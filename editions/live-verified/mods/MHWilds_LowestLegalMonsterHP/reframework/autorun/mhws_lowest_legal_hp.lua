-- MHWilds_LowestLegalMonsterHP
-- Locks newly spawned monster HP random tier to the lowest legal non-zero probability tier
-- defined in app.user_data.EmParamDifficulty2 (Solo or Initial Quest Host only).
-- Never modifies existing monsters or monsters in a quest where local player started as guest
-- and later inherited host via host migration.
-- Standalone REFramework Lua script (no external library dependencies).

local MOD_ID = "mhws_lowest_legal_hp"
local CONFIG_PATH = MOD_ID .. ".json"
local VERSION = "1.0.5"
local STORAGE_KEY = "__" .. MOD_ID .. "_ctx"
local APPLY_KEY = "__" .. MOD_ID .. "_apply"

--------------------------------------------------------------------------------
-- Configuration
--------------------------------------------------------------------------------
local config = {
    enabled = true,
    boss_only = true,
    allow_quest_host = true, -- When true: Solo + Initial Quest Host; when false: Solo only
    ui_lang = "auto",        -- "auto" (English unless verified CJK font), "en", "zh"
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
                if k == "ui_lang" then
                    if v == "auto" or v == "en" or v == "zh" then
                        config[k] = v
                    end
                else
                    config[k] = v
                end
            end
        end
    else
        save_config()
    end
end

load_config()

--------------------------------------------------------------------------------
-- Reliable CJK Font Loader (verifies real glyph width; never assumes index 0 == CJK)
--------------------------------------------------------------------------------
local CJK_RANGES = {
    0x0020, 0x00FF,
    0x2000, 0x206F,
    0x3000, 0x30FF,
    0x4E00, 0x9FAF,
    0xFF00, 0xFFEF,
    0,
}

local FONT_CANDIDATES = { "NotoSansSC-Regular.otf", "NotoSansSC-Bold.otf" }
local font_candidates_loaded = {}
local font_probe_attempts = 0
local ui_font = nil
local cjk_font_ready = false
local loaded_font_name = nil

do
    if imgui and type(imgui.load_font) == "function" then
        for _, fname in ipairs(FONT_CANDIDATES) do
            local ok, f = pcall(imgui.load_font, fname, 18, CJK_RANGES)
            if ok and type(f) == "number" and f >= 0 then
                font_candidates_loaded[#font_candidates_loaded + 1] = { name = fname, id = f }
            end
        end
    end
end

local function font_renders_cjk(font_id)
    if not imgui or type(imgui.push_font) ~= "function" or type(imgui.pop_font) ~= "function"
        or type(imgui.calc_text_size) ~= "function" then
        return false
    end
    local ok, is_cjk = pcall(function()
        imgui.push_font(font_id)
        local ok2, res = pcall(function()
            local s_cjk = imgui.calc_text_size("怪物猎人荒野")
            local s_q   = imgui.calc_text_size("??????")
            local w_cjk = s_cjk and (s_cjk.x or s_cjk[1]) or 0
            local w_q   = s_q   and (s_q.x   or s_q[1])   or 0
            -- Missing glyphs render as FallbackGlyph ('?') so w_cjk == w_q.
            -- Real CJK fonts render full-width ideographs noticeably wider than '?'.
            return type(w_cjk) == "number" and type(w_q) == "number"
                and w_cjk > 0 and w_q > 0
                and math.abs(w_cjk - w_q) > 2.0
                and w_cjk > w_q * 1.2
        end)
        pcall(imgui.pop_font)
        return ok2 and res == true
    end)
    return ok and is_cjk == true
end

local function ensure_font_probed()
    if cjk_font_ready or font_probe_attempts >= 3 then return end
    font_probe_attempts = font_probe_attempts + 1
    for _, cand in ipairs(font_candidates_loaded) do
        if font_renders_cjk(cand.id) then
            ui_font = cand.id
            cjk_font_ready = true
            loaded_font_name = cand.name
            return
        end
    end
end

local function use_zh_ui()
    if config.ui_lang == "en" then return false end
    if config.ui_lang == "zh" then return true end
    return cjk_font_ready
end

local function T(zh, en)
    return use_zh_ui() and zh or en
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

local function find_enum_const(type_name, field_name, fallback)
    local td = sdk.find_type_definition(type_name)
    if not td then return fallback end
    local ok_f, f = pcall(td.get_field, td, field_name)
    if not ok_f or not f then return fallback end
    local ok_v, v = pcall(f.get_data, f, nil)
    if ok_v and type(v) == "number" then return v end
    return fallback
end

local function safe_to_managed(ptr)
    if ptr == nil then return nil end
    if type(sdk.is_managed_object) == "function" then
        local ok_is, is_m = pcall(sdk.is_managed_object, ptr)
        if ok_is and not is_m then return nil end
    end
    local ok, obj = pcall(sdk.to_managed_object, ptr)
    if ok and obj ~= nil then
        return obj
    end
    return nil
end

local function safe_address(obj)
    if not obj then return nil end
    local ok, addr = pcall(obj.get_address, obj)
    if ok and type(addr) == "number" and addr ~= 0 then
        return addr
    end
    return nil
end

local function safe_field_strict(obj, field_name)
    if not obj then return false, nil end
    local ok, val = pcall(function() return obj:get_field(field_name) end)
    if not ok then return false, nil end
    return true, val
end

local function safe_prop_strict(obj, prop_name)
    if not obj then return false, nil end
    local ok_m, val_m = pcall(function() return obj:call("get_" .. prop_name .. "()") end)
    if ok_m then return true, val_m end
    for _, fname in ipairs({
        "<" .. prop_name .. ">k__BackingField",
        "<_" .. prop_name .. ">k__BackingField",
        "_" .. prop_name,
        prop_name,
    }) do
        local ok_f, val_f = pcall(function() return obj:get_field(fname) end)
        if ok_f then return true, val_f end
    end
    return false, nil
end

local function unbox_int(v)
    if v == nil then return nil end
    if type(v) == "number" then
        if v == v and v ~= math.huge and v ~= -math.huge and math.floor(v) == v then
            return math.tointeger(v) or v
        end
        return nil
    end
    local ok, mv = pcall(function() return v:get_field("m_value") end)
    if ok and type(mv) == "number" and math.floor(mv) == mv then
        return math.tointeger(mv) or mv
    end
    return nil
end

local function to_uint32(ptr)
    if ptr == nil then return nil end
    local ok, v = pcall(sdk.to_int64, ptr)
    if not ok or type(v) ~= "number" then return nil end
    return v & 0xFFFFFFFF
end

local function get_array_int32(arr, idx)
    if not arr then return nil end
    local ok_g, vg = pcall(function() return arr:call("Get(System.Int32)", idx) end)
    if ok_g then
        local n = unbox_int(vg)
        if n ~= nil then return n end
    end
    local ok, v = pcall(function() return arr:get_element(idx) end)
    if not ok then return nil end
    return unbox_int(v)
end

local function set_array_int32(arr, idx, val)
    local attempts = {
        function() arr:call("Set(System.Int32, System.Int32)", idx, val) end,
        function() arr:set_element(idx, val) end,
        function() arr[idx] = val end,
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

local function is_finite_positive(v)
    return type(v) == "number" and v == v and v > 0 and v < math.huge
end

-- Resolved Game Constants
local E = {
    HEALTH      = find_enum_const("app.EnemyDef.DIFFICULTY_RANDOM_TYPE", "HEALTH", 0),
    ATTACK      = find_enum_const("app.EnemyDef.DIFFICULTY_RANDOM_TYPE", "ATTACK", 1),
    BOSS_CAT    = find_enum_const("app.EnemyDef.CATEGORY", "BOSS", 0),
    SYNC_AUTO   = find_enum_const("app.EnemyDef.SYNC_TYPE", "AUTO", 0),
    SYNC_MASTER = find_enum_const("app.EnemyDef.SYNC_TYPE", "ONLY_MASTER", 1),
    SYNC_LOCAL  = find_enum_const("app.EnemyDef.SYNC_TYPE", "ONLY_LOCAL", 2),
    SYNC_KEEP   = find_enum_const("app.EnemyDef.SYNC_TYPE", "ONLY_MASTER_FOR_KEEP_QUEST", 3),
    DIFF_OFFSET = find_enum_const("app.EnemyDef", "DifficultyRandomOffset", 3),
    SESS_QUEST  = find_enum_const("app.net_session_manager.SESSION_TYPE", "QUEST", 2),
    STATE_INACT = find_enum_const("app.net_session_manager.SessionManager.SESSION_STATE", "INACTIVE", 0),
    STATE_ACT   = find_enum_const("app.net_session_manager.SessionManager.SESSION_STATE", "ACTIVE", 2),
    LEAVE_NONE  = find_enum_const("app.net_quest_session.cQuestSession.LEAVE_STATE", "NONE", 0),
}

local M_EnemyName = find_method("app.EnemyDef", "EnemyName(app.EnemyDef.ID)")
local M_MsgGet = find_method("via.gui.message", "get(System.Guid)")
local M_GetDiffRateRandom = find_method("app.EnemyUtil", "getDifficultyRateRandom(app.cEnemyContextHolder, app.EnemyDef.DIFFICULTY_RANDOM_TYPE)")
local M_NetGetInstance = find_method("ace.GAElement`1<app.NetworkManager>", "get_Instance()")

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
-- Independent Quest Session / Host / Host-Migration Verification (P1-3 & P2-5)
-- - Requires observing a clean offline/solo state before trusting an online quest
--   as "Initial Quest Host", so REFramework Reset scripts after host migration
--   can NEVER re-enable HP edits for the current online hunt.
-- - Checks IsQuestJoinWait BEFORE the solo/online split so join-in-progress states
--   can NEVER be misclassified as Solo.
--------------------------------------------------------------------------------
local host_guard = {
    verified_clean_before_quest = false,
    loaded_mid_online_quest = false,
    online_active = false,
    initial_host_idx = nil,
    started_as_client = false,
    host_migrated = false,
    last_role = "unknown",
    last_reason = "waiting",
}

local function get_network_manager()
    local ok, net = pcall(sdk.get_managed_singleton, "app.NetworkManager")
    if ok and net then return net end
    if M_NetGetInstance then
        local ok2, net2 = pcall(function() return M_NetGetInstance:call(nil) end)
        if ok2 and net2 then return net2 end
    end
    return nil
end

local function read_session_snapshot()
    local net = get_network_manager()
    if not net then return nil, "no_network_mgr" end

    local ok_sw, switching = safe_field_strict(net, "_IsSwitchingLocal")
    if not ok_sw or switching ~= false then return nil, "switching_local" end

    local ok_ln, is_local = safe_field_strict(net, "_IsLocalNetwork")
    if not ok_ln or type(is_local) ~= "boolean" then return nil, "bad_local_flag" end

    local ok_ui, user_mgr = safe_field_strict(net, "_UserInfoManager")
    if not ok_ui or user_mgr == nil then return nil, "no_user_mgr" end

    local ok_sv, service = safe_field_strict(net, "_SessionService")
    if not ok_sv or service == nil then return nil, "no_session_service" end

    local ok_qs, q = safe_field_strict(service, "_QuestSession")
    if not ok_qs or q == nil then return nil, "no_quest_session" end

    local ok_st, kind = safe_field_strict(q, "_SessionType")
    if not ok_st or kind ~= E.SESS_QUEST then return nil, "bad_session_type" end

    local ok_lv, leave_state = safe_field_strict(q, "_LeaveState")
    if not ok_lv or leave_state ~= E.LEAVE_NONE then return nil, "quest_leaving" end

    local ok_end, ending = safe_field_strict(q, "_CallEndQuest")
    if not ok_end or ending ~= false then return nil, "quest_ending" end

    local ok_p, param = safe_field_strict(q, "SessionParam")
    if not ok_p or param == nil then return nil, "no_session_param" end

    local ok_ss, s_state = safe_field_strict(param, "_SessionState")
    local ok_me, me_idx = safe_field_strict(param, "_SelfMemberIndex")
    local ok_ho, host_idx = safe_field_strict(param, "_HostMemberIndex")
    s_state = ok_ss and unbox_int(s_state) or nil
    me_idx = ok_me and unbox_int(me_idx) or nil
    host_idx = ok_ho and unbox_int(host_idx) or nil
    if s_state == nil or me_idx == nil or host_idx == nil then
        return nil, "incomplete_session_param"
    end

    -- Optional native guest join-sync packet indicator on cQuestSession.QuestJoinMemberList
    local recv_join_sync = false
    local ok_jm, join_list = safe_field_strict(q, "QuestJoinMemberList")
    if ok_jm and join_list ~= nil then
        local ok_rj, rj = safe_field_strict(join_list, "_IsRecvJoinSyncPacket")
        if ok_rj and rj == true then
            recv_join_sync = true
        end
    end

    -- Always inspect _LocalSession.IsQuestJoinWait when _LocalSession exists (P2-5!),
    -- and strictly require both IsQuestJoinWait & IsQuestHost when is_local == true.
    local local_sess, local_host = nil, false
    local local_join_wait = false
    local ok_ls, ls = safe_field_strict(service, "_LocalSession")
    if is_local then
        if not ok_ls or ls == nil then return nil, "no_local_session" end
        local_sess = ls
        local ok_jw, jw = safe_field_strict(ls, "IsQuestJoinWait")
        local ok_lh, lh = safe_field_strict(ls, "IsQuestHost")
        if not ok_jw or type(jw) ~= "boolean" or not ok_lh or type(lh) ~= "boolean" then
            return nil, "incomplete_local_session"
        end
        local_join_wait = jw
        local_host = lh
    elseif ok_ls and ls ~= nil then
        local_sess = ls
        local ok_jw, jw = safe_field_strict(ls, "IsQuestJoinWait")
        if ok_jw then
            if type(jw) == "boolean" then
                local_join_wait = jw
            elseif jw ~= nil then
                return nil, "invalid_join_wait_flag"
            end
        end
    end

    local nid = safe_address(net)
    local sid = safe_address(service)
    local qid = safe_address(q)
    local lid = is_local and safe_address(local_sess) or (local_sess and safe_address(local_sess) or 0)
    if not nid or not sid or not qid or (is_local and not lid) then
        return nil, "invalid_session_addr"
    end

    local stamp = string.format("%d/%d/%d/%d/%d/%d/%d/%d/%d/%d",
        nid, sid, qid, lid, s_state, me_idx, host_idx,
        local_host and 1 or 0, local_join_wait and 1 or 0, recv_join_sync and 1 or 0)
    return {
        stamp = stamp,
        service = service,
        is_local = is_local,
        state = s_state,
        me = me_idx,
        host = host_idx,
        local_host = local_host,
        local_join_wait = local_join_wait,
        recv_join_sync = recv_join_sync,
    }, nil
end

local function is_clean_offline_state(snap, online, multi)
    return snap ~= nil
        and online == false
        and multi == false
        and snap.state == E.STATE_INACT
        and snap.me == -1
        and snap.host == -1
        and snap.local_join_wait == false
        and snap.recv_join_sync == false
end

local function update_host_migration_latch(snap, online, multi, is_host_now)
    if not snap then return end
    -- Join-wait / join-sync always taints as client and NEVER resets host_guard to clean solo!
    if snap.local_join_wait == true or snap.recv_join_sync == true then
        host_guard.started_as_client = true
        if online == true then
            host_guard.online_active = true
        end
        return
    end

    if is_clean_offline_state(snap, online, multi) then
        -- Cleanly in offline/solo state between quests; safe to clear prior quest taint
        host_guard.verified_clean_before_quest = true
        host_guard.loaded_mid_online_quest = false
        host_guard.online_active = false
        host_guard.initial_host_idx = nil
        host_guard.started_as_client = false
        host_guard.host_migrated = false
        return
    end

    if online == true then
        if not host_guard.online_active then
            host_guard.online_active = true
            host_guard.initial_host_idx = snap.host
            if not host_guard.verified_clean_before_quest then
                -- Script loaded/reloaded mid-online-quest without observing clean quest start (P1-3!)
                host_guard.loaded_mid_online_quest = true
            end
            if not is_host_now or (not snap.is_local and snap.me ~= 0) then
                host_guard.started_as_client = true
            end
        else
            if not is_host_now then
                host_guard.started_as_client = true
            end
            if host_guard.initial_host_idx ~= nil and snap.host ~= host_guard.initial_host_idx then
                host_guard.host_migrated = true
            end
        end
    end
end

local function poll_session_guard(is_startup_probe)
    local snap = read_session_snapshot()
    if not snap then return end

    if snap.local_join_wait == true or snap.recv_join_sync == true then
        host_guard.started_as_client = true
        if is_startup_probe then
            host_guard.loaded_mid_online_quest = true
            host_guard.last_role = "blocked"
            host_guard.last_reason = snap.local_join_wait and "quest_join_wait" or "received_join_sync"
        end
        return
    end

    local ok_on, online = pcall(function()
        return snap.service:call("isOnline(app.net_session_manager.SESSION_TYPE)", E.SESS_QUEST)
    end)
    local ok_mp, multi = pcall(function()
        return snap.service:call("isMultiplay(app.net_session_manager.SESSION_TYPE)", E.SESS_QUEST)
    end)
    if not ok_on or type(online) ~= "boolean" then return end

    if online == false then
        if ok_mp and type(multi) == "boolean" then
            if is_clean_offline_state(snap, false, multi) then
                update_host_migration_latch(snap, false, false, true)
                if is_startup_probe then
                    host_guard.last_role = "solo"
                    host_guard.last_reason = "ok_solo"
                end
            elseif is_startup_probe then
                host_guard.loaded_mid_online_quest = true
                host_guard.last_role = "blocked"
                host_guard.last_reason = "loaded_mid_transition"
            end
        end
        return
    end

    -- online == true
    local ok_qh, is_qhost = pcall(function()
        return snap.service:call("isQuestSessionHost(System.Boolean)", true)
    end)
    local ok_sh, is_shost = pcall(function()
        return snap.service:call("isSessionHost(app.net_session_manager.SESSION_TYPE, System.Boolean)", E.SESS_QUEST, true)
    end)
    local structural_host = snap.is_local
        and ((not snap.local_join_wait) and snap.local_host == true)
        or (snap.state == E.STATE_ACT and snap.me >= 0 and snap.me == snap.host)
    local confirmed_host = structural_host and ok_qh and (is_qhost == true) and ok_sh and (is_shost == true)

    if is_startup_probe then
        -- Script was loaded/reloaded while already inside an active online quest -> fail closed!
        host_guard.verified_clean_before_quest = false
        host_guard.loaded_mid_online_quest = true
        host_guard.online_active = true
        host_guard.initial_host_idx = snap.host
        if not confirmed_host or (not snap.is_local and snap.me ~= 0) then
            host_guard.started_as_client = true
        end
        host_guard.last_role = "unverified-online-blocked"
        host_guard.last_reason = "loaded_mid_online_quest"
        return
    end

    update_host_migration_latch(snap, true, (ok_mp and multi == true), confirmed_host)
end

-- Returns role_tag ("solo" | "quest-host" | "local-host"), session_stamp, reason
-- Fails CLOSED (returns nil) on unknown, join-wait, guest, transitioning, ending,
-- migrated-host, or mid-online-quest script reload states.
local function verify_session_authority()
    local snap, err = read_session_snapshot()
    if not snap then
        host_guard.last_role = "blocked"
        host_guard.last_reason = err or "session_unavailable"
        return nil, nil, host_guard.last_reason
    end

    -- Unified transition / join-wait checks BEFORE solo vs online branch (P2-5!)
    if snap.local_join_wait == true then
        host_guard.started_as_client = true
        host_guard.last_role = "blocked"
        host_guard.last_reason = "quest_join_wait"
        return nil, nil, host_guard.last_reason
    end
    if snap.recv_join_sync == true then
        host_guard.started_as_client = true
        host_guard.last_role = "blocked"
        host_guard.last_reason = "received_join_sync"
        return nil, nil, host_guard.last_reason
    end

    local ok_on, online = pcall(function()
        return snap.service:call("isOnline(app.net_session_manager.SESSION_TYPE)", E.SESS_QUEST)
    end)
    if not ok_on or type(online) ~= "boolean" then
        host_guard.last_role = "blocked"
        host_guard.last_reason = "online_query_failed"
        return nil, nil, host_guard.last_reason
    end

    local ok_mp, multi = pcall(function()
        return snap.service:call("isMultiplay(app.net_session_manager.SESSION_TYPE)", E.SESS_QUEST)
    end)

    if online == false then
        if not ok_mp or not is_clean_offline_state(snap, false, multi) then
            host_guard.last_role = "blocked"
            host_guard.last_reason = "offline_state_mismatch"
            return nil, nil, host_guard.last_reason
        end
        update_host_migration_latch(snap, false, false, true)
        -- Re-read snapshot to guard against mid-query transition
        local snap2 = read_session_snapshot()
        if not snap2 or snap2.stamp ~= snap.stamp then
            return nil, nil, "session_race"
        end
        host_guard.last_role = "solo"
        host_guard.last_reason = "ok_solo"
        return "solo", snap.stamp, "ok_solo"
    end

    -- online == true
    local ok_qh, is_qhost = pcall(function()
        return snap.service:call("isQuestSessionHost(System.Boolean)", true)
    end)
    local ok_sh, is_shost = pcall(function()
        return snap.service:call("isSessionHost(app.net_session_manager.SESSION_TYPE, System.Boolean)", E.SESS_QUEST, true)
    end)
    local structural_host = false
    if snap.is_local then
        structural_host = (not snap.local_join_wait) and (snap.local_host == true)
    else
        structural_host = (snap.state == E.STATE_ACT) and (snap.me >= 0) and (snap.me == snap.host)
    end
    local confirmed_host = structural_host and ok_qh and (is_qhost == true) and ok_sh and (is_shost == true)

    update_host_migration_latch(snap, true, (ok_mp and multi == true), confirmed_host)

    if not config.allow_quest_host then
        host_guard.last_role = "blocked"
        host_guard.last_reason = "quest_host_disabled_by_user"
        return nil, nil, host_guard.last_reason
    end
    if host_guard.loaded_mid_online_quest or not host_guard.verified_clean_before_quest then
        host_guard.last_role = "unverified-online-blocked"
        host_guard.last_reason = "unverified_online_origin"
        return nil, nil, host_guard.last_reason
    end
    if host_guard.started_as_client or host_guard.host_migrated then
        host_guard.last_role = "migrated-host-blocked"
        host_guard.last_reason = "host_migrated_from_guest"
        return nil, nil, host_guard.last_reason
    end
    if not confirmed_host then
        host_guard.last_role = "guest"
        host_guard.last_reason = "not_quest_host"
        return nil, nil, host_guard.last_reason
    end
    if not snap.is_local and snap.me ~= 0 then
        host_guard.started_as_client = true
        host_guard.last_role = "guest"
        host_guard.last_reason = "non_initial_member_slot"
        return nil, nil, host_guard.last_reason
    end

    local snap2 = read_session_snapshot()
    if not snap2 or snap2.stamp ~= snap.stamp then
        return nil, nil, "session_race"
    end
    local role = snap.is_local and "local-host" or "quest-host"
    host_guard.last_role = role
    host_guard.last_reason = "ok_" .. role
    return role, snap.stamp, host_guard.last_reason
end

-- Probe session immediately at script startup (detects Reset scripts mid-online-quest!)
poll_session_guard(true)

--------------------------------------------------------------------------------
-- Difficulty2 Table Introspection (Strict Validation; Zero Silent Fallbacks)
--------------------------------------------------------------------------------
local TIER_LABELS = { "M3 (-3)", "M2 (-2)", "M1 (-1)", "0 (Base)", "P1 (+1)", "P2 (+2)", "P3 (+3)" }
local PROB_FIELDS = { "_ProbM3", "_ProbM2", "_ProbM1", "_Prob0", "_ProbP1", "_ProbP2", "_ProbP3" }
local VAL_FIELDS  = { "_ValueM3", "_ValueM2", "_ValueM1", "_Value0", "_ValueP1", "_ValueP2", "_ValueP3" }

local diff_cache = {
    initialized = false,
    index_base = -E.DIFF_OFFSET,
    health_rates = {},
    prob_tables = {},
    last_error = nil,
}

local function evaluate_prob_table(ptbl, health_rates, orig_tier, index_base)
    if not ptbl or not health_rates then return nil end
    local probs = {}
    local covered = 0
    local reachable_count = 0
    local best_slot = nil
    local best_rate = nil
    local orig_rate = nil

    for i = 1, 7 do
        local ok_p, raw_p = safe_field_strict(ptbl, PROB_FIELDS[i])
        local p = ok_p and unbox_int(raw_p) or nil
        if p == nil or p < 0 then
            return nil -- Incomplete or corrupted probability row -> preserve vanilla
        end
        probs[i] = p
        if p > 0 and covered < 100 then
            local rate = health_rates[i]
            if not is_finite_positive(rate) then
                return nil -- Missing or non-positive rate -> preserve vanilla
            end
            reachable_count = reachable_count + 1
            local tier_val = (i - 1) + index_base
            if orig_tier ~= nil and orig_tier == tier_val then
                orig_rate = rate
            end
            if best_rate == nil or rate < best_rate then
                best_rate = rate
                best_slot = i
            end
        end
        covered = covered + p
    end

    if best_slot == nil or best_rate == nil or reachable_count == 0 then
        return nil -- All-zero weights or unreachable -> preserve vanilla (fixes P1-1!)
    end

    return {
        probs = probs,
        reachable_count = reachable_count,
        lowest_slot = best_slot,
        lowest_tier_val = (best_slot - 1) + index_base,
        lowest_rate = best_rate,
        orig_rate = orig_rate,
    }
end

local function read_live_difficulty_tables(em_mgr)
    local mgr = em_mgr
    if not mgr then
        local ok_m, s = pcall(sdk.get_managed_singleton, "app.EnemyManager")
        if ok_m then mgr = s end
    end
    if not mgr then return nil, "no_enemy_manager" end

    local ok_s, setting = safe_field_strict(mgr, "_Setting")
    if not ok_s or not setting then return nil, "no_setting" end
    local ok_d, diff2 = safe_field_strict(setting, "_Difficulty2")
    if not ok_d or not diff2 then return nil, "no_difficulty2" end

    local ok_ra, rate_arr = safe_field_strict(diff2, "_RandomRateTblArray")
    local ok_pa, prob_arr = safe_field_strict(diff2, "_RandomProbabilityTblArray")
    if not ok_ra or not rate_arr or not ok_pa or not prob_arr then
        return nil, "missing_table_arrays"
    end

    local ok_rsz, rsz = pcall(function() return rate_arr:get_size() end)
    if not ok_rsz or type(rsz) ~= "number" or rsz <= E.HEALTH then
        return nil, "bad_rate_array_size"
    end
    local ok_hrt, health_rate_tbl = pcall(function() return rate_arr:get_element(E.HEALTH) end)
    if not ok_hrt or not health_rate_tbl then
        return nil, "missing_health_rate_tbl"
    end

    local health_rates = {}
    for i = 1, 7 do
        local ok_v, val = safe_field_strict(health_rate_tbl, VAL_FIELDS[i])
        if not ok_v or not is_finite_positive(val) then
            return nil, "incomplete_health_rates"
        end
        health_rates[i] = val
    end

    local ok_psz, prob_count = pcall(function() return prob_arr:get_size() end)
    if not ok_psz or type(prob_count) ~= "number" or prob_count < 1 then
        return nil, "bad_prob_array_size"
    end

    local detected_base = nil
    for r = 0, prob_count - 1 do
        local ok_pt, ptbl = pcall(function() return prob_arr:get_element(r) end)
        if ok_pt and ptbl then
            local ok_pm3, pm3 = safe_field_strict(ptbl, "_ProbM3")
            local ok_p0, p0 = safe_field_strict(ptbl, "_Prob0")
            pm3 = ok_pm3 and unbox_int(pm3) or nil
            p0 = ok_p0 and unbox_int(p0) or nil
            if p0 and p0 > 0 and pm3 and pm3 ~= p0 then
                local ok0, v0 = pcall(function() return ptbl:call("getProb(System.Int32)", 0) end)
                local ok3, v3 = pcall(function() return ptbl:call("getProb(System.Int32)", 3) end)
                if ok0 and ok3 then
                    if v3 == p0 and v0 == pm3 then
                        detected_base = 0
                        break
                    elseif v0 == p0 then
                        detected_base = -E.DIFF_OFFSET
                        break
                    end
                end
            end
        end
    end
    local index_base = detected_base or -E.DIFF_OFFSET

    -- Update UI diagnostic cache (best-effort)
    diff_cache.index_base = index_base
    diff_cache.health_rates = health_rates
    diff_cache.prob_tables = {}
    for r = 0, prob_count - 1 do
        local ok_pt, ptbl = pcall(function() return prob_arr:get_element(r) end)
        if ok_pt and ptbl then
            local eval = evaluate_prob_table(ptbl, health_rates, nil, index_base)
            if eval then
                diff_cache.prob_tables[r] = eval
            end
        end
    end
    diff_cache.initialized = true
    diff_cache.last_error = nil

    return {
        prob_arr = prob_arr,
        prob_count = prob_count,
        health_rates = health_rates,
        index_base = index_base,
    }, nil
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

local function detect_encoding_with_holder(holder, arr, health_rates, fallback_base)
    if not M_GetDiffRateRandom or not holder or not arr then return fallback_base end
    local ok, cur_rate = pcall(function() return M_GetDiffRateRandom:call(nil, holder, E.HEALTH) end)
    local raw_val = get_array_int32(arr, E.HEALTH)
    if not ok or not is_finite_positive(cur_rate) or type(raw_val) ~= "number" then
        return fallback_base
    end
    local slot_if_0 = raw_val + 1
    local slot_if_m3 = raw_val + 1 + E.DIFF_OFFSET
    local err_0 = (slot_if_0 >= 1 and slot_if_0 <= 7) and math.abs((health_rates[slot_if_0] or 99) - cur_rate) or 99
    local err_m3 = (slot_if_m3 >= 1 and slot_if_m3 <= 7) and math.abs((health_rates[slot_if_m3] or 99) - cur_rate) or 99

    if err_0 < 0.0005 and err_m3 > 0.0005 then
        return 0
    elseif err_m3 < 0.0005 and err_0 > 0.0005 then
        return -E.DIFF_OFFSET
    end
    return fallback_base
end

--------------------------------------------------------------------------------
-- State Tracking, Identity Verification & Read-Only Telemetry
--------------------------------------------------------------------------------
local generation = 0
local frame_count = 0
local recent_logs = {}
local pending_telemetry = {} -- [em_addr] = { em_addr, basic_addr, uid, em_id, session_stamp, generation, frame, rec }
local MAX_LOGS = 25
local hook_status = {}
local stats = {
    calls = 0,
    checked = 0,
    locked = 0,
    skipped_role = 0,
    skipped_net = 0,
    skipped_fixed = 0,
    skipped_invalid = 0,
    verify_errors = 0,
    last_reason = "waiting",
}

local function push_history(entry)
    table.insert(recent_logs, 1, entry)
    if #recent_logs > MAX_LOGS then
        table.remove(recent_logs)
    end
end

local function has_no_received_array(create_arg)
    if not create_arg then return false end
    local ok, val = safe_prop_strict(create_arg, "DifficultyRandomArrayForReceiveNet")
    return ok and val == nil
end

local function read_enemy_identity(holder)
    if not holder then return nil end
    local ok_d, destroyed = safe_field_strict(holder, "<IsDestroyed>k__BackingField")
    if ok_d and destroyed == true then return nil end

    local ok_em, em = safe_field_strict(holder, "_Em")
    if not ok_em or not em then return nil end
    local em_addr = safe_address(em)
    if not em_addr then return nil end

    local ok_rm, removing = safe_field_strict(em, "IsRequestRemoveContext")
    if ok_rm and removing == true then return nil end

    local ok_ns, net_sync = safe_field_strict(em, "IsNetSyncCreate")
    if ok_ns and net_sync == true then return nil end

    local ok_b, basic = safe_field_strict(em, "Basic")
    if not ok_b or not basic then return nil end
    local basic_addr = safe_address(basic)
    if not basic_addr then return nil end

    local ok_u, uid = safe_field_strict(basic, "UniqueIndex")
    local ok_id, em_id = safe_field_strict(basic, "EmID")
    uid = ok_u and unbox_int(uid) or nil
    em_id = ok_id and unbox_int(em_id) or nil
    if uid == nil or em_id == nil then return nil end

    local is_boss = false
    local ok_boss, bval = pcall(function() return em:call("get_IsBoss()") end)
    if ok_boss and type(bval) == "boolean" then
        is_boss = bval
    else
        local ok_cat, cat = safe_field_strict(basic, "Category")
        is_boss = ok_cat and unbox_int(cat) == E.BOSS_CAT
    end

    return {
        em = em,
        em_addr = em_addr,
        basic_addr = basic_addr,
        uid = uid,
        em_id = em_id,
        is_boss = is_boss,
    }
end

local function matches_identity(saved, live_id)
    if not saved or not live_id then return false end
    return saved.em_addr == live_id.em_addr
        and saved.basic_addr == live_id.basic_addr
        and saved.uid == live_id.uid
        and saved.em_id == live_id.em_id
        and saved.is_boss == live_id.is_boss
end

local function is_local_actor_authority(holder, em, sync_type)
    local ok_m, is_master = pcall(function() return holder:call("get_IsMaster()") end)
    if not ok_m or is_master ~= true then
        return false
    end
    if sync_type == E.SYNC_LOCAL then
        return true
    end
    if sync_type ~= E.SYNC_AUTO and sync_type ~= E.SYNC_MASTER and sync_type ~= E.SYNC_KEEP then
        return false
    end
    local ok_ni, net_info = safe_field_strict(em, "NetInfo")
    if ok_ni and net_info ~= nil then
        local ok_h, leader = safe_field_strict(net_info, "_HostMemberIndex")
        local ok_s, own = safe_field_strict(net_info, "_SelfMemberIndex")
        leader = ok_h and unbox_int(leader) or nil
        own = ok_s and unbox_int(own) or nil
        if leader == nil or own == nil or own < -1 then
            return false
        end
        if leader ~= -1 and (own < 0 or leader ~= own) then
            return false
        end
    end
    return true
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

-- 1. Primary Creation Hook: app.EnemyManager.setupNetSyncRandomValue
--    Per-call metadata lives strictly in thread.get_hook_storage() (no cross-instance address map!).
install_hook(
    "app.EnemyManager",
    "setupNetSyncRandomValue(app.cEnemyContextHolder, app.cContextCreateArg_Enemy, app.EnemyDef.SYNC_TYPE)",
    function(args)
        local storage = thread.get_hook_storage()
        if storage then storage[STORAGE_KEY] = nil end
        if not config.enabled then return end

        stats.calls = stats.calls + 1
        local started_gen = generation

        local manager = safe_to_managed(args[2])
        local holder = safe_to_managed(args[3])
        local create_arg = safe_to_managed(args[4])
        local sync_type = to_uint32(args[5])
        if not manager or not holder or not create_arg or sync_type == nil then
            stats.skipped_invalid = stats.skipped_invalid + 1
            stats.last_reason = "invalid_args"
            return
        end

        if not has_no_received_array(create_arg) then
            stats.skipped_net = stats.skipped_net + 1
            stats.last_reason = "received_net_array"
            return
        end

        local ok_r, raw_range = safe_prop_strict(create_arg, "DifficultyAdjustRange")
        local range_idx = ok_r and unbox_int(raw_range) or nil
        if range_idx == nil or range_idx < 0 then
            stats.skipped_invalid = stats.skipped_invalid + 1
            stats.last_reason = "invalid_range"
            return
        end

        local ident = read_enemy_identity(holder)
        if not ident then
            stats.skipped_invalid = stats.skipped_invalid + 1
            stats.last_reason = "invalid_enemy_identity"
            return
        end
        if config.boss_only and not ident.is_boss then
            stats.last_reason = "non_boss_skipped"
            return
        end

        local role, session_stamp, reason = verify_session_authority()
        if not role or not session_stamp or started_gen ~= generation or not config.enabled then
            stats.skipped_role = stats.skipped_role + 1
            stats.last_reason = reason or "role_rejected"
            return
        end

        if storage then
            storage[STORAGE_KEY] = {
                manager_ptr = args[2],
                holder_ptr = args[3],
                arg_ptr = args[4],
                sync_type = sync_type,
                range_idx = range_idx,
                role = role,
                session_stamp = session_stamp,
                generation = started_gen,
                em_addr = ident.em_addr,
                basic_addr = ident.basic_addr,
                uid = ident.uid,
                em_id = ident.em_id,
                is_boss = ident.is_boss,
            }
        end
    end,
    function(retval)
        local storage = thread.get_hook_storage()
        local token = storage and storage[STORAGE_KEY] or nil
        if storage then storage[STORAGE_KEY] = nil end
        if not token then return retval end
        if not config.enabled or token.generation ~= generation then return retval end

        local manager = safe_to_managed(token.manager_ptr)
        local holder = safe_to_managed(token.holder_ptr)
        local create_arg = safe_to_managed(token.arg_ptr)
        if not manager or not holder or not create_arg then
            stats.skipped_invalid = stats.skipped_invalid + 1
            stats.last_reason = "post_context_lost"
            return retval
        end

        local ident = read_enemy_identity(holder)
        if not matches_identity(token, ident) then
            stats.skipped_invalid = stats.skipped_invalid + 1
            stats.last_reason = "identity_mismatch"
            return retval
        end

        if not has_no_received_array(create_arg) then
            stats.skipped_net = stats.skipped_net + 1
            stats.last_reason = "post_received_net_array"
            return retval
        end

        local ok_r, raw_range = safe_prop_strict(create_arg, "DifficultyAdjustRange")
        local range_idx = ok_r and unbox_int(raw_range) or nil
        if range_idx ~= token.range_idx then
            stats.skipped_invalid = stats.skipped_invalid + 1
            stats.last_reason = "range_changed"
            return retval
        end

        if not is_local_actor_authority(holder, ident.em, token.sync_type) then
            stats.skipped_role = stats.skipped_role + 1
            stats.last_reason = "actor_not_local_master"
            return retval
        end

        local role_now, stamp_now, reason_now = verify_session_authority()
        if role_now ~= token.role or stamp_now ~= token.session_stamp then
            stats.skipped_role = stats.skipped_role + 1
            stats.last_reason = reason_now or "session_changed_mid_spawn"
            return retval
        end

        local ok_arr, arr = safe_field_strict(ident.em, "DifficultyRandomArray")
        if not ok_arr or not arr then
            stats.skipped_invalid = stats.skipped_invalid + 1
            stats.last_reason = "no_diff_array"
            return retval
        end
        local ok_sz, sz = pcall(function() return arr:get_size() end)
        if not ok_sz or type(sz) ~= "number" or sz <= E.ATTACK then
            stats.skipped_invalid = stats.skipped_invalid + 1
            stats.last_reason = "bad_diff_array_size"
            return retval
        end

        local orig_tier = get_array_int32(arr, E.HEALTH)
        if orig_tier == nil then
            stats.skipped_invalid = stats.skipped_invalid + 1
            stats.last_reason = "unreadable_orig_tier"
            return retval
        end

        local tables, tbl_err = read_live_difficulty_tables(manager)
        if not tables or range_idx >= tables.prob_count then
            stats.skipped_invalid = stats.skipped_invalid + 1
            stats.last_reason = tbl_err or "range_out_of_bounds"
            return retval
        end

        local index_base = detect_encoding_with_holder(holder, arr, tables.health_rates, tables.index_base)
        diff_cache.index_base = index_base

        local ok_pt, ptbl = pcall(function() return tables.prob_arr:get_element(range_idx) end)
        if not ok_pt or not ptbl then
            stats.skipped_invalid = stats.skipped_invalid + 1
            stats.last_reason = "missing_prob_row"
            return retval
        end

        local eval = evaluate_prob_table(ptbl, tables.health_rates, orig_tier, index_base)
        if not eval or eval.orig_rate == nil then
            -- All-zero weights, partial table, or orig_tier not in legal reachable set -> preserve vanilla!
            stats.skipped_invalid = stats.skipped_invalid + 1
            stats.last_reason = "table_or_orig_unverified"
            return retval
        end

        local target_tier = eval.lowest_tier_val
        local orig_rate = eval.orig_rate
        local target_rate = eval.lowest_rate
        local is_fixed = (eval.reachable_count < 2)

        -- Final pre-write check: identity + session + array unchanged
        local ident2 = read_enemy_identity(holder)
        local role2, stamp2 = verify_session_authority()
        if not matches_identity(token, ident2) or role2 ~= token.role or stamp2 ~= token.session_stamp
            or get_array_int32(arr, E.HEALTH) ~= orig_tier then
            stats.skipped_invalid = stats.skipped_invalid + 1
            stats.last_reason = "race_before_write"
            return retval
        end

        local wrote = false
        if not is_fixed and target_tier ~= orig_tier and target_rate < orig_rate then
            wrote = set_array_int32(arr, E.HEALTH, target_tier)
            local readback = get_array_int32(arr, E.HEALTH)
            if not wrote or readback ~= target_tier then
                stats.verify_errors = stats.verify_errors + 1
                stats.last_reason = "write_verify_failed"
                log.error(string.format(
                    "[%s] Write verification failed for EmID=%d (wanted=%d got=%s), attempting revert to %d",
                    MOD_ID, ident.em_id, target_tier, tostring(readback), orig_tier
                ))
                set_array_int32(arr, E.HEALTH, orig_tier)
                return retval
            end
            stats.locked = stats.locked + 1
            stats.last_reason = "locked"
        else
            if is_fixed then
                stats.skipped_fixed = stats.skipped_fixed + 1
                stats.last_reason = "fixed_tier_kept"
            else
                stats.last_reason = "already_minimum"
            end
            target_tier = orig_tier
            target_rate = orig_rate
        end

        stats.checked = stats.checked + 1

        local rec = {
            time = os.date("%H:%M:%S"),
            role = token.role,
            em_id = ident.em_id,
            uid = ident.uid,
            name = get_enemy_name(ident.em_id),
            range_idx = range_idx,
            reachable_count = eval.reachable_count,
            orig_tier = orig_tier,
            target_tier = target_tier,
            orig_rate = orig_rate,
            new_rate = target_rate,
            max_hp = nil,
            wrote = wrote,
        }
        push_history(rec)

        -- Register read-only observation ticket for first applyDifficulty_Health
        pending_telemetry[ident.em_addr] = {
            em_addr = ident.em_addr,
            basic_addr = ident.basic_addr,
            uid = ident.uid,
            em_id = ident.em_id,
            is_boss = ident.is_boss,
            session_stamp = token.session_stamp,
            generation = token.generation,
            frame = frame_count,
            rec = rec,
        }

        log_debug(string.format(
            "[%s] %s (EmID=%d, UID=%d, Range=%d, Reachable=%d): tier %s -> %s | rate %.4f -> %.4f | wrote=%s",
            token.role, rec.name, ident.em_id, ident.uid, range_idx, eval.reachable_count,
            tier_val_to_label(orig_tier), tier_val_to_label(target_tier),
            orig_rate, target_rate, tostring(wrote)
        ))

        return retval
    end
)

-- 2. Host Migration Detector (read-only): latches if Quest host changes mid-hunt
--    Does NOT block an initial Quest Host whose own member index matches initial_host_idx at quest start.
install_hook(
    "app.EnemyManager",
    "evNetHostChange(app.net_session_manager.SESSION_TYPE, System.Int32)",
    function(args)
        local sess_type = to_uint32(args[3])
        local new_host = to_uint32(args[4])
        if sess_type == E.SESS_QUEST then
            if host_guard.started_as_client then
                host_guard.host_migrated = true
                log_debug("Detected QUEST evNetHostChange after joining as guest -> mod locked OFF for rest of quest")
            elseif host_guard.initial_host_idx ~= nil and new_host ~= nil and new_host ~= host_guard.initial_host_idx then
                host_guard.host_migrated = true
                log_debug(string.format("Detected QUEST host migration (%s -> %s) -> mod locked OFF for rest of quest",
                    tostring(host_guard.initial_host_idx), tostring(new_host)))
            else
                local snap = read_session_snapshot()
                if snap and new_host ~= nil and snap.me ~= new_host then
                    host_guard.started_as_client = true
                elseif snap and snap.me > 0 and new_host == snap.me then
                    -- Joined as non-zero member and just inherited host
                    host_guard.started_as_client = true
                    host_guard.host_migrated = true
                end
            end
        end
    end,
    nil
)

-- 3. Strictly READ-ONLY MaxHealth Telemetry Observer on applyDifficulty_Health
--    NEVER writes DifficultyRandomArray, so existing monsters NEVER change HP on host migration or player-count changes.
install_hook(
    "app.cEnemyContext",
    "applyDifficulty_Health(app.cEnemyContextHolder)",
    function(args)
        local storage = thread.get_hook_storage()
        if storage then storage[APPLY_KEY] = nil end
        local ctx = safe_to_managed(args[2])
        local holder = safe_to_managed(args[3])
        if not ctx or not holder then return end

        local addr = safe_address(ctx)
        local ticket = addr and pending_telemetry[addr] or nil
        if not ticket then return end

        local ident = read_enemy_identity(holder)
        if not matches_identity(ticket, ident) then
            pending_telemetry[addr] = nil
            return
        end
        if storage then
            storage[APPLY_KEY] = { ticket = ticket, holder_ptr = args[3], addr = addr }
        end
    end,
    function(retval)
        local storage = thread.get_hook_storage()
        local obs = storage and storage[APPLY_KEY] or nil
        if storage then storage[APPLY_KEY] = nil end
        if not obs then return retval end

        pending_telemetry[obs.addr] = nil
        local holder = safe_to_managed(obs.holder_ptr)
        if not holder then return retval end
        local ident = read_enemy_identity(holder)
        if not matches_identity(obs.ticket, ident) then return retval end

        pcall(function()
            local chara = holder:get_field("_Chara")
            if not chara then return end
            local ok_hm, hm = safe_prop_strict(chara, "HealthManager")
            if ok_hm and hm then
                local hp = hm:call("get_MaxHealth()")
                if is_finite_positive(hp) then
                    obs.ticket.rec.max_hp = hp
                end
            end
        end)
        return retval
    end
)

-- Periodic host-migration latch monitor & stale telemetry cleanup
if re and type(re.on_frame) == "function" then
    re.on_frame(function()
        frame_count = frame_count + 1
        if (not host_guard.verified_clean_before_quest) or (not host_guard.online_active) or (frame_count % 10) == 0 then
            poll_session_guard(false)
        end
        if (frame_count % 120) == 0 then
            for addr, ticket in pairs(pending_telemetry) do
                if (frame_count - ticket.frame) > 900 then
                    pending_telemetry[addr] = nil
                end
            end
        end
    end)
end

--------------------------------------------------------------------------------
-- ImGui UI
--------------------------------------------------------------------------------
local show_tables = false
local show_hooks = false
local LANG_ITEMS = { "Auto (EN fallback)", "English", "中文 (NotoSansSC)" }
local LANG_VALUES = { "auto", "en", "zh" }

local function lang_to_idx(val)
    for i, v in ipairs(LANG_VALUES) do
        if v == val then return i end
    end
    return 1
end

re.on_draw_ui(function()
    ensure_font_probed()
    local pushed = false
    if use_zh_ui() and ui_font ~= nil then
        pushed = pcall(imgui.push_font, ui_font)
    end

    local title = T(
        "怪物血量固定最低档位 (Lowest Legal Monster HP) v" .. VERSION,
        "Lowest Legal Monster HP v" .. VERSION
    )

    if imgui.tree_node(title) then
        local changed = false

        local c1, v1 = imgui.checkbox(
            T("启用：自动锁定为当前任务最低合法血量档位", "Enable: Lock Monster HP to Lowest Legal Tier"),
            config.enabled
        )
        if c1 then
            config.enabled = v1
            generation = generation + 1
            pending_telemetry = {}
            changed = true
        end

        local c2, v2 = imgui.checkbox(
            T("仅对大型怪物生效（推荐，不影响小怪/环境生物）", "Large Monsters (Boss) Only (Recommended)"),
            config.boss_only
        )
        if c2 then config.boss_only = v2; changed = true end

        local c3, v3 = imgui.checkbox(
            T("联机作为初始任务房主时也生效（客机或房主掉线继承时自动跳过）", "Also Enable as Initial Quest Host (Skips Guests & Host Migration)"),
            config.allow_quest_host
        )
        if c3 then config.allow_quest_host = v3; changed = true end

        local c4, v4 = imgui.checkbox(
            T("输出调试日志到 reframework.log", "Enable Debug Logging"),
            config.debug_log
        )
        if c4 then config.debug_log = v4; changed = true end

        local cl, li = imgui.combo(
            T("界面语言 / UI Language", "UI Language"),
            lang_to_idx(config.ui_lang),
            LANG_ITEMS
        )
        if cl and LANG_VALUES[li] then
            config.ui_lang = LANG_VALUES[li]
            changed = true
        end

        if changed then save_config() end

        imgui.separator()
        if not diff_cache.initialized then
            read_live_difficulty_tables(nil)
        end

        imgui.text(string.format(
            T("当前会话状态：%s（%s）| 回调=%d 已核对=%d 已锁定=%d 跳过(身份=%d/网络=%d/固定=%d)",
              "Session: %s (%s) | Calls=%d Checked=%d Locked=%d Skipped(Role=%d/Net=%d/Fixed=%d)"),
            host_guard.last_role, host_guard.last_reason,
            stats.calls, stats.checked, stats.locked,
            stats.skipped_role, stats.skipped_net, stats.skipped_fixed
        ))
        if host_guard.loaded_mid_online_quest then
            imgui.text_colored(
                T("脚本在联机任务中途加载/重载，无法确认是否为初始房主：本场任务已自动跳过，返回据点/单人状态开启新任务后恢复。",
                  "Script loaded/reloaded mid-online-quest (cannot verify initial host): HP edits paused until next fresh quest."),
                0xFF66CCFF
            )
        elseif host_guard.started_as_client or host_guard.host_migrated then
            imgui.text_colored(
                T("检测到本场任务以客机加入或发生房主迁移：已锁定跳过，绝不改动怪物血量。",
                  "Host migration / guest join detected for this quest: HP edits locked OFF."),
                0xFF66CCFF
            )
        end

        if diff_cache.initialized then
            imgui.text(string.format(
                T("难度表状态：已就绪（索引基准 = %d，只修改新生成怪物血量槽，不改攻击）",
                  "Difficulty2 Tables: Ready (index_base = %d, HEALTH slot only)"),
                diff_cache.index_base
            ))
        else
            imgui.text(T("难度表状态：等待进入游戏加载...", "Difficulty2 Tables: Waiting for game world..."))
        end

        local _, st = imgui.checkbox(T("查看游戏内实时难度概率表与倍率", "Inspect Live Difficulty2 Tables"), show_tables)
        show_tables = st
        if show_tables and diff_cache.initialized then
            local rate_strs = {}
            for i = 1, 7 do
                table.insert(rate_strs, string.format("%s=%.3f", TIER_LABELS[i], diff_cache.health_rates[i] or 0))
            end
            imgui.text(T("血量倍率表: ", "HP Multipliers: ") .. table.concat(rate_strs, " | "))
            for r = 0, 10 do
                local info = diff_cache.prob_tables[r]
                if info then
                    imgui.text(string.format(
                        "  Range %d: probs=[%s] => Lowest=%s (x%.3f, reachable=%d)",
                        r, table.concat(info.probs, ","),
                        tier_val_to_label(info.lowest_tier_val), info.lowest_rate, info.reachable_count
                    ))
                end
            end
        end

        imgui.separator()
        imgui.text(T(
            string.format("最近锁定记录（共 %d 条）：", #recent_logs),
            string.format("Recent Spawn Lock History (%d):", #recent_logs)
        ))
        if #recent_logs == 0 then
            imgui.text(T("  （尚无记录，进图生成大型怪物后将在此显示）", "  (No records yet; spawn a large monster in Solo/Host quest)"))
        else
            for i = 1, math.min(#recent_logs, 12) do
                local r = recent_logs[i]
                local hp_txt = r.max_hp and string.format(" | MaxHP=%.0f", r.max_hp) or ""
                local act_txt = r.wrote and T("[已锁定]", "[LOCKED]")
                    or (r.reachable_count < 2 and T("[固定档]", "[FIXED]") or T("[原已最低]", "[ALREADY MIN]"))
                imgui.text(string.format(
                    "  [%s][%s] %s %s (R%d): %s -> %s (x%.3f->x%.3f)%s",
                    r.time, r.role, act_txt, r.name, r.range_idx,
                    tier_val_to_label(r.orig_tier), tier_val_to_label(r.target_tier),
                    r.orig_rate, r.new_rate, hp_txt
                ))
            end
        end

        local _, sh = imgui.checkbox(T("查看 Hook 与字体状态", "Show Hook & Font Status"), show_hooks)
        show_hooks = sh
        if show_hooks then
            imgui.text(string.format("  CJK Font: %s (%s)", tostring(cjk_font_ready), tostring(loaded_font_name or "none")))
            for k, v in pairs(hook_status) do
                imgui.text("  " .. k .. " => " .. v)
            end
        end

        imgui.tree_pop()
    end

    if pushed then pcall(imgui.pop_font) end
end)
