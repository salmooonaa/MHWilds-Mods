-- MHWilds_ReduceElementalVFX
-- Reduces elemental weapon attack & hit VFX clutter at runtime via REFramework hooks
-- on app.EPVExpertHit / app.cEffectController / app.EPVExpertCommon.
-- Supports scale reduction, sub-layer suppression (DISABLE_SUB), faster dissipation (PlaySpeed),
-- multi-hit throttling, full suppression, per-element toggles, and Training Area VFX capture.
-- Standalone REFramework Lua script (no external library dependencies).

local MOD_ID = "mhws_reduce_elemental_vfx"
local CONFIG_PATH = MOD_ID .. ".json"
local VERSION = "1.0.3"

--------------------------------------------------------------------------------
-- Configuration
--------------------------------------------------------------------------------
local config = {
    enabled = true,
    -- Mode: 1 = Scale + Speed + Throttle + Sub-layer suppression (Recommended)
    --       2 = Throttle Only (keep original scale, skip rapid repeats)
    --       3 = Fully Hide Elemental VFX (0% particles)
    mode = 1,
    effect_scale = 0.40,         -- 0.05 .. 1.00
    play_speed = 1.40,           -- 1.00 .. 3.00 (higher = clears faster)
    disable_sub_layer = true,    -- Sets UPDATE_FLAG.DISABLE_SUB (9) on cEffectOverwriteParams
    throttle_ms = 80,            -- 0 .. 500 ms minimum interval per EffectID (0 = off)
    reduce_weapon_common = true, -- Also reduce weapon elemental discharge/awake/sword-enhanced VFX (WP08/WP09/WP11)

    -- Element toggles
    elem_fire = true,
    elem_water = true,
    elem_ice = true,
    elem_elec = true,
    elem_dragon = true,

    -- Optional extra categories
    include_status = false,      -- Poison, Paralyze, Sleep, Blast, Stun
    include_skill_burst = false, -- Scorching, Ryuki Explosion
    include_critical = false,    -- Critical hit flashes

    -- Training Area live capture / UI / debug
    capture_mode = false,
    ui_lang = "auto", -- "auto" (English unless verified CJK font), "en", "zh"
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
-- Safe SDK Helpers
--------------------------------------------------------------------------------
local function find_method(type_name, sig)
    local td = sdk.find_type_definition(type_name)
    if not td then return nil end
    local ok, m = pcall(td.get_method, td, sig)
    return ok and m or nil
end

local function to_int32(ptr)
    if ptr == nil then return nil end
    local ok, v = pcall(sdk.to_int64, ptr)
    if not ok or type(v) ~= "number" then return nil end
    v = v & 0xFFFFFFFF
    if v >= 0x80000000 then v = v - 0x100000000 end
    return v
end

local function safe_to_managed(ptr)
    if ptr == nil then return nil end
    local ok, obj = pcall(sdk.to_managed_object, ptr)
    if ok and obj ~= nil then return obj end
    return nil
end

--------------------------------------------------------------------------------
-- Dynamic Classification of app.EffectID_Hit.ID & app.EffectID_Common.ID
-- (Zero hardcoded enum IDs — reads live enum definitions directly from TDB)
--------------------------------------------------------------------------------
local hit_id_to_name = {}     -- [id] = enum name string
local hit_id_to_cat = {}      -- [id] = "fire" | "water" | "ice" | "elec" | "dragon" | "status" | "skill" | "crit"
local common_id_to_name = {}  -- [id] = enum name string
local common_id_to_cat = {}   -- [id] = "fire" | "water" | "ice" | "elec" | "dragon" | "status"

local stats = {
    hit_classified = 0,
    common_classified = 0,
    scaled_count = 0,
    throttled_count = 0,
    hidden_count = 0,
}

local function classify_hit_name(name)
    if not name or not name:match("^PL_") then return nil end
    if name:find("_FIRE$", 1) then return "fire" end
    if name:find("_WATER$", 1) then return "water" end
    if name:find("_ICE$", 1) then return "ice" end
    if name:find("_ELEC$", 1) then return "elec" end
    if name:find("_DRAGON$", 1) then return "dragon" end
    if name:find("_POISON$", 1) or name:find("_PARALYSE$", 1) or name:find("_SLEEP$", 1)
       or name:find("_BLAST$", 1) or name:find("_STUN$", 1) then
        return "status"
    end
    if name:find("_SKILL_SCORCHING$", 1) or name:find("_SKILL_RYUKI_EXPLOSION$", 1) then
        return "skill"
    end
    if name:find("_CRITICAL$", 1) or name:find("_NEGATIVE$", 1) then
        return "crit"
    end
    return nil
end

local function classify_common_name(name)
    if not name or not name:match("^PL_WP%d+_") then return nil end
    if name:find("_FIRE", 1, true) then return "fire" end
    if name:find("_WATER", 1, true) then return "water" end
    if name:find("_ICE", 1, true) then return "ice" end
    if name:find("_ELEC", 1, true) then return "elec" end
    if name:find("_DRAGON", 1, true) then return "dragon" end
    if name:find("_POISON", 1, true) or name:find("_PARALYSE", 1, true)
       or name:find("_SLEEP", 1, true) or name:find("_BLAST", 1, true) then
        return "status"
    end
    return nil
end

local function build_effect_maps()
    -- 1. app.EffectID_Hit.ID
    local td_hit = sdk.find_type_definition("app.EffectID_Hit.ID")
    if td_hit then
        for _, f in ipairs(td_hit:get_fields() or {}) do
            if f:is_static() then
                local name = f:get_name()
                local ok, val = pcall(function() return f:get_data(nil) end)
                if ok and type(val) == "number" and val > 0 then
                    hit_id_to_name[val] = name
                    local cat = classify_hit_name(name)
                    if cat then
                        hit_id_to_cat[val] = cat
                        stats.hit_classified = stats.hit_classified + 1
                    end
                end
            end
        end
    end

    -- 2. app.EffectID_Common.ID
    local td_cmn = sdk.find_type_definition("app.EffectID_Common.ID")
    if td_cmn then
        for _, f in ipairs(td_cmn:get_fields() or {}) do
            if f:is_static() then
                local name = f:get_name()
                local ok, val = pcall(function() return f:get_data(nil) end)
                if ok and type(val) == "number" and val > 0 then
                    common_id_to_name[val] = name
                    local cat = classify_common_name(name)
                    if cat then
                        common_id_to_cat[val] = cat
                        stats.common_classified = stats.common_classified + 1
                    end
                end
            end
        end
    end

    log.info(string.format(
        "[%s] Classified %d elemental/status Hit VFX IDs and %d Weapon Common VFX IDs",
        MOD_ID, stats.hit_classified, stats.common_classified
    ))
end

build_effect_maps()

local function is_category_active(cat)
    if not cat then return false end
    if cat == "fire" then return config.elem_fire end
    if cat == "water" then return config.elem_water end
    if cat == "ice" then return config.elem_ice end
    if cat == "elec" then return config.elem_elec end
    if cat == "dragon" then return config.elem_dragon end
    if cat == "status" then return config.include_status end
    if cat == "skill" then return config.include_skill_burst end
    if cat == "crit" then return config.include_critical end
    return false
end

--------------------------------------------------------------------------------
-- Throttling & Live Capture Log
--------------------------------------------------------------------------------
local last_play_clock = {} -- [key] = os.clock()
local capture_logs = {}
local MAX_CAPTURE = 30

local function push_capture(kind, eff_id, name, cat, action)
    if not config.capture_mode then return end
    table.insert(capture_logs, 1, {
        time = os.date("%H:%M:%S"),
        kind = kind,
        id = eff_id,
        name = name or ("ID_" .. tostring(eff_id)),
        cat = cat or "-",
        action = action,
    })
    if #capture_logs > MAX_CAPTURE then
        table.remove(capture_logs)
    end
end

local function should_throttle(throttle_key)
    if config.throttle_ms <= 0 then return false end
    local now = os.clock()
    local prev = last_play_clock[throttle_key]
    if prev and ((now - prev) * 1000.0) < config.throttle_ms then
        return true
    end
    last_play_clock[throttle_key] = now
    return false
end

-- Update cEffectOverwriteParams._Scale & _BitFlag (UPDATE_FLAG.SCALE=3, DISABLE_SUB=9)
local BIT_SCALE = 1 << 3       -- UPDATE_FLAG.SCALE = 3
local BIT_DISABLE_SUB = 1 << 9 -- UPDATE_FLAG.DISABLE_SUB = 9

local function restore_overwrite_params(restore)
    if not restore or not restore.ow then return end
    if restore.wrote_scale ~= false then
        local ok_s, err_s = pcall(function()
            restore.ow:set_field("_Scale", restore.orig_scale)
        end)
        if not ok_s then
            log.error("[" .. MOD_ID .. "] Failed to restore _Scale: " .. tostring(err_s))
        end
    end
    if restore.wrote_bits_val ~= false or restore.wrote_bits_field ~= false then
        local ok_bf, bf = pcall(function() return restore.ow:get_field("_BitFlag") end)
        if ok_bf and bf then
            if restore.wrote_bits_val ~= false then
                local ok_v, err_v = pcall(function() bf:set_field("_Value", restore.orig_bits) end)
                if not ok_v then
                    log.error("[" .. MOD_ID .. "] Failed to restore _BitFlag._Value: " .. tostring(err_v))
                end
            end
            if restore.wrote_bits_field ~= false then
                local ok_f, err_f = pcall(function() restore.ow:set_field("_BitFlag", bf) end)
                if not ok_f then
                    log.error("[" .. MOD_ID .. "] Failed to restore _BitFlag field: " .. tostring(err_f))
                end
            end
        end
    end
end

local function modify_overwrite_params(ow_params, scale_val, disable_sub)
    if not ow_params then return nil end

    -- Phase 1: Capture complete original snapshot BEFORE any mutation (P2-6)
    local ok_snap, snapshot = pcall(function()
        local bf = ow_params:get_field("_BitFlag")
        if not bf then return nil end
        local orig_bits = bf:get_field("_Value")
        local orig_scale = ow_params:get_field("_Scale")
        if type(orig_bits) ~= "number" or type(orig_scale) ~= "number" then
            return nil
        end
        return {
            ow = ow_params,
            orig_scale = orig_scale,
            orig_bits = orig_bits,
            wrote_scale = false,
            wrote_bits_val = false,
            wrote_bits_field = false,
        }
    end)
    if not ok_snap or not snapshot then return nil end

    -- Phase 2: Compute desired values purely in Lua before touching native fields
    local orig_bits = snapshot.orig_bits
    local orig_scale = snapshot.orig_scale
    local new_bits = orig_bits
    local need_scale = false
    local target_scale = orig_scale

    if scale_val and scale_val < 0.999 then
        if (orig_bits & BIT_SCALE) ~= 0 and orig_scale > 0.01 then
            target_scale = orig_scale * scale_val
        else
            target_scale = scale_val
        end
        new_bits = new_bits | BIT_SCALE
        need_scale = true
    end

    if disable_sub then
        new_bits = new_bits | BIT_DISABLE_SUB
    end

    local need_bits = (new_bits ~= orig_bits)
    if not need_scale and not need_bits then
        return nil
    end

    -- Phase 3: Apply each field in isolated pcall; roll back immediately on ANY partial write error
    if need_scale then
        local ok_s, err_s = pcall(function()
            ow_params:set_field("_Scale", target_scale)
        end)
        if not ok_s then
            log.error("[" .. MOD_ID .. "] Failed to write _Scale: " .. tostring(err_s))
            return nil
        end
        snapshot.wrote_scale = true
    end

    if need_bits then
        local ok_b, err_b = pcall(function()
            local bf = ow_params:get_field("_BitFlag")
            if not bf then error("_BitFlag unavailable before write") end
            bf:set_field("_Value", new_bits)
            snapshot.wrote_bits_val = true
            ow_params:set_field("_BitFlag", bf)
            snapshot.wrote_bits_field = true
        end)
        if not ok_b then
            log.error("[" .. MOD_ID .. "] Partial overwrite error updating _BitFlag (" .. tostring(err_b) .. "); rolling back")
            restore_overwrite_params(snapshot)
            return nil
        end
    end

    return snapshot
end

local function apply_container_tweaks(container, scale_val, play_speed)
    if not container then return end
    if scale_val and scale_val < 0.999 then
        pcall(function() container:call("setUniformScale(System.Single)", scale_val) end)
    end
    if play_speed and play_speed > 1.01 then
        pcall(function() container:call("setPlaySpeed(System.Single)", play_speed) end)
    end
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

-- Core handler shared by EPVExpertHit.playEffect (and cEffectController fallback)
local function handle_vfx_pre(kind, eff_id, ow_params, cat_map, name_map, is_weapon_common)
    local name = name_map[eff_id]
    local cat = cat_map[eff_id]

    if not config.enabled then
        push_capture(kind, eff_id, name, cat, "OFF")
        return nil
    end
    if is_weapon_common and not config.reduce_weapon_common then
        push_capture(kind, eff_id, name, cat, "PASS(common_off)")
        return nil
    end
    if not is_category_active(cat) then
        push_capture(kind, eff_id, name, cat, "PASS")
        return nil
    end

    -- Mode 3: Completely suppress elemental hit particles
    if config.mode == 3 then
        stats.hidden_count = stats.hidden_count + 1
        push_capture(kind, eff_id, name, cat, "HIDE")
        return { skip = true }
    end

    -- Throttle check (Mode 1 or Mode 2)
    local throttle_key = kind .. ":" .. tostring(cat)
    if should_throttle(throttle_key) then
        stats.throttled_count = stats.throttled_count + 1
        push_capture(kind, eff_id, name, cat, "THROTTLED")
        return { skip = true }
    end

    -- Mode 2: Throttle only (keep original size)
    if config.mode == 2 then
        push_capture(kind, eff_id, name, cat, "KEEP(throttle_ok)")
        return nil
    end

    -- Mode 1: Scale + optional sub-layer suppression + faster play speed
    local scale = config.effect_scale
    local speed = config.play_speed
    local restore = modify_overwrite_params(ow_params, scale, config.disable_sub_layer)
    stats.scaled_count = stats.scaled_count + 1
    push_capture(kind, eff_id, name, cat, string.format("SCALE=%.0f%% SPD=%.2fx", scale * 100, speed))
    return { skip = false, scale = scale, speed = speed, restore = restore }
end

-- 1. Primary Hit VFX Hook: app.EPVExpertHit.playEffect(EffectID_Hit.ID, GameObject, cEffectOverwriteParams, GameObject)
install_hook(
    "app.EPVExpertHit",
    "playEffect(app.EffectID_Hit.ID, via.GameObject, app.cEffectOverwriteParams, via.GameObject)",
    function(args)
        local st = thread.get_hook_storage()
        st["hit_act"] = nil
        local eff_id = to_int32(args[3])
        if not eff_id then return end
        local ow = safe_to_managed(args[5])
        local act = handle_vfx_pre("HIT", eff_id, ow, hit_id_to_cat, hit_id_to_name, false)
        if not act then return end
        st["hit_act"] = act
        if act.skip then
            return sdk.PreHookResult.SKIP_ORIGINAL
        end
    end,
    function(retval)
        local st = thread.get_hook_storage()
        local act = st["hit_act"]
        st["hit_act"] = nil
        if not act then return retval end
        if act.restore then restore_overwrite_params(act.restore) end
        if act.skip then
            return sdk.to_ptr(0)
        end
        local container = safe_to_managed(retval)
        if container then
            apply_container_tweaks(container, act.scale, act.speed)
        end
        return retval
    end
)

-- 2. Weapon Common Elemental VFX Hook: app.EPVExpertCommon.playEffect(EffectID_Common.ID, GameObject, cEffectOverwriteParams, UInt32, GameObject)
install_hook(
    "app.EPVExpertCommon",
    "playEffect(app.EffectID_Common.ID, via.GameObject, app.cEffectOverwriteParams, System.UInt32, via.GameObject)",
    function(args)
        local st = thread.get_hook_storage()
        st["cmn_act"] = nil
        local eff_id = to_int32(args[3])
        if not eff_id then return end
        -- Skip non-player common effects quickly unless capture_mode is on
        if not common_id_to_cat[eff_id] and not config.capture_mode then return end
        if config.capture_mode and not (common_id_to_name[eff_id] and common_id_to_name[eff_id]:match("^PL_")) then
            return
        end
        local ow = safe_to_managed(args[5])
        local act = handle_vfx_pre("COMMON", eff_id, ow, common_id_to_cat, common_id_to_name, true)
        if not act then return end
        st["cmn_act"] = act
        if act.skip then
            return sdk.PreHookResult.SKIP_ORIGINAL
        end
    end,
    function(retval)
        local st = thread.get_hook_storage()
        local act = st["cmn_act"]
        st["cmn_act"] = nil
        if not act then return retval end
        if act.restore then restore_overwrite_params(act.restore) end
        if act.skip then
            return sdk.to_ptr(0)
        end
        local container = safe_to_managed(retval)
        if container then
            apply_container_tweaks(container, act.scale, act.speed)
        end
        return retval
    end
)

-- 3. Weapon Common Loop Elemental VFX Hook (e.g. Switch Axe elemental awake / Charge Blade sword enhanced)
-- NOTE: Never return SKIP_ORIGINAL / null container for loop effects so weapon handles (e.g. Bow _BottleLoopEffect)
-- remain valid non-null CreatedEffectContainers and cannot affect any weapon or projectile mechanic.
install_hook(
    "app.EPVExpertCommon",
    "playEffectLoop(app.EffectID_Common.ID, System.UInt64, via.GameObject, app.cEffectOverwriteParams, System.UInt32, via.GameObject)",
    function(args)
        local st = thread.get_hook_storage()
        st["cmnl_act"] = nil
        local eff_id = to_int32(args[3])
        if not eff_id then return end
        if not common_id_to_cat[eff_id] and not config.capture_mode then return end
        if config.capture_mode and not (common_id_to_name[eff_id] and common_id_to_name[eff_id]:match("^PL_")) then
            return
        end
        local ow = safe_to_managed(args[6])
        local act = handle_vfx_pre("COMMON_LOOP", eff_id, ow, common_id_to_cat, common_id_to_name, true)
        if not act then return end
        st["cmnl_act"] = act
        -- Always CALL_ORIGINAL for loop effects; silence visually in post-hook if act.skip is true.
    end,
    function(retval)
        local st = thread.get_hook_storage()
        local act = st["cmnl_act"]
        st["cmnl_act"] = nil
        if not act then return retval end
        if act.restore then restore_overwrite_params(act.restore) end
        local container = safe_to_managed(retval)
        if container then
            if act.skip then
                pcall(function() container:call("setEmitMaskBit(System.UInt32)", 0) end)
                pcall(function() container:call("setUniformScale(System.Single)", 0.0) end)
            else
                apply_container_tweaks(container, act.scale, act.speed)
            end
        end
        return retval
    end
)

--------------------------------------------------------------------------------
-- ImGui UI
--------------------------------------------------------------------------------
local show_diag = false
local MODE_LABELS_ZH = {
    "缩放尺寸 + 去次要层 + 加速消散 + 连击节流（推荐）",
    "仅高频连击节流（保持原尺寸，降低重叠频率）",
    "完全屏蔽属性特效（0% 粒子，保留物理打击）",
}
local MODE_LABELS_EN = {
    "Scale + Strip Sub-Layer + Speedup + Throttle (Recommended)",
    "Throttle Only (Original Size, Skip Rapid Repeats)",
    "Hide Elemental VFX Completely (0% Particles)",
}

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
        "减少属性武器攻击特效 (Reduce Elemental VFX) v" .. VERSION,
        "Reduce Elemental Weapon VFX v" .. VERSION
    )

    if imgui.tree_node(title) then
        local changed = false

        local c0, v0 = imgui.checkbox(
            T("总开关：启用减少属性武器攻击特效", "Master Enable: Reduce Elemental Weapon VFX"),
            config.enabled
        )
        if c0 then config.enabled = v0; changed = true end

        if config.enabled then
            imgui.separator()
            -- Quick presets
            imgui.text(T("一键预设：", "Quick Presets:"))
            if imgui.button(T("轻度减弱 (55%尺寸 / 60ms节流)", "Light (55% / 60ms)")) then
                config.mode = 1; config.effect_scale = 0.55; config.play_speed = 1.25; config.disable_sub_layer = false; config.throttle_ms = 60
                changed = true
            end
            imgui.same_line()
            if imgui.button(T("推荐清屏 (40%尺寸 / 80ms节流)", "Balanced (40% / 80ms)")) then
                config.mode = 1; config.effect_scale = 0.40; config.play_speed = 1.40; config.disable_sub_layer = true; config.throttle_ms = 80
                changed = true
            end
            imgui.same_line()
            if imgui.button(T("大幅减弱 (25%尺寸 / 140ms节流)", "Heavy (25% / 140ms)")) then
                config.mode = 1; config.effect_scale = 0.25; config.play_speed = 1.75; config.disable_sub_layer = true; config.throttle_ms = 140
                changed = true
            end
            imgui.same_line()
            if imgui.button(T("极简无粒子", "Hide All")) then
                config.mode = 3
                changed = true
            end

            imgui.separator()
            local cm, vm = imgui.combo(T("减弱模式", "Reduction Mode"), config.mode, use_zh_ui() and MODE_LABELS_ZH or MODE_LABELS_EN)
            if cm then config.mode = vm; changed = true end

            if config.mode == 1 then
                local cs, vs = imgui.slider_float(T("特效尺寸比例 (Scale)", "Effect Scale"), config.effect_scale, 0.05, 1.00, "%.2f")
                if cs then config.effect_scale = vs; changed = true end

                local cp, vp = imgui.slider_float(T("消散加速倍率 (PlaySpeed)", "Dissipation Speed"), config.play_speed, 1.00, 3.00, "%.2fx")
                if cp then config.play_speed = vp; changed = true end

                local csub, vsub = imgui.checkbox(
                    T("屏蔽次要爆发光效层 (DISABLE_SUB，大幅减少刺眼闪光)", "Suppress Sub-Layer Flashes (DISABLE_SUB)"),
                    config.disable_sub_layer
                )
                if csub then config.disable_sub_layer = vsub; changed = true end
            end

            if config.mode == 1 or config.mode == 2 then
                local ct, vt = imgui.slider_int(T("高频连击节流间隔 (毫秒，0=关闭)", "Multi-Hit Throttle (ms, 0=Off)"), config.throttle_ms, 0, 500)
                if ct then config.throttle_ms = vt; changed = true end
            end

            imgui.separator()
            imgui.text(T("按属性分类开关：", "Per-Element Toggles:"))
            local cf, vf = imgui.checkbox(T("火属性", "Fire"), config.elem_fire); if cf then config.elem_fire = vf; changed = true end
            imgui.same_line()
            local cw, vw = imgui.checkbox(T("水属性", "Water"), config.elem_water); if cw then config.elem_water = vw; changed = true end
            imgui.same_line()
            local ci, vi = imgui.checkbox(T("冰属性", "Ice"), config.elem_ice); if ci then config.elem_ice = vi; changed = true end
            imgui.same_line()
            local ce, ve = imgui.checkbox(T("雷属性", "Thunder"), config.elem_elec); if ce then config.elem_elec = ve; changed = true end
            imgui.same_line()
            local cd, vd = imgui.checkbox(T("龙属性", "Dragon"), config.elem_dragon); if cd then config.elem_dragon = vd; changed = true end

            local cwc, vwc = imgui.checkbox(
                T("同时减弱武器专属元素特效（斩斧属性解放/盾斧属性剑等）", "Also reduce weapon elemental discharge/awake VFX"),
                config.reduce_weapon_common
            )
            if cwc then config.reduce_weapon_common = vwc; changed = true end

            local cst, vst = imgui.checkbox(
                T("包含异常状态命中特效（毒/麻痹/睡眠/爆破/气绝）", "Include Status Effects (Poison/Para/Sleep/Blast/Stun)"),
                config.include_status
            )
            if cst then config.include_status = vst; changed = true end

            local csk, vsk = imgui.checkbox(
                T("包含技能元素爆发特效（灼热/龙气爆发）", "Include Skill Elemental Bursts (Scorching/Ryuki)"),
                config.include_skill_burst
            )
            if csk then config.include_skill_burst = vsk; changed = true end

            local ccr, vcr = imgui.checkbox(
                T("包含会心/负会心闪光特效（默认关闭，保留打击感）", "Include Critical Hit Flashes (Off by default)"),
                config.include_critical
            )
            if ccr then config.include_critical = vcr; changed = true end
        end

        imgui.separator()
        imgui.text(string.format(
            T("已生效统计：缩小 %d 次 | 节流跳过 %d 次 | 屏蔽 %d 次",
              "Stats: Scaled=%d | Throttled=%d | Hidden=%d"),
            stats.scaled_count, stats.throttled_count, stats.hidden_count
        ))

        -- Training area capture panel
        local ccap, vcap = imgui.checkbox(
            T("训练场实时特效抓包模式（挥刀时记录触发的玩家特效名）", "Training Area Live VFX Capture Mode"),
            config.capture_mode
        )
        if ccap then config.capture_mode = vcap; changed = true end

        if config.capture_mode then
            imgui.same_line()
            if imgui.button(T("清空抓包列表", "Clear Capture")) then
                capture_logs = {}
            end
            if #capture_logs == 0 then
                imgui.text(T("  （请在训练场用属性武器攻击木桩观察捕获列表）", "  (Attack training dummy with elemental weapon)"))
            else
                for _, c in ipairs(capture_logs) do
                    imgui.text(string.format("  [%s][%s] %s (%s) => %s", c.time, c.kind, c.name, c.cat, c.action))
                end
            end
        end

        local cl, li = imgui.combo(
            T("界面语言 / UI Language", "UI Language"),
            lang_to_idx(config.ui_lang),
            LANG_ITEMS
        )
        if cl and LANG_VALUES[li] then config.ui_lang = LANG_VALUES[li]; changed = true end

        local _, sd = imgui.checkbox(T("查看识别数量与 Hook 状态", "Show Classified Counts & Hook Status"), show_diag)
        show_diag = sd
        if show_diag then
            imgui.text(string.format("  Hit IDs=%d | Weapon Common IDs=%d | CJKFont=%s (%s)",
                stats.hit_classified, stats.common_classified, tostring(cjk_font_ready), tostring(loaded_font_name or "none")))
            for k, v in pairs(hook_status) do
                imgui.text("  " .. k .. " => " .. v)
            end
        end

        if changed then save_config() end
        imgui.tree_pop()
    end

    if pushed then pcall(imgui.pop_font) end
end)

log.info(string.format("[%s] Loaded v%s (lang=%s)", MOD_ID, VERSION, config.ui_lang))
