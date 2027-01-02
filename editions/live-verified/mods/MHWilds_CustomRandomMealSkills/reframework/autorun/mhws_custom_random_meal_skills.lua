-- MHWilds_CustomRandomMealSkills
-- Keeps the native tent / portable BBQ cooking flow, ingredient consumption,
-- base stat bonuses, and your 2 chosen ingredient skills intact, while letting you
-- choose the 2 bonus random meal skills within the game's legal MealSkillRandomTable.
-- Standalone REFramework Lua script (no external library dependencies).

local MOD_ID = "mhws_custom_random_meal_skills"
local CONFIG_PATH = MOD_ID .. ".json"
local VERSION = "1.0.4"
local PRESET_COUNT = 5

--------------------------------------------------------------------------------
-- Configuration & Presets (5 Presets; Strict Per-Ingredient Legality Always Enforced)
--------------------------------------------------------------------------------
local function make_default_presets()
    local list = {}
    for i = 1, PRESET_COUNT do
        list[i] = { name = string.format("预设 %d (Preset %d)", i, i), slot1 = 0, slot2 = 0 }
    end
    return list
end

local config = {
    enabled = true,
    slot1_skill = 0,         -- 0 = keep vanilla random; otherwise app.MealDef.SKILL enum id
    slot2_skill = 0,         -- 0 = keep vanilla random; otherwise app.MealDef.SKILL enum id
    allow_all_random_tables_in_ui = false, -- Display-only: inspect all MealSkillRandomTable skills; writes ALWAYS enforce current ingredient table!
    ui_lang = "auto",          -- "auto" (English unless verified CJK font), "en", "zh"
    debug_log = false,
    presets = make_default_presets(),
}

local function normalize_presets(raw_presets)
    local out = make_default_presets()
    if type(raw_presets) == "table" then
        for i = 1, math.max(PRESET_COUNT, #raw_presets) do
            local src = raw_presets[i]
            if type(src) == "table" then
                local name = (type(src.name) == "string" and #src.name > 0)
                    and src.name
                    or string.format("预设 %d (Preset %d)", i, i)
                local s1 = (type(src.slot1) == "number") and math.floor(src.slot1) or 0
                local s2 = (type(src.slot2) == "number") and math.floor(src.slot2) or 0
                out[i] = { name = name, slot1 = s1, slot2 = s2 }
            end
        end
    end
    return out
end

local function save_config()
    pcall(json.dump_file, CONFIG_PATH, config)
end

local function load_config()
    local ok, loaded = pcall(json.load_file, CONFIG_PATH)
    if ok and type(loaded) == "table" then
        for k, v in pairs(loaded) do
            if k == "presets" then
                config.presets = normalize_presets(v)
            elseif config[k] ~= nil and type(v) == type(config[k]) then
                if k == "ui_lang" then
                    if v == "auto" or v == "en" or v == "zh" then config[k] = v end
                else
                    config[k] = v
                end
            end
        end
        config.presets = normalize_presets(config.presets)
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

local function unbox_int(v)
    if v == nil then return nil end
    if type(v) == "number" then return v end
    local ok, mv = pcall(function() return v:get_field("m_value") end)
    if ok and type(mv) == "number" then return mv end
    local ok2, v2 = pcall(function() return v:get_field("value__") end)
    if ok2 and type(v2) == "number" then return v2 end
    return tonumber(v)
end

local function safe_to_managed(ptr)
    if ptr == nil then return nil end
    local ok, obj = pcall(sdk.to_managed_object, ptr)
    if ok and obj ~= nil then return obj end
    return nil
end

local M_MsgGet = find_method("via.gui.message", "get(System.Guid)")
local M_MealSkillName = find_method("app.MessageUtil", "getMealSkillName(app.MealDef.SKILL)")

local function is_valid_text(s)
    return type(s) == "string" and #s > 0 and not s:find("#Rejected#", 1, true) and s ~= "---"
end

local function get_guid_text(guid)
    if not guid or not M_MsgGet then return "" end
    local ok, s = pcall(function() return M_MsgGet:call(nil, guid) end)
    return (ok and type(s) == "string") and s or ""
end

local function get_meal_skill_name(skill_id)
    if type(skill_id) ~= "number" or skill_id <= 0 then
        return T("保持原版随机", "Vanilla Random")
    end
    if M_MealSkillName then
        local ok, s = pcall(function()
            local g = M_MealSkillName:call(nil, skill_id)
            return get_guid_text(g)
        end)
        if ok and is_valid_text(s) then return s end
    end
    return string.format("MealSkill_%d", skill_id)
end

local function log_debug(msg)
    if config.debug_log then
        log.info("[" .. MOD_ID .. "] " .. msg)
    end
end

--------------------------------------------------------------------------------
-- Native MealSkillRandomTable Introspection
--------------------------------------------------------------------------------
local meal_db = {
    initialized = false,
    last_error = nil,
    -- All tables: [table_id] = { [skill_enum] = cData_obj }
    by_table = {},
    -- Any legal cData for a skill across cooking tables / all tables
    cooking_table_ids = {},      -- set: [table_id] = true
    any_cooking_cdata = {},      -- [skill_enum] = cData_obj
    any_global_cdata = {},       -- [skill_enum] = cData_obj
    skill_names = {},            -- [skill_enum] = localized string
    skill_descs = {},            -- [skill_enum] = localized description
    skill_tables = {},           -- [skill_enum] = sorted list of table_ids containing it
    cooking_skill_ids = {},      -- sorted list of skill_enums legal in self-cooking tables
    all_skill_ids = {},          -- sorted list of all skill_enums in MealSkillRandomTable
    -- Prebuilt combo lists (1-indexed for imgui.combo)
    ui_cooking_ids = { 0 },
    ui_cooking_labels = {},
    ui_all_ids = { 0 },
    ui_all_labels = {},
    last_labels_zh = nil,
}

local function get_excel_values(ud)
    if not ud then return nil end
    local ok, v = pcall(function() return ud:get_field("_Values") end)
    if ok and v ~= nil then return v end
    local ok2, v2 = pcall(function() return ud._Values end)
    if ok2 and v2 ~= nil then return v2 end
    return nil
end

local function refresh_meal_ui_labels()
    local zh = use_zh_ui()
    if meal_db.last_labels_zh == zh and #meal_db.ui_cooking_labels > 0 then return end
    meal_db.last_labels_zh = zh
    local default_label = T("（保持原版随机）", "(Keep Vanilla Random)")
    meal_db.ui_cooking_ids = { 0 }
    meal_db.ui_cooking_labels = { default_label }
    for _, sk in ipairs(meal_db.cooking_skill_ids) do
        meal_db.ui_cooking_ids[#meal_db.ui_cooking_ids + 1] = sk
        local t1 = meal_db.by_table[1] and meal_db.by_table[1][sk] ~= nil
        local t2 = meal_db.by_table[2] and meal_db.by_table[2][sk] ~= nil
        local tag = ""
        if t1 and not t2 then
            tag = T(" [仅表1]", " [Tbl1]")
        elseif t2 and not t1 then
            tag = T(" [仅表2]", " [Tbl2]")
        end
        meal_db.ui_cooking_labels[#meal_db.ui_cooking_labels + 1] = string.format("%s [%d]%s", meal_db.skill_names[sk] or ("Skill_" .. sk), sk, tag)
    end

    meal_db.ui_all_ids = { 0 }
    meal_db.ui_all_labels = { default_label }
    for _, sk in ipairs(meal_db.all_skill_ids) do
        meal_db.ui_all_ids[#meal_db.ui_all_ids + 1] = sk
        local tag = meal_db.any_cooking_cdata[sk] and "" or T(" [村落/大餐表]", " [Feast Tbl]")
        meal_db.ui_all_labels[#meal_db.ui_all_labels + 1] = string.format("%s [%d]%s", meal_db.skill_names[sk] or ("Skill_" .. sk), sk, tag)
    end
end

local function init_meal_db()
    if meal_db.initialized then return true end
    local ok, err = pcall(function()
        local vdm = sdk.get_managed_singleton("app.VariousDataManager")
        if not vdm then return end
        local setting = vdm:get_field("_Setting")
        if not setting then return end
        local fac = setting:get_field("_FacilitySetting")
        if not fac then return end
        local dining = fac:get_field("_FacilityDiningSetting")
        if not dining then return end

        -- 1. Read MealSkillData descriptions
        local ms_arr = get_excel_values(dining:get_field("_MealSkill"))
        if ms_arr then
            for i = 0, ms_arr:get_size() - 1 do
                local d = ms_arr:get_element(i)
                if d then
                    local ok_s, sk = pcall(function() return d:call("get_MealSkill()") end)
                    if ok_s and type(sk) == "number" and sk > 0 then
                        local ok_e, ex = pcall(function() return d:call("get_Explain()") end)
                        if ok_e and ex then
                            local desc = get_guid_text(ex)
                            if is_valid_text(desc) then
                                meal_db.skill_descs[sk] = desc
                            end
                        end
                    end
                end
            end
        end

        -- 2. Discover which RANDOM_SKILL_TBL_Fixed table IDs are referenced by self-cooking (MealData & FoodData)
        local function scan_random_tables(excel_ud, label)
            local arr = get_excel_values(excel_ud)
            if not arr then return end
            for i = 0, arr:get_size() - 1 do
                local d = arr:get_element(i)
                if d then
                    local rts = d:get_field("_RandomTable")
                    if rts then
                        for j = 0, rts:get_size() - 1 do
                            local tid = unbox_int(rts:get_element(j))
                            if type(tid) == "number" and tid > 0 then
                                meal_db.cooking_table_ids[tid] = true
                            end
                        end
                    end
                end
            end
        end

        scan_random_tables(dining:get_field("_MealData"), "MealData")
        scan_random_tables(dining:get_field("_FoodData"), "FoodData")

        -- Fallback: if cooking_table_ids ended up empty for any reason, default to TBL0 (1)
        local cook_tbl_list = {}
        for tid in pairs(meal_db.cooking_table_ids) do
            cook_tbl_list[#cook_tbl_list + 1] = tid
        end
        table.sort(cook_tbl_list)
        if #cook_tbl_list == 0 then
            meal_db.cooking_table_ids[1] = true
            cook_tbl_list = { 1 }
        end

        -- 3. Read all rows from MealSkillRandomTable
        local arr = get_excel_values(dining:get_field("_MealSkillRandomTable"))
        if not arr then
            meal_db.last_error = "_MealSkillRandomTable._Values missing"
            return
        end

        local cnt = arr:get_size()
        local skill_tbl_sets = {}

        for i = 0, cnt - 1 do
            local d = arr:get_element(i)
            if d then
                local tid = unbox_int(d:get_field("_RandomTable"))
                local ok_sk, sk = pcall(function() return d:call("get_MealSkill()") end)
                sk = ok_sk and unbox_int(sk) or nil
                if type(tid) == "number" and tid > 0 and type(sk) == "number" and sk > 0 then
                    local name = get_meal_skill_name(sk)
                    meal_db.skill_names[sk] = name

                    meal_db.by_table[tid] = meal_db.by_table[tid] or {}
                    if not meal_db.by_table[tid][sk] then
                        meal_db.by_table[tid][sk] = d
                    end

                    skill_tbl_sets[sk] = skill_tbl_sets[sk] or {}
                    skill_tbl_sets[sk][tid] = true

                    if not meal_db.any_global_cdata[sk] then
                        meal_db.any_global_cdata[sk] = d
                    end
                    if meal_db.cooking_table_ids[tid] and not meal_db.any_cooking_cdata[sk] then
                        meal_db.any_cooking_cdata[sk] = d
                    end
                end
            end
        end

        -- Build sorted lists & UI combo entries
        for sk, tset in pairs(skill_tbl_sets) do
            local tlist = {}
            for tid in pairs(tset) do tlist[#tlist + 1] = tid end
            table.sort(tlist)
            meal_db.skill_tables[sk] = tlist
            meal_db.all_skill_ids[#meal_db.all_skill_ids + 1] = sk
            if meal_db.any_cooking_cdata[sk] then
                meal_db.cooking_skill_ids[#meal_db.cooking_skill_ids + 1] = sk
            end
        end

        table.sort(meal_db.cooking_skill_ids)
        table.sort(meal_db.all_skill_ids)

        refresh_meal_ui_labels()

        meal_db.initialized = true
        meal_db.last_error = nil

        local cook_strs = {}
        for _, tid in ipairs(cook_tbl_list) do cook_strs[#cook_strs + 1] = tostring(tid) end
        log.info(string.format(
            "[%s] Loaded MealSkillRandomTable: %d rows | self-cooking table IDs=[%s] (%d skills) | all tables (%d skills)",
            MOD_ID, cnt, table.concat(cook_strs, ","), #meal_db.cooking_skill_ids, #meal_db.all_skill_ids
        ))
    end)
    if not ok then
        meal_db.last_error = tostring(err)
    end
    return meal_db.initialized
end

--------------------------------------------------------------------------------
-- Active Meal Effect Conflict Checking & Hook Logic
--------------------------------------------------------------------------------
local hook_status = {}
local recent_rolls = {}
local MAX_ROLL_LOGS = 20

-- Per-cMealEffect cooking session tracking: [addr] = { slots_done = 0, used_choices = { [1]=bool, [2]=bool }, is_custom_cook = bool }
local meal_sessions = {}

local function push_roll_log(entry)
    table.insert(recent_rolls, 1, entry)
    if #recent_rolls > MAX_ROLL_LOGS then
        table.remove(recent_rolls)
    end
end

local function trim_sessions_if_needed()
    local n = 0
    for _ in pairs(meal_sessions) do n = n + 1 end
    if n > 128 then meal_sessions = {} end
end

local function meal_has_skill(meal_effect, skill_id)
    if not meal_effect or type(skill_id) ~= "number" or skill_id <= 0 then return false end
    -- Check _SkillFlag bitset first
    local ok_f, has_f = pcall(function()
        local sf = meal_effect:call("get_SkillFlag()")
        if sf then
            return sf:call("isOn(System.Int32)", skill_id)
        end
        return false
    end)
    if ok_f and has_f then return true end

    -- Fallback: scan _SkillEnum array
    local ok_e, has_e = pcall(function()
        local arr = meal_effect:get_field("_SkillEnum")
        if not arr then return false end
        for i = 0, arr:get_size() - 1 do
            if unbox_int(arr:get_element(i)) == skill_id then
                return true
            end
        end
        return false
    end)
    return ok_e and has_e or false
end

-- Same-family Small/Large meal skill mutex pairs (Defense 1/2, Body 3/4, Evade 5/6, Guts 7/8, Uneven 9/10)
local SKILL_MUTEX_PAIR = {
    [1] = 2, [2] = 1,
    [3] = 4, [4] = 3,
    [5] = 6, [6] = 5,
    [7] = 8, [8] = 7,
    [9] = 10, [10] = 9,
}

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

-- Per-thread active addRandomTableParam stack (safe across nested hooks; REF isolates hook storage per hook!)
local active_rand_table_stack = {}

local function push_rand_table(meal_addr, tbl_fixed)
    local tid = get_thread_key()
    local stack = active_rand_table_stack[tid]
    if not stack then
        stack = {}
        active_rand_table_stack[tid] = stack
    end
    stack[#stack + 1] = { meal_addr = meal_addr, tbl_fixed = tbl_fixed }
    return tid
end

local function pop_rand_table(tid)
    local stack = active_rand_table_stack[tid]
    if not stack then return end
    stack[#stack] = nil
    if #stack == 0 then
        active_rand_table_stack[tid] = nil
    end
end

local function peek_rand_table(meal_addr)
    local tid = get_thread_key()
    local stack = active_rand_table_stack[tid]
    if not stack or #stack == 0 then return nil end
    local top = stack[#stack]
    if top and top.meal_addr == meal_addr then
        return top.tbl_fixed
    end
    return nil
end

local function meal_has_skill_or_mutex(meal_effect, skill_id)
    if meal_has_skill(meal_effect, skill_id) then return true end
    local pair = SKILL_MUTEX_PAIR[skill_id]
    if pair and meal_has_skill(meal_effect, pair) then return true end
    return false
end

-- Strict legality lookup (P2-4):
-- ALWAYS requires tbl_fixed to be a verified self-cooking table AND skill_id to exist
-- inside meal_db.by_table[tbl_fixed]. No UI checkbox or manual JSON edit can ever inject
-- cross-table or village-feast-exclusive skills into self-cooking!
local function find_legal_cdata(tbl_fixed, skill_id)
    if type(skill_id) ~= "number" or skill_id <= 0 then return nil, "vanilla" end
    if type(tbl_fixed) ~= "number" or not meal_db.cooking_table_ids[tbl_fixed] then
        return nil, "illegal_table"
    end
    local tmap = meal_db.by_table[tbl_fixed]
    if tmap and tmap[skill_id] then
        return tmap[skill_id], "exact_table"
    end
    if meal_db.any_cooking_cdata[skill_id] then
        return nil, "not_in_current_ingredient_table"
    end
    if meal_db.any_global_cdata[skill_id] then
        return nil, "feast_only_forbidden_in_cooking"
    end
    return nil, "unknown_skill"
end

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

-- Track start of self-cooking meal construction (MealData = Portable BBQ / Tent)
install_hook(
    "app.cMealEffect",
    "copyFrom(app.user_data.MealData.cData, System.Boolean)",
    function(args)
        local me = safe_to_managed(args[2])
        if not me then return end
        trim_sessions_if_needed()
        meal_sessions[me:get_address()] = {
            slots_done = 0,
            used_choices = {},
            is_custom_cook = true,
        }
        log_debug(string.format("[copyFrom MealData] started custom cook session for cMealEffect 0x%X", me:get_address()))
    end,
    nil
)

-- Mark village / lobby meals as non-custom-cook so we do NOT interfere with NPC village feasts
install_hook(
    "app.cMealEffect",
    "copyFrom(app.user_data.MealDataLifeArea.cData, System.Boolean)",
    function(args)
        local me = safe_to_managed(args[2])
        if not me then return end
        meal_sessions[me:get_address()] = {
            slots_done = 0,
            used_choices = {},
            is_custom_cook = false,
        }
    end,
    nil
)

install_hook(
    "app.cMealEffect",
    "copyFrom(app.user_data.MealDataLobby.cData, System.Boolean)",
    function(args)
        local me = safe_to_managed(args[2])
        if not me then return end
        meal_sessions[me:get_address()] = {
            slots_done = 0,
            used_choices = {},
            is_custom_cook = false,
        }
    end,
    nil
)

install_hook(
    "app.cMealEffect",
    "copyFrom(app.net_packet.cPlMealEffect)",
    function(args)
        local me = safe_to_managed(args[2])
        if not me then return end
        meal_sessions[me:get_address()] = {
            slots_done = 0,
            used_choices = {},
            is_custom_cook = false,
        }
    end,
    nil
)

-- Capture exact RANDOM_SKILL_TBL_Fixed table ID on addRandomTableParam using a per-thread stack.
-- NOTE (P2-5): NEVER increment slots_done here and NEVER pass cross-hook state via thread.get_hook_storage(),
-- because REFramework allocates a separate hook storage table for each nested hook call.
install_hook(
    "app.cMealEffect",
    "addRandomTableParam(app.MealDef.RANDOM_SKILL_TBL_Fixed)",
    function(args)
        local st = thread.get_hook_storage()
        if st then st["rt_tid"] = nil end
        local me = safe_to_managed(args[2])
        local tbl_fixed = to_int32(args[3])
        if not me or not tbl_fixed then return end

        local addr = me:get_address()
        local sess = meal_sessions[addr]
        if not sess or not sess.is_custom_cook then
            return -- Unknown source or non-self-cook meal: do NOT default to custom cook!
        end
        local tid = push_rand_table(addr, tbl_fixed)
        if st then st["rt_tid"] = tid end
        log_debug(string.format("[addRandomTableParam] pushed tbl_fixed=%d for cMealEffect 0x%X", tbl_fixed, addr))
    end,
    function(retval)
        local st = thread.get_hook_storage()
        local tid = st and st["rt_tid"] or nil
        if st then st["rt_tid"] = nil end
        if tid then
            pop_rand_table(tid)
        end
        return retval
    end
)

-- Intercept addRandomData(MealSkillRandomTable.cData) and replace args[3] cleanly with native cData.
-- Counts slots_done STRICTLY ONCE here whether addRandomTableParam was inlined or nested.
install_hook(
    "app.cMealEffect",
    "addRandomData(app.user_data.MealSkillRandomTable.cData)",
    function(args)
        if not config.enabled then return end
        if not init_meal_db() then return end

        local me = safe_to_managed(args[2])
        local orig_cdata = safe_to_managed(args[3])
        if not me then return end

        local addr = me:get_address()
        local sess = meal_sessions[addr]
        if not sess or not sess.is_custom_cook then
            return -- Unknown source or village/lobby/net meal: keep vanilla untouched!
        end

        local tbl_fixed = peek_rand_table(addr)
        if not tbl_fixed and orig_cdata then
            tbl_fixed = unbox_int(orig_cdata:get_field("_RandomTable"))
        end

        sess.slots_done = (sess.slots_done or 0) + 1
        local slot_idx = sess.slots_done

        local orig_skill = 0
        if orig_cdata then
            local ok_s, sk = pcall(function() return orig_cdata:call("get_MealSkill()") end)
            if ok_s then orig_skill = unbox_int(sk) or 0 end
        end

        -- Pick desired skill for this slot (smart order: if one chosen skill is exclusive to this table
        -- and the other works in both cooking tables, assign the table-exclusive skill first so both succeed legally!)
        local desired_slots = {}
        if slot_idx == 1 then
            local s1 = config.slot1_skill or 0
            local s2 = config.slot2_skill or 0
            local s1_here = s1 > 0 and meal_db.by_table[tbl_fixed] and meal_db.by_table[tbl_fixed][s1] ~= nil
            local s2_here = s2 > 0 and meal_db.by_table[tbl_fixed] and meal_db.by_table[tbl_fixed][s2] ~= nil
            local other_tbl = (tbl_fixed == 1) and 2 or 1
            local s1_other = s1 > 0 and meal_db.by_table[other_tbl] and meal_db.by_table[other_tbl][s1] ~= nil
            local s2_other = s2 > 0 and meal_db.by_table[other_tbl] and meal_db.by_table[other_tbl][s2] ~= nil
            if s2_here and not s2_other and s1_here and s1_other then
                desired_slots = { { idx = 2, skill = s2 }, { idx = 1, skill = s1 } }
            else
                desired_slots = { { idx = 1, skill = s1 }, { idx = 2, skill = s2 } }
            end
        elseif slot_idx == 2 then
            desired_slots = { { idx = 2, skill = config.slot2_skill }, { idx = 1, skill = config.slot1_skill } }
        else
            return
        end

        local chosen_cdata = nil
        local chosen_skill = nil
        local chosen_slot_ref = nil
        local reason = "vanilla"

        for order_i, item in ipairs(desired_slots) do
            local want = item.skill or 0
            local already_used = sess and sess.used_choices[item.idx]
            if want > 0 and not already_used then
                if meal_has_skill_or_mutex(me, want) then
                    if order_i == 1 then reason = "conflict_already_active_or_mutex" end
                else
                    local cdata, rsn = find_legal_cdata(tbl_fixed, want)
                    if cdata then
                        chosen_cdata = cdata
                        chosen_skill = want
                        chosen_slot_ref = item.idx
                        reason = rsn
                        break
                    else
                        if order_i == 1 then reason = rsn end
                    end
                end
            elseif order_i == 1 and want == 0 then
                -- Player explicitly asked for vanilla random on this slot
                reason = "vanilla"
                break
            end
        end

        if chosen_cdata and chosen_skill then
            args[3] = sdk.to_ptr(chosen_cdata)
            if sess and chosen_slot_ref then
                sess.used_choices[chosen_slot_ref] = true
            end
            log_debug(string.format(
                "[addRandomData] Slot %d (tbl=%s): %s(%d) -> %s(%d) [%s]",
                slot_idx, tostring(tbl_fixed),
                get_meal_skill_name(orig_skill), orig_skill,
                get_meal_skill_name(chosen_skill), chosen_skill,
                reason
            ))
            push_roll_log({
                time = os.date("%H:%M:%S"),
                slot = slot_idx,
                tbl = tbl_fixed or -1,
                orig_name = get_meal_skill_name(orig_skill),
                final_name = get_meal_skill_name(chosen_skill),
                status = "REPLACED (" .. reason .. ")",
            })
        else
            log_debug(string.format(
                "[addRandomData] Slot %d (tbl=%s): kept vanilla %s(%d) [reason=%s]",
                slot_idx, tostring(tbl_fixed),
                get_meal_skill_name(orig_skill), orig_skill,
                reason
            ))
            push_roll_log({
                time = os.date("%H:%M:%S"),
                slot = slot_idx,
                tbl = tbl_fixed or -1,
                orig_name = get_meal_skill_name(orig_skill),
                final_name = get_meal_skill_name(orig_skill),
                status = "VANILLA (" .. reason .. ")",
            })
        end
    end,
    nil
)

-- Initialize DB eagerly
init_meal_db()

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

local function find_combo_index(id_list, skill_id)
    for idx, val in ipairs(id_list) do
        if val == skill_id then return idx end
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
        "自选烹饪随机猫饭技能 (Custom Random Meal Skills) v" .. VERSION,
        "Custom Random Meal Skills v" .. VERSION
    )

    if imgui.tree_node(title) then
        init_meal_db()

        local changed = false
        local c0, v0 = imgui.checkbox(
            T("启用：自己做饭时指定 2 个随机猫饭技能（合法范围）", "Enable: Choose 2 Bonus Random Meal Skills When Cooking"),
            config.enabled
        )
        if c0 then config.enabled = v0; changed = true end

        if not meal_db.initialized then
            imgui.text(T("餐食数据表：等待进入游戏加载...", "Meal tables: Waiting for game..."))
            if meal_db.last_error then imgui.text("Error: " .. meal_db.last_error) end
        else
            refresh_meal_ui_labels()
            local id_list = config.allow_all_random_tables_in_ui and meal_db.ui_all_ids or meal_db.ui_cooking_ids
            local labels  = config.allow_all_random_tables_in_ui and meal_db.ui_all_labels or meal_db.ui_cooking_labels

            imgui.separator()
            imgui.text(T("选择做饭后额外获得的 2 个随机技能（正常进烤肉/帐篷选 3 个食材做饭即生效）：",
                         "Pick the 2 bonus random meal skills (cook normally via BBQ/Tent to apply):"))

            -- Slot 1 Combo
            local idx1 = find_combo_index(id_list, config.slot1_skill)
            local ch1, new_idx1 = imgui.combo(T("随机技能槽位 1##slot1", "Random Skill Slot 1##slot1"), idx1, labels)
            if ch1 and id_list[new_idx1] ~= nil then
                config.slot1_skill = id_list[new_idx1]
                changed = true
            end
            if config.slot1_skill > 0 and meal_db.skill_descs[config.slot1_skill] then
                imgui.text("  " .. meal_db.skill_descs[config.slot1_skill])
            end
            if config.slot1_skill > 0 and not meal_db.any_cooking_cdata[config.slot1_skill] then
                imgui.text_colored(
                    T("  提示：该技能不属于自炊随机池（村落/大餐专属），实际做饭时将被严格校验拦截并回退原版随机。",
                      "  Note: Feast-only skill (not in self-cooking tables); blocked by strict validation and falls back to vanilla."),
                    0xFF44AAFF
                )
            end

            -- Slot 2 Combo
            local idx2 = find_combo_index(id_list, config.slot2_skill)
            local ch2, new_idx2 = imgui.combo(T("随机技能槽位 2##slot2", "Random Skill Slot 2##slot2"), idx2, labels)
            if ch2 and id_list[new_idx2] ~= nil then
                config.slot2_skill = id_list[new_idx2]
                changed = true
            end
            if config.slot2_skill > 0 and meal_db.skill_descs[config.slot2_skill] then
                imgui.text("  " .. meal_db.skill_descs[config.slot2_skill])
            end
            if config.slot2_skill > 0 and not meal_db.any_cooking_cdata[config.slot2_skill] then
                imgui.text_colored(
                    T("  提示：该技能不属于自炊随机池（村落/大餐专属），实际做饭时将被严格校验拦截并回退原版随机。",
                      "  Note: Feast-only skill (not in self-cooking tables); blocked by strict validation and falls back to vanilla."),
                    0xFF44AAFF
                )
            end

            -- Duplicate warning
            if config.slot1_skill > 0 and config.slot1_skill == config.slot2_skill then
                imgui.text_colored(
                    T("警告：槽位 1 和槽位 2 选了相同技能！游戏不允许重复技能，槽位 2 将自动回退原版随机。",
                      "Warning: Slot 1 and Slot 2 are identical! Slot 2 will fall back to vanilla random."),
                    0xFF44AAFF
                )
            end

            imgui.separator()
            -- Presets
            if imgui.tree_node(T("常用组合预设 (保存 / 一键切换)", "Skill Presets (Save / Load)")) then
                for i, preset in ipairs(config.presets) do
                    local s1_name = get_meal_skill_name(preset.slot1)
                    local s2_name = get_meal_skill_name(preset.slot2)
                    imgui.text(string.format("%s: %s + %s", preset.name, s1_name, s2_name))
                    if imgui.button(T("应用##apply_" .. i, "Apply##apply_" .. i)) then
                        config.slot1_skill = preset.slot1 or 0
                        config.slot2_skill = preset.slot2 or 0
                        changed = true
                    end
                    imgui.same_line()
                    if imgui.button(T("覆盖保存当前选择##save_" .. i, "Save Current##save_" .. i)) then
                        preset.slot1 = config.slot1_skill
                        preset.slot2 = config.slot2_skill
                        changed = true
                    end
                end
                imgui.tree_pop()
            end

            imgui.separator()
            imgui.text(T(
                "合法校验：始终强制按当前食材对应随机表校验（村落/大餐专属与跨表技能不会写入）",
                "Legality Guard: Always strictly enforced per current ingredient table (feast/cross-table writes blocked)"
            ))

            local c_all, v_all = imgui.checkbox(
                T("仅展示：在下拉列表中查看全部随机表技能（含村落大餐池，不可写入自炊）",
                  "Display Only: Inspect all MealSkillRandomTable skills (feast skills still blocked on cook)"),
                config.allow_all_random_tables_in_ui
            )
            if c_all then config.allow_all_random_tables_in_ui = v_all; changed = true end

            local c_dbg, v_dbg = imgui.checkbox(T("输出调试日志", "Debug Logging"), config.debug_log)
            if c_dbg then config.debug_log = v_dbg; changed = true end

            local cl, li = imgui.combo(
                T("界面语言 / UI Language", "UI Language"),
                lang_to_idx(config.ui_lang),
                LANG_ITEMS
            )
            if cl and LANG_VALUES[li] then config.ui_lang = LANG_VALUES[li]; changed = true end

            -- Recent cooking roll logs
            if imgui.tree_node(T("最近烹饪替换记录 (" .. tostring(#recent_rolls) .. ")", "Recent Cooking Rolls (" .. tostring(#recent_rolls) .. ")")) then
                if #recent_rolls == 0 then
                    imgui.text(T("  （暂无记录：请去便携烤肉架或帐篷自己做一次饭）", "  (No records yet: cook a meal via BBQ/Tent)"))
                else
                    for _, r in ipairs(recent_rolls) do
                        imgui.text(string.format(
                            "  [%s] 槽位%d (表%d): %s -> %s [%s]",
                            r.time, r.slot, r.tbl, r.orig_name, r.final_name, r.status
                        ))
                    end
                end
                imgui.tree_pop()
            end

            local _, sd = imgui.checkbox(T("查看随机表信息与 Hook 状态", "Show Table Info & Hook Status"), show_diag)
            show_diag = sd
            if show_diag then
                imgui.text(string.format(
                    T("  自烹饪合法池：%d 项 | 全随机表池：%d 项 | CJKFont=%s (%s)", "  Self-cook pool: %d | All random tables: %d | CJKFont=%s (%s)"),
                    #meal_db.cooking_skill_ids, #meal_db.all_skill_ids, tostring(cjk_font_ready), tostring(loaded_font_name or "none")
                ))
                for k, v in pairs(hook_status) do
                    imgui.text("  " .. k .. " => " .. v)
                end
            end
        end

        if changed then save_config() end
        imgui.tree_pop()
    end

    if pushed then pcall(imgui.pop_font) end
end)

log.info(string.format("[%s] Loaded v%s (lang=%s)", MOD_ID, VERSION, config.ui_lang))
