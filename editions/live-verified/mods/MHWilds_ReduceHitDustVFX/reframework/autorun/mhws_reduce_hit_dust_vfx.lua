-- MHWilds_ReduceHitDustVFX
-- Reduces or removes blinding dust/smoke/debris VFX kicked up when weapon attacks
-- or ranged projectiles hit monsters, terrain, or objects.
-- Purely visual layer: NEVER alters hit detection, pierce hit counts, damage, or hitstop,
-- and NEVER skips returning a valid CreatedEffectContainer from EPVExpertHit/Common.
-- Zero overlap with MHWilds_ReduceElementalVFX (elemental IDs are untouched here).
-- Standalone REFramework Lua script (no external library dependencies).

local MOD_ID = "mhws_reduce_hit_dust_vfx"
local CONFIG_PATH = MOD_ID .. ".json"
local VERSION = "1.0.3"

--------------------------------------------------------------------------------
-- Configuration
--------------------------------------------------------------------------------
local config = {
    enabled = true,
    -- Mode: 1 = Scale + Speedup + Sub-layer Strip + Throttle (Recommended: crisp light feedback, minimal dust)
    --       2 = Completely Hide/Delete Hit Dust (0% dust particles)
    --       3 = Translucent Fade + Shrink (keep faint impact hint)
    mode = 1,
    effect_scale = 0.25,          -- 0.05 .. 1.00
    play_speed = 1.80,            -- 1.00 .. 3.50 (faster dissipation clears lingering dust)
    disable_sub_layer = true,     -- Sets UPDATE_FLAG.DISABLE_SUB (9)
    throttle_ms = 80,             -- 0 .. 500 ms minimum interval per category (0 = off)
    fade_alpha = 0.20,            -- 0.00 .. 1.00 (used in Mode 3)

    -- Dust / Smoke category toggles
    hit_physical_dust = true,     -- PL_*_ZAKU, SHINZAKU, THROUGH, POOH, NON_ATTR, POINT
    hit_hard_kan = true,          -- PL_*_KAN (hard part sparks/dust)
    shell_terrain_dust = true,    -- SHELL_COMMON_HIT_GROUND/WALL/CEILING/OBJECT/CHARA & SHELL_HIT_MARK_*
    ground_smoke_system = true,   -- AppEffectManager.requestGroundSmoke (ground impact dust clouds)
    shell_water_splash = false,   -- SHELL_COMMON_HIT_WATER_SURFACE/GROUND (off by default)
    part_break_debris = false,    -- EM_COMMON_PARTS_BREKE_* / EM_COMMON_SCAR_PARTS_* (off by default)

    -- Weapon attack type filters (all enabled by default)
    filter_melee = true,          -- SLASH / BLOW / STAB / PARRY
    filter_ranged = true,         -- SHOT / ARROW / SHELL

    ui_lang = "auto",             -- "auto" (English unless verified CJK font), "en", "zh"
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
    return (ok and obj ~= nil) and obj or nil
end

--------------------------------------------------------------------------------
-- Dynamic Classification of Dust / Hit-Smoke VFX IDs (zero hardcoded IDs)
--------------------------------------------------------------------------------
local hit_id_info = {}    -- [id] = { cat = "phys"|"kan", domain = "melee"|"ranged", name = str }
local common_id_info = {} -- [id] = { cat = "shell_dust"|"shell_water", domain = "ranged", name = str }
local damage_id_info = {} -- [id] = { cat = "part_debris", domain = "all", name = str }

local stats = {
    hit_classified = 0,
    common_classified = 0,
    damage_classified = 0,
    reduced_count = 0,
    hidden_count = 0,
    ground_smoke_blocked = 0,
}

local function classify_hit_name(name)
    if not name or not name:match("^PL_") then return nil, nil end
    local domain = nil
    if name:match("^PL_SLASH_") or name:match("^PL_BLOW_") or name:match("^PL_STAB_") or name:match("^PL_PARRY_") then
        domain = "melee"
    elseif name:match("^PL_SHOT_") or name:match("^PL_ARROW_") then
        domain = "ranged"
    else
        return nil, nil
    end

    if name:find("_KAN$", 1) then
        return "kan", domain
    end
    if name:find("_ZAKU$", 1) or name:find("_SHINZAKU$", 1) or name:find("_THROUGH$", 1)
       or name:find("_POOH$", 1) or name:find("_NON_ATTR$", 1) or name:find("_POINT$", 1) then
        return "phys", domain
    end
    return nil, nil
end

local function classify_common_name(name)
    if not name then return nil end
    if name == "SHELL_COMMON_HIT_GROUND" or name == "SHELL_COMMON_HIT_WALL"
       or name == "SHELL_COMMON_HIT_CEILING" or name == "SHELL_COMMON_HIT_OBJECT"
       or name == "SHELL_COMMON_HIT_CHARA" or name:match("^SHELL_HIT_MARK_") then
        return "shell_dust"
    end
    if name == "SHELL_COMMON_HIT_WATER_SURFACE" or name == "SHELL_COMMON_HIT_WATER_GROUND" then
        return "shell_water"
    end
    return nil
end

local function classify_damage_name(name)
    if not name then return nil end
    if name:match("^EM_COMMON_PARTS_BREKE_") or name:match("^EM_COMMON_SCAR_PARTS_") then
        return "part_debris"
    end
    return nil
end

local function build_maps()
    local td_hit = sdk.find_type_definition("app.EffectID_Hit.ID")
    if td_hit then
        for _, f in ipairs(td_hit:get_fields() or {}) do
            if f:is_static() then
                local name = f:get_name()
                local ok, val = pcall(function() return f:get_data(nil) end)
                if ok and type(val) == "number" and val > 0 then
                    local cat, dom = classify_hit_name(name)
                    if cat then
                        hit_id_info[val] = { cat = cat, domain = dom, name = name }
                        stats.hit_classified = stats.hit_classified + 1
                    end
                end
            end
        end
    end

    local td_cmn = sdk.find_type_definition("app.EffectID_Common.ID")
    if td_cmn then
        for _, f in ipairs(td_cmn:get_fields() or {}) do
            if f:is_static() then
                local name = f:get_name()
                local ok, val = pcall(function() return f:get_data(nil) end)
                if ok and type(val) == "number" and val > 0 then
                    local cat = classify_common_name(name)
                    if cat then
                        common_id_info[val] = { cat = cat, domain = "ranged", name = name }
                        stats.common_classified = stats.common_classified + 1
                    end
                end
            end
        end
    end

    local td_dmg = sdk.find_type_definition("app.EffectID_Damage.ID")
    if td_dmg then
        for _, f in ipairs(td_dmg:get_fields() or {}) do
            if f:is_static() then
                local name = f:get_name()
                local ok, val = pcall(function() return f:get_data(nil) end)
                if ok and type(val) == "number" and val > 0 then
                    local cat = classify_damage_name(name)
                    if cat then
                        damage_id_info[val] = { cat = cat, domain = "all", name = name }
                        stats.damage_classified = stats.damage_classified + 1
                    end
                end
            end
        end
    end

    log.info(string.format(
        "[%s] Classified dust/debris VFX IDs: hit=%d, shell_common=%d, part_damage=%d",
        MOD_ID, stats.hit_classified, stats.common_classified, stats.damage_classified
    ))
end

build_maps()

local function is_info_active(info)
    if not info or not config.enabled then return false end
    if info.domain == "melee" and not config.filter_melee then return false end
    if info.domain == "ranged" and not config.filter_ranged then return false end
    if info.cat == "phys" then return config.hit_physical_dust end
    if info.cat == "kan" then return config.hit_hard_kan end
    if info.cat == "shell_dust" then return config.shell_terrain_dust end
    if info.cat == "shell_water" then return config.shell_water_splash end
    if info.cat == "part_debris" then return config.part_break_debris end
    return false
end

--------------------------------------------------------------------------------
-- Safe Pure-Visual Modifiers (NEVER skips returning a valid container!)
--------------------------------------------------------------------------------
local BIT_SCALE        = 1 << 3 -- UPDATE_FLAG.SCALE
local BIT_DISABLE_MAIN = 1 << 8 -- UPDATE_FLAG.DISABLE_MAIN
local BIT_DISABLE_SUB  = 1 << 9 -- UPDATE_FLAG.DISABLE_SUB

local last_play_clock = {}

local function should_throttle(key)
    if config.throttle_ms <= 0 then return false end
    local now = os.clock()
    local prev = last_play_clock[key]
    if prev and ((now - prev) * 1000.0) < config.throttle_ms then
        return true
    end
    last_play_clock[key] = now
    return false
end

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

local function apply_overwrite_params(ow_params, hide_all, scale_val, disable_sub)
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

    -- Phase 2: Compute target values purely in Lua before touching native fields
    local orig_bits = snapshot.orig_bits
    local orig_scale = snapshot.orig_scale
    local new_bits = orig_bits
    local need_scale = false
    local target_scale = orig_scale

    if hide_all then
        target_scale = 0.0
        new_bits = new_bits | BIT_SCALE | BIT_DISABLE_MAIN | BIT_DISABLE_SUB
        need_scale = true
    else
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

local function make_alpha_color(alpha_f)
    local ok, col = pcall(function()
        local td = sdk.find_type_definition("via.Color")
        if not td then return nil end
        local c = ValueType.new(td)
        local a = math.max(0, math.min(255, math.floor(alpha_f * 255 + 0.5)))
        -- via.Color stores a single uint32_t rgba field (little-endian bytes: r, g, b, a)
        c:set_field("rgba", (a << 24) | 0x00FFFFFF)
        return c
    end)
    return ok and col or nil
end

local function apply_post_container(container, act)
    if not container or not act then return end
    if act.hide then
        pcall(function() container:call("setEmitMaskBit(System.UInt32)", 0) end)
        pcall(function() container:call("setUniformScale(System.Single)", 0.0) end)
        pcall(function() container:call("killAll()") end)
        return
    end
    if act.scale and act.scale < 0.999 then
        pcall(function() container:call("setUniformScale(System.Single)", act.scale) end)
    end
    if act.speed and act.speed > 1.01 then
        pcall(function() container:call("setPlaySpeed(System.Single)", act.speed) end)
    end
    if act.alpha and act.alpha < 0.99 then
        local col = make_alpha_color(act.alpha)
        if col then
            pcall(function() container:call("setRootColor(via.Color)", col) end)
        end
    end
end

local function evaluate_pre(kind, info, ow_params)
    if not is_info_active(info) then return nil end

    if config.mode == 2 then
        -- Completely hide hit dust (pure visual kill, keeps valid container; restores ow_params in POST)
        local restore = apply_overwrite_params(ow_params, true, 0.0, true)
        stats.hidden_count = stats.hidden_count + 1
        return { hide = true, restore = restore }
    end

    -- Multi-hit throttle (in Mode 1 & Mode 3): rapidly repeating dust puffs are silently hidden
    local tkey = kind .. ":" .. info.cat
    if should_throttle(tkey) then
        local restore = apply_overwrite_params(ow_params, true, 0.0, true)
        stats.hidden_count = stats.hidden_count + 1
        return { hide = true, restore = restore }
    end

    if config.mode == 3 then
        -- Translucent fade + shrink
        local sc = config.effect_scale
        local spd = config.play_speed
        local restore = apply_overwrite_params(ow_params, false, sc, config.disable_sub_layer)
        stats.reduced_count = stats.reduced_count + 1
        return { hide = false, scale = sc, speed = spd, alpha = config.fade_alpha, restore = restore }
    end

    -- Mode 1: Scale + Speedup + Sub-layer Strip
    local sc = config.effect_scale
    local spd = config.play_speed
    local restore = apply_overwrite_params(ow_params, false, sc, config.disable_sub_layer)
    stats.reduced_count = stats.reduced_count + 1
    return { hide = false, scale = sc, speed = spd, restore = restore }
end

--------------------------------------------------------------------------------
-- Hooks Installation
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

-- 1. Physical Hit Dust/Smoke: app.EPVExpertHit.playEffect
install_hook(
    "app.EPVExpertHit",
    "playEffect(app.EffectID_Hit.ID, via.GameObject, app.cEffectOverwriteParams, via.GameObject)",
    function(args)
        local st = thread.get_hook_storage()
        st["dust_hit_act"] = nil
        local eff_id = to_int32(args[3])
        local info = eff_id and hit_id_info[eff_id]
        if not info then return end
        local ow = safe_to_managed(args[5])
        st["dust_hit_act"] = evaluate_pre("HIT", info, ow)
    end,
    function(retval)
        local st = thread.get_hook_storage()
        local act = st["dust_hit_act"]
        st["dust_hit_act"] = nil
        if act then
            if act.restore then restore_overwrite_params(act.restore) end
            apply_post_container(safe_to_managed(retval), act)
        end
        return retval
    end
)

-- 2. Shell Terrain / Object / Hitmark Dust: app.EPVExpertCommon.playEffect
install_hook(
    "app.EPVExpertCommon",
    "playEffect(app.EffectID_Common.ID, via.GameObject, app.cEffectOverwriteParams, System.UInt32, via.GameObject)",
    function(args)
        local st = thread.get_hook_storage()
        st["dust_cmn_act"] = nil
        local eff_id = to_int32(args[3])
        local info = eff_id and common_id_info[eff_id]
        if not info then return end
        local ow = safe_to_managed(args[5])
        st["dust_cmn_act"] = evaluate_pre("COMMON", info, ow)
    end,
    function(retval)
        local st = thread.get_hook_storage()
        local act = st["dust_cmn_act"]
        st["dust_cmn_act"] = nil
        if act then
            if act.restore then restore_overwrite_params(act.restore) end
            apply_post_container(safe_to_managed(retval), act)
        end
        return retval
    end
)

-- 3. Optional Part Break / Scar Debris: app.EPVExpertDamage.playEffect
install_hook(
    "app.EPVExpertDamage",
    "playEffect(app.EffectID_Damage.ID, via.GameObject, app.cEffectOverwriteParams, via.GameObject)",
    function(args)
        local st = thread.get_hook_storage()
        st["dust_dmg_act"] = nil
        if not config.part_break_debris then return end
        local eff_id = to_int32(args[3])
        local info = eff_id and damage_id_info[eff_id]
        if not info then return end
        local ow = safe_to_managed(args[5])
        st["dust_dmg_act"] = evaluate_pre("DAMAGE", info, ow)
    end,
    function(retval)
        local st = thread.get_hook_storage()
        local act = st["dust_dmg_act"]
        st["dust_dmg_act"] = nil
        if act then
            if act.restore then restore_overwrite_params(act.restore) end
            apply_post_container(safe_to_managed(retval), act)
        end
        return retval
    end
)

-- 4. Ground Impact Dust System: app.AppEffectManager.requestGroundSmoke (System.Void)
install_hook(
    "app.AppEffectManager",
    "requestGroundSmoke(via.vec3, System.UInt32, System.UInt32[])",
    function(args)
        if not config.enabled or not config.ground_smoke_system then return end
        if config.mode == 2 or should_throttle("GROUND_SMOKE") then
            stats.ground_smoke_blocked = stats.ground_smoke_blocked + 1
            return sdk.PreHookResult.SKIP_ORIGINAL
        end
    end,
    nil
)

--------------------------------------------------------------------------------
-- ImGui UI
--------------------------------------------------------------------------------
local show_diag = false
local MODE_LABELS_ZH = {
    "缩放尺寸 + 加速消散 + 连击节流（推荐，大幅去尘并留微弱反馈）",
    "彻底删除/隐藏命中粉尘（0% 灰尘粒子，极致清屏）",
    "半透明淡化 + 缩小尺寸（淡化粉尘存在感）",
}
local MODE_LABELS_EN = {
    "Scale + Faster Dissipation + Throttle (Recommended)",
    "Completely Delete/Hide Hit Dust (0% Particles)",
    "Translucent Fade + Shrink",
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
        "减少/删除武器命中粉尘特效 (Reduce Hit Dust VFX) v" .. VERSION,
        "Reduce/Remove Weapon Hit Dust VFX v" .. VERSION
    )

    if imgui.tree_node(title) then
        local changed = false

        local c0, v0 = imgui.checkbox(
            T("总开关：启用减少/删除命中粉尘特效", "Master Enable: Reduce/Remove Hit Dust VFX"),
            config.enabled
        )
        if c0 then config.enabled = v0; changed = true end

        if config.enabled then
            imgui.separator()
            imgui.text(T("一键预设：", "Quick Presets:"))
            if imgui.button(T("轻度去尘 (45%尺寸)", "Light (45% Scale)")) then
                config.mode = 1; config.effect_scale = 0.45; config.play_speed = 1.40; config.disable_sub_layer = true; config.throttle_ms = 60
                changed = true
            end
            imgui.same_line()
            if imgui.button(T("大幅去尘 (25%尺寸，推荐)", "Heavy (25% Scale, Rec)")) then
                config.mode = 1; config.effect_scale = 0.25; config.play_speed = 1.80; config.disable_sub_layer = true; config.throttle_ms = 80
                changed = true
            end
            imgui.same_line()
            if imgui.button(T("彻底删除粉尘 (0%完全隐藏)", "Delete All Dust (0%)")) then
                config.mode = 2
                changed = true
            end

            imgui.separator()
            local cm, vm = imgui.combo(T("处理模式", "Mode"), config.mode, use_zh_ui() and MODE_LABELS_ZH or MODE_LABELS_EN)
            if cm then config.mode = vm; changed = true end

            if config.mode == 1 or config.mode == 3 then
                local cs, vs = imgui.slider_float(T("粉尘尺寸比例 (Scale)", "Dust Scale"), config.effect_scale, 0.05, 1.00, "%.2f")
                if cs then config.effect_scale = vs; changed = true end

                local cp, vp = imgui.slider_float(T("消散加速倍率 (PlaySpeed)", "Dissipation Speed"), config.play_speed, 1.00, 3.50, "%.2fx")
                if cp then config.play_speed = vp; changed = true end

                local ct, vt = imgui.slider_int(T("高频连击节流间隔 (毫秒，0=关闭)", "Multi-Hit Throttle (ms, 0=Off)"), config.throttle_ms, 0, 500)
                if ct then config.throttle_ms = vt; changed = true end

                local csub, vsub = imgui.checkbox(
                    T("屏蔽次要灰尘/闪光层 (DISABLE_SUB)", "Strip Sub-Layer Dust (DISABLE_SUB)"),
                    config.disable_sub_layer
                )
                if csub then config.disable_sub_layer = vsub; changed = true end
            end

            if config.mode == 3 then
                local ca, va = imgui.slider_float(T("淡化不透明度 (Alpha)", "Opacity (Alpha)"), config.fade_alpha, 0.00, 1.00, "%.2f")
                if ca then config.fade_alpha = va; changed = true end
            end

            imgui.separator()
            imgui.text(T("生效粉尘类型：", "Target Dust Categories:"))

            local cp1, vp1 = imgui.checkbox(
                T("物理命中扬尘/打击烟雾 (Zaku/ShinZaku/Through/Pooh)", "Physical Hit Dust/Smoke (Zaku/ShinZaku/Through)"),
                config.hit_physical_dust
            )
            if cp1 then config.hit_physical_dust = vp1; changed = true end

            local cp2, vp2 = imgui.checkbox(
                T("硬质部位/弹刀扬尘火花 (Kan)", "Hard Part / Deflect Sparks & Dust (Kan)"),
                config.hit_hard_kan
            )
            if cp2 then config.hit_hard_kan = vp2; changed = true end

            local cp3, vp3 = imgui.checkbox(
                T("弹药/箭矢命中地面/墙体/物体扬尘 (SHELL_HIT_GROUND 等)", "Projectile Ground/Wall/Object Dust (SHELL_HIT)"),
                config.shell_terrain_dust
            )
            if cp3 then config.shell_terrain_dust = vp3; changed = true end

            local cp4, vp4 = imgui.checkbox(
                T("地面冲击扬尘系统 (GroundSmoke)", "Ground Impact Smoke System"),
                config.ground_smoke_system
            )
            if cp4 then config.ground_smoke_system = vp4; changed = true end

            local cp5, vp5 = imgui.checkbox(
                T("部位破坏/伤口飞屑烟尘（可选，默认关闭）", "Part Break / Wound Debris (Optional)"),
                config.part_break_debris
            )
            if cp5 then config.part_break_debris = vp5; changed = true end

            local cp6, vp6 = imgui.checkbox(
                T("弹药入水溅射水花（可选，默认关闭）", "Projectile Water Splashes (Optional)"),
                config.shell_water_splash
            )
            if cp6 then config.shell_water_splash = vp6; changed = true end

            imgui.separator()
            imgui.text(T("适用武器范围：", "Weapon Scope:"))
            local fm, vfm = imgui.checkbox(T("近战武器 (斩/打/突/防反)", "Melee Weapons"), config.filter_melee)
            if fm then config.filter_melee = vfm; changed = true end
            imgui.same_line()
            local fr, vfr = imgui.checkbox(T("远程武器 (弓/轻弩/重弩)", "Ranged Weapons (Bow/Bowguns)"), config.filter_ranged)
            if fr then config.filter_ranged = vfr; changed = true end
        end

        imgui.separator()
        imgui.text(string.format(
            T("已生效统计：缩小淡化 %d 次 | 隐藏/节流 %d 次 | 拦截地面扬尘 %d 次",
              "Stats: Reduced=%d | Hidden/Throttled=%d | GroundSmoke Blocked=%d"),
            stats.reduced_count, stats.hidden_count, stats.ground_smoke_blocked
        ))

        local cl, li = imgui.combo(
            T("界面语言 / UI Language", "UI Language"),
            lang_to_idx(config.ui_lang),
            LANG_ITEMS
        )
        if cl and LANG_VALUES[li] then config.ui_lang = LANG_VALUES[li]; changed = true end

        local _, sd = imgui.checkbox(T("查看识别数量与 Hook 状态", "Show Classified Counts & Hook Status"), show_diag)
        show_diag = sd
        if show_diag then
            imgui.text(string.format("  HitDust=%d | ShellDust=%d | PartDebris=%d | CJKFont=%s (%s)",
                stats.hit_classified, stats.common_classified, stats.damage_classified,
                tostring(cjk_font_ready), tostring(loaded_font_name or "none")))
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
