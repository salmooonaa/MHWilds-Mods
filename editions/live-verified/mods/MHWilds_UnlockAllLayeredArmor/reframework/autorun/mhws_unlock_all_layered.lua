-- MHWilds_UnlockAllLayeredArmor
-- Scoped runtime hook unlocking regular, non-DLC Hunter Layered Armor,
-- Palico (Otomo) Layered Armor & Weapon, and Hunter Layered Weapons
-- without crafting base equipment.
-- Preserves native ownership / entitlement checks for all paid DLC and unknown entries.
-- Avoids mutating save ownership bitsets for Hunter Armor & Otomo; Hunter Weapon
-- list temporary bit flips maintain a zero-discard persistent recovery registry,
-- verify readback restoration, retry on frame/reset/save, and block dirty saves on fault.
-- Standalone REFramework Lua script (no external library dependencies).

local MOD_ID = "mhws_unlock_all_layered"
local CONFIG_PATH = MOD_ID .. ".json"
local VERSION = "1.0.6"

--------------------------------------------------------------------------------
-- Configuration
--------------------------------------------------------------------------------
local config = {
    enabled = true,
    unlock_hunter_armor = true,
    unlock_otomo_outer = true,
    unlock_hunter_weapon = true,
    prevent_unowned_strip = true,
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
-- Cached SDK Methods, Constants & Safe Helpers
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

local function build_fixed_to_runtime_map(runtime_type, fixed_type)
    local map = {}
    local td_r = sdk.find_type_definition(runtime_type)
    local td_f = sdk.find_type_definition(fixed_type)
    if not td_r or not td_f then return map, 0 end
    local ok_fs, fields = pcall(td_r.get_fields, td_r)
    if not ok_fs or not fields then return map, 0 end
    local count = 0
    for _, fr in ipairs(fields) do
        local ok_st, is_st = pcall(fr.is_static, fr)
        if ok_st and is_st then
            local ok_n, name = pcall(fr.get_name, fr)
            if ok_n and type(name) == "string" and name ~= "value__" and name ~= "MAX" then
                local ok_ff, ff = pcall(td_f.get_field, td_f, name)
                if ok_ff and ff then
                    local ok_rv, rv = pcall(fr.get_data, fr, nil)
                    local ok_fv, fv = pcall(ff.get_data, ff, nil)
                    if ok_rv and ok_fv and type(rv) == "number" and type(fv) == "number" then
                        map[fv] = rv
                        count = count + 1
                    end
                end
            end
        end
    end
    return map, count
end

local E = {
    SERIES_CLEAR     = find_enum_const("app.ArmorDef.SERIES", "ID_000", 1),
    GENDER_MALE      = find_enum_const("app.CharacterDef.GENDER", "MALE", 0),
    GENDER_FEMALE    = find_enum_const("app.CharacterDef.GENDER", "FEMALE", 1),
    VARIETY_BOTH     = find_enum_const("app.ArmorDef.MODEL_VARIETY_Fixed", "BOTH", 0),
    VARIETY_ONLY_M   = find_enum_const("app.ArmorDef.MODEL_VARIETY_Fixed", "ONLY02", 1),
    VARIETY_ONLY_F   = find_enum_const("app.ArmorDef.MODEL_VARIETY_Fixed", "ONLY03", 2),
    DLC_OUTER_ARMOR  = find_enum_const("app.DLC_ITEM_TYPE", "OUTER_ARMOR", 4),
    DLC_OTOMO_ARMOR  = find_enum_const("app.DLC_ITEM_TYPE", "OTOMO_OUTER_ARMOR", 5),
    DLC_OUTER_WEAPON = find_enum_const("app.DLC_ITEM_TYPE", "OUTER_WEAPON", 23),
    DLC_STATE_INVALID = find_enum_const("app.DLC_ITEM_STATE", "INVALID", -1),
    MAX_USERS        = find_enum_const("app.SaveDataManager", "MAX_USER_SAVEDATA", 3),
}

local M_MsgGet = find_method("via.gui.message", "get(System.Guid)")
local M_ArmorGetSeries = find_method("app.ArmorUtil", "getSeries(app.ArmorDef.SERIES_Serializable)")
local M_ArmorGetParts  = find_method("app.ArmorUtil", "getArmorParts(app.ArmorDef.ARMOR_PARTS_Serializable)")
local M_OtGetEquipType = find_method("app.EquipUtil_Otomo", "getEquipType(app.OtEquipDef.EQUIP_TYPE_Serializable)")
local M_OtGetSeries    = find_method("app.EquipUtil_Otomo", "getEquipSeries(app.OtEquipDef.EQUIP_DATA_ID_Serializable)")
local M_OtIsArmorType  = find_method("app.EquipUtil_Otomo", "isArmorType(app.OtEquipDef.EQUIP_TYPE)")
local M_GetOuterWpUD   = find_method("app.WeaponUtil", "getOuterWeaponUserData(app.WeaponDef.TYPE)")
local M_GetWpDataFromWork = find_method("app.WeaponUtil", "getWeaponData(app.savedata.cEquipWork)")
local M_GetWpTypeFromData = find_method("app.WeaponUtil", "getWeaponType(app.user_data.WeaponData.cData)")
local M_GetWpIdFromData   = find_method("app.WeaponUtil", "getWeaponIdValueFromData(app.user_data.WeaponData.cData)")
local M_GetWpIdFromOuter  = find_method("app.WeaponUtil", "getWeaponIdValueFromData(app.user_data.OuterWeaponData.cData, app.WeaponDef.TYPE)")

-- WeaponDef.TYPE (0..13) -> cOuterWeaponFlagParam getter names
local WEAPON_FLAG_GETTERS = {
    [0]  = "get_LongSword()",
    [1]  = "get_ShortSword()",
    [2]  = "get_TwinSword()",
    [3]  = "get_Tachi()",
    [4]  = "get_Hammer()",
    [5]  = "get_Whistle()",
    [6]  = "get_Lance()",
    [7]  = "get_GunLance()",
    [8]  = "get_SlashAxe()",
    [9]  = "get_ChargeAxe()",
    [10] = "get_Rod()",
    [11] = "get_Bow()",
    [12] = "get_HeavyBowgun()",
    [13] = "get_LightBowgun()",
}

local function is_valid_text(s)
    if type(s) ~= "string" or #s == 0 then return false end
    if s:find("#Rejected#", 1, true) then return false end
    if s == "---" or s == "NONE" or s == "INVALID" then return false end
    if not s:match("%S") then return false end
    return true
end

local function read_guid_text(guid)
    if not guid or not M_MsgGet then return "" end
    local ok, txt = pcall(function() return M_MsgGet:call(nil, guid) end)
    return (ok and type(txt) == "string") and txt or ""
end

local function to_int32(ptr)
    if ptr == nil then return nil end
    local ok, v = pcall(sdk.to_int64, ptr)
    if not ok or type(v) ~= "number" then return nil end
    v = v & 0xFFFFFFFF
    if v >= 0x80000000 then v = v - 0x100000000 end
    return v
end

local function unbox_int(v)
    if v == nil then return nil end
    if type(v) == "number" then return math.tointeger(v) or v end
    local ok, mv = pcall(function() return v:get_field("m_value") end)
    if ok and type(mv) == "number" then return math.tointeger(mv) or mv end
    return nil
end

local function safe_to_managed(ptr)
    if ptr == nil then return nil end
    local ok, obj = pcall(sdk.to_managed_object, ptr)
    return (ok and obj ~= nil) and obj or nil
end

local function safe_address(obj)
    if not obj then return nil end
    local ok, addr = pcall(obj.get_address, obj)
    if ok and type(addr) == "number" and addr ~= 0 then
        return addr
    end
    return nil
end

local function is_retval_true(retval)
    if retval == nil then return false end
    local ok, v = pcall(sdk.to_int64, retval)
    return ok and (v & 0xFF) ~= 0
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

local function get_current_save_slot()
    local ok, slot = pcall(function()
        local sdm = sdk.get_managed_singleton("app.SaveDataManager")
        if not sdm then return nil end
        return unbox_int(sdm:get_field("CurrentUserDataIndex"))
    end)
    if ok and type(slot) == "number" and slot >= 0 and slot < E.MAX_USERS then
        return slot
    end
    return nil
end

local function is_current_save_slot(arg_slot)
    local cur = get_current_save_slot()
    if cur == nil then return false end
    if arg_slot == nil or arg_slot == -1 then return true end
    return arg_slot == cur
end

local function get_current_user_save_and_equip()
    local cur_slot = get_current_save_slot()
    if cur_slot == nil then return nil end
    local ok, user_save, eq = pcall(function()
        local sdm = sdk.get_managed_singleton("app.SaveDataManager")
        if not sdm then return nil, nil end
        local us = sdm:call("getCurrentUserSaveData()")
        if not us then return nil, nil end
        local ep = us:get_field("_Equip")
        return us, ep
    end)
    if not ok or not user_save or not eq then return nil end
    local user_addr = safe_address(user_save)
    local eq_addr = safe_address(eq)
    if not user_addr or not eq_addr then return nil end
    return cur_slot, user_save, user_addr, eq, eq_addr
end

local function get_current_equip_param()
    local _, _, _, eq = get_current_user_save_and_equip()
    return eq
end

local function log_debug(msg)
    if config.debug_log then
        log.info("[" .. MOD_ID .. "] " .. msg)
    end
end

--------------------------------------------------------------------------------
-- Per-Thread Operation Scope Stacks (Strictly Separates Browse/Preview vs Confirm)
--------------------------------------------------------------------------------
local scope_depths = {
    hunter = {},
    hunter_decide = {},
    otomo = {},
    otomo_decide = {},
    weapon = {},
    cancel = {},
}

local function push_scope(kind)
    local tid = get_thread_key()
    scope_depths[kind][tid] = (scope_depths[kind][tid] or 0) + 1
end

local function pop_scope(kind)
    local tid = get_thread_key()
    local d = (scope_depths[kind][tid] or 0) - 1
    if d <= 0 then
        scope_depths[kind][tid] = nil
    else
        scope_depths[kind][tid] = d
    end
end

local function in_scope(kind)
    local tid = get_thread_key()
    return (scope_depths[kind][tid] or 0) > 0
end

--------------------------------------------------------------------------------
-- Live DLC Service Entitlement Verification (Fail-Closed for Paid/Unknown DLC)
--------------------------------------------------------------------------------
local function get_dlc_module_if_ready(dlc_item_type)
    local ok, dlc = pcall(function()
        local gui = sdk.get_managed_singleton("app.GUIManager")
        if not gui then return nil end
        local mod = gui:get_field("<DLC>k__BackingField")
        if not mod then
            local ok_g, m2 = pcall(function() return gui:call("get_DLC()") end)
            if ok_g then mod = m2 end
        end
        if not mod then return nil end
        local links = mod:get_field("_Links")
        if not links then return nil end
        local sz = links:get_size()
        if type(sz) ~= "number" or dlc_item_type < 0 or dlc_item_type >= sz then
            return nil
        end
        local dict = links:get_element(dlc_item_type)
        if not dict then return nil end
        return mod
    end)
    return (ok and dlc) or nil
end

local function is_confirmed_non_dlc_int(dlc_item_type, item_id)
    if type(item_id) ~= "number" then return false end
    local dlc = get_dlc_module_if_ready(dlc_item_type)
    if not dlc then return false end -- Fail-closed when DLC service is unavailable

    local ok_l, is_dlc = pcall(function()
        return dlc:call("isDlcItem(app.DLC_ITEM_TYPE, System.Int32)", dlc_item_type, item_id)
    end)
    if not ok_l or is_dlc ~= false then
        return false
    end

    local ok_s, st = pcall(function()
        return dlc:call("getDlcItemState(app.DLC_ITEM_TYPE, System.Int32)", dlc_item_type, item_id)
    end)
    st = ok_s and unbox_int(st) or nil
    return st == E.DLC_STATE_INVALID
end

local function is_confirmed_non_dlc_weapon(wp_type, outer_id)
    if type(wp_type) ~= "number" or type(outer_id) ~= "number" then return false end
    local dlc = get_dlc_module_if_ready(E.DLC_OUTER_WEAPON)
    if not dlc then return false end -- Fail-closed when DLC service is unavailable

    local ok_s, st = pcall(function()
        return dlc:call(
            "getDlcItemState(app.DLC_ITEM_TYPE, app.WeaponDef.TYPE, app.WeaponDef.OuterWeaponId)",
            E.DLC_OUTER_WEAPON, wp_type, outer_id
        )
    end)
    st = ok_s and unbox_int(st) or nil
    return st == E.DLC_STATE_INVALID
end

--------------------------------------------------------------------------------
-- Dynamic Whitelist Builder (Excludes Invalid Placeholders AND All Paid DLC)
--------------------------------------------------------------------------------
local wl = {
    initialized = false,
    last_save_slot = nil,
    hunter_armor_ready = false,
    hunter_armor = {},          -- [series * 32 + parts * 2 + gender] = true
    hunter_armor_count = 0,
    paid_hunter_series = {},
    paid_hunter_count = 0,

    otomo_ready = false,
    otomo_armor = {},           -- [equipType * 10000 + dataId] = true
    otomo_armor_count = 0,
    otomo_weapon = {},          -- [dataId] = true
    otomo_weapon_count = 0,
    paid_otomo_ids = {},
    paid_otomo_count = 0,

    hunter_weapon_ready = false,
    hunter_weapon = {},         -- [wpType * 10000 + outerId] = true
    hunter_weapon_by_type = {}, -- [wpType] = { outerId1, outerId2, ... }
    hunter_weapon_by_wpid = {}, -- [wpType * 100000 + weaponIdVal] = outerId
    hunter_weapon_count = 0,
    paid_hunter_weapons = {},
    paid_weapon_count = 0,

    last_error = nil,
}

local function reset_whitelists()
    wl.initialized = false
    wl.hunter_armor_ready = false
    wl.hunter_armor = {}
    wl.hunter_armor_count = 0
    wl.paid_hunter_series = {}
    wl.paid_hunter_count = 0
    wl.otomo_ready = false
    wl.otomo_armor = {}
    wl.otomo_armor_count = 0
    wl.otomo_weapon = {}
    wl.otomo_weapon_count = 0
    wl.paid_otomo_ids = {}
    wl.paid_otomo_count = 0
    wl.hunter_weapon_ready = false
    wl.hunter_weapon = {}
    wl.hunter_weapon_by_type = {}
    wl.hunter_weapon_by_wpid = {}
    wl.hunter_weapon_count = 0
    wl.paid_hunter_weapons = {}
    wl.paid_weapon_count = 0
end

local function get_excel_values(ud)
    if not ud then return nil end
    local ok, v = pcall(function() return ud:get_field("_Values") end)
    if ok and v ~= nil then return v end
    local ok2, v2 = pcall(function() return ud._Values end)
    if ok2 and v2 ~= nil then return v2 end
    return nil
end

local function load_paid_sets(setting)
    local dlc_data = setting:get_field("_DlcLinkData")
    if not dlc_data then return false, false, false end

    local series_f2r = build_fixed_to_runtime_map("app.ArmorDef.SERIES", "app.ArmorDef.SERIES_Fixed")
    local otomo_f2r  = build_fixed_to_runtime_map("app.OtEquipDef.EQUIP_DATA_ID", "app.OtEquipDef.EQUIP_DATA_ID_Fixed")
    local wptype_f2r = build_fixed_to_runtime_map("app.WeaponDef.TYPE", "app.WeaponDef.TYPE_Fixed")
    local outerw_f2r = build_fixed_to_runtime_map("app.WeaponDef.OuterWeaponId", "app.WeaponDef.OuterWeaponId_Fixed")

    local ok_ha = false
    local oa_link = dlc_data:get_field("_OuterArmor")
    local oa_arr = get_excel_values(oa_link)
    if oa_arr then
        local cnt = oa_arr:get_size()
        if type(cnt) == "number" then
            ok_ha = true
            for i = 0, cnt - 1 do
                local d = oa_arr:get_element(i)
                if d then
                    local fval = unbox_int(d:get_field("_ArmorSeries_Fixed"))
                    local rid = fval and series_f2r[fval] or nil
                    if rid then
                        if not wl.paid_hunter_series[rid] then
                            wl.paid_hunter_series[rid] = true
                            wl.paid_hunter_count = wl.paid_hunter_count + 1
                        end
                    else
                        ok_ha = false
                        break
                    end
                end
            end
        end
    end

    local ok_ot = false
    local ot_link = dlc_data:get_field("_OtomoOuterArmor")
    local ot_arr = get_excel_values(ot_link)
    if ot_arr then
        local cnt = ot_arr:get_size()
        if type(cnt) == "number" then
            ok_ot = true
            for i = 0, cnt - 1 do
                local d = ot_arr:get_element(i)
                if d then
                    local fval = unbox_int(d:get_field("_OtEquipDataId_Fixed"))
                    local rid = fval and otomo_f2r[fval] or nil
                    if rid then
                        if not wl.paid_otomo_ids[rid] then
                            wl.paid_otomo_ids[rid] = true
                            wl.paid_otomo_count = wl.paid_otomo_count + 1
                        end
                    else
                        ok_ot = false
                        break
                    end
                end
            end
        end
    end

    local ok_wp = false
    local wp_link = dlc_data:get_field("_OuterWeapon")
    local wp_arr = get_excel_values(wp_link)
    if wp_arr then
        local cnt = wp_arr:get_size()
        if type(cnt) == "number" then
            ok_wp = true
            for i = 0, cnt - 1 do
                local d = wp_arr:get_element(i)
                if d then
                    local wf = unbox_int(d:get_field("_WeaponType_Fixed"))
                    local of = unbox_int(d:get_field("_OuterWeaponId_Fixed"))
                    local wt = wf and wptype_f2r[wf] or nil
                    local oi = of and outerw_f2r[of] or nil
                    if wt ~= nil and oi ~= nil then
                        local key = wt * 10000 + oi
                        if not wl.paid_hunter_weapons[key] then
                            wl.paid_hunter_weapons[key] = true
                            wl.paid_weapon_count = wl.paid_weapon_count + 1
                        end
                    else
                        ok_wp = false
                        break
                    end
                end
            end
        end
    end

    return ok_ha, ok_ot, ok_wp
end

local function build_whitelists()
    local cur_slot = get_current_save_slot()
    if cur_slot ~= nil and wl.last_save_slot ~= nil and wl.last_save_slot ~= cur_slot then
        reset_whitelists()
    end
    if wl.initialized then return true end
    wl.last_save_slot = cur_slot

    local ok, err = pcall(function()
        local vdm = sdk.get_managed_singleton("app.VariousDataManager")
        if not vdm then return end
        local setting = vdm:get_field("_Setting")
        if not setting then return end
        local equip_setting = setting:get_field("_EquipDatas")
        if not equip_setting then
            wl.last_error = "_EquipDatas field not found"
            return
        end

        local ok_ha_dlc, ok_ot_dlc, ok_wp_dlc = load_paid_sets(setting)

        -- Optional ArmorSeriesData map for model variety (male-only / female-only / both)
        local series_variety = {}
        local as_arr = get_excel_values(equip_setting:get_field("_ArmorSeriesData"))
        if as_arr then
            local cnt = as_arr:get_size()
            for i = 0, cnt - 1 do
                local d = as_arr:get_element(i)
                if d then
                    local s_ser = d:get_field("_Series")
                    local mv_ser = d:get_field("_ModelVariety")
                    local series = (s_ser and M_ArmorGetSeries) and M_ArmorGetSeries:call(nil, s_ser) or nil
                    local mv_val = mv_ser and unbox_int(mv_ser:get_field("_Value")) or nil
                    if type(series) == "number" and series > 0 and mv_val ~= nil then
                        series_variety[series] = mv_val
                    end
                end
            end
        end

        -- 1. Hunter Outer Armor (regular, non-DLC, per-gender validated)
        if ok_ha_dlc then
            local oa_arr = get_excel_values(equip_setting:get_field("_OuterArmorData"))
            if oa_arr then
                local cnt = oa_arr:get_size()
                for i = 0, cnt - 1 do
                    local d = oa_arr:get_element(i)
                    if d then
                        local s_ser = d:call("get_Series()")
                        local p_ser = d:call("get_PartsType()")
                        local series = (s_ser and M_ArmorGetSeries) and M_ArmorGetSeries:call(nil, s_ser) or nil
                        local parts  = (p_ser and M_ArmorGetParts) and M_ArmorGetParts:call(nil, p_ser) or nil
                        local idx_val = unbox_int(d:get_field("_Index"))
                        local data_val = unbox_int(d:get_field("_DataValue"))
                        if type(series) == "number" and series > E.SERIES_CLEAR
                            and not wl.paid_hunter_series[series]
                            and type(parts) == "number" and parts >= 0 and parts < 5
                            and (idx_val == nil or idx_val >= 0)
                            and (data_val == nil or data_val > 0) then
                            local ok_gm, gm = pcall(function() return d:call("get_NameMale()") end)
                            local ok_gf, gf = pcall(function() return d:call("get_NameFemale()") end)
                            local nm_m = read_guid_text((ok_gm and gm) or d:get_field("_NameMale"))
                            local nm_f = read_guid_text((ok_gf and gf) or d:get_field("_NameFemale"))
                            local mv = series_variety[series]
                            local allow_m = (mv == nil or mv ~= E.VARIETY_ONLY_F) and is_valid_text(nm_m)
                            local allow_f = (mv == nil or mv ~= E.VARIETY_ONLY_M) and is_valid_text(nm_f)
                            if allow_m then
                                local k = series * 32 + parts * 2 + E.GENDER_MALE
                                if not wl.hunter_armor[k] then
                                    wl.hunter_armor[k] = true
                                    wl.hunter_armor_count = wl.hunter_armor_count + 1
                                end
                            end
                            if allow_f then
                                local k = series * 32 + parts * 2 + E.GENDER_FEMALE
                                if not wl.hunter_armor[k] then
                                    wl.hunter_armor[k] = true
                                    wl.hunter_armor_count = wl.hunter_armor_count + 1
                                end
                            end
                        end
                    end
                end
                if wl.hunter_armor_count > 0 then
                    wl.hunter_armor_ready = true
                end
            end
        end

        -- 2. Otomo Outer Armor & Weapon (regular, non-DLC)
        if ok_ot_dlc then
            local ot_arr = get_excel_values(equip_setting:get_field("_OtomoOuterArmorData"))
            if ot_arr then
                local cnt = ot_arr:get_size()
                for i = 0, cnt - 1 do
                    local d = ot_arr:get_element(i)
                    if d then
                        local eq_ser = d:call("get_EquipType()")
                        local id_ser = d:call("get_Series()")
                        local eq_type = (eq_ser and M_OtGetEquipType) and M_OtGetEquipType:call(nil, eq_ser) or nil
                        local data_id = (id_ser and M_OtGetSeries) and M_OtGetSeries:call(nil, id_ser) or nil
                        if type(eq_type) == "number" and type(data_id) == "number" and data_id > 0
                            and not wl.paid_otomo_ids[data_id] then
                            local ok_gn, gn = pcall(function() return d:call("get_Name()") end)
                            local nm = read_guid_text((ok_gn and gn) or d:get_field("_Name"))
                            if is_valid_text(nm) then
                                local is_armor = M_OtIsArmorType and M_OtIsArmorType:call(nil, eq_type) or false
                                if is_armor then
                                    local key = eq_type * 10000 + data_id
                                    if not wl.otomo_armor[key] then
                                        wl.otomo_armor[key] = true
                                        wl.otomo_armor_count = wl.otomo_armor_count + 1
                                    end
                                else
                                    if not wl.otomo_weapon[data_id] then
                                        wl.otomo_weapon[data_id] = true
                                        wl.otomo_weapon_count = wl.otomo_weapon_count + 1
                                    end
                                end
                            end
                        end
                    end
                end
                if wl.otomo_armor_count > 0 or wl.otomo_weapon_count > 0 then
                    wl.otomo_ready = true
                end
            end
        end

        -- 3. Hunter Outer Weapons (regular, non-DLC)
        if ok_wp_dlc and M_GetOuterWpUD then
            for wp_type = 0, 13 do
                wl.hunter_weapon_by_type[wp_type] = {}
                local ok_u, ud = pcall(function() return M_GetOuterWpUD:call(nil, wp_type) end)
                local w_arr = (ok_u and ud) and get_excel_values(ud) or nil
                if w_arr then
                    local cnt = w_arr:get_size()
                    for i = 0, cnt - 1 do
                        local d = w_arr:get_element(i)
                        if d then
                            local ok_id, outer_id = pcall(function() return d:call("get_Id()") end)
                            outer_id = ok_id and unbox_int(outer_id) or nil
                            if type(outer_id) == "number" and outer_id >= 0 then
                                local key = wp_type * 10000 + outer_id
                                if not wl.paid_hunter_weapons[key] then
                                    local ok_gn, gn = pcall(function() return d:call("get_Name()") end)
                                    local nm = read_guid_text((ok_gn and gn) or d:get_field("_Name"))
                                    if is_valid_text(nm) then
                                        if not wl.hunter_weapon[key] then
                                            wl.hunter_weapon[key] = true
                                            wl.hunter_weapon_count = wl.hunter_weapon_count + 1
                                            table.insert(wl.hunter_weapon_by_type[wp_type], outer_id)
                                        end
                                        if M_GetWpIdFromOuter then
                                            local ok_wid, wid = pcall(function() return M_GetWpIdFromOuter:call(nil, d, wp_type) end)
                                            wid = ok_wid and unbox_int(wid) or nil
                                            if wid and wid >= 0 then
                                                wl.hunter_weapon_by_wpid[wp_type * 100000 + wid] = outer_id
                                            end
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            end
            if wl.hunter_weapon_count > 0 then
                wl.hunter_weapon_ready = true
            end
        end

        if wl.hunter_armor_ready or wl.otomo_ready or wl.hunter_weapon_ready then
            wl.initialized = true
            wl.last_error = nil
            log.info(string.format(
                "[%s] Regular non-DLC whitelists built: hunterArmor=%d (exclDLC=%d), otomoArmor=%d, otomoWeapon=%d (exclDLC=%d), hunterWeapon=%d (exclDLC=%d)",
                MOD_ID, wl.hunter_armor_count, wl.paid_hunter_count,
                wl.otomo_armor_count, wl.otomo_weapon_count, wl.paid_otomo_count,
                wl.hunter_weapon_count, wl.paid_weapon_count
            ))
        end
    end)
    if not ok then
        wl.last_error = tostring(err)
    end
    return wl.initialized
end

local function is_eligible_hunter_armor(series, parts, gender)
    if not (wl.hunter_armor_ready and type(series) == "number" and type(parts) == "number" and type(gender) == "number") then
        return false
    end
    if gender ~= E.GENDER_MALE and gender ~= E.GENDER_FEMALE then return false end
    if parts < 0 or parts >= 5 or series <= E.SERIES_CLEAR then return false end
    if wl.paid_hunter_series[series] then return false end
    if not wl.hunter_armor[series * 32 + parts * 2 + gender] then return false end
    return is_confirmed_non_dlc_int(E.DLC_OUTER_ARMOR, series)
end

local function is_eligible_otomo_armor(eq_type, data_id)
    if not (wl.otomo_ready and type(eq_type) == "number" and type(data_id) == "number") then
        return false
    end
    if wl.paid_otomo_ids[data_id] then return false end
    if not wl.otomo_armor[eq_type * 10000 + data_id] then return false end
    return is_confirmed_non_dlc_int(E.DLC_OTOMO_ARMOR, data_id)
end

local function is_eligible_otomo_weapon(data_id)
    if not (wl.otomo_ready and type(data_id) == "number") then
        return false
    end
    if wl.paid_otomo_ids[data_id] then return false end
    if not wl.otomo_weapon[data_id] then return false end
    return is_confirmed_non_dlc_int(E.DLC_OTOMO_ARMOR, data_id)
end

local function is_eligible_hunter_weapon(wp_type, outer_id)
    if not (wl.hunter_weapon_ready and type(wp_type) == "number" and type(outer_id) == "number") then
        return false
    end
    local key = wp_type * 10000 + outer_id
    if wl.paid_hunter_weapons[key] then return false end
    if not wl.hunter_weapon[key] then return false end
    return is_confirmed_non_dlc_weapon(wp_type, outer_id)
end

--------------------------------------------------------------------------------
-- Armored Temporary Bitset Flip Helpers (Hunter Weapon List Only; P1-1 Safe)
-- - Never flips unless original bit value is strictly confirmed == false
-- - Registers every flipped bit in a persistent module-level recovery registry
--   (pending_restore_bits) and NEVER discards a token until readback isOn() == false
-- - Retries un-restored bits on re.on_frame, re.on_script_reset, and before any save
-- - Blocks dirty saves from persisting if any temporary weapon bit cannot be cleared
-- - Trips circuit-breaker immediately on ANY restore failure
--------------------------------------------------------------------------------
local bitset_faulted = false
local bitset_fault_msg = nil
local bitset_restore_failures = 0
local bitset_recoveries = 0
local save_blocks_on_dirty_bits = 0
local active_weapon_flip_depth = 0
local active_flipped_bits = {} -- [key] = token currently flipped ON inside an active hook call
local failed_restore_bits = {} -- [key] = token whose restore failed; retained until readback confirms isOn == false

local function has_pending_restores()
    return next(failed_restore_bits) ~= nil or next(active_flipped_bits) ~= nil
end

local function count_pending_restores()
    local n = 0
    local seen = {}
    for k in pairs(failed_restore_bits) do
        seen[k] = true
        n = n + 1
    end
    for k in pairs(active_flipped_bits) do
        if not seen[k] then
            n = n + 1
        end
    end
    return n
end

local function make_bit_key(bitset, wp_type, bit_idx)
    return string.format("%s:%s:%d", tostring(safe_address(bitset) or 0), tostring(wp_type or -1), bit_idx)
end

local function try_raw_bitset_clear(bitset, bit_idx)
    if not bitset or type(bit_idx) ~= "number" or bit_idx < 0 then return false end
    local ok = pcall(function()
        local words = bitset:get_field("_Value")
        if not words then return end
        local sz = words:get_size()
        local word_idx = bit_idx >> 5
        if type(sz) ~= "number" or word_idx < 0 or word_idx >= sz then return end
        local raw = unbox_int(words:get_element(word_idx))
        if type(raw) ~= "number" then return end
        local cleared = raw & (~(1 << (bit_idx & 31)) & 0xFFFFFFFF)
        if cleared ~= raw then
            if type(words.set_element) == "function" then
                words:set_element(word_idx, cleared)
            else
                words[word_idx] = cleared
            end
        end
    end)
    return ok
end

local function resolve_candidate_bitsets(token)
    local out = {}
    local seen = {}
    local function add_bs(bs)
        if not bs then return end
        local a = safe_address(bs) or bs
        if not seen[a] then
            seen[a] = true
            out[#out + 1] = bs
        end
    end
    add_bs(token.bitset)
    local getter = token.wp_type ~= nil and WEAPON_FLAG_GETTERS[token.wp_type] or nil
    if getter then
        local function add_from_eq(eq)
            if not eq then return end
            local ok_fp, fp = pcall(function() return eq:call("get_OuterWeaponFlagParam()") end)
            if ok_fp and fp then
                local ok_b, bs = pcall(function() return fp:call(getter) end)
                if ok_b and bs then add_bs(bs) end
            end
        end
        add_from_eq(token.eq_param)
        local cur_slot, _, _, cur_eq = get_current_user_save_and_equip()
        if cur_eq and (token.save_slot == nil or cur_slot == token.save_slot) then
            add_from_eq(cur_eq)
        end
    end
    return out
end

local function temp_flip_single_bit_on(bitset, bit_idx, label, wp_type, eq_param, save_slot)
    if bitset_faulted or next(failed_restore_bits) ~= nil then return nil end
    if not bitset or type(bit_idx) ~= "number" or bit_idx < 0 then return nil end
    local ok_max, max_el = pcall(function() return bitset:call("getMaxElement()") end)
    if not ok_max or type(max_el) ~= "number" or bit_idx >= max_el then
        return nil
    end
    local ok_on, was_on = pcall(function() return bitset:call("isOn(System.Int32)", bit_idx) end)
    -- Strict: only operate when original value is confirmed strictly boolean false
    if not ok_on or was_on ~= false then
        return nil
    end

    local key = make_bit_key(bitset, wp_type, bit_idx)
    local token = {
        key = key,
        bitset = bitset,
        bitset_addr = safe_address(bitset),
        eq_param = eq_param,
        save_slot = save_slot,
        wp_type = wp_type,
        idx = bit_idx,
        label = label or "bitset",
        orig_on = false,
        fail_count = 0,
        last_error = nil,
    }
    -- Record in active_flipped_bits BEFORE mutating so mid-call throws never lose track
    active_flipped_bits[key] = token

    local ok_set, err_set = pcall(function() bitset:call("on(System.Int32)", bit_idx) end)
    if not ok_set then
        local ok_chk, still_on = pcall(function() return bitset:call("isOn(System.Int32)", bit_idx) end)
        if ok_chk and still_on == false then
            active_flipped_bits[key] = nil
            log.error(string.format("[%s] Bitset on(%d) failed cleanly (%s): %s", MOD_ID, bit_idx, tostring(label), tostring(err_set)))
            return nil
        end
        active_flipped_bits[key] = nil
        failed_restore_bits[key] = token
        bitset_faulted = true
        bitset_restore_failures = bitset_restore_failures + 1
        token.fail_count = token.fail_count + 1
        token.last_error = "on_failed_state_uncertain: " .. tostring(err_set)
        bitset_fault_msg = string.format("Bit on(%d) error with uncertain state (%s): %s", bit_idx, tostring(label), tostring(err_set))
        log.error("[" .. MOD_ID .. "] CRITICAL: " .. bitset_fault_msg .. " — retained in recovery queue!")
        return token
    end
    return token
end

local function restore_single_bit(token, reason)
    if not token then return true end
    local candidates = resolve_candidate_bitsets(token)
    local all_verified_off = (#candidates > 0)
    local last_err = nil

    for _, bs in ipairs(candidates) do
        local ok_off, err_off = pcall(function() bs:call("off(System.Int32)", token.idx) end)
        local ok_chk, still_on = pcall(function() return bs:call("isOn(System.Int32)", token.idx) end)
        if not (ok_off and ok_chk and still_on == false) then
            -- Secondary recovery attempt via raw ace.Bitset._Value word if available
            try_raw_bitset_clear(bs, token.idx)
            local ok_chk2, still_on2 = pcall(function() return bs:call("isOn(System.Int32)", token.idx) end)
            if ok_chk2 and still_on2 == false then
                ok_off = true
                ok_chk = true
                still_on = false
            else
                all_verified_off = false
                last_err = string.format(
                    "ok_off=%s err=%s ok_chk=%s still_on=%s",
                    tostring(ok_off), tostring(err_off), tostring(ok_chk), tostring(still_on)
                )
            end
        end
    end

    if all_verified_off then
        active_flipped_bits[token.key] = nil
        failed_restore_bits[token.key] = nil
        if (token.fail_count or 0) > 0 then
            bitset_recoveries = bitset_recoveries + 1
            log.info(string.format(
                "[%s] Recovered previously faulted bit (%s idx=%d) during %s; pending=%d",
                MOD_ID, tostring(token.label), token.idx, tostring(reason or "restore"), count_pending_restores()
            ))
        end
        return true
    end

    -- NEVER discard token on failure: retain in failed_restore_bits until readback confirms false!
    token.fail_count = (token.fail_count or 0) + 1
    token.last_error = last_err or "unknown_restore_failure"
    active_flipped_bits[token.key] = nil
    failed_restore_bits[token.key] = token
    bitset_faulted = true
    bitset_restore_failures = bitset_restore_failures + 1
    bitset_fault_msg = string.format(
        "Bit restore failed (%s idx=%d, %s): %s [retained in recovery queue, pending=%d]",
        tostring(token.label), token.idx, tostring(reason or "post"), token.last_error, count_pending_restores()
    )
    log.error("[" .. MOD_ID .. "] CRITICAL: " .. bitset_fault_msg .. " — further temporary bit flips halted!")
    return false
end

local function restore_flipped_bits(flipped, reason)
    if not flipped then return true end
    local all_ok = true
    local failed_n = 0
    for i = #flipped, 1, -1 do
        local ok = restore_single_bit(flipped[i], reason)
        if not ok then
            all_ok = false
            failed_n = failed_n + 1
        end
    end
    if failed_n > 0 then
        log.error(string.format(
            "[%s] CRITICAL: Batch bitset restore had %d/%d failure(s); %d token(s) retained for recovery; circuit-breaker tripped.",
            MOD_ID, failed_n, #flipped, count_pending_restores()
        ))
    end
    return all_ok
end

local function flush_pending_restores(reason)
    if not has_pending_restores() then return 0 end
    local snapshot = {}
    local seen = {}
    for k, tok in pairs(failed_restore_bits) do
        seen[k] = true
        snapshot[#snapshot + 1] = tok
    end
    for k, tok in pairs(active_flipped_bits) do
        if not seen[k] then
            snapshot[#snapshot + 1] = tok
        end
    end
    for i = #snapshot, 1, -1 do
        restore_single_bit(snapshot[i], reason)
    end
    return count_pending_restores()
end

-- Temporarily enable verified non-DLC regular outer weapon bits (only when DLC service is ready & not faulted)
local function temp_enable_outer_weapon_bits(out_tokens)
    if bitset_faulted or next(failed_restore_bits) ~= nil then return nil end
    if not build_whitelists() or not wl.hunter_weapon_ready then return nil end
    if not get_dlc_module_if_ready(E.DLC_OUTER_WEAPON) then return nil end

    local cur_slot, _, _, eq = get_current_user_save_and_equip()
    if not eq then return nil end
    local ok_fp, flag_param = pcall(function() return eq:call("get_OuterWeaponFlagParam()") end)
    if not ok_fp or not flag_param then return nil end

    local flipped = out_tokens or {}
    for wp_type = 0, 13 do
        if bitset_faulted then break end
        local getter = WEAPON_FLAG_GETTERS[wp_type]
        local ids = wl.hunter_weapon_by_type[wp_type]
        if getter and ids and #ids > 0 then
            local ok_b, bs = pcall(function() return flag_param:call(getter) end)
            if ok_b and bs then
                for _, oid in ipairs(ids) do
                    if bitset_faulted then break end
                    if is_eligible_hunter_weapon(wp_type, oid) then
                        local tok = temp_flip_single_bit_on(bs, oid, "OuterWeapon_" .. tostring(wp_type), wp_type, eq, cur_slot)
                        if tok then
                            flipped[#flipped + 1] = tok
                        end
                    end
                end
            end
        end
    end
    return flipped
end

--------------------------------------------------------------------------------
-- Hook Installation & Counters
--------------------------------------------------------------------------------
local hook_status = {}
local hit_counts = {
    hunter_armor = 0,
    hunter_armor_flag = 0,
    hunter_armor_equip = 0,
    otomo_armor = 0,
    otomo_weapon = 0,
    otomo_armor_flag = 0,
    otomo_equip = 0,
    hunter_weapon = 0,
    hunter_weapon_open = 0,
    hunter_artian_open = 0,
    hunter_weapon_box = 0,
}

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

local function install_scope_hook(scope_kind, type_name, sig, cond_fn)
    install_hook(
        type_name,
        sig,
        function(args)
            local st = thread.get_hook_storage()
            if st then st["sc_" .. scope_kind] = false end
            if cond_fn and not cond_fn(args) then return end
            push_scope(scope_kind)
            if st then st["sc_" .. scope_kind] = true end
        end,
        function(retval)
            local st = thread.get_hook_storage()
            if st and st["sc_" .. scope_kind] then
                st["sc_" .. scope_kind] = false
                pop_scope(scope_kind)
            end
            return retval
        end
    )
end

local function install_confirm_scope_hook(base_scope, decide_scope, type_name, sig)
    install_hook(
        type_name,
        sig,
        function()
            local st = thread.get_hook_storage()
            if st then
                st["sc_" .. base_scope] = false
                st["sc_" .. decide_scope] = false
            end
            push_scope(base_scope)
            push_scope(decide_scope)
            if st then
                st["sc_" .. base_scope] = true
                st["sc_" .. decide_scope] = true
            end
        end,
        function(retval)
            local st = thread.get_hook_storage()
            if st and st["sc_" .. decide_scope] then
                st["sc_" .. decide_scope] = false
                pop_scope(decide_scope)
            end
            if st and st["sc_" .. base_scope] then
                st["sc_" .. base_scope] = false
                pop_scope(base_scope)
            end
            return retval
        end
    )
end

-- ============================================================================
-- 1. Hunter Layered Armor (ZERO _OuterArmorFlags bitset mutations!)
-- ============================================================================
-- Browse / List / Preview / Load scopes (read-only unlock; NEVER enables direct equip writes)
install_scope_hook("hunter", "app.GUI080200HunterOverview", "setupDisplayCore()")
install_scope_hook("hunter", "app.GUI080200HunterOverview", "updateValuesCore()")
install_scope_hook("hunter", "app.GUI080200HunterOuterEquipList", "setupArmorSeriesCore()")
install_scope_hook("hunter", "app.GUI080200HunterOuterEquipList", "isVisibleItem(app.cGUIArmorSeriesListParts.ListDispInfo, app.ArmorDef.ARMOR_PARTS)")
install_scope_hook("hunter", "app.GUI080200HunterOuterEquipList", "iconAddSetting(app.cGUIArmorSeriesListParts.ListDispInfo, via.gui.SelectItem, via.gui.Panel, via.gui.Panel, via.gui.Panel, via.gui.Panel, via.gui.Panel)")
install_scope_hook("hunter", "app.GUI080200HunterOuterEquipList", "getFirstHitEquip()")
install_scope_hook("hunter", "app.GUI080200HunterOuterEquipList", "updatePreview()")

-- Explicit user-confirm scopes (ONLY these allow direct fallback equip writes)
install_confirm_scope_hook("hunter", "hunter_decide", "app.GUI080200HunterOuterEquipList", "decide(System.Int32)")
install_confirm_scope_hook("hunter", "hunter_decide", "app.GUI080200HunterOuterEquipList", "callbackDecide(via.gui.Control, via.gui.SelectItem, System.UInt32)")

-- Cancel scopes (explicitly block any fallback equip writes during cancel/revert)
install_scope_hook("cancel", "app.GUI080200HunterOuterEquipList", "callbackCancel(via.gui.Control, via.gui.SelectItem, System.UInt32)")
install_scope_hook("cancel", "app.GUI080200HunterOverview", "callbackCancel(via.gui.Control, via.gui.SelectItem, System.UInt32)")
install_scope_hook("cancel", "app.GUI080200HunterOverview", "cancel()")

-- Let native checkUnowned run! Only push hunter scope for current user when prevent_unowned_strip is on
-- so unowned paid DLC or invalid entries still get natively stripped while regular items stay worn.
install_scope_hook(
    "hunter",
    "app.savedata.cOuterArmorSet",
    "checkUnowned(ace.Bitset, System.Boolean, System.Int32)",
    function(args)
        if not (config.enabled and config.unlock_hunter_armor and config.prevent_unowned_strip) then
            return false
        end
        local save_slot = to_int32(args[5])
        return is_current_save_slot(save_slot)
    end
)

install_hook(
    "app.EquipUtil",
    "isHaveOuterArmor(app.ArmorDef.SERIES, app.ArmorDef.ARMOR_PARTS, app.CharacterDef.GENDER, System.Int32)",
    function(args)
        local st = thread.get_hook_storage()
        st["ha_allow"] = false
        if not (config.enabled and config.unlock_hunter_armor) then return end
        if not in_scope("hunter") then return end
        if not build_whitelists() then return end

        local series = to_int32(args[2])
        local parts  = to_int32(args[3])
        local gender = to_int32(args[4])
        local slot   = to_int32(args[5])
        if not is_current_save_slot(slot) then return end
        if is_eligible_hunter_armor(series, parts, gender) then
            st["ha_allow"] = true
        end
    end,
    function(retval)
        local st = thread.get_hook_storage()
        local allow = st["ha_allow"]
        st["ha_allow"] = false
        if allow and not is_retval_true(retval) then
            hit_counts.hunter_armor = hit_counts.hunter_armor + 1
            return sdk.to_ptr(1)
        end
        return retval
    end
)

install_hook(
    "app.savedata.cEquipParam",
    "getOuterArmorFlag(app.ArmorDef.ARMOR_PARTS, app.ArmorDef.SERIES, app.CharacterDef.GENDER)",
    function(args)
        local st = thread.get_hook_storage()
        st["haf_allow"] = false
        if not (config.enabled and config.unlock_hunter_armor) then return end
        if not in_scope("hunter") then return end
        if not build_whitelists() then return end

        local parts  = to_int32(args[3])
        local series = to_int32(args[4])
        local gender = to_int32(args[5])
        if is_eligible_hunter_armor(series, parts, gender) then
            st["haf_allow"] = true
        end
    end,
    function(retval)
        local st = thread.get_hook_storage()
        local allow = st["haf_allow"]
        st["haf_allow"] = false
        if allow and not is_retval_true(retval) then
            hit_counts.hunter_armor_flag = hit_counts.hunter_armor_flag + 1
            return sdk.to_ptr(1)
        end
        return retval
    end
)

-- Zero-bitset-mutation equip fallback on EquipUtil.setCurrentOuterArmor:
-- Strictly gated to user-confirm scope (hunter_decide) and re-verifies save slot + object
-- identity between PRE and POST so preview, cancel, load, or character switch never write.
install_hook(
    "app.EquipUtil",
    "setCurrentOuterArmor(app.ArmorDef.ARMOR_PARTS, app.ArmorDef.SERIES, app.CharacterDef.GENDER)",
    function(args)
        local st = thread.get_hook_storage()
        st["ha_wear"] = nil
        if not (config.enabled and config.unlock_hunter_armor) then return end
        if not in_scope("hunter_decide") or in_scope("cancel") then return end
        if not build_whitelists() then return end

        local parts  = to_int32(args[2])
        local series = to_int32(args[3])
        local gender = to_int32(args[4])
        if not is_eligible_hunter_armor(series, parts, gender) then return end

        local cur_slot, _, user_addr, eq, eq_addr = get_current_user_save_and_equip()
        if cur_slot == nil then return end
        local cur_set = eq:call("get_OuterArmorCurrent()")
        local cur_set_addr = safe_address(cur_set)
        local part_obj = cur_set and cur_set:call("getPart(app.ArmorDef.ARMOR_PARTS)", parts) or nil
        local part_addr = safe_address(part_obj)
        if not cur_set_addr or not part_obj or not part_addr then return end

        st["ha_wear"] = {
            save_slot = cur_slot,
            user_addr = user_addr,
            eq_addr = eq_addr,
            cur_set_addr = cur_set_addr,
            part_addr = part_addr,
            parts = parts,
            series = series,
            gender = gender,
            before_series = unbox_int(part_obj:get_field("Series")),
            before_gender = unbox_int(part_obj:get_field("Gender")),
        }
    end,
    function(retval)
        local st = thread.get_hook_storage()
        local req = st["ha_wear"]
        st["ha_wear"] = nil
        if not req or not (config.enabled and config.unlock_hunter_armor) then return retval end
        if not in_scope("hunter_decide") or in_scope("cancel") then return retval end
        if not is_eligible_hunter_armor(req.series, req.parts, req.gender) then return retval end

        pcall(function()
            local cur_slot, _, user_addr, eq, eq_addr = get_current_user_save_and_equip()
            if cur_slot ~= req.save_slot or user_addr ~= req.user_addr or eq_addr ~= req.eq_addr then
                return
            end
            local cur_set = eq:call("get_OuterArmorCurrent()")
            if safe_address(cur_set) ~= req.cur_set_addr then return end
            local part_obj = cur_set:call("getPart(app.ArmorDef.ARMOR_PARTS)", req.parts)
            if not part_obj or safe_address(part_obj) ~= req.part_addr then return end

            local after_s = unbox_int(part_obj:get_field("Series"))
            local after_g = unbox_int(part_obj:get_field("Gender"))
            if after_s == req.before_series and after_g == req.before_gender
                and (after_s ~= req.series or after_g ~= req.gender) then
                part_obj:call("set(app.ArmorDef.SERIES, app.CharacterDef.GENDER)", req.series, req.gender)
                hit_counts.hunter_armor_equip = hit_counts.hunter_armor_equip + 1
                log_debug(string.format("[setCurrentOuterArmor] direct slot set parts=%d series=%d gender=%d (0 bitset writes)",
                    req.parts, req.series, req.gender))
            end
        end)
        return retval
    end
)

install_hook(
    "app.EquipUtil",
    "getOwnedOuterArmorCount(System.Int32)",
    function(args)
        local st = thread.get_hook_storage()
        st["ha_cnt_ok"] = config.enabled and config.unlock_hunter_armor
            and in_scope("hunter") and is_current_save_slot(to_int32(args[2]))
            and build_whitelists() and wl.hunter_armor_ready
            and get_dlc_module_if_ready(E.DLC_OUTER_ARMOR) ~= nil
    end,
    function(retval)
        local st = thread.get_hook_storage()
        local ok_cnt = st["ha_cnt_ok"]
        st["ha_cnt_ok"] = false
        if ok_cnt and wl.hunter_armor_count > 0 then
            local cur = to_int32(retval) or 0
            if cur == 0 then
                return sdk.to_ptr(wl.hunter_armor_count)
            end
        end
        return retval
    end
)

-- ============================================================================
-- 2. Palico (Otomo) Layered Armor & Weapon (ZERO _OtOuter*Flags bitset mutations!)
-- ============================================================================
-- Browse / List / Preview / Load scopes (read-only unlock; NEVER enables direct equip writes)
install_scope_hook("otomo", "app.GUI080200OtomoOverview", "setupDisplayCore()")
install_scope_hook("otomo", "app.GUI080200OtomoOuterEquipList", "setupRowInfoCore()")
install_scope_hook("otomo", "app.GUI080200OtomoOuterEquipList", "updateItemIcon(via.gui.SelectItem, via.gui.Panel, via.gui.Panel, app.OtEquipDef.EQUIP_DATA_ID, app.OtEquipDef.EQUIP_TYPE)")
install_scope_hook("otomo", "app.GUI080200OtomoOuterEquipList", "updatePreview()")
install_scope_hook("otomo", "app.GUI080200OtomoOuterEquipList", "getCursorStartingRowIndex(app.OtEquipDef.EQUIP_TYPE)")

-- Explicit user-confirm scopes (ONLY these allow direct Otomo fallback equip writes)
install_confirm_scope_hook("otomo", "otomo_decide", "app.GUI080200OtomoOuterEquipList", "decide(System.Int32)")
install_confirm_scope_hook("otomo", "otomo_decide", "app.GUI080200OtomoOuterEquipList", "callbackDecide(via.gui.Control, via.gui.SelectItem, System.UInt32)")
install_confirm_scope_hook("otomo", "otomo_decide", "app.GUI080200OtomoOverview", "<callbackDecide>b__11_0(app.OtEquipDef.EQUIP_TYPE, app.OtEquipDef.EQUIP_DATA_ID)")

-- Cancel scopes (explicitly block any fallback equip writes during cancel/revert)
install_scope_hook("cancel", "app.GUI080200OtomoOuterEquipList", "callbackCancelCore(via.gui.Control, via.gui.SelectItem, System.UInt32)")
install_scope_hook("cancel", "app.GUI080200OtomoOverview", "callbackCancel(via.gui.Control, via.gui.SelectItem, System.UInt32)")
install_scope_hook("cancel", "app.GUI080200OtomoOverview", "cancel()")

install_scope_hook(
    "otomo",
    "app.savedata.cOtOuterArmorSet",
    "checkUnowned(ace.Bitset, System.Boolean, System.Int32)",
    function(args)
        if not (config.enabled and config.unlock_otomo_outer and config.prevent_unowned_strip) then
            return false
        end
        local save_slot = to_int32(args[5])
        return is_current_save_slot(save_slot)
    end
)

install_hook(
    "app.EquipUtil_Otomo",
    "isHaveOuterArmor(app.OtEquipDef.EQUIP_TYPE, app.OtEquipDef.EQUIP_DATA_ID, System.Int32)",
    function(args)
        local st = thread.get_hook_storage()
        st["oa_allow"] = false
        if not (config.enabled and config.unlock_otomo_outer) then return end
        if not in_scope("otomo") then return end
        if not build_whitelists() then return end

        local eq_type = to_int32(args[2])
        local data_id = to_int32(args[3])
        local slot    = to_int32(args[4])
        if not is_current_save_slot(slot) then return end
        if is_eligible_otomo_armor(eq_type, data_id) then
            st["oa_allow"] = true
        end
    end,
    function(retval)
        local st = thread.get_hook_storage()
        local allow = st["oa_allow"]
        st["oa_allow"] = false
        if allow and not is_retval_true(retval) then
            hit_counts.otomo_armor = hit_counts.otomo_armor + 1
            return sdk.to_ptr(1)
        end
        return retval
    end
)

install_hook(
    "app.EquipUtil_Otomo",
    "isHaveOuterWeapon(app.OtEquipDef.EQUIP_DATA_ID, System.Int32)",
    function(args)
        local st = thread.get_hook_storage()
        st["ow_allow"] = false
        if not (config.enabled and config.unlock_otomo_outer) then return end
        if not in_scope("otomo") then return end
        if not build_whitelists() then return end

        local data_id = to_int32(args[2])
        local slot    = to_int32(args[3])
        if not is_current_save_slot(slot) then return end
        if is_eligible_otomo_weapon(data_id) then
            st["ow_allow"] = true
        end
    end,
    function(retval)
        local st = thread.get_hook_storage()
        local allow = st["ow_allow"]
        st["ow_allow"] = false
        if allow and not is_retval_true(retval) then
            hit_counts.otomo_weapon = hit_counts.otomo_weapon + 1
            return sdk.to_ptr(1)
        end
        return retval
    end
)

install_hook(
    "app.savedata.cEquipParam",
    "getOtomoOuterArmorFlag(app.OtEquipDef.EQUIP_TYPE, app.OtEquipDef.EQUIP_DATA_ID)",
    function(args)
        local st = thread.get_hook_storage()
        st["oaf_allow"] = false
        if not (config.enabled and config.unlock_otomo_outer) then return end
        if not in_scope("otomo") then return end
        if not build_whitelists() then return end

        local eq_type = to_int32(args[3])
        local data_id = to_int32(args[4])
        if is_eligible_otomo_armor(eq_type, data_id) or (eq_type == 0 and is_eligible_otomo_weapon(data_id)) then
            st["oaf_allow"] = true
        end
    end,
    function(retval)
        local st = thread.get_hook_storage()
        local allow = st["oaf_allow"]
        st["oaf_allow"] = false
        if allow and not is_retval_true(retval) then
            hit_counts.otomo_armor_flag = hit_counts.otomo_armor_flag + 1
            return sdk.to_ptr(1)
        end
        return retval
    end
)

-- Zero-bitset-mutation equip fallback for Otomo Layered Armor (uses cOtOuterArmorSet.setPart)
-- Strictly gated to user-confirm scope (otomo_decide) with PRE/POST save-slot & object identity checks.
install_hook(
    "app.EquipUtil_Otomo",
    "setCurrentOuterArmor(app.OtEquipDef.EQUIP_TYPE, app.OtEquipDef.EQUIP_DATA_ID)",
    function(args)
        local st = thread.get_hook_storage()
        st["ot_wear"] = nil
        if not (config.enabled and config.unlock_otomo_outer) then return end
        if not in_scope("otomo_decide") or in_scope("cancel") then return end
        if not build_whitelists() then return end

        local eq_type = to_int32(args[2])
        local data_id = to_int32(args[3])
        if not is_eligible_otomo_armor(eq_type, data_id) then return end

        local cur_slot, _, user_addr, eq, eq_addr = get_current_user_save_and_equip()
        if cur_slot == nil then return end
        local ot_set = eq:call("get_OtOuterArmorCurrent()")
        local ot_set_addr = safe_address(ot_set)
        if not ot_set or not ot_set_addr then return end
        local before_id = unbox_int(ot_set:call("getPart(app.OtEquipDef.EQUIP_TYPE)", eq_type))
        st["ot_wear"] = {
            save_slot = cur_slot,
            user_addr = user_addr,
            eq_addr = eq_addr,
            ot_set_addr = ot_set_addr,
            eq_type = eq_type,
            data_id = data_id,
            before_id = before_id,
        }
    end,
    function(retval)
        local st = thread.get_hook_storage()
        local req = st["ot_wear"]
        st["ot_wear"] = nil
        if not req or not (config.enabled and config.unlock_otomo_outer) then return retval end
        if not in_scope("otomo_decide") or in_scope("cancel") then return retval end
        if not is_eligible_otomo_armor(req.eq_type, req.data_id) then return retval end

        pcall(function()
            local cur_slot, _, user_addr, eq, eq_addr = get_current_user_save_and_equip()
            if cur_slot ~= req.save_slot or user_addr ~= req.user_addr or eq_addr ~= req.eq_addr then
                return
            end
            local ot_set = eq:call("get_OtOuterArmorCurrent()")
            if not ot_set or safe_address(ot_set) ~= req.ot_set_addr then return end
            local after_id = unbox_int(ot_set:call("getPart(app.OtEquipDef.EQUIP_TYPE)", req.eq_type))
            if after_id == req.before_id and after_id ~= req.data_id then
                ot_set:call("setPart(app.OtEquipDef.EQUIP_TYPE, app.OtEquipDef.EQUIP_DATA_ID)", req.eq_type, req.data_id)
                hit_counts.otomo_equip = hit_counts.otomo_equip + 1
                log_debug(string.format("[Otomo setCurrentOuterArmor] direct setPart type=%d id=%d (0 bitset writes)", req.eq_type, req.data_id))
            end
        end)
        return retval
    end
)

-- Zero-bitset-mutation equip fallback for Otomo Layered Weapon (sets OtOuterWeaponCurrent directly)
-- Strictly gated to user-confirm scope (otomo_decide) with PRE/POST save-slot & object identity checks.
install_hook(
    "app.EquipUtil_Otomo",
    "setCurrentOuterWeapon(app.OtEquipDef.EQUIP_DATA_ID)",
    function(args)
        local st = thread.get_hook_storage()
        st["ot_wp_wear"] = nil
        if not (config.enabled and config.unlock_otomo_outer) then return end
        if not in_scope("otomo_decide") or in_scope("cancel") then return end
        if not build_whitelists() then return end

        local data_id = to_int32(args[2])
        if not is_eligible_otomo_weapon(data_id) then return end

        local cur_slot, _, user_addr, eq, eq_addr = get_current_user_save_and_equip()
        if cur_slot == nil then return end
        local before_id = unbox_int(eq:get_field("OtOuterWeaponCurrent"))
        st["ot_wp_wear"] = {
            save_slot = cur_slot,
            user_addr = user_addr,
            eq_addr = eq_addr,
            data_id = data_id,
            before_id = before_id,
        }
    end,
    function(retval)
        local st = thread.get_hook_storage()
        local req = st["ot_wp_wear"]
        st["ot_wp_wear"] = nil
        if not req or not (config.enabled and config.unlock_otomo_outer) then return retval end
        if not in_scope("otomo_decide") or in_scope("cancel") then return retval end
        if not is_eligible_otomo_weapon(req.data_id) then return retval end

        pcall(function()
            local cur_slot, _, user_addr, eq, eq_addr = get_current_user_save_and_equip()
            if cur_slot ~= req.save_slot or user_addr ~= req.user_addr or eq_addr ~= req.eq_addr then
                return
            end
            local after_id = unbox_int(eq:get_field("OtOuterWeaponCurrent"))
            if after_id == req.before_id and after_id ~= req.data_id then
                eq:set_field("OtOuterWeaponCurrent", req.data_id)
                hit_counts.otomo_equip = hit_counts.otomo_equip + 1
                log_debug(string.format("[Otomo setCurrentOuterWeapon] direct slot set id=%d (0 bitset writes)", req.data_id))
            end
        end)
        return retval
    end
)

install_hook(
    "app.EquipUtil_Otomo",
    "getOwnedOtomoOuterArmorCount(System.Int32)",
    function(args)
        local st = thread.get_hook_storage()
        st["oa_cnt_ok"] = config.enabled and config.unlock_otomo_outer
            and in_scope("otomo") and is_current_save_slot(to_int32(args[2]))
            and build_whitelists() and wl.otomo_ready
            and get_dlc_module_if_ready(E.DLC_OTOMO_ARMOR) ~= nil
    end,
    function(retval)
        local st = thread.get_hook_storage()
        local ok_cnt = st["oa_cnt_ok"]
        st["oa_cnt_ok"] = false
        if ok_cnt and wl.otomo_armor_count > 0 then
            local cur = to_int32(retval) or 0
            if cur == 0 then
                return sdk.to_ptr(wl.otomo_armor_count)
            end
        end
        return retval
    end
)

install_hook(
    "app.EquipUtil_Otomo",
    "getOwnedOtomoOuterWeaponCount(System.Int32)",
    function(args)
        local st = thread.get_hook_storage()
        st["ow_cnt_ok"] = config.enabled and config.unlock_otomo_outer
            and in_scope("otomo") and is_current_save_slot(to_int32(args[2]))
            and build_whitelists() and wl.otomo_ready
            and get_dlc_module_if_ready(E.DLC_OTOMO_ARMOR) ~= nil
    end,
    function(retval)
        local st = thread.get_hook_storage()
        local ok_cnt = st["ow_cnt_ok"]
        st["ow_cnt_ok"] = false
        if ok_cnt and wl.otomo_weapon_count > 0 then
            local cur = to_int32(retval) or 0
            if cur == 0 then
                return sdk.to_ptr(wl.otomo_weapon_count)
            end
        end
        return retval
    end
)

-- ============================================================================
-- 3. Hunter Layered Weapons (Non-DLC Whitelisted + Armored Temporary Bit Flip)
-- ============================================================================
install_scope_hook("weapon", "app.GUI080200EquipBoxController", "updatePreview()")

install_hook(
    "app.WeaponUtil",
    "getIsHaveOuterWeapon(app.WeaponDef.TYPE, app.WeaponDef.OuterWeaponId)",
    function(args)
        local st = thread.get_hook_storage()
        st["hw_allow"] = false
        if not (config.enabled and config.unlock_hunter_weapon) then return end
        if not in_scope("weapon") then return end
        if not build_whitelists() then return end

        local wp_type  = to_int32(args[2])
        local outer_id = to_int32(args[3])
        if is_eligible_hunter_weapon(wp_type, outer_id) then
            st["hw_allow"] = true
        end
    end,
    function(retval)
        local st = thread.get_hook_storage()
        local allow = st["hw_allow"]
        st["hw_allow"] = false
        if allow and not is_retval_true(retval) then
            hit_counts.hunter_weapon = hit_counts.hunter_weapon + 1
            return sdk.to_ptr(1)
        end
        return retval
    end
)

-- Whitelist-verified & non-DLC-gated (never blindly returns true for unknown or DLC recipes!)
install_hook(
    "app.WeaponUtil",
    "isOpenOuterWeapon(app.EquipDef.WeaponRecipeInfo)",
    function(args)
        local st = thread.get_hook_storage()
        st["hwo_allow"] = false
        if not (config.enabled and config.unlock_hunter_weapon) then return end
        if not in_scope("weapon") then return end
        if not build_whitelists() or not wl.hunter_weapon_ready then return end

        local recipe = safe_to_managed(args[2])
        if not recipe then return end
        local wp_type = unbox_int(recipe:get_field("_WeaponType"))
        local wp_data = recipe:get_field("_WeaponData")
        if wp_type == nil or not wp_data or not M_GetWpIdFromData then return end
        local ok_id, wid = pcall(function() return M_GetWpIdFromData:call(nil, wp_data) end)
        wid = ok_id and unbox_int(wid) or nil
        local outer_id = wid and wl.hunter_weapon_by_wpid[wp_type * 100000 + wid] or nil
        if outer_id ~= nil and is_eligible_hunter_weapon(wp_type, outer_id) then
            st["hwo_allow"] = true
        end
    end,
    function(retval)
        local st = thread.get_hook_storage()
        local allow = st["hwo_allow"]
        st["hwo_allow"] = false
        if allow and not is_retval_true(retval) then
            hit_counts.hunter_weapon_open = hit_counts.hunter_weapon_open + 1
            return sdk.to_ptr(1)
        end
        return retval
    end
)

install_hook(
    "app.WeaponUtil",
    "getIsOpenOuterArtianWeapon(app.savedata.cEquipWork)",
    function(args)
        local st = thread.get_hook_storage()
        st["hwa_allow"] = false
        if not (config.enabled and config.unlock_hunter_weapon) then return end
        if not in_scope("weapon") then return end
        if not build_whitelists() or not wl.hunter_weapon_ready then return end
        if not M_GetWpDataFromWork or not M_GetWpTypeFromData or not M_GetWpIdFromData then return end

        local work = safe_to_managed(args[2])
        if not work then return end
        local ok_wd, wp_data = pcall(function() return M_GetWpDataFromWork:call(nil, work) end)
        if not ok_wd or not wp_data then return end
        local ok_wt, wp_type = pcall(function() return M_GetWpTypeFromData:call(nil, wp_data) end)
        local ok_wi, wid = pcall(function() return M_GetWpIdFromData:call(nil, wp_data) end)
        wp_type = ok_wt and unbox_int(wp_type) or nil
        wid = ok_wi and unbox_int(wid) or nil
        local outer_id = (wp_type ~= nil and wid ~= nil) and wl.hunter_weapon_by_wpid[wp_type * 100000 + wid] or nil
        if outer_id ~= nil and is_eligible_hunter_weapon(wp_type, outer_id) then
            st["hwa_allow"] = true
        end
    end,
    function(retval)
        local st = thread.get_hook_storage()
        local allow = st["hwa_allow"]
        st["hwa_allow"] = false
        if allow and not is_retval_true(retval) then
            hit_counts.hunter_artian_open = hit_counts.hunter_artian_open + 1
            return sdk.to_ptr(1)
        end
        return retval
    end
)

-- Armored temporary bitset flip around OuterWeaponEquipBoxInfo.setupEquipList
-- & GUI080200EquipBoxController.decide (verified non-DLC regular IDs only; persistent recovery + save guard)
install_hook(
    "app.OuterWeaponEquipBoxInfo",
    "setupEquipList()",
    function(args)
        local st = thread.get_hook_storage()
        st["hw_box_flipped"] = nil
        st["hw_box_scoped"] = false
        st["hw_box_depth"] = false
        if not (config.enabled and config.unlock_hunter_weapon) then return end
        push_scope("weapon")
        st["hw_box_scoped"] = true
        active_weapon_flip_depth = active_weapon_flip_depth + 1
        st["hw_box_depth"] = true
        local call_tokens = {}
        st["hw_box_flipped"] = call_tokens
        local flipped = temp_enable_outer_weapon_bits(call_tokens)
        if flipped and #flipped > 0 then
            hit_counts.hunter_weapon_box = hit_counts.hunter_weapon_box + 1
            log_debug(string.format("[OuterWeapon setupEquipList] temporarily enabled %d verified non-DLC bits", #flipped))
        end
    end,
    function(retval)
        local st = thread.get_hook_storage()
        restore_flipped_bits(st["hw_box_flipped"], "setupEquipList_post")
        st["hw_box_flipped"] = nil
        if st["hw_box_depth"] then
            st["hw_box_depth"] = false
            active_weapon_flip_depth = math.max(0, active_weapon_flip_depth - 1)
        end
        if st["hw_box_scoped"] then
            st["hw_box_scoped"] = false
            pop_scope("weapon")
        end
        return retval
    end
)

install_hook(
    "app.GUI080200EquipBoxController",
    "decide(via.gui.Control, via.gui.SelectItem, System.UInt32)",
    function(args)
        local st = thread.get_hook_storage()
        st["hw_dec_flipped"] = nil
        st["hw_dec_scoped"] = false
        st["hw_dec_depth"] = false
        if not (config.enabled and config.unlock_hunter_weapon) then return end
        push_scope("weapon")
        st["hw_dec_scoped"] = true
        active_weapon_flip_depth = active_weapon_flip_depth + 1
        st["hw_dec_depth"] = true
        local call_tokens = {}
        st["hw_dec_flipped"] = call_tokens
        local flipped = temp_enable_outer_weapon_bits(call_tokens)
        if flipped and #flipped > 0 then
            log_debug(string.format("[OuterWeapon decide] temporarily enabled %d verified non-DLC bits", #flipped))
        end
    end,
    function(retval)
        local st = thread.get_hook_storage()
        restore_flipped_bits(st["hw_dec_flipped"], "decide_post")
        st["hw_dec_flipped"] = nil
        if st["hw_dec_depth"] then
            st["hw_dec_depth"] = false
            active_weapon_flip_depth = math.max(0, active_weapon_flip_depth - 1)
        end
        if st["hw_dec_scoped"] then
            st["hw_dec_scoped"] = false
            pop_scope("weapon")
        end
        return retval
    end
)

-- ============================================================================
-- 4. Save-Time, Frame-Retry & Script-Reset Recovery Guards (P1-1 Defense-in-Depth)
-- ============================================================================
local function make_before_save_hook(tag)
    return function()
        if not has_pending_restores() then return end
        local remaining = flush_pending_restores(tag)
        if remaining > 0 then
            log.error(string.format(
                "[%s] CRITICAL (%s): %d temporary weapon bit(s) STILL unrestored before save serialization!",
                MOD_ID, tag, remaining
            ))
        end
    end
end

install_hook("app.savedata.cEquipParam", "setupBeforeSave()", make_before_save_hook("cEquipParam.setupBeforeSave"), nil)
install_hook("app.savedata.cEquipParam", "setupBeforeSaveAutoGen()", make_before_save_hook("cEquipParam.setupBeforeSaveAutoGen"), nil)
install_hook("app.savedata.cOuterWeaponFlagParam", "setupBeforeSave()", make_before_save_hook("cOuterWeaponFlagParam.setupBeforeSave"), nil)

local function make_save_request_guard(tag)
    return function()
        if not has_pending_restores() then return end
        local remaining = flush_pending_restores(tag)
        if remaining > 0 then
            save_blocks_on_dirty_bits = save_blocks_on_dirty_bits + 1
            log.error(string.format(
                "[%s] CRITICAL (%s): Blocked save request because %d temporary weapon bit(s) could not be restored!",
                MOD_ID, tag, remaining
            ))
            return sdk.PreHookResult.SKIP_ORIGINAL
        end
    end
end

install_hook("app.SaveDataManager", "requestSaveDataManualSave(app.SaveDataManager.SaveDataRequestAppCallback)", make_save_request_guard("manual_save"), nil)
install_hook("app.SaveDataManager", "requestSaveDataAutoSave(app.SaveDataManager.SaveDataRequestAppCallback)", make_save_request_guard("auto_save"), nil)
install_hook("app.SaveDataManager", "requestSaveDataAutoSave_Festa(app.SaveDataManager.SaveDataRequestAppCallback)", make_save_request_guard("festa_auto_save"), nil)

if re and type(re.on_frame) == "function" then
    re.on_frame(function()
        if active_weapon_flip_depth == 0 and has_pending_restores() then
            flush_pending_restores("on_frame")
        end
    end)
end

if re and type(re.on_script_reset) == "function" then
    re.on_script_reset(function()
        if has_pending_restores() then
            flush_pending_restores("script_reset")
        end
    end)
end

--------------------------------------------------------------------------------
-- ImGui UI
--------------------------------------------------------------------------------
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
        "外观装备幻化全解锁 (Unlock All Layered Armor) v" .. VERSION,
        "Unlock All Layered Armor v" .. VERSION
    )

    if imgui.tree_node(title) then
        local changed = false

        local pending_n = count_pending_restores()
        if bitset_faulted or pending_n > 0 then
            imgui.text_colored(
                T(string.format("警告：临时武器位还原异常，已熔断停止后续翻转！待恢复=%d | 已恢复=%d | 已拦截脏保存=%d",
                                pending_n, bitset_recoveries, save_blocks_on_dirty_bits),
                  string.format("WARNING: Temporary weapon bitset restore fault — circuit-breaker tripped! Pending=%d | Recovered=%d | BlockedSaves=%d",
                                pending_n, bitset_recoveries, save_blocks_on_dirty_bits)),
                0xFF4444FF
            )
            if bitset_fault_msg then
                imgui.text("  " .. bitset_fault_msg)
            end
            if pending_n > 0 then
                if imgui.button(T("立即重试还原残留位集##retry_bits", "Retry Restore Pending Bits Now##retry_bits")) then
                    flush_pending_restores("manual_ui_retry")
                end
            end
        end

        local c0, v0 = imgui.checkbox(
            T("总开关：启用常规外观幻化解锁（保留付费 DLC 原生校验）", "Master Enable: Unlock Regular Non-DLC Layered Equipment"),
            config.enabled
        )
        if c0 then config.enabled = v0; changed = true end

        if config.enabled then
            local c1, v1 = imgui.checkbox(
                T("解锁猎人防具外观（不修改 _OuterArmorFlags 位集）", "Unlock Hunter Layered Armor (0 ownership bitset writes)"),
                config.unlock_hunter_armor
            )
            if c1 then config.unlock_hunter_armor = v1; changed = true end

            local c2, v2 = imgui.checkbox(
                T("解锁随从防具与武器外观（不修改随从持有位集）", "Unlock Palico Layered Armor & Weapon (0 bitset writes)"),
                config.unlock_otomo_outer
            )
            if c2 then config.unlock_otomo_outer = v2; changed = true end

            local c3, v3 = imgui.checkbox(
                T("解锁猎人武器外观（仅常规非 DLC 武器，带还原校验）", "Unlock Hunter Layered Weapons (Regular non-DLC, verified restore)"),
                config.unlock_hunter_weapon
            )
            if c3 then config.unlock_hunter_weapon = v3; changed = true end

            local c4, v4 = imgui.checkbox(
                T("防脱衣保护：在原生 checkUnowned 中保留常规外观（不绕过付费 DLC 检查）", "Preserve Regular Uncrafted Layered Gear in Native checkUnowned"),
                config.prevent_unowned_strip
            )
            if c4 then config.prevent_unowned_strip = v4; changed = true end
        end

        local c5, v5 = imgui.checkbox(
            T("输出调试日志到 reframework.log", "Enable Debug Logging"),
            config.debug_log
        )
        if c5 then config.debug_log = v5; changed = true end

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
        if not wl.initialized then
            build_whitelists()
        end

        if wl.initialized then
            imgui.text(string.format(
                T("常规非 DLC 白名单：猎人防具(含款式) %d（排除DLC系列 %d）| 随从防具 %d / 武器 %d（排除DLC %d）| 猎人武器 %d（排除DLC %d）",
                  "Non-DLC Whitelists: HunterArmor=%d (exclDLC=%d) | Palico=%d/%d (exclDLC=%d) | Weapon=%d (exclDLC=%d)"),
                wl.hunter_armor_count, wl.paid_hunter_count,
                wl.otomo_armor_count, wl.otomo_weapon_count, wl.paid_otomo_count,
                wl.hunter_weapon_count, wl.paid_weapon_count
            ))
        else
            imgui.text(T("白名单状态：等待游戏装备表与 DLC 映射就绪...", "Whitelists: Waiting for game equip & DLC tables..."))
        end

        imgui.text(string.format(
            T("本次运行生效：猎人防具 %d（确认穿戴 %d）| 随从 %d（确认穿戴 %d）| 猎人武器 %d（列表 %d）| 位还原异常 %d（待恢复 %d）",
              "Session Hits: HunterArmor=%d (confirm=%d) | Palico=%d (confirm=%d) | Weapon=%d (box=%d) | RestoreFaults=%d (Pending=%d)"),
            hit_counts.hunter_armor + hit_counts.hunter_armor_flag, hit_counts.hunter_armor_equip,
            hit_counts.otomo_armor + hit_counts.otomo_weapon + hit_counts.otomo_armor_flag, hit_counts.otomo_equip,
            hit_counts.hunter_weapon + hit_counts.hunter_weapon_open + hit_counts.hunter_artian_open, hit_counts.hunter_weapon_box,
            bitset_restore_failures, count_pending_restores()
        ))

        imgui.text(T(
            "说明：本 Mod 不向持有位集永久写入未解锁位；当前穿戴的外观槽位由游戏按常规保存，禁用/卸载后原生检查可能脱下未制作外观。",
            "Note: Ownership bitflags are never permanently unlocked; active worn slots save normally and may be unequipped by vanilla after uninstall."
        ))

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
