-- MHWilds_UnlockAllLayeredArmor
-- Non-destructive runtime hook unlocking all valid Hunter Layered Armor,
-- Palico (Otomo) Layered Armor & Weapon, and Hunter Layered Weapons
-- without crafting base equipment or mutating save-file unlock bitflags.
-- Standalone REFramework Lua script (no external library dependencies).

local MOD_ID = "mhws_unlock_all_layered"
local CONFIG_PATH = MOD_ID .. ".json"
local VERSION = "1.0.4"

--------------------------------------------------------------------------------
-- Configuration
--------------------------------------------------------------------------------
local config = {
    enabled = true,
    unlock_hunter_armor = true,
    unlock_otomo_outer = true,
    unlock_hunter_weapon = true,
    prevent_unowned_strip = true,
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
-- Cached SDK Methods & Safe Helpers
--------------------------------------------------------------------------------
local function find_method(type_name, sig)
    local td = sdk.find_type_definition(type_name)
    if not td then return nil end
    local ok, m = pcall(td.get_method, td, sig)
    return ok and m or nil
end

local M_MsgGet = find_method("via.gui.message", "get(System.Guid)")
local M_ArmorGetSeries = find_method("app.ArmorUtil", "getSeries(app.ArmorDef.SERIES_Serializable)")
local M_ArmorGetParts  = find_method("app.ArmorUtil", "getArmorParts(app.ArmorDef.ARMOR_PARTS_Serializable)")
local M_OtGetEquipType = find_method("app.EquipUtil_Otomo", "getEquipType(app.OtEquipDef.EQUIP_TYPE_Serializable)")
local M_OtGetSeries    = find_method("app.EquipUtil_Otomo", "getEquipSeries(app.OtEquipDef.EQUIP_DATA_ID_Serializable)")
local M_OtIsArmorType  = find_method("app.EquipUtil_Otomo", "isArmorType(app.OtEquipDef.EQUIP_TYPE)")
local M_GetOuterWpUD   = find_method("app.WeaponUtil", "getOuterWeaponUserData(app.WeaponDef.TYPE)")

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

local function is_retval_true(retval)
    if retval == nil then return false end
    local ok, v = pcall(sdk.to_int64, retval)
    return ok and (v & 0xFF) ~= 0
end

local function get_current_equip_param()
    local ok, eq = pcall(function()
        local sdm = sdk.get_managed_singleton("app.SaveDataManager")
        if not sdm then return nil end
        local user_save = sdm:call("getCurrentUserSaveData()")
        if not user_save then return nil end
        return user_save:get_field("_Equip")
    end)
    return ok and eq or nil
end

local function log_debug(msg)
    if config.debug_log then
        log.info("[" .. MOD_ID .. "] " .. msg)
    end
end

--------------------------------------------------------------------------------
-- Dynamic Whitelist Builder (Excludes Unimplemented / Invalid Placeholder IDs)
--------------------------------------------------------------------------------
local wl = {
    initialized = false,
    hunter_armor = {},          -- [series * 16 + parts] = true
    hunter_armor_count = 0,
    otomo_armor = {},           -- [equipType * 10000 + dataId] = true
    otomo_armor_count = 0,
    otomo_weapon = {},          -- [dataId] = true
    otomo_weapon_count = 0,
    hunter_weapon = {},         -- [wpType * 10000 + outerId] = true
    hunter_weapon_by_type = {}, -- [wpType] = { outerId1, outerId2, ... }
    hunter_weapon_count = 0,
    last_error = nil,
}

local function build_whitelists()
    if wl.initialized then return true end
    local ok, err = pcall(function()
        local vdm = sdk.get_managed_singleton("app.VariousDataManager")
        if not vdm then return end
        local setting = vdm:get_field("_Setting")
        if not setting then return end
        local equip_setting = setting:get_field("_EquipDatas")
        if not equip_setting then
            wl.last_error = "_EquipDatas field not found on VariousDataManager._Setting"
            return
        end

        -- 1. Hunter Outer Armor (app.user_data.OuterArmorData)
        local oa_data = equip_setting:get_field("_OuterArmorData")
        if oa_data and oa_data._Values then
            local arr = oa_data._Values
            local cnt = arr:get_size()
            for i = 0, cnt - 1 do
                local d = arr:get_element(i)
                if d then
                    local s_ser = d:call("get_Series()")
                    local p_ser = d:call("get_PartsType()")
                    local series = (s_ser and M_ArmorGetSeries) and M_ArmorGetSeries:call(nil, s_ser) or nil
                    local parts  = (p_ser and M_ArmorGetParts) and M_ArmorGetParts:call(nil, p_ser) or nil
                    if type(series) == "number" and series > 0 and type(parts) == "number" and parts >= 0 then
                        local nm_m = read_guid_text(d:call("get_NameMale()"))
                        local nm_f = read_guid_text(d:call("get_NameFemale()"))
                        if is_valid_text(nm_m) or is_valid_text(nm_f) then
                            local key = series * 16 + parts
                            if not wl.hunter_armor[key] then
                                wl.hunter_armor[key] = true
                                wl.hunter_armor_count = wl.hunter_armor_count + 1
                            end
                        end
                    end
                end
            end
        end

        -- 2. Otomo (Palico) Outer Armor & Weapon (app.user_data.OtomoOuterArmorData)
        local ot_data = equip_setting:get_field("_OtomoOuterArmorData")
        if ot_data and ot_data._Values then
            local arr = ot_data._Values
            local cnt = arr:get_size()
            for i = 0, cnt - 1 do
                local d = arr:get_element(i)
                if d then
                    local eq_ser = d:call("get_EquipType()")
                    local id_ser = d:call("get_Series()")
                    local eq_type = (eq_ser and M_OtGetEquipType) and M_OtGetEquipType:call(nil, eq_ser) or nil
                    local data_id = (id_ser and M_OtGetSeries) and M_OtGetSeries:call(nil, id_ser) or nil
                    if type(eq_type) == "number" and type(data_id) == "number" and data_id > 0 then
                        local nm = read_guid_text(d:call("get_Name()"))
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
        end

        -- 3. Hunter Outer Weapons (app.user_data.OuterWeaponData per weapon type 0..13)
        if M_GetOuterWpUD then
            for wp_type = 0, 13 do
                wl.hunter_weapon_by_type[wp_type] = {}
                local ok_u, ud = pcall(function() return M_GetOuterWpUD:call(nil, wp_type) end)
                if ok_u and ud and ud._Values then
                    local arr = ud._Values
                    local cnt = arr:get_size()
                    for i = 0, cnt - 1 do
                        local d = arr:get_element(i)
                        if d then
                            local ok_id, outer_id = pcall(function() return d:call("get_Id()") end)
                            if ok_id and type(outer_id) == "number" and outer_id >= 0 then
                                local nm = read_guid_text(d:call("get_Name()"))
                                if is_valid_text(nm) then
                                    local key = wp_type * 10000 + outer_id
                                    if not wl.hunter_weapon[key] then
                                        wl.hunter_weapon[key] = true
                                        wl.hunter_weapon_count = wl.hunter_weapon_count + 1
                                        table.insert(wl.hunter_weapon_by_type[wp_type], outer_id)
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end

        if wl.hunter_armor_count > 0 or wl.otomo_armor_count > 0 or wl.hunter_weapon_count > 0 then
            wl.initialized = true
            wl.last_error = nil
            log.info(string.format(
                "[%s] Whitelists built: hunterArmor=%d, otomoArmor=%d, otomoWeapon=%d, hunterWeapon=%d",
                MOD_ID, wl.hunter_armor_count, wl.otomo_armor_count, wl.otomo_weapon_count, wl.hunter_weapon_count
            ))
        end
    end)
    if not ok then
        wl.last_error = tostring(err)
    end
    return wl.initialized
end

--------------------------------------------------------------------------------
-- Non-Destructive Temporary Bitset Flip Helpers (PRE on -> POST restore)
--------------------------------------------------------------------------------
local function temp_flip_single_bit_on(bitset, bit_idx)
    if not bitset or type(bit_idx) ~= "number" or bit_idx < 0 then return nil end
    local ok_max, max_el = pcall(function() return bitset:call("getMaxElement()") end)
    if ok_max and type(max_el) == "number" and bit_idx >= max_el then
        return nil
    end
    local ok_on, was_on = pcall(function() return bitset:call("isOn(System.Int32)", bit_idx) end)
    if not ok_on or was_on then
        return nil -- Already owned, no temporary flip needed
    end
    local ok_set = pcall(function() bitset:call("on(System.Int32)", bit_idx) end)
    if ok_set then
        return { bitset = bitset, idx = bit_idx }
    end
    return nil
end

local function restore_single_bit(token)
    if not token then return end
    pcall(function() token.bitset:call("off(System.Int32)", token.idx) end)
end

-- Temporarily enable valid weapon outer bits across all 14 weapon types and return exact restore list
local function temp_enable_outer_weapon_bits()
    if not build_whitelists() then return nil end
    local eq = get_current_equip_param()
    if not eq then return nil end
    local flag_param = eq:call("get_OuterWeaponFlagParam()")
    if not flag_param then return nil end

    local flipped = {}
    for wp_type = 0, 13 do
        local getter = WEAPON_FLAG_GETTERS[wp_type]
        local ids = wl.hunter_weapon_by_type[wp_type]
        if getter and ids and #ids > 0 then
            local ok_b, bs = pcall(function() return flag_param:call(getter) end)
            if ok_b and bs then
                local ok_max, max_el = pcall(function() return bs:call("getMaxElement()") end)
                max_el = (ok_max and type(max_el) == "number") and max_el or 0
                for _, oid in ipairs(ids) do
                    if oid >= 0 and oid < max_el then
                        local ok_is, was_on = pcall(function() return bs:call("isOn(System.Int32)", oid) end)
                        if ok_is and not was_on then
                            if pcall(function() bs:call("on(System.Int32)", oid) end) then
                                flipped[#flipped + 1] = { bitset = bs, idx = oid }
                            end
                        end
                    end
                end
            end
        end
    end
    return flipped
end

local function restore_flipped_bits(flipped)
    if not flipped then return end
    for i = #flipped, 1, -1 do
        local item = flipped[i]
        pcall(function() item.bitset:call("off(System.Int32)", item.idx) end)
    end
end

--------------------------------------------------------------------------------
-- Hook Installation & Counters
--------------------------------------------------------------------------------
local hook_status = {}
local hit_counts = {
    hunter_armor = 0,
    hunter_armor_flag = 0,
    hunter_armor_equip = 0,
    hunter_unowned_skip = 0,
    otomo_armor = 0,
    otomo_weapon = 0,
    otomo_armor_flag = 0,
    otomo_equip = 0,
    otomo_unowned_skip = 0,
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

-- ============================================================================
-- 1. Hunter Layered Armor
-- ============================================================================

install_hook(
    "app.EquipUtil",
    "isHaveOuterArmor(app.ArmorDef.SERIES, app.ArmorDef.ARMOR_PARTS, app.CharacterDef.GENDER, System.Int32)",
    function(args)
        local st = thread.get_hook_storage()
        st["ha_allow"] = false
        if not (config.enabled and config.unlock_hunter_armor) then return end
        if not build_whitelists() then return end

        local series = to_int32(args[2])
        local parts  = to_int32(args[3])
        if series and parts and wl.hunter_armor[series * 16 + parts] then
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
        if not build_whitelists() then return end

        local parts  = to_int32(args[3])
        local series = to_int32(args[4])
        if series and parts and wl.hunter_armor[series * 16 + parts] then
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

-- Non-destructive temporary bit flip around EquipUtil.setCurrentOuterArmor
-- Allows equipping any valid uncrafted layered armor natively while restoring bitset immediately after.
install_hook(
    "app.EquipUtil",
    "setCurrentOuterArmor(app.ArmorDef.ARMOR_PARTS, app.ArmorDef.SERIES, app.CharacterDef.GENDER)",
    function(args)
        local st = thread.get_hook_storage()
        st["ha_equip_token"] = nil
        st["ha_equip_req"] = nil
        if not (config.enabled and config.unlock_hunter_armor) then return end
        if not build_whitelists() then return end

        local parts  = to_int32(args[2])
        local series = to_int32(args[3])
        local gender = to_int32(args[4])
        if not (series and parts and gender and wl.hunter_armor[series * 16 + parts]) then return end

        local eq = get_current_equip_param()
        if not eq then return end
        local flag_idx = eq:call("getOuterArmorFlagIndex(app.ArmorDef.ARMOR_PARTS, app.ArmorDef.SERIES, app.CharacterDef.GENDER)", parts, series, gender)
        local bs = eq:call("get_OuterArmorFlags()")
        local token = temp_flip_single_bit_on(bs, flag_idx)
        st["ha_equip_token"] = token
        st["ha_equip_req"] = { parts = parts, series = series, gender = gender, flag_idx = flag_idx, flipped = (token ~= nil) }
        if token then
            hit_counts.hunter_armor_equip = hit_counts.hunter_armor_equip + 1
        end
    end,
    function(retval)
        local st = thread.get_hook_storage()
        local token = st["ha_equip_token"]
        local req = st["ha_equip_req"]
        st["ha_equip_token"] = nil
        st["ha_equip_req"] = nil

        -- Verify whether native setCurrentOuterArmor applied; if blocked by another check, apply directly to runtime cOuterArmorCurrent
        if req then
            pcall(function()
                local eq = get_current_equip_param()
                local cur_set = eq and eq:call("get_OuterArmorCurrent()") or nil
                local part_obj = cur_set and cur_set:call("getPart(app.ArmorDef.ARMOR_PARTS)", req.parts) or nil
                local after_s = part_obj and part_obj:get_field("Series") or nil
                local after_g = part_obj and part_obj:get_field("Gender") or nil
                log_debug(string.format(
                    "[setCurrentOuterArmor] req=(parts=%d,series=%d,gender=%d) flagIdx=%s flipped=%s -> after=(series=%s,gender=%s)",
                    req.parts, req.series, req.gender, tostring(req.flag_idx), tostring(req.flipped), tostring(after_s), tostring(after_g)
                ))
            end)
        end

        restore_single_bit(token)
        return retval
    end
)

install_hook(
    "app.savedata.cOuterArmorSet",
    "checkUnowned(ace.Bitset, System.Boolean, System.Int32)",
    function(args)
        if config.enabled and config.unlock_hunter_armor and config.prevent_unowned_strip then
            hit_counts.hunter_unowned_skip = hit_counts.hunter_unowned_skip + 1
            return sdk.PreHookResult.SKIP_ORIGINAL
        end
    end,
    function(retval)
        if config.enabled and config.unlock_hunter_armor and config.prevent_unowned_strip then
            return sdk.to_ptr(0)
        end
        return retval
    end
)

install_hook(
    "app.EquipUtil",
    "getOwnedOuterArmorCount(System.Int32)",
    nil,
    function(retval)
        if config.enabled and config.unlock_hunter_armor and build_whitelists() and wl.hunter_armor_count > 0 then
            local cur = to_int32(retval) or 0
            if cur < wl.hunter_armor_count then
                return sdk.to_ptr(wl.hunter_armor_count)
            end
        end
        return retval
    end
)

-- ============================================================================
-- 2. Palico (Otomo) Layered Armor & Weapon
-- ============================================================================

install_hook(
    "app.EquipUtil_Otomo",
    "isHaveOuterArmor(app.OtEquipDef.EQUIP_TYPE, app.OtEquipDef.EQUIP_DATA_ID, System.Int32)",
    function(args)
        local st = thread.get_hook_storage()
        st["oa_allow"] = false
        if not (config.enabled and config.unlock_otomo_outer) then return end
        if not build_whitelists() then return end

        local eq_type = to_int32(args[2])
        local data_id = to_int32(args[3])
        if eq_type and data_id and wl.otomo_armor[eq_type * 10000 + data_id] then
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
        if not build_whitelists() then return end

        local data_id = to_int32(args[2])
        if data_id and wl.otomo_weapon[data_id] then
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
        if not build_whitelists() then return end

        local eq_type = to_int32(args[3])
        local data_id = to_int32(args[4])
        if eq_type and data_id and (wl.otomo_armor[eq_type * 10000 + data_id] or wl.otomo_weapon[data_id]) then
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

-- Non-destructive temporary bit flip around EquipUtil_Otomo.setCurrentOuterArmor
install_hook(
    "app.EquipUtil_Otomo",
    "setCurrentOuterArmor(app.OtEquipDef.EQUIP_TYPE, app.OtEquipDef.EQUIP_DATA_ID)",
    function(args)
        local st = thread.get_hook_storage()
        st["ot_armor_token"] = nil
        if not (config.enabled and config.unlock_otomo_outer) then return end
        if not build_whitelists() then return end

        local eq_type = to_int32(args[2])
        local data_id = to_int32(args[3])
        if not (eq_type and data_id and wl.otomo_armor[eq_type * 10000 + data_id]) then return end

        local eq = get_current_equip_param()
        if not eq then return end
        local flag_idx = eq:call("getOtomoOuterArmorFlagIndex(app.OtEquipDef.EQUIP_TYPE, app.OtEquipDef.EQUIP_DATA_ID)", eq_type, data_id)
        local bs = eq:call("get_OtOuterArmorFlags()")
        local token = temp_flip_single_bit_on(bs, flag_idx)
        st["ot_armor_token"] = token
        if token then
            hit_counts.otomo_equip = hit_counts.otomo_equip + 1
            log_debug(string.format("[Otomo setCurrentOuterArmor] type=%d id=%d flagIdx=%s flipped=true", eq_type, data_id, tostring(flag_idx)))
        end
    end,
    function(retval)
        local st = thread.get_hook_storage()
        restore_single_bit(st["ot_armor_token"])
        st["ot_armor_token"] = nil
        return retval
    end
)

-- Non-destructive temporary bit flip around EquipUtil_Otomo.setCurrentOuterWeapon
install_hook(
    "app.EquipUtil_Otomo",
    "setCurrentOuterWeapon(app.OtEquipDef.EQUIP_DATA_ID)",
    function(args)
        local st = thread.get_hook_storage()
        st["ot_wp_tokens"] = nil
        if not (config.enabled and config.unlock_otomo_outer) then return end
        if not build_whitelists() then return end

        local data_id = to_int32(args[2])
        if not (data_id and wl.otomo_weapon[data_id]) then return end

        local eq = get_current_equip_param()
        if not eq then return end
        local bs = eq:call("get_OtOuterWeaponFlags()")
        if not bs then return end

        local tokens = {}
        -- Try both direct data_id index and getOtomoOuterArmorFlagIndex(WEAPON=0, data_id)
        local t1 = temp_flip_single_bit_on(bs, data_id)
        if t1 then tokens[#tokens + 1] = t1 end
        local ok_i, flag_idx = pcall(function() return eq:call("getOtomoOuterArmorFlagIndex(app.OtEquipDef.EQUIP_TYPE, app.OtEquipDef.EQUIP_DATA_ID)", 0, data_id) end)
        if ok_i and flag_idx and flag_idx ~= data_id then
            local t2 = temp_flip_single_bit_on(bs, flag_idx)
            if t2 then tokens[#tokens + 1] = t2 end
        end
        if #tokens > 0 then
            st["ot_wp_tokens"] = tokens
            hit_counts.otomo_equip = hit_counts.otomo_equip + 1
            log_debug(string.format("[Otomo setCurrentOuterWeapon] id=%d flipped=%d bit(s)", data_id, #tokens))
        end
    end,
    function(retval)
        local st = thread.get_hook_storage()
        restore_flipped_bits(st["ot_wp_tokens"])
        st["ot_wp_tokens"] = nil
        return retval
    end
)

install_hook(
    "app.savedata.cOtOuterArmorSet",
    "checkUnowned(ace.Bitset, System.Boolean, System.Int32)",
    function(args)
        if config.enabled and config.unlock_otomo_outer and config.prevent_unowned_strip then
            hit_counts.otomo_unowned_skip = hit_counts.otomo_unowned_skip + 1
            return sdk.PreHookResult.SKIP_ORIGINAL
        end
    end,
    function(retval)
        if config.enabled and config.unlock_otomo_outer and config.prevent_unowned_strip then
            return sdk.to_ptr(0)
        end
        return retval
    end
)

install_hook(
    "app.EquipUtil_Otomo",
    "getOwnedOtomoOuterArmorCount(System.Int32)",
    nil,
    function(retval)
        if config.enabled and config.unlock_otomo_outer and build_whitelists() and wl.otomo_armor_count > 0 then
            local cur = to_int32(retval) or 0
            if cur < wl.otomo_armor_count then
                return sdk.to_ptr(wl.otomo_armor_count)
            end
        end
        return retval
    end
)

install_hook(
    "app.EquipUtil_Otomo",
    "getOwnedOtomoOuterWeaponCount(System.Int32)",
    nil,
    function(retval)
        if config.enabled and config.unlock_otomo_outer and build_whitelists() and wl.otomo_weapon_count > 0 then
            local cur = to_int32(retval) or 0
            if cur < wl.otomo_weapon_count then
                return sdk.to_ptr(wl.otomo_weapon_count)
            end
        end
        return retval
    end
)

-- ============================================================================
-- 3. Hunter Layered Weapons
-- ============================================================================

install_hook(
    "app.WeaponUtil",
    "getIsHaveOuterWeapon(app.WeaponDef.TYPE, app.WeaponDef.OuterWeaponId)",
    function(args)
        local st = thread.get_hook_storage()
        st["hw_allow"] = false
        if not (config.enabled and config.unlock_hunter_weapon) then return end
        if not build_whitelists() then return end

        local wp_type  = to_int32(args[2])
        local outer_id = to_int32(args[3])
        if wp_type and outer_id and wl.hunter_weapon[wp_type * 10000 + outer_id] then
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

install_hook(
    "app.WeaponUtil",
    "isOpenOuterWeapon(app.EquipDef.WeaponRecipeInfo)",
    nil,
    function(retval)
        if config.enabled and config.unlock_hunter_weapon and not is_retval_true(retval) then
            hit_counts.hunter_weapon_open = hit_counts.hunter_weapon_open + 1
            return sdk.to_ptr(1)
        end
        return retval
    end
)

install_hook(
    "app.WeaponUtil",
    "getIsOpenOuterArtianWeapon(app.savedata.cEquipWork)",
    nil,
    function(retval)
        if config.enabled and config.unlock_hunter_weapon and not is_retval_true(retval) then
            hit_counts.hunter_artian_open = hit_counts.hunter_artian_open + 1
            return sdk.to_ptr(1)
        end
        return retval
    end
)

-- Non-destructive temporary bitset flip around OuterWeaponEquipBoxInfo.setupEquipList
-- & GUI080200EquipBoxController.decide so even direct Bitset checks see all valid weapons
install_hook(
    "app.OuterWeaponEquipBoxInfo",
    "setupEquipList()",
    function(args)
        local st = thread.get_hook_storage()
        st["hw_box_flipped"] = nil
        if not (config.enabled and config.unlock_hunter_weapon) then return end
        local flipped = temp_enable_outer_weapon_bits()
        if flipped and #flipped > 0 then
            st["hw_box_flipped"] = flipped
            hit_counts.hunter_weapon_box = hit_counts.hunter_weapon_box + 1
            log_debug(string.format("[OuterWeapon setupEquipList] temporarily enabled %d valid bits", #flipped))
        end
    end,
    function(retval)
        local st = thread.get_hook_storage()
        restore_flipped_bits(st["hw_box_flipped"])
        st["hw_box_flipped"] = nil
        return retval
    end
)

install_hook(
    "app.GUI080200EquipBoxController",
    "decide(via.gui.Control, via.gui.SelectItem, System.UInt32)",
    function(args)
        local st = thread.get_hook_storage()
        st["hw_dec_flipped"] = nil
        if not (config.enabled and config.unlock_hunter_weapon) then return end
        local flipped = temp_enable_outer_weapon_bits()
        if flipped and #flipped > 0 then
            st["hw_dec_flipped"] = flipped
            log_debug(string.format("[OuterWeapon decide] temporarily enabled %d valid bits", #flipped))
        end
    end,
    function(retval)
        local st = thread.get_hook_storage()
        restore_flipped_bits(st["hw_dec_flipped"])
        st["hw_dec_flipped"] = nil
        return retval
    end
)

-- Build whitelists eagerly on script load/reset
build_whitelists()

--------------------------------------------------------------------------------
-- ImGui UI
--------------------------------------------------------------------------------
local show_diag = false

re.on_draw_ui(function()
    if ui_font then imgui.push_font(ui_font) end

    local title = T(
        "外观装备幻化全解锁 (Unlock All Layered) v" .. VERSION,
        "Unlock All Layered Equipment v" .. VERSION
    )

    if imgui.tree_node(title) then
        build_whitelists()

        local changed = false
        local c0, v0 = imgui.checkbox(
            T("总开关：启用外观装备幻化全解锁（非破坏性，不改存档）", "Master Enable: Unlock All Layered (Non-Destructive)"),
            config.enabled
        )
        if c0 then config.enabled = v0; changed = true end

        if config.enabled then
            local c1, v1 = imgui.checkbox(T("  解锁全部合法猎人防具外观", "  Unlock Hunter Layered Armor"), config.unlock_hunter_armor)
            if c1 then config.unlock_hunter_armor = v1; changed = true end

            local c2, v2 = imgui.checkbox(T("  解锁全部合法随从艾露猫防具与武器外观", "  Unlock Palico Layered Armor & Weapon"), config.unlock_otomo_outer)
            if c2 then config.unlock_otomo_outer = v2; changed = true end

            local c3, v3 = imgui.checkbox(T("  解锁全部合法猎人武器外观", "  Unlock Hunter Layered Weapons"), config.unlock_hunter_weapon)
            if c3 then config.unlock_hunter_weapon = v3; changed = true end

            local c4, v4 = imgui.checkbox(T("  防止切区/读档时自动脱下未制作的外观", "  Prevent Stripping Unowned Layered on Load"), config.prevent_unowned_strip)
            if c4 then config.prevent_unowned_strip = v4; changed = true end

            local c5, v5 = imgui.checkbox(T("  输出调试日志", "  Debug Logging"), config.debug_log)
            if c5 then config.debug_log = v5; changed = true end
        end

        if changed then save_config() end

        imgui.separator()
        if wl.initialized then
            imgui.text(string.format(
                T("合法白名单已加载：猎人防具 %d 件 | 随从防具 %d 件 | 随从武器 %d 件 | 猎人武器 %d 件",
                  "Whitelists: HunterArmor=%d | PalicoArmor=%d | PalicoWeapon=%d | HunterWeapon=%d"),
                wl.hunter_armor_count, wl.otomo_armor_count, wl.otomo_weapon_count, wl.hunter_weapon_count
            ))
        else
            imgui.text(T("合法白名单：等待进入游戏加载...", "Whitelists: Waiting for game..."))
            if wl.last_error then
                imgui.text("Error: " .. wl.last_error)
            end
        end

        imgui.text(T("提示：切换开关后请重新打开营地「装备外观设定」刷新列表。", "Tip: Re-open Appearance Menu in camp after toggling."))

        local _, sd = imgui.checkbox(T("查看 Hook 状态与运行时拦截计数", "Show Hook Status & Runtime Hit Counters"), show_diag)
        show_diag = sd
        if show_diag then
            imgui.text(string.format(
                "  HunterArmor=%d (Flag=%d, Equip=%d, SkipStrip=%d) | Palico=%d/%d (Equip=%d, SkipStrip=%d) | HunterWeapon=%d (Box=%d)",
                hit_counts.hunter_armor, hit_counts.hunter_armor_flag, hit_counts.hunter_armor_equip, hit_counts.hunter_unowned_skip,
                hit_counts.otomo_armor, hit_counts.otomo_weapon, hit_counts.otomo_equip, hit_counts.otomo_unowned_skip,
                hit_counts.hunter_weapon, hit_counts.hunter_weapon_box
            ))
            for k, v in pairs(hook_status) do
                imgui.text("  " .. k .. " => " .. v)
            end
        end

        imgui.tree_pop()
    end

    if ui_font then imgui.pop_font() end
end)

log.info(string.format("[%s] Loaded v%s (use_zh=%s)", MOD_ID, VERSION, tostring(use_zh)))
