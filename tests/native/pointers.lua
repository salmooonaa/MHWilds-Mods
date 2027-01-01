-- Optional offline adapter for the ordinary release fixtures. Give Lua the same
-- argument types as ScriptRunner, while keeping the fake managed objects private.
local objects, addresses, serial = {}, {}, 0
local wrapped = setmetatable({}, {__mode="kv"})
local inner = setmetatable({}, {__mode="k"})
local dispatch, meta = {}, {}
local depth = 0
local function inject(object, key)
    return wire.fault and depth > 0 and wire.fault(object, key)
end
local function unwrap(v)
    return inner[v] or v
end
local function wrap(value)
    if type(value) ~= "table" then return value end
    local existing = wrapped[value]
    if existing then return existing end
    local handle = wire.box(meta)
    inner[handle], wrapped[value] = value, handle
    return handle
end
function meta:__len()
    return #inner[self]
end
function meta:__index(key)
    local value = inner[self][key]
    if math.type(key) == "integer" then return wrap(value) end
    if type(value) ~= "function" then return nil end
    if not dispatch[key] then
        dispatch[key] = function(handle, ...)
            local object = assert(inner[handle], "missing receiver")
            if inject(object, key) then return nil end
            local args = table.pack(...)
            for i = 1, args.n do args[i] = unwrap(args[i]) end
            local result = object[key](object, table.unpack(args, 1, args.n))
            if key == "get_function" and type(result) == "number" then return wire.ptr(result) end
            return wrap(result)
        end
    end
    return dispatch[key]
end
local function encode(obj)
    if obj == nil then return wire.ptr(0) end
    if type(obj) == "number" then return wire.ptr(obj) end
    if not addresses[obj] then
        serial = serial + 1
        local p = wire.ptr(0x123400000000 + serial * 16)
        objects[p], addresses[obj] = obj, p
    end
    return addresses[obj]
end
local function decode(p)
    if inner[p] then return inner[p] end
    if type(p) ~= "userdata" then return p end
    return objects[p] or wire.integer(p)
end
local function install(sdk)
    local valid, managed, hook, ptr = sdk.is_managed_object, sdk.to_managed_object, sdk.hook, sdk.to_ptr
    local context, find, singleton = sdk.get_thread_context, sdk.find_type_definition, sdk.get_managed_singleton
    sdk.find_type_definition = function(name) return wrap(find(name)) end
    if singleton then
        sdk.get_managed_singleton = function(name) return wrap(singleton(name)) end
    end
    sdk.get_thread_context = function()
        if inject(sdk, "sdk.get_thread_context") then return wire.ptr(0) end
        return encode(context())
    end
    sdk.to_int64 = function(p)
        if inject(sdk, "sdk.to_int64") then return nil end
        return wire.integer(p)
    end
    sdk.is_managed_object = function(p)
        if inject(sdk, "sdk.is_managed_object") then return false end
        return valid(decode(p))
    end
    sdk.to_managed_object = function(p)
        if inject(sdk, "sdk.to_managed_object") then return nil end
        return wrap(managed(decode(p)))
    end
    if ptr then
        sdk.to_ptr = function(v)
            if inject(sdk, "sdk.to_ptr") then return nil end
            local value = ptr(unwrap(v))
            if value ~= nil then return encode(value) end
        end
    end
    sdk.hook = function(m, before, after)
        m = unwrap(m)
        local first = m:is_static() and 2 or 3
        local count = m:get_num_params() + first - 1
        local params = m:get_param_types()
        local returns = m:get_return_type():get_full_name()
        return hook(m, function(args)
            local slots, saved = {}, {}
            for i = 1, count do
                local v = args[i]
                local td = params[i - first + 1]
                local kind = td and td:get_full_name()
                if math.type(v) == "integer" and td and (kind == "System.Int32" or
                    (td.is_enum and td:is_enum()) or kind == "app.EnemyDef.SYNC_TYPE" or
                    kind == "app.ArmorDef.SERIES" or kind == "app.ArmorDef.ARMOR_PARTS" or kind == "app.CharacterDef.GENDER") then
                    v = 0x0753000000000000 | (v & 0xffffffff)
                end
                slots[i] = encode(v)
                saved[i] = slots[i]
            end
            depth = depth + 1
            wire.pre(before, slots, count)
            depth = depth - 1
            for i = 1, count do
                if slots[i] ~= saved[i] then args[i] = decode(slots[i]) end
            end
        end, function(ret)
            local p = encode(ret)
            if returns == "System.Boolean" then
                p = encode((ret & 0xff) | 0x30770000007b2300)
            elseif returns == "System.UInt32" then
                p = encode((ret & 0xffffffff) | 0x4576000000000000)
            end
            depth = depth + 1
            local output = wire.invoke(after, p)
            depth = depth - 1
            if output == p then return ret end
            return decode(output)
        end)
    end
end

assert(type(wire.ptr(0)) == "userdata" and wire.ptr(0) and wire.integer(wire.ptr(-1)) == -1)
local example = wrap({fields={hidden=true}, get_address=function() return 7 end})
assert(type(example)=="userdata" and example.fields==nil and example:get_address()==7)
setmetatable(_G, {__newindex=function(t, key, value)
    if key == "sdk" then
        setmetatable(t, nil)
        install(value)
    end
    rawset(t, key, value)
end})
