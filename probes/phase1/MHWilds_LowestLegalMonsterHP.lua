-- Phase 1 diagnostic only, Wilds TDB 81. No modification of arguments, results or game data.
local PREFIX, VERSION = "[P1HP] ", "0.1.0"
local guard_key = "__MHWilds_LowestLegalMonsterHP_probe"
local function logline(text)
    if not log or not log.info or not pcall(log.info, PREFIX .. text) then
        pcall(print, PREFIX .. text)
    end
end
if _G["__MHWilds_LowestLegalMonsterHP"] then
    logline("BLOCKED gameplay script loaded")
    return
end
if _G[guard_key] then
    logline("ALREADY_LOADED use Reset scripts")
    return
end

local frame, serial, queued, issues = 0, 0, 0, 0
local active, warnings = false, {}
local types, methods, fields, enum, calls = {}, {}, {}, {}, {}
local function warn(key)
    if warnings[key] then return end
    warnings[key] = true
    issues = issues + 1
    if issues <= 16 then logline("GAP " .. key) end
end

local function safe(fn, ...)
    if not fn then return nil end
    local ok, value = pcall(fn, ...)
    if ok then return value end
    return nil
end

local function dispatch(obj, key, ...)
    return obj[key](obj, ...)
end

local function call(obj, key, ...)
    if obj == nil then return nil end
    local ok, result = pcall(dispatch, obj, key, ...)
    if ok then return result end
    warn("access " .. key)
    return nil
end

local function full(td)
    return call(td, "get_full_name")
end

local function resolve(name)
    if types[name] == nil then
        local td = safe(sdk.find_type_definition, name)
        types[name] = (td and full(td) == name and td) or false
        if not types[name] then warn("type " .. name) end
    end
    return types[name] or nil
end

local function matches(obj, name)
    local expected = types[name]
    if obj == nil or not expected then return false end
    local actual = call(obj, "get_type_definition")
    return actual ~= nil and (actual == expected or call(actual, "is_a", expected) == true)
end

local function reference(raw, name)
    if raw == nil or safe(sdk.is_managed_object, raw) ~= true then return nil end
    local obj = safe(sdk.to_managed_object, raw)
    if matches(obj, name) then return obj end
    return nil
end

local function int32(raw)
    if raw == nil then return nil end
    local n = safe(sdk.to_int64, raw)
    if math.type(n) ~= "integer" then return nil end
    n = n & 0xffffffff
    return n >= 0x80000000 and n - 0x100000000 or n
end

local function boolbit(raw)
    local n = int32(raw)
    if n == nil then return nil end
    n = n & 0xff
    if n <= 1 then return n == 1 end
    return nil
end

local function scalar(value)
    if type(value) == "boolean" then return value and "1" or "0" end
    if type(value) ~= "number" or value ~= value or math.abs(value) == math.huge then return "?" end
    if math.type(value) == "integer" then return tostring(value) end
    return string.format("%.9g", value)
end

local function thread_ready()
    local ptr = safe(sdk.get_thread_context)
    local n = ptr ~= nil and safe(sdk.to_int64, ptr)
    if type(n) == "number" and n ~= 0 then return true end
    warn("thread context unavailable")
    return false
end

local function bind_field(key, owner, name, value_type, static)
    local field = call(resolve(owner), "get_field", name)
    if not field or call(field, "get_name") ~= name or full(call(field, "get_type")) ~= value_type
        or full(call(field, "get_declaring_type")) ~= owner or call(field, "is_static") ~= (static == true) then
        warn("field " .. owner .. "." .. name)
        return
    end
    fields[key] = {owner = owner, field = field, static = static}
end

local function read(obj, key)
    local f = fields[key]
    if not f or (not f.static and not matches(obj, f.owner)) then return nil end
    return call(f.field, "get_data", obj)
end

local function bind_enum(key, owner, name, expected)
    bind_field(key, owner, name, owner, true)
    local f = fields[key]
    local n = f and call(f.field, "is_literal") == true and read(nil, key)
    if n ~= expected then
        warn("enum " .. owner .. "." .. name)
    else
        enum[key] = n
    end
end

local HOLDER, ARG = "app.cEnemyContextHolder", "app.cContextCreateArg_Enemy"
local EM, BASIC = "app.cEnemyContext", "app.cEmModuleBasic"
local MANAGER, UTIL = "app.EnemyManager", "app.EnemyUtil"
local DIFF = "app.user_data.EmParamDifficulty2"
local PROB, RATE = DIFF .. ".cRandomProbabilityTable", DIFF .. ".cRandomRateTable"
local CHARA, HEALTH = "app.cCharacterContext", "app.cHealthManager"
local SERVICE, SESSION = "app.Net_SessionService", "app.net_session_manager.SessionManager"
local QUEST = "app.net_quest_session.cQuestSession"
local RANDOM = "app.EnemyDef.DIFFICULTY_RANDOM_TYPE"
local INT, FLOAT, BOOL, VOID = "System.Int32", "System.Single", "System.Boolean", "System.Void"
local columns = {"M3", "M2", "M1", "0", "P1", "P2", "P3"}

local function prepare_fields()
    bind_enum("health", RANDOM, "HEALTH", 0)
    bind_enum("attack", RANDOM, "ATTACK", 1)
    bind_enum("quest", "app.net_session_manager.SESSION_TYPE", "QUEST", 2)
    bind_enum("online", SESSION .. ".SESSION_STATE", "ACTIVE", 6)
    bind_field("boxed", INT, "m_value", INT)
    bind_field("em", HOLDER, "_Em", EM)
    bind_field("chara", HOLDER, "_Chara", CHARA)
    bind_field("destroyed", "app.cGameContextHolder", "<IsDestroyed>k__BackingField", BOOL)
    bind_field("ready", "app.cGameContextHolder", "<GameReady>k__BackingField", BOOL)
    bind_field("remove", EM, "IsRequestRemoveContext", BOOL)
    bind_field("basic", EM, "Basic", BASIC)
    bind_field("rolls", EM, "DifficultyRandomArray", "System.Int32[]")
    bind_field("players", EM, "PlayerCountWhenApplyDifficulty", INT)
    bind_field("target", EM, "IsMainTarget", BOOL)
    bind_field("base", EM, "_DifficultyRate", DIFF .. ".cDifficultyRate")
    bind_field("baseHp", DIFF .. ".cDifficultyRate", "_Health", FLOAT)
    bind_field("emID", BASIC, "EmID", "app.EnemyDef.ID")
    bind_field("unique", BASIC, "UniqueIndex", INT)
    bind_field("legend", BASIC, "LegendaryID", "app.EnemyDef.LEGENDARY_ID")
    bind_field("hard", BASIC, "IsHardLegendary", BOOL)
    bind_field("healthMgr", CHARA, "<HealthManager>k__BackingField", HEALTH)
    bind_field("maxBox", HEALTH, "_MaxHealth", "via.rds.DahliaFloatBox")
    bind_field("hpBox", HEALTH, "_Health", "via.rds.DahliaFloatBox")
    bind_field("spawnID", ARG, "<EmID>k__BackingField", "app.EnemyDef.ID")
    bind_field("range", ARG, "<DifficultyAdjustRange>k__BackingField", INT)
    bind_field("stage", ARG, "<StageNo>k__BackingField", INT)
    bind_field("received", ARG, "<DifficultyRandomArrayForReceiveNet>k__BackingField", "System.Int32[]")
    bind_field("setting", MANAGER, "_Setting", "app.user_data.EnemyManagerSetting")
    bind_field("tables", "app.user_data.EnemyManagerSetting", "_Difficulty2", DIFF)
    bind_field("P", DIFF, "_RandomProbabilityTblArray", PROB .. "[]")
    bind_field("V", DIFF, "_RandomRateTblArray", RATE .. "[]")
    for _, suffix in ipairs(columns) do
        bind_field("P" .. suffix, PROB, "_Prob" .. suffix, INT)
        bind_field("V" .. suffix, RATE, "_Value" .. suffix, FLOAT)
    end
    bind_field("service", "app.NetworkManager", "_SessionService", SERVICE)
    bind_field("session", SERVICE, "_QuestSession", QUEST)
    bind_field("kind", SESSION, "_SessionType", "app.net_session_manager.SESSION_TYPE")
    bind_field("param", SESSION, "SessionParam", SESSION .. ".cSessionParam")
    bind_field("state", SESSION .. ".cSessionParam", "_SessionState", SESSION .. ".SESSION_STATE")
    bind_field("self", SESSION .. ".cSessionParam", "_SelfMemberIndex", INT)
    bind_field("host", SESSION .. ".cSessionParam", "_HostMemberIndex", INT)
    bind_field("init", QUEST, "_IsInitialized", BOOL)
    bind_field("leave", QUEST, "_LeaveState", QUEST .. ".LEAVE_STATE")
    bind_field("ending", QUEST, "_CallEndQuest", BOOL)
    bind_field("director", "app.MissionManager", "_QuestDirector", "app.cQuestDirector")
    bind_field("mission", "app.cQuestDirector", "_QuestData", "app.cActiveQuestData")
    bind_field("id", "app.cActiveQuestData", "_MissionId", "app.MissionIDList.ID")
    bind_field("missionType", "app.cActiveQuestData", "_MissionType", "app.MissionTypeList.TYPE")
    bind_field("questData", "app.cActiveQuestData", "_QuestData", "app.user_data.QuestData")
    bind_field("level", "app.user_data.QuestData", "_QuestLv", "System.Byte")
    resolve("System.Int32[]")
    resolve(PROB .. "[]")
    resolve(RATE .. "[]")
    resolve("via.rds.DahliaFloatBox")
end

-- Each hook has a bounded sample budget. The last two observe the actual table rows.
local specs = {
    {"SYNC", MANAGER, "setupNetSyncRandomValue", VOID, false, {HOLDER, ARG, "app.EnemyDef.SYNC_TYPE"}, 64},
    {"RATE", UTIL, "getDifficultyRateRandom", FLOAT, true, {HOLDER, RANDOM}, 112},
    {"APPLY", EM, "applyDifficulty_Health", VOID, false, {HOLDER}, 64},
    {"MAX", UTIL, "getMaxHealth_Difficulty", FLOAT, true, {HOLDER, BOOL}, 80},
    {"HOST", SERVICE, "isQuestSessionHost", BOOL, false, {BOOL}, 18},
    {"DRAW", PROB, "lottery", INT, false, {INT}, 72},
    {"VALUE", RATE, "getValue", FLOAT, false, {INT}, 96},
}

local function pointer(method)
    local addr = call(method, "get_function")
    if addr == nil then return nil end
    local n = safe(sdk.to_int64, addr)
    if type(n) == "number" and n ~= 0 then return n end
    return nil
end

local function checked(owner, name, ret, static, params, hook)
    local td = resolve(owner)
    local proto = name .. "(" .. table.concat(params, ", ") .. ")"
    local m = call(td, "get_method", proto)
    local addr = pointer(m)
    if not m or not addr or call(m, "get_name") ~= name or call(m, "is_static") ~= static
        or full(call(m, "get_declaring_type")) ~= owner or full(call(m, "get_return_type")) ~= ret
        or call(m, "get_num_params") ~= #params then return nil end
    local actual = call(m, "get_param_types")
    if actual == nil or #actual ~= #params then return nil end
    for i, expected in ipairs(params) do
        if full(actual[i]) ~= expected then return nil end
    end
    if hook then
        local list = call(td, "get_methods")
        if list == nil then return nil end
        local hits = 0
        for i = 1, #list do
            if pointer(list[i]) == addr then hits = hits + 1 end
        end
        if hits ~= 1 then return nil end
    end
    return {method = m, owner = owner, static = static, address = addr, proto = proto}
end

local function accessor(key, owner, name, ret, static)
    local m = checked(owner, name, ret, static, {}, false)
    if not m then warn("getter " .. owner .. "." .. name) end
    methods[key] = m
end

local function get(obj, key)
    local m = methods[key]
    if not m or (not m.static and not matches(obj, m.owner)) then return nil end
    return call(m.method, "call", obj)
end

local function array_length(arr, element_type)
    if not matches(arr, element_type .. "[]") then return nil end
    local n = call(arr, "get_size")
    if math.type(n) == "integer" and n >= 0 then return n end
    return nil
end

local function rolls(arr)
    local n = array_length(arr, INT)
    if not n then return "?" end
    if n > 8 then return "len:" .. n end
    local values = {}
    for i = 0, n - 1 do
        local item = call(arr, "get_element", i)
        values[i + 1] = scalar(read(item, "boxed"))
    end
    return "[" .. table.concat(values, ",") .. "]"
end

local ids, lastID, samples, nextWindow = {}, 0, {}, 1800
local knownRows, kept, capped = {}, {}, 0
local lines, head, tail, dropped = {}, 1, 0, 0
-- Only scalar summaries enter this queue. Avoid synchronous console floods inside game calls.
local function budget(tag)
    if tag == "RATE" or tag == "MAX" or tag == "VALUE" then
        -- Leave room for the first four samples of a different low-priority source.
        return (samples[tag] or 0) <= 4 and 108 or 96
    end
    if tag == "DRAW" then return 144 end
    return 192
end

local function emit(line, tag)
    if tail - head + 1 >= budget(tag) then
        dropped = dropped + 1
        return false
    end
    tail = tail + 1
    lines[tail] = line
    if tag then kept[tag] = (kept[tag] or 0) + 1 end
    return true
end

local function flush()
    for _ = 1, 3 do
        if head > tail then break end
        logline(lines[head])
        lines[head] = nil
        head = head + 1
    end
    if head > tail then head, tail = 1, 0 end
end

local function label(obj)
    local addr = call(obj, "get_address")
    if not addr or addr == 0 then return "?" end
    if not ids[addr] then
        lastID = lastID + 1
        ids[addr] = lastID
    end
    return tostring(ids[addr])
end

local function row_values(obj, kind)
    local out = {}
    for i, suffix in ipairs(columns) do out[i] = scalar(read(obj, kind .. suffix)) end
    return table.concat(out, ",")
end

local function tables(manager)
    if samples.tables then return end
    local data = read(read(manager, "setting"), "tables")
    if not data then return end
    local ok = true
    for _, kind in ipairs({"P", "V"}) do
        local arr = read(data, kind)
        local td = kind == "P" and PROB or RATE
        local n = array_length(arr, td)
        if n and n > 0 and n <= 16 then
            for i = 0, n - 1 do
                local obj = call(arr, "get_element", i)
                if matches(obj, td) then
                    local row = label(obj)
                    if emit("TABLE " .. kind .. "[" .. i .. "] row=" .. row .. " " .. row_values(obj, kind))
                        and row ~= "?" then knownRows[row] = true end
                else
                    warn("table element " .. kind)
                end
            end
        else
            warn("table " .. kind .. " length=" .. scalar(n))
            ok = false
        end
    end
    samples.tables = ok or (samples.SYNC or 0) >= 1
end

local function session(service)
    local q = read(service, "session")
    local p = read(q, "param")
    return " session=" .. scalar(read(q, "kind")) .. " state=" .. scalar(read(p, "state"))
        .. " init=" .. scalar(read(q, "init")) .. " leave=" .. scalar(read(q, "leave"))
        .. " end=" .. scalar(read(q, "ending")) .. " self=" .. scalar(read(p, "self"))
        .. " host=" .. scalar(read(p, "host"))
end

local function quest()
    local mission = read(read(get(nil, "missionMgr"), "director"), "mission")
    return " mission=" .. scalar(read(mission, "id")) .. " type=" .. scalar(read(mission, "missionType"))
        .. " lv=" .. scalar(read(read(mission, "questData"), "level"))
        .. session(read(get(nil, "networkMgr"), "service"))
end

local function snapshot(holder, with_hp, entering)
    if read(holder, "destroyed") ~= false then return " invalidHolder" end
    local em = read(holder, "em")
    if not em or read(em, "remove") ~= false then return " contextNotReady" end
    local basic = read(em, "basic")
    local s = " em=" .. scalar(read(basic, "emID")) .. " uid=" .. scalar(read(basic, "unique"))
        .. " roll=" .. rolls(read(em, "rolls")) .. " players=" .. scalar(read(em, "players"))
    if with_hp then
        local ready = read(holder, "ready")
        local h
        if not entering or ready == true then h = read(read(holder, "chara"), "healthMgr") end
        local hp, max
        if matches(read(h, "maxBox"), "via.rds.DahliaFloatBox") then max = get(h, "getMax") end
        if matches(read(h, "hpBox"), "via.rds.DahliaFloatBox") then hp = get(h, "getHp") end
        s = s .. " hp=" .. scalar(hp) .. " max=" .. scalar(max)
            .. " ready=" .. scalar(ready) .. " main=" .. scalar(read(em, "target"))
            .. " legend=" .. scalar(read(basic, "legend")) .. " hard=" .. scalar(read(basic, "hard"))
            .. " baseHp=" .. scalar(read(read(em, "base"), "baseHp"))
    end
    return s
end

local function pre(spec, args)
    if not active or not args then return end
    local tag, owner = spec[1], spec[2]
    calls[tag] = calls[tag] + 1
    if (samples[tag] or 0) >= spec[7] then capped = capped + 1 return end
    if tail - head + 1 >= budget(tag) then dropped = dropped + 1 return end
    if not thread_ready() then return end
    local storage = thread.get_hook_storage()
    if not storage then return end
    local receiver = not spec[5] and reference(args[2], owner) or nil
    if not spec[5] and not receiver then warn(tag .. " receiver") return end
    serial = serial + 1
    local id = tag .. "#" .. serial .. " f=" .. frame .. " t=" .. scalar(safe(thread.get_id))
    local data = {id = id, tag = tag}
    if tag == "HOST" then
        data.more = " flag=" .. scalar(boolbit(args[3])) .. session(receiver)
    elseif tag == "DRAW" or tag == "VALUE" then
        local kind = tag == "DRAW" and "P" or "V"
        local row = label(receiver)
        data.more = " row=" .. row .. " arg=" .. scalar(int32(args[3]))
        if not knownRows[row] then
            data.more = data.more .. " cols=" .. row_values(receiver, kind)
            if row ~= "?" then data.row = row end
        end
    else
        local rawHolder = args[spec[5] and 2 or 3]
        local holder = reference(rawHolder, HOLDER)
        if not holder then warn(tag .. " holder") return end
        data.id = id .. " ctx=" .. label(holder)
        if tag == "SYNC" or tag == "APPLY" then
            local extra = ""
            if tag == "SYNC" then
                local arg = reference(args[4], ARG)
                extra = " spawn=" .. scalar(read(arg, "spawnID")) .. " stage=" .. scalar(read(arg, "stage"))
                    .. " range=" .. scalar(read(arg, "range")) .. " sync=" .. scalar(int32(args[5]))
                    .. " received=" .. rolls(read(arg, "received"))
                tables(receiver)
            else
                local em = read(holder, "em")
                if not em or label(em) == "?" or label(em) ~= label(receiver) then
                    warn("APPLY receiver/holder mismatch")
                    return
                end
            end
            data.rawHolder = rawHolder
            emit(data.id .. " enter" .. extra .. snapshot(holder, tag == "APPLY", true) .. quest(), tag)
        elseif tag == "RATE" then
            local k = int32(args[3])
            local kind = k ~= nil and k == enum.health and "HEALTH" or (k ~= nil and k == enum.attack and "ATTACK" or "?")
            data.more = " kind=" .. kind .. "(" .. scalar(k) .. ")" .. snapshot(holder, false)
        elseif tag == "MAX" then
            data.more = " flag=" .. scalar(boolbit(args[3])) .. snapshot(holder, false)
        end
    end
    samples[tag] = (samples[tag] or 0) + 1
    storage[guard_key] = data
end

local function post(spec, retval)
    if not active then return end
    local storage = thread.get_hook_storage()
    local data = storage and storage[guard_key]
    if not data or data.tag ~= spec[1] then return end
    storage[guard_key] = nil
    if data.rawHolder ~= nil then
        local holder = thread_ready() and reference(data.rawHolder, HOLDER)
        if holder then
            emit(data.id .. " exit" .. snapshot(holder, data.tag == "APPLY"), data.tag)
        else
            emit(data.id .. " exit invalidHolder", data.tag)
        end
        return
    end
    local value
    if spec[4] == FLOAT and retval ~= nil then value = safe(sdk.to_float, retval)
    elseif spec[4] == BOOL then value = boolbit(retval)
    elseif spec[4] == INT then value = int32(retval) end
    if emit(data.id .. data.more .. " result=" .. scalar(value), data.tag) and data.row then
        knownRows[data.row] = true
    end
end

local function update()
    frame = frame + 1
    if head <= tail and frame % 4 == 0 then flush() end
    if frame >= nextWindow then
        samples, ids, knownRows, nextWindow = {}, {}, {}, frame + 1800
    end
end

local function status()
    local out = {"queued=" .. queued .. "/" .. #specs, "gaps=" .. issues, "dropped=" .. dropped,
        "capped=" .. capped, "pending=" .. (tail-head+1), "hits/queuedLines"}
    for _, spec in ipairs(specs) do
        out[#out + 1] = spec[1] .. "=" .. (calls[spec[1]] or 0) .. "/" .. (kept[spec[1]] or 0)
    end
    return table.concat(out, " ")
end

local function start()
    local game = call(reframework, "get_game_name")
    local version = sdk and safe(sdk.get_tdb_version)
    local revision = call(reframework, "get_commit_hash")
    logline("BOOT " .. VERSION .. " read-only game=" .. tostring(game) .. " TDB=" .. tostring(version)
        .. " REF=" .. tostring(revision))
    if game ~= "mhwilds" or version ~= 81 or not thread or not thread.get_hook_storage
        or not sdk.hook or not sdk.get_thread_context or not sdk.to_float or not sdk.to_int64
        or not sdk.to_managed_object or not sdk.is_managed_object or not re or not re.on_frame
        or not re.on_script_reset then
        logline("BLOCKED game, TDB or API mismatch")
        return
    end
    prepare_fields()
    accessor("getMax", HEALTH, "get_MaxHealth", FLOAT, false)
    accessor("getHp", HEALTH, "get_Health", FLOAT, false)
    for _, pair in ipairs({{"networkMgr", "app.NetworkManager"}, {"missionMgr", "app.MissionManager"}}) do
        local parent = call(resolve(pair[2]), "get_parent_type")
        local base = full(parent)
        if base == "ace.GAElement`1<" .. pair[2] .. ">" then
            types[base] = parent
            accessor(pair[1], base, "get_Instance", pair[2], true)
        else
            warn("manager parent " .. pair[2])
        end
    end
    local seen = {}
    for _, spec in ipairs(specs) do
        local key = spec[1]
        calls[key] = 0
        local method = checked(spec[2], spec[3], spec[4], spec[5], spec[6], true)
        if not method or seen[method.address] then
            logline("BLOCKED signature, stub or alias " .. key .. " " .. spec[2] .. "." .. spec[3])
            return
        end
        methods[key], seen[method.address] = method, true
    end
    if not fields.destroyed or not fields.remove or not fields.em or not enum.health or not enum.attack then
        logline("BLOCKED required metadata")
        return
    end
    _G[guard_key] = true
    re.on_frame(update)
    re.on_script_reset(function()
        active = false
        logline("RESET " .. status())
        ids, samples, knownRows, lines, head, tail = {}, {}, {}, {}, 1, 0
    end)
    if re.on_draw_ui then
        re.on_draw_ui(function()
            if imgui and safe(imgui.collapsing_header, "MHWilds | HP probe (read only)") then
                safe(imgui.text, status())
                if safe(imgui.button, "Log probe status") then logline("STATUS " .. status()) end
            end
        end)
    end
    for _, spec in ipairs(specs) do
        local tag = spec[1]
        local ok = pcall(sdk.hook, methods[tag].method, function(args)
            if not pcall(pre, spec, args) then warn(tag .. " pre") end
            -- No pre-hook result means CALL_ORIGINAL.
        end, function(retval)
            if not pcall(post, spec, retval) then warn(tag .. " post") end
            return retval
        end)
        if not ok then
            logline("BLOCKED queue " .. tag .. " (all callbacks inactive)")
            return
        end
        queued = queued + 1
    end
    active = true
    logline("QUEUED " .. status() .. " M3,M2,M1,0,P1,P2,P3")
end

local ok, err = pcall(start)
if not ok then
    active = false
    logline("BLOCKED startup " .. tostring(err):sub(1, 180))
end
