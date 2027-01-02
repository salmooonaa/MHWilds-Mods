-- Faithful offline REFramework mock for editions/live-verified regression tests.
-- Models REFramework Nightly 01482 C++ behavior accurately:
--   * ScriptRunner.hpp:171-201: per-hook isolated thread.get_hook_storage() stack
--   * REFramework.cpp:1617-1642: imgui.load_font returns integer index >= 0 even when font file is missing

local M = {}

function M.new_env(opts)
    opts = opts or {}
    local env = {}
    local types = {}
    local singletons = {}
    local hooks = {}       -- [type_name .. "::" .. sig] = list of { pre = fn, post = fn }
    local hook_storage_stack = {}
    local ui_callbacks = {}
    local frame_callbacks = {}
    local reset_callbacks = {}
    local configs = {}
    local logs = { info = {}, error = {} }
    local managed_by_ptr = {}
    local next_ptr = 0x100000
    local current_thread_ctx = 0x7001

    -- Font mock state: font_mode = "none" | "bold_only" | "regular"
    local font_mode = opts.font_mode or "none"
    local loaded_fonts = {}
    local font_stack = {}
    local ui_seen_titles = {}
    local ui_seen_texts = {}

    local function register_managed(obj, addr)
        addr = addr or next_ptr
        if addr >= next_ptr then next_ptr = addr + 0x100 end
        obj.__addr = addr
        obj.get_address = function(self) return self.__addr end
        managed_by_ptr[addr] = obj
        return obj
    end

    local function make_obj(spec, addr)
        local obj = spec or {}
        obj._fields = obj._fields or {}
        obj._methods = obj._methods or {}
        function obj:get_field(name)
            if self._field_errors and self._field_errors[name] then
                error("mock field read error: " .. name)
            end
            return self._fields[name]
        end
        function obj:set_field(name, val)
            if self._set_errors and self._set_errors[name] then
                error("mock field write error: " .. name)
            end
            self._fields[name] = val
        end
        function obj:call(sig, ...)
            local fn = self._methods[sig]
            if not fn then
                -- allow bare name match
                local bare = sig:match("^([^(]+)")
                fn = bare and self._methods[bare]
            end
            if not fn then
                error("mock method not found: " .. tostring(sig))
            end
            return fn(self, ...)
        end
        return register_managed(obj, addr)
    end

    local function make_array(items, addr)
        local data = {}
        for i, v in ipairs(items or {}) do data[i - 1] = v end
        local arr = make_obj({
            _data = data,
            _size = #(items or {}),
            get_size = function(self) return self._size end,
            get_element = function(self, idx) return self._data[idx] end,
            set_element = function(self, idx, val) self._data[idx] = val end,
            _methods = {
                ["Get(System.Int32)"] = function(self, idx) return self._data[idx] end,
                ["Set(System.Int32, System.Int32)"] = function(self, idx, val) self._data[idx] = val end,
            },
        }, addr)
        return arr
    end

    local function make_bitset(max_el, initial_on, fail_off_set, sticky_off_set)
        local bits = {}
        for _, idx in ipairs(initial_on or {}) do bits[idx] = true end
        local fail_off = {}
        for _, idx in ipairs(fail_off_set or {}) do fail_off[idx] = true end
        local sticky_off = {}
        for _, idx in ipairs(sticky_off_set or {}) do sticky_off[idx] = true end
        local bs = make_obj({
            _bits = bits,
            _fail_off = fail_off,
            _sticky_off = sticky_off,
            _on_calls = 0,
            _off_calls = 0,
            _methods = {
                ["getMaxElement()"] = function() return max_el or 1024 end,
                ["isOn(System.Int32)"] = function(self, idx) return self._bits[idx] == true end,
                ["on(System.Int32)"] = function(self, idx)
                    self._on_calls = self._on_calls + 1
                    self._bits[idx] = true
                end,
                ["off(System.Int32)"] = function(self, idx)
                    self._off_calls = self._off_calls + 1
                    if self._fail_off[idx] then
                        error("simulated bitset off failure at " .. tostring(idx))
                    end
                    if not self._sticky_off[idx] then
                        self._bits[idx] = false
                    end
                end,
            },
        })
        return bs
    end

    local function define_type(type_name, methods_map, static_fields)
        local td = types[type_name] or { _name = type_name, _methods = {}, _fields = {} }
        if methods_map then
            for sig, impl in pairs(methods_map) do
                td._methods[sig] = {
                    _owner = type_name,
                    _sig = sig,
                    _impl = impl,
                    call = function(self, obj, ...)
                        if type(self._impl) == "function" then
                            return self._impl(obj, ...)
                        end
                        return nil
                    end,
                }
            end
        end
        if static_fields then
            for fname, fval in pairs(static_fields) do
                td._fields[fname] = {
                    _name = fname,
                    _val = fval,
                    is_static = function() return true end,
                    get_name = function(self) return self._name end,
                    get_data = function(self) return self._val end,
                }
            end
        end
        function td:get_method(sig)
            local m = self._methods[sig]
            if not m then
                -- Auto-create stub method so hooks can always register cleanly
                m = { _owner = self._name, _sig = sig, call = function() return nil end }
                self._methods[sig] = m
            end
            return m
        end
        function td:get_field(name)
            return self._fields[name]
        end
        function td:get_fields()
            local list = {}
            for _, f in pairs(self._fields) do list[#list + 1] = f end
            return list
        end
        types[type_name] = td
        return td
    end

    -- Expose REFramework globals in a sandboxed chunk environment
    local sandbox = setmetatable({}, { __index = _G })
    sandbox.log = {
        info = function(msg) logs.info[#logs.info + 1] = tostring(msg) end,
        error = function(msg) logs.error[#logs.error + 1] = tostring(msg) end,
    }
    sandbox.json = {
        load_file = function(path) return configs[path] end,
        dump_file = function(path, tbl)
            local copy = {}
            for k, v in pairs(tbl) do copy[k] = v end
            configs[path] = copy
            return true
        end,
    }
    sandbox.re = {
        on_draw_ui = function(fn) ui_callbacks[#ui_callbacks + 1] = fn end,
        on_frame = function(fn) frame_callbacks[#frame_callbacks + 1] = fn end,
        on_script_reset = function(fn) reset_callbacks[#reset_callbacks + 1] = fn end,
    }
    sandbox.thread = {
        get_hook_storage = function()
            return hook_storage_stack[#hook_storage_stack]
        end,
    }
    sandbox.ValueType = {
        new = function(td)
            return make_obj({ _type = td and td._name or "ValueType" })
        end,
    }
    sandbox.sdk = {
        PreHookResult = { CALL_ORIGINAL = 0, SKIP_ORIGINAL = 1 },
        find_type_definition = function(name)
            if not types[name] then define_type(name) end
            return types[name]
        end,
        get_managed_singleton = function(name)
            return singletons[name]
        end,
        is_managed_object = function(ptr)
            if type(ptr) == "table" and ptr.__addr then return true end
            return managed_by_ptr[ptr] ~= nil
        end,
        to_managed_object = function(ptr)
            if type(ptr) == "table" then return ptr end
            return managed_by_ptr[ptr]
        end,
        to_int64 = function(v)
            if type(v) == "number" then return v end
            if type(v) == "boolean" then return v and 1 or 0 end
            if type(v) == "table" and v.__addr then return v.__addr end
            error("cannot convert to int64")
        end,
        to_ptr = function(v)
            if type(v) == "table" and v.__addr then return v.__addr end
            return v
        end,
        get_thread_context = function()
            return current_thread_ctx
        end,
        hook = function(method_obj, pre_fn, post_fn)
            local key = method_obj._owner .. "::" .. method_obj._sig
            hooks[key] = hooks[key] or {}
            table.insert(hooks[key], { pre = pre_fn, post = post_fn })
            return true
        end,
    }

    -- Faithful ImGui mock modeling REFramework.cpp:1617-1642
    sandbox.imgui = {
        load_font = function(fname, size)
            for i, entry in ipairs(loaded_fonts) do
                if entry.name == fname and math.abs(entry.size - size) < 0.1 then
                    return i - 1
                end
            end
            local is_cjk = false
            if font_mode == "regular" and fname == "NotoSansSC-Regular.otf" then
                is_cjk = true
            elseif font_mode == "bold_only" and fname == "NotoSansSC-Bold.otf" then
                is_cjk = true
            elseif font_mode == "both" and (fname == "NotoSansSC-Regular.otf" or fname == "NotoSansSC-Bold.otf") then
                is_cjk = true
            end
            loaded_fonts[#loaded_fonts + 1] = { name = fname, size = size, is_cjk = is_cjk }
            return #loaded_fonts - 1 -- ALWAYS returns >= 0 (0, 1, ...) even when missing!
        end,
        push_font = function(fid)
            font_stack[#font_stack + 1] = loaded_fonts[fid + 1]
        end,
        pop_font = function()
            font_stack[#font_stack] = nil
        end,
        calc_text_size = function(text)
            local cur = font_stack[#font_stack]
            if cur and cur.is_cjk then
                -- Full-width CJK glyphs (~18px per UTF-8 char) vs half-width ASCII (~7px)
                local w = 0
                for _, cp in utf8.codes(text) do
                    w = w + ((cp > 0x7F) and 18.0 or 7.0)
                end
                return { x = w, y = 18.0 }
            else
                -- Default ASCII font: every non-ASCII char falls back to '?' (7px)
                local cnt = 0
                for _ in utf8.codes(text) do cnt = cnt + 1 end
                return { x = cnt * 7.0, y = 13.0 }
            end
        end,
        tree_node = function(title)
            ui_seen_titles[#ui_seen_titles + 1] = title
            return true
        end,
        tree_pop = function() end,
        checkbox = function(label, val)
            ui_seen_texts[#ui_seen_texts + 1] = label
            return false, val
        end,
        combo = function(label, idx)
            ui_seen_texts[#ui_seen_texts + 1] = label
            return false, idx
        end,
        slider_float = function(label, val) return false, val end,
        slider_int = function(label, val) return false, val end,
        button = function() return false end,
        same_line = function() end,
        separator = function() end,
        text = function(s) ui_seen_texts[#ui_seen_texts + 1] = s end,
        text_colored = function(s) ui_seen_texts[#ui_seen_texts + 1] = s end,
    }

    -- Invoke a hooked method with isolated per-hook storage stack (ScriptRunner.hpp:171-201)
    local function invoke_hooked(type_name, sig, args, orig_fn)
        local key = type_name .. "::" .. sig
        local list = hooks[key] or {}
        -- Nested execution of hook chain (each hook gets its own isolated storage table!)
        local function run_chain(idx)
            if idx > #list then
                if orig_fn then return orig_fn(args) end
                return nil
            end
            local h = list[idx]
            hook_storage_stack[#hook_storage_stack + 1] = {}
            local res = sandbox.sdk.PreHookResult.CALL_ORIGINAL
            if h.pre then
                res = h.pre(args)
            end
            local retval = nil
            if res ~= sandbox.sdk.PreHookResult.SKIP_ORIGINAL then
                retval = run_chain(idx + 1)
            end
            if h.post then
                retval = h.post(retval)
            end
            hook_storage_stack[#hook_storage_stack] = nil
            return retval
        end
        return run_chain(1)
    end

    function env.load_script(path)
        local chunk, err = loadfile(path, "t", sandbox)
        assert(chunk, "Failed to load script " .. path .. ": " .. tostring(err))
        return chunk()
    end

    function env.draw_ui()
        ui_seen_titles = {}
        ui_seen_texts = {}
        for _, fn in ipairs(ui_callbacks) do fn() end
        return ui_seen_titles, ui_seen_texts
    end

    function env.step_frame(n)
        for _ = 1, (n or 1) do
            for _, fn in ipairs(frame_callbacks) do fn() end
        end
    end

    function env.trigger_script_reset()
        for _, fn in ipairs(reset_callbacks) do fn() end
    end

    function env.reset_scripts()
        env.trigger_script_reset()
        for k in pairs(hooks) do hooks[k] = nil end
        ui_callbacks = {}
        frame_callbacks = {}
        reset_callbacks = {}
        hook_storage_stack = {}
    end

    function env.set_config(path, tbl) configs[path] = tbl end
    function env.get_config(path) return configs[path] end
    function env.set_singleton(name, obj) singletons[name] = obj end
    function env.set_thread(tid) current_thread_ctx = tid end
    env.define_type = define_type
    env.make_obj = make_obj
    env.make_array = make_array
    env.make_bitset = make_bitset
    env.invoke_hooked = invoke_hooked
    env.logs = logs
    env.hooks = hooks
    env.sandbox = sandbox
    return env
end

return M
