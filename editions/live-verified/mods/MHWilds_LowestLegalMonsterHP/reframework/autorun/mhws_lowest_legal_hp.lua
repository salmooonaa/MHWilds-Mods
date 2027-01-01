-- MHWilds_LowestLegalMonsterHP
-- Locks spawned monster HP random tier to the lowest legal non-zero probability tier
-- defined in app.user_data.EmParamDifficulty2 (Solo / Quest Host only).
-- Standalone REFramework Lua script (no external library dependencies).

local MOD_ID = "mhws_lowest_legal_hp"
local CONFIG_PATH = MOD_ID .. ".json"
local VERSION = "1.0.3"

--------------------------------------------------------------------------------
-- Configuration
--------------------------------------------------------------------------------
local config = {
    enabled = true,
    boss_only = true,
    debug_log = false,
}

local function save_config()
    pcall(json.dump_file, CONFIG_PATH, config)
end

local function load_config()
    local ok, loaded = pcall(json.load_file, CONFIG_PATH)
    if ok and type(loaded) == "table" then
        for k, v in pairs(loaded) do
            if config[k] ~= nil and type(v) == type(config[k]) then
                config[k] = v
            end
        end
    else
        save_config()
    end
end

load_config()

--------------------------------------------------------------------------------
-- CJK Font Loader (reuses existing NotoSansSC font, falls back to English)
--------------------------------------------------------------------------------
local CJK_RANGES = {
    0x0020, 0x00FF,
    0x2000, 0x206F,
    0x3000, 0x30FF,
    0x4E00, 0x9FAF,
    0xFF00, 0xFFEF,
    0,
}

local ui_font = nil
local use_zh = false

do
    if type(imgui.load_font) == "function" then
        for _, fname in ipairs({ "NotoSansSC-Regular.otf", "NotoSansSC-Bold.otf" }) do
            local ok, f = pcall(imgui.load_font, fname, 18, CJK_RANGES)
            if ok and f then
                ui_font = f
                use_zh = true
                break
            end
        end
    end
end

local function T(zh, en)
    return use_zh and zh or en
end

--------------------------------------------------------------------------------
-- Safe SDK Helpers
--------------------------------------------------------------------------------
local function find_method(type_name, sig)
    local td = sdk.find_type_definition(type_name)
    if not td then return nil end
    local ok, m = pcall(td.get_method, td, sig)
    return ok and m or nil
end

local function safe_to_managed(ptr)
    if ptr == nil then return nil end
    local ok, obj = pcall(sdk.to_managed_object, ptr)
    if ok and obj ~= nil then
        return obj
    end
    local ok2, deref_obj = pcall(function()
        local slot = sdk.to_valuetype(ptr, "System.UInt64")
        local addr = slot and slot:get_field("m_value") or nil
        if not addr or addr == 0 then return nil end
        return sdk.to_managed_object(addr)
    end)
    if ok2 and deref_obj ~= nil then
        return deref_obj
    end
    return nil
end

local function safe_get_prop(obj, prop_name)
    if not obj then return nil end
    local ok_m, val_m = pcall(function() return obj:call("get_" .. prop_name .. "()") end)
    if ok_m and val_m ~= nil then return val_m end
    for _, fname in ipairs({
        "<" .. prop_name .. ">k__BackingField",
        "<_" .. prop_name .. ">k__BackingField",
        "_" .. prop_name,
        prop_name,
    }) do
        local ok_f, val_f = pcall(function() return obj:get_field(fname) end)
        if ok_f and val_f ~= nil then return val_f end
    end
    return nil
end

local function unbox_int(v)
    if v == nil then return nil end
    if type(v) == "number" then return v end
    local ok, mv = pcall(function() return v:get_field("m_value") end)
    if ok and type(mv) == "number" then return mv end
    return tonumber(v)
end

local function get_array_int32(arr, idx)
    if not arr then return nil end
    local ok, v = pcall(function() return arr:get_element(idx) end)
    if not ok then return nil end
    return unbox_int(v)
end

local function set_array_int32(arr, idx, val)
    local attempts = {
        function() arr:set_element(idx, val) end,
        function() arr[idx] = val end,
        function() arr:call("Set(System.Int32, System.Int32)", idx, val) end,
    }
    for _, fn in ipairs(attempts) do
        local ok = pcall(fn)
        if ok then
            local cur = get_array_int32(arr, idx)
            if cur == val then return true end
        end
    end
    return false
end

local M_EnemyName = find_method("app.EnemyDef", "EnemyName(app.EnemyDef.ID)")
local M_MsgGet = find_method("via.gui.message", "get(System.Guid)")
local M_GetDiffRateRandom = find_method("app.EnemyUtil", "getDifficultyRateRandom(app.cEnemyContextHolder, app.EnemyDef.DIFFICULTY_RANDOM_TYPE)")
local M_GetMaxHealthDiff = find_method("app.EnemyUtil", "getMaxHealth_Difficulty(app.cEnemyContextHolder, System.Boolean)")

local enemy_name_cache = {}
local function get_enemy_name(em_id)
    if type(em_id) ~= "number" then return "Unknown" end
    if enemy_name_cache[em_id] then return enemy_name_cache[em_id] end
    local name = string.format("EmID_%d", em_id)
    if M_EnemyName and M_MsgGet then
        local ok, s = pcall(function()
            local guid = M_EnemyName:call(nil, em_id)
            if not guid then return nil end
            local txt = M_MsgGet:call(nil, guid)
            if type(txt) == "string" and #txt > 0 and not txt:find("#Rejected#", 1, true) then
                return txt
            end
            return nil
        end)
        if ok and s then name = s end
    end
    enemy_name_cache[em_id] = name
    return name
end

local function log_debug(msg)
    if config.debug_log then
        log.info("[" .. MOD_ID .. "] " .. msg)
    end
end

--------------------------------------------------------------------------------
-- Difficulty2 Table Introspection (Zero Hardcoded Assumptions)
--------------------------------------------------------------------------------
local TIER_LABELS = { "M3 (-3)", "M2 (-2)", "M1 (-1)", "0 (Base)", "P1 (+1)", "P2 (+2)", "P3 (+3)" }
local PROB_FIELDS = { "_ProbM3", "_ProbM2", "_ProbM1", "_Prob0", "_ProbP1", "_ProbP2", "_ProbP3" }
local VAL_FIELDS  = { "_ValueM3", "_ValueM2", "_ValueM1", "_Value0", "_ValueP1", "_ValueP2", "_ValueP3" }

local diff_cache = {
    initialized = false,
    index_base = -3,
    health_rates = {},
    prob_tables = {},
    last_error = nil,
}

local function rebuild_lowest_tier_vals()
    for _, entry in pairs(diff_cache.prob_tables) do
        entry.lowest_tier_val = (entry.lowest_slot - 1) + diff_cache.index_base
    end
end

local function init_difficulty_tables()
    if diff_cache.initialized then return true end
    local ok, err = pcall(function()
        local em_mgr = sdk.get_managed_singleton("app.EnemyManager")
        if not em_mgr then return end
        local setting = em_mgr:get_field("_Setting")
        if not setting then return end
        local diff2 = setting:get_field("_Difficulty2")
        if not diff2 then return end

        local rate_arr = diff2:get_field("_RandomRateTblArray")
        local prob_arr = diff2:get_field("_RandomProbabilityTblArray")
        if not rate_arr or not prob_arr then return end

        local health_rate_tbl = rate_arr:get_element(0)
        if health_rate_tbl then
            for i = 1, 7 do
                diff_cache.health_rates[i] = tonumber(health_rate_tbl:get_field(VAL_FIELDS[i])) or 1.0
            end
        end

        local prob_count = prob_arr:get_size()
        local detected_base = nil
        for r = 0, prob_count - 1 do
            local ptbl = prob_arr:get_element(r)
            if ptbl then
                local p_m3 = tonumber(ptbl:get_field("_ProbM3")) or 0
                local p_0  = tonumber(ptbl:get_field("_Prob0")) or 0
                if p_0 > 0 and p_m3 ~= p_0 then
                    local ok0, v0 = pcall(function() return ptbl:call("getProb(System.Int32)", 0) end)
                    local ok3, v3 = pcall(function() return ptbl:call("getProb(System.Int32)", 3) end)
                    if ok0 and ok3 then
                        if v3 == p_0 and v0 == p_m3 then
                            detected_base = 0
                            break
                        elseif v0 == p_0 then
                            detected_base = -3
                            break
                        end
                    end
                end
            end
        end
        diff_cache.index_base = detected_base or -3

        for r = 0, prob_count - 1 do
            local ptbl = prob_arr:get_element(r)
            if ptbl then
                local probs = {}
                local best_slot = 4
                local best_rate = math.huge
                for i = 1, 7 do
                    local p = tonumber(ptbl:get_field(PROB_FIELDS[i])) or 0
                    probs[i] = p
                    if p > 0 then
                        local rate = diff_cache.health_rates[i] or 1.0
                        if rate < best_rate then
                            best_rate = rate
                            best_slot = i
                        end
                    end
                end
                diff_cache.prob_tables[r] = {
                    probs = probs,
                    lowest_slot = best_slot,
                    lowest_tier_val = (best_slot - 1) + diff_cache.index_base,
                    lowest_rate = diff_cache.health_rates[best_slot] or 1.0,
                }
            end
        end

        diff_cache.initialized = true
        diff_cache.last_error = nil
    end)
    if not ok then
        diff_cache.last_error = tostring(err)
    end
    return diff_cache.initialized
end

local function tier_val_to_label(val)
    val = unbox_int(val)
    if type(val) ~= "number" then return "?" end
    local slot = (val - diff_cache.index_base) + 1
    if slot >= 1 and slot <= 7 then
        return string.format("%s [%d]", TIER_LABELS[slot], val)
    end
    return tostring(val)
end

local function verify_encoding_with_holder(holder, arr)
    if not M_GetDiffRateRandom or not holder or not arr then return end
    local ok, cur_rate = pcall(function() return M_GetDiffRateRandom:call(nil, holder, 0) end)
    local raw_val = get_array_int32(arr, 0)
    if not ok or type(cur_rate) ~= "number" or type(raw_val) ~= "number" then return end

    local slot_if_0 = raw_val + 1
    local slot_if_m3 = raw_val + 4
    local err_0 = (slot_if_0 >= 1 and slot_if_0 <= 7) and math.abs((diff_cache.health_rates[slot_if_0] or 99) - cur_rate) or 99
    local err_m3 = (slot_if_m3 >= 1 and slot_if_m3 <= 7) and math.abs((diff_cache.health_rates[slot_if_m3] or 99) - cur_rate) or 99

    if err_0 < 0.0005 and err_m3 > 0.0005 and diff_cache.index_base ~= 0 then
        diff_cache.index_base = 0
        rebuild_lowest_tier_vals()
    elseif err_m3 < 0.0005 and err_0 > 0.0005 and diff_cache.index_base ~= -3 then
        diff_cache.index_base = -3
        rebuild_lowest_tier_vals()
    end
end

--------------------------------------------------------------------------------
-- State Tracking & History
--------------------------------------------------------------------------------
local ctx_meta = {}
local recent_logs = {}
local MAX_LOGS = 25
local hook_status = {}

local function push_history(entry)
    table.insert(recent_logs, 1, entry)
    if #recent_logs > MAX_LOGS then
        table.remove(recent_logs)
    end
end

local function trim_meta_if_needed()
    local count = 0
    for _ in pairs(ctx_meta) do count = count + 1 end
    if count > 512 then
        ctx_meta = {}
    end
end

local function try_lock_context_hp(ctx, holder, source_tag)
    if not config.enabled then return nil end
    if not ctx or not holder then return nil end
    if not init_difficulty_tables() then return nil end

    -- Strict Solo / Host check
    local ok_m, is_master = pcall(function() return holder:call("get_IsMaster()") end)
    if not ok_m or not is_master then
        return nil
    end

    local ok_b, is_boss = pcall(function() return ctx:call("get_IsBoss()") end)
    if config.boss_only and (not ok_b or not is_boss) then
        return nil
    end

    local addr = ctx:get_address()
    local meta = ctx_meta[addr]
    if not meta or meta.fromNet then
        return nil
    end
    -- Avoid duplicate history records when create5 wraps create3
    if meta.locked and source_tag == "create5" then
        return nil
    end

    local arr = ctx:get_field("DifficultyRandomArray")
    if not arr then return nil end
    local ok_sz, sz = pcall(function() return arr:get_size() end)
    if not ok_sz or sz < 1 then return nil end

    verify_encoding_with_holder(holder, arr)

    local range_idx = meta.rangeIdx
    if range_idx == nil then return nil end

    local tbl_info = diff_cache.prob_tables[range_idx]
    if not tbl_info then return nil end

    local orig_tier = get_array_int32(arr, 0)
    local target_tier = tbl_info.lowest_tier_val
    local orig_rate = nil
    if M_GetDiffRateRandom then
        local ok_r, r = pcall(function() return M_GetDiffRateRandom:call(nil, holder, 0) end)
        if ok_r then orig_rate = r end
    end

    local wrote = false
    if orig_tier ~= target_tier then
        wrote = set_array_int32(arr, 0, target_tier)
    end

    local new_rate = orig_rate
    if M_GetDiffRateRandom then
        local ok_r, r = pcall(function() return M_GetDiffRateRandom:call(nil, holder, 0) end)
        if ok_r then new_rate = r end
    end

    local em_id = meta.emId
    if em_id == nil then
        pcall(function()
            local basic = ctx:get_field("Basic")
            if basic then em_id = basic:get_field("EmID") end
        end)
    end

    meta.locked = true
    meta.origTier = meta.origTier or orig_tier
    meta.newTier = target_tier

    local rec = {
        time = os.date("%H:%M:%S"),
        source = source_tag,
        em_id = em_id,
        name = get_enemy_name(em_id),
        range_idx = range_idx,
        orig_tier = orig_tier,
        target_tier = target_tier,
        orig_rate = orig_rate or 0,
        new_rate = new_rate or 0,
        max_hp = nil,
        wrote = wrote,
    }

    log_debug(string.format(
        "[%s] Boss %s (EmID=%s, Range=%d): tier %s -> %s | rate %.4f -> %.4f | wrote=%s",
        source_tag, rec.name, tostring(em_id), range_idx,
        tier_val_to_label(orig_tier), tier_val_to_label(target_tier),
        rec.orig_rate, rec.new_rate, tostring(wrote)
    ))

    return rec
end

--------------------------------------------------------------------------------
-- Hooks Installation
--------------------------------------------------------------------------------
local function install_hook(type_name, sig, pre_fn, post_fn)
    local m = find_method(type_name, sig)
    if not m then
        hook_status[type_name .. "::" .. sig] = "NOT FOUND"
        log.error("[" .. MOD_ID .. "] Method not found: " .. type_name .. "::" .. sig)
        return false
    end
    local ok, err = pcall(sdk.hook, m,
        function(args)
            if pre_fn then
                local pok, res = pcall(pre_fn, args)
                if not pok then
                    log.error("[" .. MOD_ID .. "] pre-hook error in " .. sig .. ": " .. tostring(res))
                elseif res ~= nil then
                    return res
                end
            end
            return sdk.PreHookResult.CALL_ORIGINAL
        end,
        function(retval)
            if post_fn then
                local pok, res = pcall(post_fn, retval)
                if not pok then
                    log.error("[" .. MOD_ID .. "] post-hook error in " .. sig .. ": " .. tostring(res))
                elseif res ~= nil then
                    return res
                end
            end
            return retval
        end
    )
    hook_status[type_name .. "::" .. sig] = ok and "OK" or ("ERR: " .. tostring(err))
    return ok
end

local function make_create_hooks(arg_index, tag)
    local function pre(args)
        local storage = thread.get_hook_storage()
        storage["create_meta_" .. tag] = nil
        local create_arg = safe_to_managed(args[arg_index])
        if not create_arg then return end

        local range_idx = safe_get_prop(create_arg, "DifficultyAdjustRange")
        local net_arr = safe_get_prop(create_arg, "DifficultyRandomArrayForReceiveNet")
        local em_id = safe_get_prop(create_arg, "EmID")
        storage["create_meta_" .. tag] = {
            rangeIdx = range_idx,
            fromNet = (net_arr ~= nil),
            emId = em_id,
        }
    end

    local function post(retval)
        local storage = thread.get_hook_storage()
        local meta = storage["create_meta_" .. tag]
        storage["create_meta_" .. tag] = nil
        if not meta then return retval end

        local manage_info = safe_to_managed(retval)
        if not manage_info then return retval end

        local holder = safe_get_prop(manage_info, "Context")
        if not holder then return retval end
        local ctx = holder:get_field("_Em")
        if not ctx then return retval end

        local addr = ctx:get_address()
        trim_meta_if_needed()
        if not ctx_meta[addr] then
            ctx_meta[addr] = meta
        else
            ctx_meta[addr].rangeIdx = ctx_meta[addr].rangeIdx or meta.rangeIdx
            ctx_meta[addr].emId = ctx_meta[addr].emId or meta.emId
        end

        local rec = try_lock_context_hp(ctx, holder, tag)
        if rec then
            local ch = safe_get_prop(manage_info, "Character")
            if ch then
                local hm = ch:call("get_HealthMgr()")
                if hm then rec.max_hp = hm:call("get_MaxHealth()") end
            end
            push_history(rec)
        end
        return retval
    end

    return pre, post
end

do
    local pre5, post5 = make_create_hooks(5, "create5")
    install_hook(
        "app.EnemyManager",
        "create(app.EnemyDef.CONTEXT_SUB_CATEGORY, System.Int32, app.cContextCreateArg_Enemy, app.EnemyDef.SYNC_TYPE, via.GameObject)",
        pre5, post5
    )

    local pre3, post3 = make_create_hooks(4, "create3")
    install_hook(
        "app.EnemyManager",
        "create(System.Int32, app.cContextCreateArg_Enemy, app.EnemyDef.SYNC_TYPE)",
        pre3, post3
    )
end

install_hook(
    "app.cEnemyContext",
    "applyDifficulty_Health(app.cEnemyContextHolder)",
    function(args)
        local storage = thread.get_hook_storage()
        storage["apply_rec"] = nil
        storage["apply_holder"] = nil

        local ctx = safe_to_managed(args[2])
        local holder = safe_to_managed(args[3])
        if not ctx or not holder then return end

        local meta = ctx_meta[ctx:get_address()]
        if meta and meta.locked then return end

        local rec = try_lock_context_hp(ctx, holder, "applyHP")
        if rec then
            storage["apply_rec"] = rec
            storage["apply_holder"] = holder
        end
    end,
    function(retval)
        local storage = thread.get_hook_storage()
        local rec = storage["apply_rec"]
        local holder = storage["apply_holder"]
        storage["apply_rec"] = nil
        storage["apply_holder"] = nil

        if rec and holder then
            if M_GetMaxHealthDiff and (rec.range_idx or 0) > 0 then
                local ok_hp, hp = pcall(function() return M_GetMaxHealthDiff:call(nil, holder, false) end)
                if ok_hp then rec.max_hp = hp end
            end
            push_history(rec)
        end
        return retval
    end
)

--------------------------------------------------------------------------------
-- Live Scene Monster Scanner
--------------------------------------------------------------------------------
local function collect_active_bosses()
    local list = {}
    pcall(function()
        local em_mgr = sdk.get_managed_singleton("app.EnemyManager")
        if not em_mgr then return end
        local dyn = em_mgr:get_field("_EnemyCharacterValidList")
        if not dyn then
            dyn = em_mgr:call("get_EnemyCharacterValidList_Old()")
        end
        if not dyn then return end
        local raw_arr = dyn:get_field("_Array")
        local cnt = tonumber(dyn:get_field("_Count")) or 0
        if not raw_arr or cnt <= 0 then return end
        for i = 0, cnt - 1 do
            local info = raw_arr:get_element(i)
            if info then
                local holder = safe_get_prop(info, "Context")
                local ch = safe_get_prop(info, "Character")
                local ctx = holder and holder:get_field("_Em") or nil
                if ctx and ctx:call("get_IsBoss()") then
                    local em_id = nil
                    pcall(function()
                        local basic = ctx:get_field("Basic")
                        if basic then em_id = basic:get_field("EmID") end
                    end)
                    local is_master = holder:call("get_IsMaster()")
                    local diff_arr = ctx:get_field("DifficultyRandomArray")
                    local hp_tier = (diff_arr and diff_arr:get_size() > 0) and get_array_int32(diff_arr, 0) or nil
                    local atk_tier = (diff_arr and diff_arr:get_size() > 1) and get_array_int32(diff_arr, 1) or nil
                    local hp_rate = M_GetDiffRateRandom and M_GetDiffRateRandom:call(nil, holder, 0) or nil
                    local cur_hp, max_hp = nil, nil
                    if ch then
                        local hm = ch:call("get_HealthMgr()")
                        if hm then
                            cur_hp = hm:call("get_Health()")
                            max_hp = hm:call("get_MaxHealth()")
                        end
                    end
                    local meta = ctx_meta[ctx:get_address()]
                    list[#list + 1] = {
                        name = get_enemy_name(em_id),
                        is_master = is_master,
                        hp_tier = hp_tier,
                        atk_tier = atk_tier,
                        hp_rate = hp_rate,
                        cur_hp = cur_hp,
                        max_hp = max_hp,
                        range_idx = meta and meta.rangeIdx or nil,
                        orig_tier = meta and meta.origTier or nil,
                    }
                end
            end
        end
    end)
    return list
end

--------------------------------------------------------------------------------
-- ImGui UI
--------------------------------------------------------------------------------
local show_tables = false
local show_active = false

re.on_draw_ui(function()
    if ui_font then imgui.push_font(ui_font) end

    local title = T(
        "怪物血量固定最低档位 (Lowest Legal Monster HP) v" .. VERSION,
        "Lowest Legal Monster HP v" .. VERSION
    )

    if imgui.tree_node(title) then
        init_difficulty_tables()

        local changed = false
        local c1, v1 = imgui.checkbox(
            T("启用：锁定怪物血量为当前任务合法最低档位（仅单人/房主生效）", "Enable: Lock Monster HP to Lowest Legal Tier (Solo/Host Only)"),
            config.enabled
        )
        if c1 then config.enabled = v1; changed = true end

        local c2, v2 = imgui.checkbox(
            T("仅对大型怪物 (Boss) 生效", "Large Monsters (Boss) Only"),
            config.boss_only
        )
        if c2 then config.boss_only = v2; changed = true end

        local c3, v3 = imgui.checkbox(
            T("输出调试日志", "Debug Logging"),
            config.debug_log
        )
        if c3 then config.debug_log = v3; changed = true end

        if changed then save_config() end

        imgui.separator()
        if diff_cache.initialized then
            imgui.text(string.format(
                T("难度表状态：已加载 (全怪物与全任务自动适配)", "Difficulty2 Tables: Loaded (Auto-adapts to all monsters & quests)")
            ))
        else
            imgui.text(T("难度表状态：等待进入游戏加载...", "Difficulty2 Tables: Waiting for game..."))
        end

        local _, sa = imgui.checkbox(T("实时查看当前场上大型怪物血量", "Inspect Active Large Monsters"), show_active)
        show_active = sa
        if show_active then
            local bosses = collect_active_bosses()
            if #bosses == 0 then
                imgui.text(T("  （当前地图无已加载的大型怪物）", "  (No active large monsters loaded)"))
            else
                for _, b in ipairs(bosses) do
                    imgui.text(string.format(
                        "  %s | %s | Range=%s | HP=%s (原:%s) | ATK=%s | 倍率=%.2f | %.0f/%.0f",
                        tostring(b.name),
                        b.is_master and T("房主", "Master") or T("客机", "Client"),
                        tostring(b.range_idx or "?"),
                        tier_val_to_label(b.hp_tier),
                        b.orig_tier and tier_val_to_label(b.orig_tier) or "-",
                        tier_val_to_label(b.atk_tier),
                        b.hp_rate or 0,
                        b.cur_hp or 0,
                        b.max_hp or 0
                    ))
                end
            end
        end

        if imgui.tree_node(T("最近锁定记录 (" .. tostring(#recent_logs) .. ")", "Recent HP Locks (" .. tostring(#recent_logs) .. ")")) then
            if #recent_logs == 0 then
                imgui.text(T("  （暂无记录：请接取任务或刷新怪物后查看）", "  (No records yet)"))
            else
                for _, r in ipairs(recent_logs) do
                    imgui.text(string.format(
                        "  [%s] %s | Range=%d | %s -> %s | 倍率 %.2f -> %.2f | MaxHP=%s",
                        r.time,
                        tostring(r.name),
                        r.range_idx or -1,
                        tier_val_to_label(r.orig_tier),
                        tier_val_to_label(r.target_tier),
                        r.orig_rate or 0,
                        r.new_rate or 0,
                        r.max_hp and string.format("%.0f", r.max_hp) or "?"
                    ))
                end
            end
            imgui.tree_pop()
        end

        local _, st = imgui.checkbox(T("查看游戏原生血量档位表与 Hook 状态", "Show Native Difficulty2 Tables & Hook Status"), show_tables)
        show_tables = st
        if show_tables then
            local rate_parts = {}
            for i = 1, 7 do
                rate_parts[#rate_parts + 1] = string.format("%s=%.2f", TIER_LABELS[i], diff_cache.health_rates[i] or 0)
            end
            imgui.text("  " .. table.concat(rate_parts, " | "))

            local keys = {}
            for k in pairs(diff_cache.prob_tables) do keys[#keys + 1] = k end
            table.sort(keys)
            for _, r in ipairs(keys) do
                local info = diff_cache.prob_tables[r]
                imgui.text(string.format(
                    "  Range %d: [%d,%d,%d,%d,%d,%d,%d] => 最低=%s (×%.2f)",
                    r,
                    info.probs[1], info.probs[2], info.probs[3], info.probs[4],
                    info.probs[5], info.probs[6], info.probs[7],
                    TIER_LABELS[info.lowest_slot], info.lowest_rate
                ))
            end

            for k, v in pairs(hook_status) do
                imgui.text("  " .. k .. " => " .. v)
            end
        end

        imgui.tree_pop()
    end

    if ui_font then imgui.pop_font() end
end)

log.info(string.format("[%s] Loaded v%s (use_zh=%s)", MOD_ID, VERSION, tostring(use_zh)))
