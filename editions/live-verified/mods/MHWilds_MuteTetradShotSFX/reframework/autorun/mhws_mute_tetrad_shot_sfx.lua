-- MHWilds_MuteTetradShotSFX
-- Cleanly mutes ONLY the verified Wwise sound effects played by the ranged weapon skill
-- Tetrad Shot (强四射击 / PL_SKILL_ASSAULT_SHOT) across Bow, LBG, and HBG.
-- Uses verified exclusive Tetrad Shot TriggerIds / EventIds only (never globally muting
-- dynamically observed IDs so unrelated weapon/hit/reload/crit sounds cannot be poisoned).
-- Dynamic discovery around PL_SKILL_ASSAULT_SHOT is strictly diagnostic-only.
-- Purely audio layer: NEVER touches shot mechanics, damage, affinity, or hit counts.
-- Standalone REFramework Lua script (no external library dependencies).

local MOD_ID = "mhws_mute_tetrad_shot_sfx"
local CONFIG_PATH = MOD_ID .. ".json"
local VERSION = "1.0.3"

-- Verified exclusive Wwise IDs from live Bow & LBG correlation with PL_SKILL_ASSAULT_SHOT (11_pl_skill_009.efx)
local VERIFIED_TETRAD_TIDS = {
    [1579882865] = true, -- 0x5E2B74B1: Tetrad Shot active-shot cue (+3ms on shots 4..N)
    [396423024]  = true, -- 0x17A120E0: Tetrad Shot 4th & 6th shot loud buff chime (+31ms on shots 4 & 6)
}
local VERIFIED_TETRAD_EIDS = {
    [2068392802] = true, -- 0x7B482CE2 (paired with 1579882865)
    [763019119]  = true, -- 0x2D7AC35F (paired with 396423024)
}

--------------------------------------------------------------------------------
-- Configuration
--------------------------------------------------------------------------------
local config = {
    enabled = true,
    also_hide_vfx = false, -- Optional: also hide PL_SKILL_ASSAULT_SHOT skill flash (off by default)
    ui_lang = "auto",      -- "auto" (English unless verified CJK font), "en", "zh"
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
                    if v == "auto" or v == "en" or v == "zh" then config[k] = v end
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
-- Safe SDK Helpers & Dynamic Enum Resolution
--------------------------------------------------------------------------------
local function find_method(type_name, sig)
    local td = sdk.find_type_definition(type_name)
    if not td then return nil end
    local ok, m = pcall(td.get_method, td, sig)
    return ok and m or nil
end

local function to_uint32(ptr)
    if ptr == nil then return nil end
    local ok, v = pcall(sdk.to_int64, ptr)
    if not ok or type(v) ~= "number" then return nil end
    return v & 0xFFFFFFFF
end

local function to_int32(ptr)
    local v = to_uint32(ptr)
    if not v then return nil end
    if v >= 0x80000000 then v = v - 0x100000000 end
    return v
end

local function safe_to_managed(ptr)
    if ptr == nil then return nil end
    local ok, obj = pcall(sdk.to_managed_object, ptr)
    return (ok and obj ~= nil) and obj or nil
end

local function get_thread_key()
    if type(sdk.get_thread_context) == "function" then
        local ok, ptr = pcall(sdk.get_thread_context)
        if ok and ptr ~= nil then
            local ok2, n = pcall(sdk.to_int64, ptr)
            if ok2 and type(n) == "number" and n ~= 0 then
                return n
            end
        end
    end
    return "main"
end

local ASSAULT_SHOT_VFX_ID = nil
do
    local td = sdk.find_type_definition("app.EffectID_Common.ID")
    if td then
        local f = td:get_field("PL_SKILL_ASSAULT_SHOT")
        if f and f:is_static() then
            local ok, val = pcall(function() return f:get_data(nil) end)
            if ok and type(val) == "number" then
                ASSAULT_SHOT_VFX_ID = val
            end
        end
    end
end

--------------------------------------------------------------------------------
-- Verified ID Predicates & Diagnostic-Only Observation Tracking (P2-7)
-- Dynamic discovery NEVER modifies the active mute filter!
--------------------------------------------------------------------------------
local assault_play_depth = {}  -- [thread_key] = nested playEffect depth (cross-hook safe!)
local assault_eff_gos = {}     -- [go_addr] = expire_clock (short 0.5s TTL, diagnostics only)
local assault_go_count = 0
local pending_containers = {}
local last_assault_clock = 0
local diag_observed_tids = {}  -- diagnostic only; NEVER used for global mute
local diag_observed_eids = {}  -- diagnostic only; NEVER used for global mute
local recent_near_assault = {}

local stats = {
    assault_vfx_seen = 0,
    muted_epv = 0,
    muted_post = 0,
    vfx_hidden = 0,
    last_mute_time = "-",
    last_muted_tid = "-",
}

local function is_verified_tetrad_tid(tid)
    return tid ~= nil and VERIFIED_TETRAD_TIDS[tid] == true
end

local function is_verified_tetrad_eid(eid)
    return eid ~= nil and VERIFIED_TETRAD_EIDS[eid] == true
end

local function is_in_assault_play()
    local tid = get_thread_key()
    return (assault_play_depth[tid] or 0) > 0
end

local function register_assault_go(go)
    if not go then return end
    local ok, addr = pcall(go.get_address, go)
    if ok and addr and addr ~= 0 then
        local now = os.clock()
        if not assault_eff_gos[addr] then
            assault_go_count = assault_go_count + 1
        end
        assault_eff_gos[addr] = now + 0.5
        if assault_go_count > 128 then
            local cleaned = {}
            local cnt = 0
            for a, exp in pairs(assault_eff_gos) do
                if exp > now then
                    cleaned[a] = exp
                    cnt = cnt + 1
                end
            end
            assault_eff_gos = cleaned
            assault_go_count = cnt
        end
    end
end

local function is_assault_go(go)
    if not go then return false end
    local ok, addr = pcall(go.get_address, go)
    if not ok or not addr then return false end
    local exp = assault_eff_gos[addr]
    if exp and exp >= os.clock() then
        return true
    end
    return false
end

local function collect_container_gos(container)
    if not container then return end
    pcall(function()
        local list = container:call("getEffectPlayerGameObject()")
        if not list then return end
        local cnt = list:call("get_Count()") or 0
        for i = 0, math.min(cnt - 1, 15) do
            local arr = list:call("get_Item(System.Int32)", i)
            if arr then
                local sz = arr:get_size() or 0
                for j = 0, math.min(sz - 1, 15) do
                    register_assault_go(arr:get_element(j))
                end
            end
        end
    end)
    pcall(function()
        local plist = container:call("getAllPlayers()")
        if not plist then return end
        local cnt = plist:call("get_Count()") or 0
        for i = 0, math.min(cnt - 1, 15) do
            local ep = plist:call("get_Item(System.Int32)", i)
            if ep then
                local go = ep:call("get_GameObject()")
                register_assault_go(go)
            end
        end
    end)
end

local function record_near_event(src, tid, eid, blocked, from_assault)
    if from_assault then
        if tid and tid ~= 0 then diag_observed_tids[tid] = true end
        if eid and eid ~= 0 then diag_observed_eids[eid] = true end
    end
    local dt_ms = (os.clock() - last_assault_clock) * 1000.0
    if dt_ms < 0 or dt_ms > 60.0 then return end
    table.insert(recent_near_assault, 1, string.format(
        "[+%.1fms] %s tid=%s eid=%s %s",
        dt_ms, src, tostring(tid), tostring(eid), blocked and "(MUTED)" or "(pass)"
    ))
    if #recent_near_assault > 15 then
        table.remove(recent_near_assault)
    end
end

if re and type(re.on_frame) == "function" then
    re.on_frame(function()
        if #pending_containers == 0 then return end
        local now = os.clock()
        local next_list = {}
        for _, item in ipairs(pending_containers) do
            if item.expire > now then
                collect_container_gos(item.c)
                table.insert(next_list, item)
            end
        end
        pending_containers = next_list
    end)
end

--------------------------------------------------------------------------------
-- Hook Installation
--------------------------------------------------------------------------------
local hook_status = {}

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

-- 1. Track PL_SKILL_ASSAULT_SHOT (11_pl_skill_009.efx) for optional VFX hide & diagnostics
if ASSAULT_SHOT_VFX_ID then
    local function on_assault_pre(args, eff_arg_idx, key_prefix)
        local st = thread.get_hook_storage()
        if st then st[key_prefix] = nil end
        if not config.enabled then return end
        local eff_id = to_int32(args[eff_arg_idx])
        if eff_id == ASSAULT_SHOT_VFX_ID then
            local tid = get_thread_key()
            assault_play_depth[tid] = (assault_play_depth[tid] or 0) + 1
            if st then st[key_prefix] = tid end
            last_assault_clock = os.clock()
            stats.assault_vfx_seen = stats.assault_vfx_seen + 1
        end
    end

    local function on_assault_post(retval, key_prefix)
        local st = thread.get_hook_storage()
        local tid = st and st[key_prefix] or nil
        if st then st[key_prefix] = nil end
        if not tid then return retval end
        local d = (assault_play_depth[tid] or 0) - 1
        if d <= 0 then assault_play_depth[tid] = nil else assault_play_depth[tid] = d end

        local container = safe_to_managed(retval)
        if container then
            collect_container_gos(container)
            if #pending_containers < 16 then
                table.insert(pending_containers, { c = container, expire = os.clock() + 0.25 })
            end
            -- Optional visual hiding (strictly cosmetic; Tetrad Shot skill damage/affinity is unaffected)
            if config.also_hide_vfx then
                stats.vfx_hidden = stats.vfx_hidden + 1
                pcall(function() container:call("setEmitMaskBit(System.UInt32)", 0) end)
                pcall(function() container:call("setUniformScale(System.Single)", 0.0) end)
                pcall(function() container:call("killAll()") end)
            end
        end
        return retval
    end

    install_hook(
        "app.EPVExpertCommon",
        "playEffect(app.EffectID_Common.ID, via.GameObject, app.cEffectOverwriteParams, System.UInt32, via.GameObject)",
        function(args) on_assault_pre(args, 3, "tetrad_cmn") end,
        function(retval) return on_assault_post(retval, "tetrad_cmn") end
    )

    install_hook(
        "app.EPVExpertCommon",
        "playEffectLoop(app.EffectID_Common.ID, System.UInt64, via.GameObject, app.cEffectOverwriteParams, System.UInt32, via.GameObject)",
        function(args) on_assault_pre(args, 3, "tetrad_cmnl") end,
        function(retval) return on_assault_post(retval, "tetrad_cmnl") end
    )
end

-- 2. Primary EPV Sound Interception: app.EPVSoundHelperApp
--    Filters ONLY verified exclusive Tetrad Shot TriggerIds (never poisons unrelated sounds!)
local function make_epv_sound_hook(label)
    return function(args)
        if not config.enabled then return end
        local param = safe_to_managed(args[3])
        if not param then return end

        local tid = nil
        local eff_go = nil
        pcall(function() tid = param:get_field("TriggerId") end)
        pcall(function() eff_go = param:get_field("EffectGameObject") end)

        local from_assault = is_in_assault_play() or is_assault_go(eff_go)
        if is_verified_tetrad_tid(tid) then
            stats.muted_epv = stats.muted_epv + 1
            stats.last_mute_time = os.date("%H:%M:%S")
            stats.last_muted_tid = tostring(tid)
            record_near_event(label, tid, nil, true, from_assault)
            if config.debug_log then
                log.info(string.format("[%s] Blocked %s (verified tid=%s, from_assault=%s)", MOD_ID, label, tostring(tid), tostring(from_assault)))
            end
            return sdk.PreHookResult.SKIP_ORIGINAL
        elseif from_assault then
            -- Diagnostic observation only; NEVER muted or added to global filter
            record_near_event(label, tid, nil, false, true)
        end
    end
end

install_hook("app.EPVSoundHelperApp", "trigger(via.effect.script.EPVSoundParam)", make_epv_sound_hook("EPV.trigger"), nil)
install_hook("app.EPVSoundHelperApp", "createdEffectTrigger(via.effect.script.EPVSoundParam)", make_epv_sound_hook("EPV.created"), nil)
install_hook("app.EPVSoundHelperApp", "effectEventTrigger(via.effect.script.EPVSoundParam)", make_epv_sound_hook("EPV.event"), nil)

-- 3. Secondary EPV Sound Interception: soundlib.SoundContainer.EffectTrigger.trigger
install_hook(
    "soundlib.SoundContainer.EffectTrigger",
    "trigger(System.UInt32, via.GameObject, via.GameObject, System.UInt32, via.GameObject)",
    function(args)
        if not config.enabled then return end
        local tid = to_uint32(args[3])
        local go1 = safe_to_managed(args[4])
        local go2 = safe_to_managed(args[5])
        local go3 = safe_to_managed(args[7])
        local from_assault = is_in_assault_play() or is_assault_go(go1) or is_assault_go(go2) or is_assault_go(go3)
        if is_verified_tetrad_tid(tid) then
            stats.muted_epv = stats.muted_epv + 1
            stats.last_mute_time = os.date("%H:%M:%S")
            stats.last_muted_tid = tostring(tid)
            record_near_event("SC.EffTrig", tid, nil, true, from_assault)
            return sdk.PreHookResult.SKIP_ORIGINAL
        elseif from_assault then
            record_near_event("SC.EffTrig", tid, nil, false, true)
        end
    end,
    nil
)

-- 4. Final Wwise Dispatch Interception: soundlib.SoundManager.postEvent (verified exclusive IDs only)
install_hook(
    "soundlib.SoundManager",
    "postEvent(soundlib.SoundManager.RequestInfo)",
    function(args)
        if not config.enabled then return end
        local req = safe_to_managed(args[2])
        if not req then return end

        local tid = req:get_field("_TriggerId")
        local eid = req:get_field("_EventId")
        local from_assault = is_in_assault_play()

        if is_verified_tetrad_tid(tid) or is_verified_tetrad_eid(eid) then
            pcall(function() req:set_field("_Mute", true) end)
            stats.muted_post = stats.muted_post + 1
            stats.last_mute_time = os.date("%H:%M:%S")
            stats.last_muted_tid = tostring(tid)
            record_near_event("postReq", tid, eid, true, from_assault)
            return sdk.PreHookResult.SKIP_ORIGINAL
        else
            record_near_event("postReq", tid, eid, false, from_assault)
        end
    end,
    nil
)

install_hook(
    "soundlib.SoundManager",
    "postEvent(System.UInt64, System.UInt32, System.UInt32, via.simplewwise.CallbackType, System.Boolean, System.Int32, via.wwiselib.CurveInterpolationType)",
    function(args)
        if not config.enabled then return end
        local eid = to_uint32(args[3])
        local from_assault = is_in_assault_play()
        if is_verified_tetrad_eid(eid) then
            stats.muted_post = stats.muted_post + 1
            stats.last_mute_time = os.date("%H:%M:%S")
            stats.last_muted_tid = "eid:" .. tostring(eid)
            record_near_event("postRaw", nil, eid, true, from_assault)
            return sdk.PreHookResult.SKIP_ORIGINAL
        elseif from_assault then
            record_near_event("postRaw", nil, eid, false, true)
        end
    end,
    nil
)

--------------------------------------------------------------------------------
-- ImGui UI
--------------------------------------------------------------------------------
local show_diag = false
local LANG_ITEMS = { "Auto (EN fallback)", "English", "中文 (NotoSansSC)" }
local LANG_VALUES = { "auto", "en", "zh" }
local function lang_to_idx(val)
    for i, v in ipairs(LANG_VALUES) do if v == val then return i end end
    return 1
end

re.on_draw_ui(function()
    ensure_font_probed()
    local pushed = false
    if use_zh_ui() and ui_font ~= nil then
        pushed = pcall(imgui.push_font, ui_font)
    end

    local title = T(
        "屏蔽强四射击音效 (Mute Tetrad Shot SFX) v" .. VERSION,
        "Mute Tetrad Shot SFX v" .. VERSION
    )

    if imgui.tree_node(title) then
        local changed = false

        local c0, v0 = imgui.checkbox(
            T("启用：屏蔽远程武器「强四射击」专属音效（含联机队友）", "Enable: Mute Tetrad Shot Skill SFX (Verified IDs Only)"),
            config.enabled
        )
        if c0 then config.enabled = v0; changed = true end

        if config.enabled then
            local c1, v1 = imgui.checkbox(
                T("同时隐藏「强四射击」触发时的枪口/技能闪光（可选，默认关闭）", "Also hide Tetrad Shot skill flash VFX (Optional)"),
                config.also_hide_vfx
            )
            if c1 then config.also_hide_vfx = v1; changed = true end
        end

        local cl, li = imgui.combo(
            T("界面语言 / UI Language", "UI Language"),
            lang_to_idx(config.ui_lang),
            LANG_ITEMS
        )
        if cl and LANG_VALUES[li] then config.ui_lang = LANG_VALUES[li]; changed = true end

        imgui.separator()
        imgui.text(string.format(
            T("强四触发检测：%d 次 | 已静音：特效音频层 %d 次 + 音频派发层 %d 次（最近：%s）",
              "Tetrad Seen: %d | Muted: EPV=%d + PostEvent=%d (Last: %s)"),
            stats.assault_vfx_seen, stats.muted_epv, stats.muted_post, stats.last_mute_time
        ))

        local _, sd = imgui.checkbox(T("查看诊断、观测 ID 与 Hook 状态", "Show Diagnostics & Hook Status"), show_diag)
        show_diag = sd
        if show_diag then
            local ot, oe = {}, {}
            for k in pairs(diag_observed_tids) do table.insert(ot, tostring(k)) end
            for k in pairs(diag_observed_eids) do table.insert(oe, tostring(k)) end
            imgui.text(string.format("  ASSAULT_VFX_ID=%s | LastMuted=%s | CJKFont=%s (%s)",
                tostring(ASSAULT_SHOT_VFX_ID), stats.last_muted_tid, tostring(cjk_font_ready), tostring(loaded_font_name or "none")))
            imgui.text(string.format("  DiagObserved(non-muting): TIDs=[%s] EIDs=[%s]",
                table.concat(ot, ", "), table.concat(oe, ", ")))
            for k, v in pairs(hook_status) do
                imgui.text("  " .. k .. " => " .. v)
            end
            if #recent_near_assault > 0 then
                imgui.text(T("  强四触发后 60ms 内音频事件：", "  Audio events within 60ms of Tetrad:"))
                for _, line in ipairs(recent_near_assault) do
                    imgui.text("    " .. line)
                end
            end
        end

        if changed then save_config() end
        imgui.tree_pop()
    end

    if pushed then pcall(imgui.pop_font) end
end)
