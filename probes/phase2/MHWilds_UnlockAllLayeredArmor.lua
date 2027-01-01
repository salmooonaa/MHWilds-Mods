-- Optional observer, never install with the gameplay mod. No original call is skipped.
local PRODUCT = "__MHWilds_UnlockAllLayeredArmor"
local GUARD, PREFIX = PRODUCT .. "_probe", "[P2ARM] "
local function logline(s)
    if not (log and log.info and pcall(log.info, PREFIX .. s)) then pcall(print, PREFIX .. s) end
end
if _G[PRODUCT] then logline("BLOCKED gameplay mod loaded") return end
if _G[GUARD] then logline("ALREADY_LOADED") return end

local active, queued, serial, frame = false, 0, 0, 0
local types, fields, hooks = {}, {}, {}
local stacks, limits, hits, warnings = {}, {}, {}, {}
local lines, head, tail, dropped, capped = {}, 1, 0, 0, 0
local function warn(s)
    if warnings[s] then return end
    warnings[s] = true
    logline("GAP " .. s)
end

local function safe(fn, ...)
    if not fn then return nil end
    local ok, value = pcall(fn, ...)
    if ok then return value end
    return nil
end
local function invoke(o, key, ...)
    return o[key](o, ...)
end
local function call(obj, key, ...)
    if obj == nil then return nil end
    return safe(invoke, obj, key, ...)
end
local function full(td)
    return call(td, "get_full_name")
end
local function resolve(name)
    if not types[name] then
        local td = safe(sdk.find_type_definition, name)
        assert(td and full(td) == name, "type " .. name)
        types[name] = td
    end
    return types[name]
end
local function matches(obj, name)
    if obj == nil or not types[name] then return false end
    local t = call(obj, "get_type_definition")
    return t ~= nil and (t == types[name] or call(t, "is_a", types[name]) == true)
end
local function reference(raw, name)
    if raw == nil or safe(sdk.is_managed_object, raw) ~= true then return nil end
    local obj = safe(sdk.to_managed_object, raw)
    if matches(obj, name) then return obj end
    return nil
end
local function i32(raw)
    if raw == nil then return nil end
    local n = safe(sdk.to_int64, raw)
    if math.type(n) ~= "integer" then return nil end
    n = n & 0xffffffff
    if n >= 0x80000000 then return n - 0x100000000 end
    return n
end
local function bit(raw)
    local n = i32(raw)
    if n ~= nil and n & 255 <= 1 then return n & 1 end
    return nil
end
local function n(x)
    if type(x) == "boolean" then return x and "1" or "0" end
    if math.type(x) == "integer" then return tostring(x) end
    return "?"
end
local function f(key, owner, name, kind)
    local field = call(resolve(owner), "get_field", name)
    assert(field and full(call(field, "get_declaring_type")) == owner
        and call(field, "get_name") == name and call(field, "is_static") == false
        and full(call(field, "get_type")) == kind, "field " .. owner .. "." .. name)
    fields[key] = {owner=owner, field=field}
end
local function read(obj, key)
    local ref = fields[key]
    if ref and matches(obj, ref.owner) then return call(ref.field, "get_data", obj) end
    return nil
end

local LIST, ITEM = "app.GUI080200HunterOuterEquipList", "app.cGUIArmorSeriesListParts.ListDispInfo"
local SERIES, PART, GENDER = "app.ArmorDef.SERIES", "app.ArmorDef.ARMOR_PARTS", "app.CharacterDef.GENDER"
local ROW, UTIL, SAVE = "app.user_data.OuterArmorData.cData", "app.EquipUtil", "app.SaveDataManager"
local EQUIP, SET, PIECE = "app.savedata.cEquipParam", "app.savedata.cOuterArmorSet", "app.savedata.cOuterArmorParam"
local VOID, INT, BOOL = "System.Void", "System.Int32", "System.Boolean"
local DLC_TYPE = "app.DLC_ITEM_TYPE"
local specs = {
    {"BUILD", LIST, "setupArmorSeriesCore", VOID, false, {}, 6},
    {"VISIBLE", LIST, "isVisibleItem", BOOL, false, {ITEM, PART}, 8},
    {"PREVIEW", LIST, "updatePreview", VOID, false, {}, 8},
    {"MODEL", "app.cGUIEquipPreviewParts", "setOuterArmor", VOID, false, {ROW, GENDER, BOOL}, 8},
    {"DECIDE", LIST, "decide", VOID, false, {INT}, 8},
    {"WEAR", UTIL, "setCurrentOuterArmor", VOID, true, {PART, SERIES, GENDER}, 10},
    {"COUNT", UTIL, "getOwnedOuterArmorCount", "System.UInt32", true, {INT}, 4},
    {"HAVE", UTIL, "isHaveOuterArmor", BOOL, true, {SERIES, PART, GENDER, INT}, 5},
    {"FLAG", EQUIP, "getOuterArmorFlag", BOOL, false, {PART, SERIES, GENDER}, 6},
    {"DLC", "app.cGUISystemModuleDlc", "getDlcItemState", "app.DLC_ITEM_STATE", false, {DLC_TYPE, INT}, 8},
    {"CONTINUE", EQUIP, "setupForContinue", VOID, false, {}, 3},
    {"MYSET", "app.savedata.cAppearanceMySet", "checkUnowned", BOOL, false, {BOOL}, 6},
    {"CHECK", SET, "checkUnowned", BOOL, false, {"ace.Bitset", BOOL, INT}, 10},
}

local function addr(m)
    local p = call(m, "get_function")
    local v = p ~= nil and safe(sdk.to_int64, p)
    if math.type(v) == "integer" and v ~= 0 then return v end
    return nil
end
local function verify()
    f("source", LIST, "_ActivateSourcePart", PART)
    f("filter", LIST, "_CurrentFilterType", LIST .. ".FilterType")
    f("ab", LIST, "_CurrentFilterAlphaBetaType", LIST .. ".AlphaBetaFilterType")
    f("allowed", LIST, "_IsPreviewAllowed", BOOL)
    f("series", ITEM, "<Series>k__BackingField", SERIES)
    f("gender", ITEM, "<Gender>k__BackingField", GENDER)
    f("rowSeries", ROW, "_Series", SERIES .. "_Serializable")
    f("rowPart", ROW, "_PartsType", PART .. "_Serializable")
    f("seriesValue", SERIES .. "_Serializable", "_Value", INT)
    f("partValue", PART .. "_Serializable", "_Value", INT)
    f("users", SAVE, "_UserSaveData", "app.savedata.cUserSaveData")
    f("slot", SAVE, "CurrentUserDataIndex", INT)
    f("data", "app.savedata.cUserSaveData", "_Data", "app.savedata.cUserSaveParam[]")
    f("equip", "app.savedata.cUserSaveParam", "_Equip", EQUIP)
    f("current", EQUIP, "_OuterArmorCurrent", SET)
    f("armor", SET, "_Armor", PIECE .. "[]")
    f("worn", PIECE, "Series", SERIES)
    f("style", PIECE, "Gender", GENDER)
    local category = call(resolve(DLC_TYPE), "get_field", "OUTER_ARMOR")
    assert(call(category, "is_static") == true and call(category, "is_literal") == true
        and full(call(category, "get_type")) == DLC_TYPE and call(category, "get_data", nil) == 4, "DLC enum")
    local seen = {}
    for _, spec in ipairs(specs) do
        local tag, owner, name, ret, static, args = table.unpack(spec)
        local proto = name .. "(" .. table.concat(args, ", ") .. ")"
        local td = resolve(owner)
        local m = call(td, "get_method", proto)
        local ptr, params = addr(m), call(m, "get_param_types")
        assert(m and ptr and not seen[ptr] and call(m, "is_static") == static
            and call(m, "get_name") == name and full(call(m, "get_return_type")) == ret
            and full(call(m, "get_declaring_type")) == owner and call(m, "get_num_params") == #args
            and params and #params == #args, "method " .. proto)
        for i, kind in ipairs(args) do assert(full(params[i]) == kind, "argument " .. proto) end
        local all = assert(call(td, "get_methods"), "methods " .. owner)
        local count = 0
        for i = 1, #all do if addr(all[i]) == ptr then count = count + 1 end end
        assert(count == 1, "stub or alias " .. proto)
        seen[ptr], hooks[tag], hits[tag] = true, m, 0
    end
end

local function element(items, i)
    local count = call(items, "get_size")
    if math.type(count) ~= "integer" or math.type(i) ~= "integer" or i < 0 or i >= count then return nil end
    return call(items, "get_element", i)
end

local function outfit(set)
    local pieces = read(set, "armor")
    if call(pieces, "get_size") ~= 5 then return "?" end
    local out = {}
    for p = 0, 4 do
        local piece = element(pieces, p)
        out[p+1] = n(read(piece, "worn")) .. "/" .. n(read(piece, "style"))
    end
    return table.concat(out, ",")
end

local function current()
    local mgr = safe(sdk.get_managed_singleton, SAVE)
    local who = element(read(read(mgr, "users"), "data"), read(mgr, "slot"))
    return outfit(read(read(who, "equip"), "current"))
end

local function enqueue(line)
    if tail - head >= 127 then dropped = dropped + 1 return end
    tail = tail + 1
    lines[tail] = line
end

local function describe(tag, obj, args)
    if tag == "BUILD" then
        return " part=" .. n(read(obj, "source")) .. " filter=" .. n(read(obj, "filter"))
            .. " ab=" .. n(read(obj, "ab"))
    elseif tag == "VISIBLE" then
        local item = reference(args[3], ITEM)
        return " s=" .. n(read(item, "series")) .. " p=" .. n(i32(args[4])) .. " g=" .. n(read(item, "gender"))
    elseif tag == "PREVIEW" then
        return " allowed=" .. n(read(obj, "allowed"))
    elseif tag == "MODEL" then
        local row = reference(args[3], ROW)
        return " fixedS=" .. n(read(read(row, "rowSeries"), "seriesValue"))
            .. " fixedP=" .. n(read(read(row, "rowPart"), "partValue"))
            .. " g=" .. n(i32(args[4])) .. " flag=" .. n(bit(args[5]))
    elseif tag == "DECIDE" then
        return " index=" .. n(i32(args[3]))
    elseif tag == "WEAR" then
        return " s=" .. n(i32(args[3])) .. " p=" .. n(i32(args[2])) .. " g=" .. n(i32(args[4]))
            .. " before=" .. current()
    elseif tag == "COUNT" then
        return " slot=" .. n(i32(args[2]))
    elseif tag == "HAVE" then
        return " s=" .. n(i32(args[2])) .. " p=" .. n(i32(args[3])) .. " g=" .. n(i32(args[4]))
            .. " slot=" .. n(i32(args[5]))
    elseif tag == "FLAG" then
        return " s=" .. n(i32(args[4])) .. " p=" .. n(i32(args[3])) .. " g=" .. n(i32(args[5]))
    elseif tag == "DLC" then
        return " type=4 key=" .. n(i32(args[4]))
    elseif tag == "CHECK" then
        return " flag=" .. n(bit(args[4])) .. " slot=" .. n(i32(args[5])) .. " before=" .. outfit(obj)
    elseif tag == "MYSET" then
        return " flag=" .. n(bit(args[3]))
    end
    return ""
end

local function enter(spec, args, store, tid)
    local tag = spec[1]
    if tag == "DLC" and i32(args[3]) ~= 4 then return end
    hits[tag] = hits[tag] + 1
    local parent = stacks[tid]
    local key = tag
    if tag == "HAVE" and parent then key = tag .. "." .. parent.tag end
    if (limits[key] or 0) >= spec[7] then capped = capped + 1 return end
    if tail - head >= 127 then dropped = dropped + 1 return end
    local obj
    if not spec[5] then
        obj = reference(args[2], spec[2])
        if not obj then warn(tag .. " receiver") return end
    end
    serial = serial + 1
    limits[key] = (limits[key] or 0) + 1
    local label = tag .. "#" .. serial
    local prefix = label .. " f=" .. frame .. " via=" .. (parent and parent.label or "-")
    local state = {label=label, tag=tag, parent=parent, born=frame, text=prefix .. describe(tag, obj, args)}
    if tag == "CHECK" then state.raw = args[2] end
    store[GUARD], stacks[tid] = state, state
end

local function leave(spec, raw, store, tid)
    local state = store[GUARD]
    store[GUARD] = nil
    if not state then return end
    if state ~= stacks[tid] or state.tag ~= spec[1] then stacks[tid] = nil return end
    stacks[tid] = state.parent
    local line = state.text
    if state.tag == "WEAR" then line = line .. " after=" .. current() end
    if state.tag == "CHECK" then line = line .. " after=" .. outfit(reference(state.raw, SET)) end
    if spec[4] ~= VOID then
        local result
        if spec[4] == BOOL then result = bit(raw) else result = i32(raw) end
        line = line .. " result=" .. n(result)
    end
    enqueue(line)
end

local function observe(fn, spec, v)
    if not active or _G[PRODUCT] then return end
    local tid = safe(thread.get_id)
    if math.type(tid) ~= "integer" then return end
    local storage = safe(thread.get_hook_storage)
    local ctx = safe(sdk.get_thread_context)
    if not storage or not ctx or (safe(sdk.to_int64, ctx) or 0) == 0 then
        stacks[tid] = nil
        warn("hook context")
        return
    end
    if not pcall(fn, spec, v, storage, tid) then
        stacks[tid] = nil
        warn(spec[1] .. " callback")
    end
end

local function status()
    local out = {"queued=" .. queued .. "/" .. #specs, "pending=" .. (tail-head+1),
        "capped=" .. capped, "dropped=" .. dropped}
    for _, s in ipairs(specs) do out[#out+1] = s[1] .. "=" .. (hits[s[1]] or 0) end
    return table.concat(out, " ")
end

local function tick()
    if not active then return end
    if _G[PRODUCT] then
        active, stacks, lines = false, {}, {}
        logline("BLOCKED gameplay mod loaded later")
        return
    end
    frame = frame + 1
    if frame % 1800 == 0 then limits = {} end
    for tid, s in pairs(stacks) do
        if frame - s.born > 30 then stacks[tid] = nil end
    end
    if frame % 4 ~= 0 then return end
    for _ = 1, 2 do
        if head > tail then break end
        logline(lines[head])
        lines[head] = nil
        head = head + 1
    end
    if head > tail then head, tail = 1, 0 end
end

local function start()
    logline("BOOT 0.1.0 passive")
    assert(sdk and safe(sdk.get_tdb_version) == 81 and call(reframework, "get_game_name") == "mhwilds"
        and sdk.hook and sdk.is_managed_object and sdk.to_managed_object and sdk.to_int64
        and sdk.get_thread_context and thread and thread.get_id and thread.get_hook_storage
        and re and re.on_frame and re.on_script_reset, "Wilds, TDB 81 or REF API")
    verify()
    _G[GUARD] = true
    re.on_frame(tick)
    re.on_script_reset(function()
        active, lines, stacks = false, {}, {}
        _G[GUARD] = nil
        logline("RESET " .. status())
    end)
    if re.on_draw_ui then
        re.on_draw_ui(function()
            if not active or not imgui or not safe(imgui.collapsing_header, "MHWilds | Armor probe (read only)") then return end
            safe(imgui.text, status())
            if safe(imgui.button, "Log armor probe status") then logline("STATUS " .. status()) end
            if safe(imgui.button, "Sample next armor actions") then limits = {} end
        end)
    end
    for _, spec in ipairs(specs) do
        local ok, result = pcall(sdk.hook, hooks[spec[1]], function(args)
            pcall(observe, enter, spec, args)
        end, function(retval)
            pcall(observe, leave, spec, retval)
            return retval
        end)
        assert(ok and result ~= false, "queue " .. spec[1])
        queued = queued + 1
    end
    active = true
    logline("QUEUED " .. status())
end

local ok, problem = pcall(start)
if not ok then active = false logline("BLOCKED " .. tostring(problem):sub(1,160)) end
