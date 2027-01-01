-- Hunter layered armor. Target: MH Wilds 1.043.00.0 / Steam 26623353 / TDB 81.
-- All installed hooks call the original. No changes to recipes, ownership, DLC or save flags.
local NAME = "MHWilds_UnlockAllLayeredArmor"
local VERSION, KEY, CFG = "0.1.3", "__" .. NAME, NAME .. ".json"
if _G[KEY] or _G[KEY .. "_probe"] then return end

local types, methods, fields, enum = {}, {}, {}, {}
local enabled, config, started, fault = true, {}, false, nil
local frame, epoch, stacks, guard = 0, 0, {}, {}
local index, lastFrame, font, saveError = nil, -1, nil, false
local nextFontTry, lockedConfig = 0, false
local function newStats()
    return {calls=0, queries=0, menu=0, preview=0, equip=0, native=0, load=0, check=0, wear=0}
end
local stats, progress, posted = newStats(), "waiting", nil
local warns, pending, wearWarning, lastSlot = {}, nil, nil, nil

local function safe(fn, ...)
    if not fn then return nil end
    local ok, value = pcall(fn, ...)
    if ok then return value end
    return nil
end

local function invoke(o, key, ...)
    return o[key](o, ...)
end

local function call(o, key, ...)
    if o == nil then return nil end
    return safe(invoke, o, key, ...)
end

local function report(msg)
    local line = "[" .. NAME .. "] " .. msg
    if not (log and log.info and pcall(log.info, line)) then pcall(print, line) end
end

local function warnOnce(tag)
    if not warns[tag] then
        warns[tag] = true
        report(tag)
    end
end

local function invalidate()
    index, lastFrame, stacks = nil, -1, {}
    epoch = epoch + 1
end

local function save()
    if lockedConfig or (not saveError and config.enabled == enabled) then return end
    config.enabled = enabled
    saveError = safe(json and json.dump_file, CFG, config) ~= true
    if saveError then warnOnce("Cannot save " .. CFG) end
end

local function loadSettings()
    -- REF's json.load_file logs a parse error for a nonexistent file. fs.read returns "".
    local raw = safe(fs and fs.read, CFG)
    if raw == "" then
        -- REF uses a case-sensitive regex. Windows can open the same file under a different case.
        local pattern = (NAME .. "[.]json"):gsub("%a", function(c) return "[" .. c:lower() .. c:upper() .. "]" end)
        local files = safe(fs.glob, pattern)
        if type(files) == "table" and not next(files) then return true end
    end
    if type(raw) == "string" then
        raw = raw:gsub("^\239\187\191", "")
        if raw:match("^%s*{") then
            local obj = safe(json and json.load_string, raw)
            if type(obj) == "table" and type(obj.enabled) == "boolean" then
                config = obj
                enabled = obj.enabled
                return false
            end
        end
    end
    lockedConfig, enabled = true, false
    warnOnce("Unreadable configuration retained. Session settings only.")
    return false
end

local function i32(n)
    if math.type(n) ~= "integer" then return nil end
    n = n & 0xffffffff
    if n >= 0x80000000 then return n - 0x100000000 end
    return n
end

local function integer(raw)
    if raw == nil then return nil end
    return i32(safe(sdk.to_int64, raw))
end

local function typeName(td)
    return call(td, "get_full_name")
end

local function resolve(name)
    if not types[name] then
        local td = safe(sdk.find_type_definition, name)
        assert(td and typeName(td) == name, "type " .. name)
        types[name] = td
    end
    return types[name]
end

local function matches(obj, name)
    local expected = types[name]
    if obj == nil or not expected then return false end
    local actual = call(obj, "get_type_definition")
    return actual ~= nil and (actual == expected or call(actual, "is_a", expected) == true)
end

local function address(obj)
    local n = call(obj, "get_address")
    if math.type(n) == "integer" and n ~= 0 then return n end
    return nil
end

local function bindField(key, owner, name, kind, static)
    local f = call(resolve(owner), "get_field", name)
    assert(f and call(f, "get_name") == name and call(f, "is_static") == (static == true)
        and typeName(call(f, "get_declaring_type")) == owner
        and typeName(call(f, "get_type")) == kind, "field " .. owner .. "." .. name)
    fields[key] = {field=f, owner=owner}
end

local function read(obj, key)
    local f = fields[key]
    if f and matches(obj, f.owner) then return call(f.field, "get_data", obj) end
    return nil
end

local function literal(owner, name, kind)
    local f = call(resolve(owner), "get_field", name)
    assert(f and call(f, "get_name") == name and call(f, "is_static") == true
        and call(f, "is_literal") == true and typeName(call(f, "get_type")) == (kind or owner)
        and typeName(call(f, "get_declaring_type")) == owner, "literal " .. owner .. "." .. name)
    return assert(i32(call(f, "get_data", nil)), "enum " .. owner .. "." .. name)
end

local function functionAddress(m)
    local p = call(m, "get_function")
    if p == nil then return nil end
    local n = safe(sdk.to_int64, p)
    if math.type(n) == "integer" and n ~= 0 then return n end
    return nil
end

local function bind(key, owner, name, result, static, params, hook)
    local proto = name .. "(" .. table.concat(params, ", ") .. ")"
    local td = resolve(owner)
    local m = call(td, "get_method", proto)
    local addr = functionAddress(m)
    local actual = call(m, "get_param_types")
    assert(m and addr and call(m, "get_name") == name and call(m, "is_static") == static
        and typeName(call(m, "get_declaring_type")) == owner
        and typeName(call(m, "get_return_type")) == result
        and call(m, "get_num_params") == #params and actual and #actual == #params,
        "method " .. owner .. "." .. proto)
    for i, want in ipairs(params) do
        assert(typeName(actual[i]) == want, "parameter " .. proto)
    end
    if hook then
        local list = assert(call(td, "get_methods"), "methods " .. owner)
        local count = 0
        for i = 1, #list do
            if functionAddress(list[i]) == addr then count = count + 1 end
        end
        assert(count == 1, "stub or shared entry " .. proto)
        for _, other in pairs(methods) do
            assert(other.addr ~= addr, "aliased hook " .. proto)
        end
    end
    methods[key] = {method=m, owner=owner, static=static, addr=addr}
end

local function method(obj, key, ...)
    local def = methods[key]
    if def and (def.static or matches(obj, def.owner)) then
        return call(def.method, "call", obj, ...)
    end
    return nil
end

local INT, UINT, BOOL, VOID = "System.Int32", "System.UInt32", "System.Boolean", "System.Void"
local SERIES, PARTS, GENDER = "app.ArmorDef.SERIES", "app.ArmorDef.ARMOR_PARTS", "app.CharacterDef.GENDER"
local ROW, MODEL = "app.user_data.OuterArmorData.cData", "app.user_data.ArmorSeriesData.cData"
local VDM, GUI, SAVE = "app.VariousDataManager", "app.GUIManager", "app.SaveDataManager"
local SETTINGS, EQUIP = "app.user_data.VariousDataManagerSetting", "app.user_data.EquipDataSetting"
local DLC, LINKS = "app.cGUISystemModuleDlc", "app.user_data.DlcLinkDataOuterArmor.cData"
local DLC_TYPE, DLC_STATE = "app.DLC_ITEM_TYPE", "app.DLC_ITEM_STATE"
local DLC_MAP = "System.Collections.Generic.Dictionary`2<System.Int32,app.dlc.DlcProductId.ID[]>"
local SHEET = "ace.user_data.ExcelUserData"
local SLOT, SET = "app.savedata.cOuterArmorParam", "app.savedata.cOuterArmorSet"
local LIST, OVERVIEW = "app.GUI080200HunterOuterEquipList", "app.GUI080200HunterOverview"
local UTIL, ENTRY = "app.EquipUtil", "app.cGUIArmorSeriesListParts.ListDispInfo"
local STYLE = "app.ArmorDef.MODEL_VARIETY"
local PANEL = "via.gui.Panel"

-- Only the concrete hunter list, overview and the per-piece load check may ask for virtual ownership.
local hooks = {
    {"menu", OVERVIEW, "setupDisplayCore", VOID, false, {}},
    {"refresh", OVERVIEW, "updateValuesCore", VOID, false, {}},
    {"build", LIST, "setupArmorSeriesCore", VOID, false, {}},
    {"visible", LIST, "isVisibleItem", BOOL, false, {ENTRY, PARTS}},
    {"icon", LIST, "iconAddSetting", VOID, false, {ENTRY, "via.gui.SelectItem", PANEL, PANEL, PANEL, PANEL, PANEL}},
    {"cursor", LIST, "getFirstHitEquip", INT, false, {}},
    {"preview", LIST, "updatePreview", VOID, false, {}},
    {"decide", LIST, "decide", VOID, false, {INT}},
    {"load", SET, "checkUnowned", BOOL, false, {"ace.Bitset", BOOL, INT}},
    {"owned", UTIL, "isHaveOuterArmor", BOOL, true, {SERIES, PARTS, GENDER, INT}},
    {"count", UTIL, "getOwnedOuterArmorCount", UINT, true, {INT}},
    {"wear", UTIL, "setCurrentOuterArmor", VOID, true, {PARTS, SERIES, GENDER}},
}

local function prepare()
    -- Join by literal name. Fixed values in the data are sparse and can be negative.
    enum.none, enum.clear, enum.max = literal(SERIES, "NONE"), literal(SERIES, "ID_000"), literal(SERIES, "MAX")
    assert(enum.none == 0 and enum.clear == 1 and enum.max == 241, "series revision")
    enum.fixed, enum.parts = {}, {}
    local all = assert(call(resolve(SERIES), "get_fields"), "series fields")
    local count = 0
    for i = 1, #all do
        local name = call(all[i], "get_name")
        if name and name:match("^ID_%d+$") then
            local id, fixed = literal(SERIES, name), literal(SERIES .. "_Fixed", name)
            assert(id > 0 and id < enum.max and not enum.fixed[fixed], "series mapping")
            enum.fixed[fixed] = id
            count = count + 1
        end
    end
    assert(count == enum.max - 1, "incomplete series mapping")
    enum.slots = literal(SET, "OUTER_ARMOR_SLOTS", UINT)
    enum.users = literal(SAVE, "MAX_USER_SAVEDATA", UINT)
    assert(enum.slots == 5 and enum.users == 3, "save layout")
    for i, name in ipairs({"HELM", "BODY", "ARM", "WAIST", "LEG"}) do
        local part = literal(PARTS, name)
        assert(part == i - 1, "part enum")
        enum.parts[literal(PARTS .. "_Fixed", name)] = part
    end
    enum.male, enum.female = literal(GENDER, "MALE"), literal(GENDER, "FEMALE")
    enum.both = literal(STYLE .. "_Fixed", "BOTH")
    enum.onlyM = literal(STYLE .. "_Fixed", "ONLY02")
    enum.onlyF = literal(STYLE .. "_Fixed", "ONLY03")
    enum.armor, enum.regular = literal(DLC_TYPE, "OUTER_ARMOR"), literal(DLC_STATE, "INVALID")
    assert(enum.male == 0 and enum.female == 1 and enum.armor == 4 and enum.regular == -1
        and enum.both == 0 and enum.onlyM == 1 and enum.onlyF == 2, "style or DLC enum")

    for _, owner in ipairs({VDM, GUI, SAVE}) do
        local td = resolve(owner)
        for _ = 1, 4 do
            td = call(td, "get_parent_type")
            local parent = typeName(td)
            if not parent then break end
            local result = parent:match("^ace%.GAElement`1<(.+)>$")
            if result and (result == owner or result == "ace.GUIManagerBase" or result == "ace.SaveDataManagerBase") then
                types[parent] = td
                pcall(bind, owner, parent, "get_Instance", result, true, {})
                pcall(bindField, owner, parent, "_Instance", result, true)
                break
            end
        end
    end
    bindField("setting", VDM, "_Setting", SETTINGS)
    bindField("equip", SETTINGS, "_EquipDatas", EQUIP)
    bindField("dlcData", SETTINGS, "_DlcLinkData", "app.user_data.DlcLinkData")
    bindField("linkSheet", "app.user_data.DlcLinkData", "_OuterArmor", "app.user_data.DlcLinkDataOuterArmor")
    bindField("linkedSeries", LINKS, "_ArmorSeries_Fixed", SERIES .. "_Fixed")
    bindField("dlc", GUI, "<DLC>k__BackingField", DLC)
    -- REF can use the assembly-qualified reflection spelling for a generic array.
    local assembly = ", System.Private.CoreLib, Version=1.0.0.0, Culture=neutral, PublicKeyToken=null"
    local linkArray = "System.Collections.Generic.Dictionary`2[[System.Int32" .. assembly
        .. "],[app.dlc.DlcProductId.ID[]" .. assembly .. "]][]"
    if not pcall(bindField, "dlcLinks", DLC, "_Links", linkArray) then
        bindField("dlcLinks", DLC, "_Links", DLC_MAP .. "[]")
    end
    bindField("outerSheet", EQUIP, "_OuterArmorData", "app.user_data.OuterArmorData")
    bindField("seriesSheet", EQUIP, "_ArmorSeriesData", "app.user_data.ArmorSeriesData")
    bindField("seriesIndex", EQUIP, "ArmorSeriesDataIndex", INT .. "[]")
    bindField("outerIndex", EQUIP, "OuterArmorDataIndex", INT .. "[][]")
    bindField("values", SHEET, "_Values", SHEET .. ".cData[]")
    bindField("int", INT, "m_value", INT)
    bindField("series", ROW, "_Series", SERIES .. "_Serializable")
    bindField("part", ROW, "_PartsType", PARTS .. "_Serializable")
    bindField("dataValue", ROW, "_DataValue", INT)
    bindField("idx", ROW, "_Index", INT)
    bindField("nameM", ROW, "_NameMale", "System.Guid")
    bindField("nameF", ROW, "_NameFemale", "System.Guid")
    bindField("modelSeries", MODEL, "_Series", SERIES .. "_Serializable")
    bindField("model", MODEL, "_ModId", INT)
    bindField("sort", MODEL, "_SortId", UINT)
    bindField("style", MODEL, "_ModelVariety", STYLE .. "_Serializable")
    bindField("oneSet", MODEL, "_IsOneSet", BOOL)
    for _, t in ipairs({SERIES, PARTS, STYLE}) do bindField(t, t .. "_Serializable", "_Value", INT) end
    for i, t in ipairs({UINT, "System.UInt16", "System.UInt16", "System.UInt64"}) do
        bindField("guid" .. i, "System.Guid", "mData" .. i .. (i == 4 and "L" or ""), t)
    end

    bindField("slot", SAVE, "CurrentUserDataIndex", INT)
    bindField("users", SAVE, "_UserSaveData", "app.savedata.cUserSaveData")
    bindField("data", "app.savedata.cUserSaveData", "_Data", "app.savedata.cUserSaveParam[]")
    bindField("gear", "app.savedata.cUserSaveParam", "_Equip", "app.savedata.cEquipParam")
    bindField("current", "app.savedata.cEquipParam", "_OuterArmorCurrent", SET)
    bindField("pieces", SET, "_Armor", SLOT .. "[]")
    bindField("wornSeries", SLOT, "Series", SERIES)
    bindField("wornGender", SLOT, "Gender", GENDER)
    bind("dlcStatus", DLC, "getDlcItemState", DLC_STATE, false, {DLC_TYPE, INT})
    bind("linked", DLC, "isDlcItem", BOOL, false, {DLC_TYPE, INT})
    -- Directly invoke only on a verified current outfit slot. Never hook this shared setter.
    bind("dress", SLOT, "set", VOID, false, {SERIES, GENDER})
    for _, spec in ipairs(hooks) do bind(spec[1], spec[2], spec[3], spec[4], spec[5], spec[6], true) end
end

local function singleton(owner)
    local obj = method(nil, owner)
    if obj == nil and fields[owner] then obj = call(fields[owner].field, "get_data", nil) end
    if obj == nil then obj = safe(sdk.get_managed_singleton, owner) end
    if matches(obj, owner) then return obj end
    return nil
end

local function size(arr)
    local n = call(arr, "get_size")
    if math.type(n) == "integer" and n >= 0 then return n end
    return nil
end

local function element(arr, i)
    if math.type(i) == "integer" and i >= 0 and i < (size(arr) or 0) then
        return call(arr, "get_element", i)
    end
    return nil
end

local function indexOf(arr, i)
    local n = element(arr, i)
    if type(n) ~= "number" then n = read(n, "int") end
    return i32(n)
end

local function value(row, key, kind)
    return i32(read(read(row, key), kind))
end

local function named(row, key)
    local guid = read(row, key)
    for i = 1, 4 do
        local n = read(guid, "guid" .. i)
        if math.type(n) ~= "integer" then return false end
        if n ~= 0 then return true end
    end
    return false
end

local function activeSlot(save)
    local slot = read(save, "slot")
    if math.type(slot) == "integer" and slot >= 0 and slot < enum.users then return slot end
    return nil
end

-- Keep no game references in the catalog, including during a title/character transition.
local function tables()
    local setting = read(singleton(VDM), "setting")
    local equip = read(setting, "equip")
    local save = singleton(SAVE)
    local current = activeSlot(save)
    local r = {
        save = save,
        outer = read(read(equip, "outerSheet"), "values"),
        series = read(read(equip, "seriesSheet"), "values"),
        link = read(read(read(setting, "dlcData"), "linkSheet"), "values"),
        outerIndex = read(equip, "outerIndex"),
        seriesIndex = read(equip, "seriesIndex"),
    }
    if current == nil then return nil end
    local stamp = {current}
    for _, k in ipairs({"outer", "series", "link", "outerIndex", "seriesIndex"}) do
        local ptr, n = address(r[k]), size(r[k])
        if not ptr or not n or n < 1 or n > 8192 then return nil end
        stamp[#stamp + 1], stamp[#stamp + 2] = ptr, n
    end
    r.stamp, r.slot = table.concat(stamp, "/"), current
    return r
end

local function seriesInfo(r, id)
    local model = element(r.series, indexOf(r.seriesIndex, id))
    if enum.fixed[value(model, "modelSeries", SERIES)] ~= id then return nil end
    if (read(model, "model") or 0) <= 0 or (read(model, "sort") or 0) <= 0 then return nil end
    local style, set = value(model, "style", STYLE), read(model, "oneSet")
    if style ~= enum.both and style ~= enum.onlyM and style ~= enum.onlyF then return nil end
    if type(set) ~= "boolean" then return nil end
    return {style=style, oneSet=set, [enum.male]=0, [enum.female]=0}
end

local function addPiece(group, row, p)
    local bit = 1 << p
    if group.style ~= enum.onlyF and named(row, "nameM") then
        group[enum.male] = group[enum.male] | bit
    end
    if group.style ~= enum.onlyM and named(row, "nameF") then
        group[enum.female] = group[enum.female] | bit
    end
end

local function paidSeries(r)
    local paid = {}
    for i = 0, size(r.link) - 1 do
        local id = enum.fixed[i32(read(element(r.link, i), "linkedSeries"))]
        if not id or id <= enum.clear then return nil end
        paid[id] = true
    end
    return paid
end

local function validRow(row)
    return (read(row, "idx") or -1) >= 0 and (read(row, "dataValue") or 0) > 0
end

local function catalog(r)
    local paid, groups = paidSeries(r), {}
    if not paid then return nil end
    local linked = 0
    for _ in pairs(paid) do linked = linked + 1 end
    local n = size(r.outer)
    for i = 0, n - 1 do
        local row = element(r.outer, i)
        local id = enum.fixed[value(row, "series", SERIES)]
        local part = enum.parts[value(row, "part", PARTS)]
        if id and id > enum.clear and part and not paid[id]
            and validRow(row)
            and indexOf(element(r.outerIndex, id), part) == i then
            if groups[id] == nil then groups[id] = seriesInfo(r, id) or false end
            if groups[id] then addPiece(groups[id], row, part) end
        end
    end
    local choices, ids = 0, {}
    local all = (1 << enum.slots) - 1
    for id, group in pairs(groups) do
        if group then
            for _, g in ipairs({enum.male, enum.female}) do
                if group.oneSet and group[g] ~= all then group[g] = 0 end
                for p = 0, enum.slots - 1 do
                    if group[g] & (1 << p) ~= 0 then choices = choices + 1 end
                end
            end
            if group[enum.male] | group[enum.female] ~= 0 then ids[#ids + 1] = id end
        end
    end
    if choices == 0 then return nil end
    return {stamp=r.stamp, slot=r.slot, groups=groups, ids=ids, choices=choices, linked=linked, rows=n}
end

local function refresh(force, rebuild)
    if not force and lastFrame == frame then return index end
    local generation = epoch
    lastFrame = frame
    local r = tables()
    if epoch ~= generation or not started or not enabled then return nil end
    if not r then
        -- A loader can finish before the next render tick.
        index, lastFrame, pending = nil, -1, "等待角色、装备表和 DLC 映射就绪"
        return nil
    end
    if lastSlot ~= nil and lastSlot ~= r.slot then
        stats, progress, posted, wearWarning = newStats(), "waiting", nil, nil
        stats.calls = 1
    end
    lastSlot = r.slot
    if rebuild or not index or r.stamp ~= index.stamp then
        local fresh = catalog(r)
        if not fresh then
            index = nil
            pending = "外观或 DLC 数据未通过核对，使用原版"
            warnOnce("Catalog unavailable; keeping native results")
            return nil
        end
        -- A complete list rebuild may refill the same arrays. Keep an enclosing
        -- decision alive when its character and table identities are unchanged.
        if index and index.stamp == fresh.stamp then
            for k, v in pairs(fresh) do index[k] = v end
        else
            index = fresh
            report(("Catalog rows=%d choices=%d excludedDlcSeries=%d"):format(index.rows, index.choices, index.linked))
        end
    end
    pending = nil
    return index, r
end

local function live(scope)
    return started and enabled and scope.epoch == epoch and stacks[scope.tid] == scope
        and index ~= nil and scope.catalog == index
end

local function serviceMap()
    local dlc = read(singleton(GUI), "dlc")
    -- The native predicates assume _Links already exists and can report an
    -- ordinary item when the dictionary for this category is still missing.
    local map = element(read(dlc, "dlcLinks"), enum.armor)
    if typeName(call(map, "get_type_definition")) == DLC_MAP then
        return dlc, address(dlc), address(map)
    end
end

local function sameMap(scope, owner, ptr)
    if not live(scope) then return false end
    local _, current, map = serviceMap()
    if current ~= owner or map ~= ptr then progress = "service" return false end
    return live(scope)
end

local function regular(scope, id)
    local dlc, owner, ptr = serviceMap()
    if not owner or not ptr then
        progress = "service"
        return nil
    end
    if not live(scope) then return nil end
    -- The dictionary can be populated in place, even within a single build.
    -- Cache the catalog, never a service result from a different query.
    local linked = method(dlc, "linked", enum.armor, id)
    if linked == true then return false end
    if linked ~= false then progress = "service" return nil end
    if not sameMap(scope, owner, ptr) then return nil end
    local status = i32(method(dlc, "dlcStatus", enum.armor, id))
    if not status then progress = "service" return nil end
    if not sameMap(scope, owner, ptr) then return nil end
    if progress == "service" then progress = "catalog" end
    return status == enum.regular
end

local function eligible(scope, id, p, g)
    if not live(scope) or not id or not p or p < 0 or p >= enum.slots
        or (g ~= enum.male and g ~= enum.female) then return false end
    local group = index.groups[id]
    if not group or group[g] & (1 << p) == 0 then return false end
    return regular(scope, id) and live(scope) and group == index.groups[id]
end

local function currentPiece(p, slot, save)
    save = save or singleton(SAVE)
    if slot == nil or activeSlot(save) ~= slot then return nil end
    local users = read(read(save, "users"), "data")
    local gear = read(element(users, slot), "gear")
    local arr = read(read(gear, "current"), "pieces")
    if size(arr) ~= enum.slots then return nil end
    local piece = element(arr, p)
    if matches(piece, SLOT) then return piece end
    return nil
end

-- The real confirmation rechecks the saved ownership bit inline. Only if it left the
-- current outfit unchanged, complete the same two-field operation on that exact slot.
local function rememberWear(scope, args)
    local p, id, g = integer(args[2]), integer(args[3]), integer(args[4])
    if not eligible(scope, id, p, g) then return nil end
    local piece = currentPiece(p, scope.catalog.slot)
    local ptr, old = address(piece), i32(read(piece, "wornSeries"))
    local style = i32(read(piece, "wornGender"))
    if not live(scope) or not ptr or not old or not style or (old == id and style == g) then return nil end
    return {p=p, id=id, g=g, ptr=ptr, old=old, style=style}
end

-- The array addresses and counts can stay identical during an in-place data refresh.
-- Recheck just the selected piece (all five for a set) and DLC links before writing.
local function stillValid(r, w)
    local paid = paidSeries(r)
    if not paid or paid[w.id] then return false end
    local group = seriesInfo(r, w.id)
    local old = index.groups[w.id]
    if not group or not old or old.oneSet ~= group.oneSet or old.style ~= group.style then return false end
    local partIndex = element(r.outerIndex, w.id)
    for part = 0, enum.slots - 1 do
        if group.oneSet or part == w.p then
            local row = element(r.outer, indexOf(partIndex, part))
            if not validRow(row) or enum.fixed[value(row, "series", SERIES)] ~= w.id
                or enum.parts[value(row, "part", PARTS)] ~= part then return false end
            addPiece(group, row, part)
            if group[w.g] & (1 << part) == 0 then return false end
        end
    end
    return true
end

local function currentChoice(scope, w)
    local cat, r = refresh(true)
    if not cat or not live(scope) then return false end
    if stillValid(r, w) then return r end
    -- Keep checking the remaining pieces independently during a native load check.
    scope.outdated = true
    return false
end

local function finishWear(scope, w)
    if not eligible(scope, w.id, w.p, w.g) then return end
    local r = currentChoice(scope, w)
    if not r then return end
    local piece = currentPiece(w.p, scope.catalog.slot, r.save)
    if not live(scope) or address(piece) ~= w.ptr then return end
    local id, gender = i32(read(piece, "wornSeries")), i32(read(piece, "wornGender"))
    if id == w.id and gender == w.g then
        w.native = true
    elseif id == w.old and gender == w.style then
        method(piece, "dress", w.id, w.g)
        w.applied = i32(read(piece, "wornSeries")) == w.id and i32(read(piece, "wornGender")) == w.g
    else
        return
    end
    -- decide can refresh the outfit after the inner setter has returned.
    -- Keep scalar expectations only and never retry a displaced assignment.
    scope.outfit = scope.outfit or {}
    scope.outfit[w.p] = w
end

local function verifyOutfit(scope)
    if not scope.outfit then return end
    local failed, applied = false, false
    for part, w in pairs(scope.outfit) do
        local piece = currentPiece(part, scope.catalog.slot)
        if address(piece) ~= w.ptr or i32(read(piece, "wornSeries")) ~= w.id
            or i32(read(piece, "wornGender")) ~= w.g then
            failed = true
        elseif w.applied then
            applied = true
            stats.equip = stats.equip + 1
        elseif w.native then
            stats.native = stats.native + 1
        else
            failed = true
        end
    end
    if failed then
        progress = "verify"
        wearWarning = "未能确认穿戴结果，请在保存前检查当前穿搭。"
        warnOnce("Outfit change could not be verified")
    else
        progress, wearWarning = applied and "worn" or "native", nil
    end
end

local function scopeStart(spec, args, tid, state)
    local kind = spec[1]
    local ctx = {kind=kind, tid=tid, parent=stacks[tid], epoch=epoch, touched=frame}
    state.open = ctx
    stacks[tid] = ctx
    local raw = args[2]
    if raw == nil or safe(sdk.is_managed_object, raw) ~= true then return end
    if not matches(safe(sdk.to_managed_object, raw), spec[2]) then return end
    local force = kind == "build" or kind == "decide" or kind == "load"
    local cat = refresh(force, kind == "build")
    if not cat then progress = "data" return end
    if progress == "waiting" or progress == "data" or progress == "context" then progress = "catalog" end
    if kind == "load" then
        local slot = integer(args[5])
        if slot ~= -1 and slot ~= cat.slot then return end
    end
    ctx.catalog = cat
end

local function record(spec, args, tid, storage)
    local kind = spec[1]
    local state = {kind=kind, tid=tid, epoch=epoch}
    if not spec[5] then
        storage[KEY] = state
        scopeStart(spec, args, tid, state)
        return
    end

    local ctx = stacks[tid]
    if not ctx or not ctx.catalog or ctx.epoch ~= epoch or ctx.catalog ~= index then return end
    ctx.touched = frame
    local overview = ctx.kind == "menu" or ctx.kind == "refresh"
    if kind == "owned" and not overview then
        local slot = integer(args[5])
        if slot ~= -1 and slot ~= ctx.catalog.slot then return end
        state.id, state.p, state.g = integer(args[2]), integer(args[3]), integer(args[4])
        stats.queries = stats.queries + 1
    elseif kind == "count" and overview and integer(args[2]) == -1 then
        -- The two overview callers only compare this value with zero.
        state.entry = true
    elseif kind == "wear" and ctx.kind == "decide" then
        stats.wear = stats.wear + 1
        state.wear = rememberWear(ctx, args)
        if not state.wear then return end
    else
        return
    end
    state.scope = ctx
    storage[KEY] = state
end

local function grant(ctx, key, original, r)
    local replacement = safe(sdk.to_ptr, 1)
    if integer(replacement) ~= 1 then progress = "pointer" return original end
    local slot = activeSlot(r and r.save or singleton(SAVE))
    if not live(ctx) then return original end
    if slot ~= ctx.catalog.slot then
        invalidate()
        progress = "data"
        pending = "角色已切换，请重新进入外观菜单。"
        return original
    end
    stats[key] = stats[key] + 1
    if key ~= "menu" then progress = "extended" end
    return replacement
end

local function complete(spec, retval, tid, storage)
    local state = storage[KEY]
    storage[KEY] = nil
    if not state or state.epoch ~= epoch then return retval end
    if state.tid ~= tid or state.kind ~= spec[1] then stacks[tid] = nil return retval end
    if state.open then
        if stacks[tid] == state.open then
            stacks[tid] = state.open.parent
            if stacks[tid] then stacks[tid].touched = frame end
            if state.open.kind == "decide" then verifyOutfit(state.open) end
        else
            stacks[tid] = nil
        end
        if state.open.outdated then
            index, lastFrame = nil, -1
            progress = "data"
            pending = "外观数据已变化，请重新进入外观菜单。"
        end
        return retval
    end

    local ctx = stacks[tid]
    if not ctx or state.scope ~= ctx or not index or ctx.catalog ~= index then return retval end
    if state.wear then
        finishWear(ctx, state.wear)
        return retval
    end
    local bits = integer(retval)
    if not bits or bits & 0xff ~= 0 then return retval end
    if state.entry then
        if bits == 0 then
            for _, id in ipairs(index.ids) do
                if not live(ctx) then return retval end
                local allowed = regular(ctx, id)
                if allowed == nil then break end
                if allowed then return grant(ctx, "menu", retval) end
            end
        end
    elseif eligible(ctx, state.id, state.p, state.g) then
        local r
        if ctx.kind == "load" or ctx.kind == "preview" or ctx.kind == "decide" then
            r = currentChoice(ctx, state)
            if not r then return retval end
        end
        local key = ctx.kind == "load" and "load" or ctx.kind == "preview" and "preview" or "check"
        return grant(ctx, key, retval, r)
    end
    return retval
end

local function dispatch(spec, before, value)
    if not started or not enabled then return value end
    if before and not spec[5] then
        stats.calls = stats.calls + 1
        if not index then progress = "context" end
    end
    local tid = safe(thread.get_id)
    if math.type(tid) ~= "integer" or guard[tid] then return value end
    if spec[5] and not stacks[tid] then return value end
    local storage = safe(thread.get_hook_storage)
    local threadPtr = safe(sdk.get_thread_context)
    local addr = threadPtr ~= nil and safe(sdk.to_int64, threadPtr)
    if not storage or type(addr) ~= "number" or addr == 0 then
        stacks[tid] = nil
        progress = "context"
        return value
    end
    guard[tid] = true
    local ok, result = pcall(before and record or complete, spec, value, tid, storage)
    guard[tid] = nil
    if not ok then
        stacks[tid] = nil
        warnOnce("Kept native result after " .. spec[1] .. " error")
        return value
    end
    return result
end

local function install(spec)
    local key = spec[1]
    local ok, queued = pcall(sdk.hook, methods[key].method, function(args)
        -- Never return a dispatch status from a pre-hook.
        if not pcall(dispatch, spec, true, args) then warnOnce("Pre-hook " .. key) end
    end, function(retval)
        local success, result = pcall(dispatch, spec, false, retval)
        if success and result ~= nil then return result end
        if not success then warnOnce("Post-hook " .. key) end
        return retval
    end)
    assert(ok and queued ~= false, "hook " .. key)
end

local function diagnostics()
    if safe(imgui.button, "写入诊断日志##" .. NAME) then
        local blocked = fault and "incompatible" or not enabled and (lockedConfig and "config" or "off")
        local result = blocked or (wearWarning and "verify" or progress)
        report(("CHECK v=%s state=%s code=%s calls=%d choices=%d queries=%d extended=%d wear=%d confirmed=%d native=%d"):format(
            VERSION, blocked or (stats.calls > 0 and "observed" or "queued"), result, stats.calls,
            index and index.choices or 0, stats.queries, stats.check + stats.preview + stats.load,
            stats.wear, stats.equip, stats.native))
        posted = frame
    end
    if posted and frame - posted < 150 then safe(imgui.text, "已请求输出诊断，请在 REF 日志中搜索 CHECK。") end
end

local function draw()
    local state = fault and "未兼容" or wearWarning and "请检查穿搭" or saveError and "未保存"
        or lockedConfig and (enabled and "仅本次启用" or "配置异常") or not enabled and "已关闭"
        or (stats.calls == 0 and "等待外观菜单" or not index and "等待读表"
            or stats.equip > 0 and "已核实补穿" or stats.queries > 0 and "已收到判定" or "已读表")
    if not safe(imgui.collapsing_header, "猎人防具幻化  [" .. state .. "]  " .. VERSION .. "###" .. NAME) then return end
    if fault then
        safe(imgui.text, "当前版本或接口不匹配，保留游戏原行为。")
        safe(imgui.text, fault)
        diagnostics()
        return
    end
    local ok, changed, nextValue = pcall(imgui.checkbox, "启用常规防具幻化##" .. NAME, enabled)
    if ok and changed and type(nextValue) == "boolean" then
        enabled = nextValue
        invalidate()
        stats, progress, posted = newStats(), "waiting", nil
        pending = nil
        save()
    end
    safe(imgui.text, "付费内容遵循游戏权限。不会写入制作或解锁标志。")
    safe(imgui.text, "切换后重进外观菜单。卸载前换回原生已解锁的穿搭。")
    if wearWarning then safe(imgui.text, wearWarning) end
    if lockedConfig then
        safe(imgui.text, "无法读取配置，已保留原文件。本次调整仅在当前会话生效。")
    end
    if saveError then
        safe(imgui.text, "配置写入失败，修改仅在本次运行生效。")
        if safe(imgui.button, "重试保存##" .. NAME) then save() end
    end
    if not enabled then
        safe(imgui.text, "已关闭。当前穿搭不会自动切换。")
        diagnostics()
        return
    elseif index then
        safe(imgui.text, ("上次读取角色槽 %d  ·  候选款式 %d 件"):format(index.slot + 1, index.choices))
        safe(imgui.text, ("外观表 %d 行  ·  DLC 系列 %d 个沿用游戏判定"):format(index.rows, index.linked))
        safe(imgui.text, ("逐件判定 %d  ·  补全 %d  ·  其中试穿 %d"):format(
            stats.queries, stats.check + stats.preview + stats.load, stats.preview))
        safe(imgui.text, ("穿戴请求 %d  ·  原版应用 %d  ·  已核实补穿 %d"):format(stats.wear, stats.native, stats.equip))
        if progress == "service" then safe(imgui.text, "DLC 判定暂不可用，保留原版。请重进菜单。")
        elseif progress == "pointer" then safe(imgui.text, "无法返回外观判定，保留原版。请核对 REF。")
        elseif stats.queries == 0 then safe(imgui.text, "尚未收到逐件判定，请进入部位列表。") end
    else
        safe(imgui.text, pending or (stats.calls == 0 and "未收到外观回调。请进入猎人外观装备列表。"
            or "已收到回调，等待有效的猎人外观界面。"))
    end
    if safe(imgui.button, "刷新外观数据##" .. NAME) then
        invalidate()
        stats, progress, posted = newStats(), "waiting", nil
        pending = "下次打开外观菜单时重新读取。"
    end
    diagnostics()
end

local function loadFont()
    if imgui and imgui.load_font and not font and frame >= nextFontTry then
        local id = safe(imgui.load_font, NAME .. "/NotoSansSC-Regular.otf", 18)
        if math.type(id) == "integer" and id >= 0 then font = id end
        nextFontTry = frame + 300
    end
end

local function paint()
    if not imgui then return end
    loadFont()
    local pushed = font and imgui.push_font and imgui.pop_font and pcall(imgui.push_font, font)
    local ok = pcall(draw)
    if pushed then safe(imgui.pop_font) end
    if not ok then warnOnce("UI unavailable") end
end

local function reset()
    started = false
    invalidate()
    font = nil
    _G[KEY] = nil
end

local function start()
    _G[KEY] = true
    assert(re and re.on_draw_ui and re.on_frame and re.on_script_reset, "REF callbacks")
    loadFont()
    re.on_draw_ui(paint)
    re.on_script_reset(reset)
    assert(sdk and call(reframework, "get_game_name") == "mhwilds"
        and safe(sdk.get_tdb_version) == 81 and sdk.hook and sdk.to_int64 and sdk.to_ptr
        and sdk.is_managed_object and sdk.to_managed_object and sdk.get_thread_context
        and thread and thread.get_hook_storage and thread.get_id, "Wilds / TDB 81 / REF")
    prepare()
    local firstRun = loadSettings()
    re.on_frame(function()
        frame = frame + 1
        -- Rendering can overlap a list build on a worker. Do not cut that build in half.
        if next(stacks) ~= nil then
            local render = safe(thread.get_id)
            for tid, ctx in pairs(stacks) do
                if tid == render or frame - ctx.touched > 8 then stacks[tid] = nil end
            end
        end
        if index and frame - lastFrame > 1800 then invalidate() end
    end)
    if re.on_config_save then pcall(re.on_config_save, save) end
    for _, spec in ipairs(hooks) do install(spec) end
    started = true
    if firstRun then save() end
    report(("BOOT v=%s state=%s hooks=%d"):format(VERSION,
        lockedConfig and "config" or enabled and "queued" or "off", #hooks))
end

local ok, why = pcall(start)
if not ok then
    started = false
    fault = tostring(why):sub(1, 180)
    report("Inactive: " .. fault)
end
