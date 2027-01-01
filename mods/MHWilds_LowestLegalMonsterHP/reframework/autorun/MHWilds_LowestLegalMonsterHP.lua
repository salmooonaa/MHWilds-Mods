-- Wilds / TDB 81. Only a locally rolled health grade may change, once at creation.
local NAME, VERSION = "MHWilds_LowestLegalMonsterHP", "0.1.3"
local CONFIG = NAME .. ".json"
local KEY = "__" .. NAME
if _G[KEY] or _G[KEY .. "_probe"] then return end
_G[KEY] = true

local function message(text)
    if log and log.info then pcall(log.info, "[" .. NAME .. "] " .. text) end
end

local function try(fn, ...)
    if not fn then return nil end
    local ok, value = pcall(fn, ...)
    if ok then return value end
    return nil
end

local cfg = {enabled = true, debug = false}
local dirty, saveError, readOnly = false, false, false
local function load_config()
    local raw = try(fs and fs.read, CONFIG)
    if raw == "" then
        -- REF also returns an empty string for an existing empty or unreadable file.
        -- REF uses a case-sensitive regex. Windows can open the same file under a different case.
        local pattern = (NAME .. "[.]json"):gsub("%a", function(c) return "[" .. c:lower() .. c:upper() .. "]" end)
        local files = try(fs.glob, pattern)
        if type(files) == "table" and not next(files) then dirty = true return end
    end
    if type(raw) == "string" then raw = raw:gsub("^\239\187\191", "") end
    local data = type(raw) == "string" and raw:match("^%s*{") and try(json and json.load_string, raw)
    if type(data) ~= "table" or type(data.enabled) ~= "boolean"
        or (data.debug ~= nil and type(data.debug) ~= "boolean") then
        cfg.enabled, readOnly = false, true
        return
    end
    cfg = data
    if cfg.debug == nil then cfg.debug = false end
end

local function save()
    if not dirty or readOnly then return end
    saveError = try(json and json.dump_file, CONFIG, cfg) ~= true
    dirty = saveError
end

local frame, generation, armed, debugHook = 0, 0, false, false
local recent, status, font = nil, "等待初始化", nil
local faults, missing = 0, nil
local calls, checked, changes, last, posted = 0, 0, 0, "waiting", nil
local bosses, bossChanges = 0, 0
local reasons = {
    waiting = "未收到生成回调。请进入新任务，等待怪物生成。",
    context = "生成上下文不可用，保留原档。",
    network = "网络管理器未就绪，保留原档。",
    role = "仅处理单人或本机任务房主的生成。",
    received = "收到同步数据或无法核实来源，保留原档。",
    storage = "生成回调未配对，保留原档。",
    authority = "本机不负责此次生成，保留原档。",
    range = "此次没有可用的随机血量范围。",
    array = "无法读取本次抽取的血量档。",
    ["table"] = "难度表未就绪或没有可确认的合法档。",
    race = "任务、生成对象或原档已变化，跳过调整。",
    verify = "写入结果未通过核对，请检查其他血量模组。",
    fixed = "本次为固定档，无需调整。",
    minimum = "原档已最低，无需调整。",
    changed = "血量档已调整并回读。最大血量由游戏结算。",
}
local function fault(site)
    faults = faults + 1
    if faults <= 3 then message("Could not verify " .. site .. ".") end
end

-- All descriptor discovery runs at initialization. No lookup in rendering or hot callbacks.
local T, F, M, E = {}, {}, {}, {}
local INT, FLOAT, BOOL, VOID = "System.Int32", "System.Single", "System.Boolean", "System.Void"
local MANAGER, HOLDER, ARG = "app.EnemyManager", "app.cEnemyContextHolder", "app.cContextCreateArg_Enemy"
local EM, BASIC, NETINFO = "app.cEnemyContext", "app.cEmModuleBasic", "app.cEnemyNetMemberInfo"
local DIFF = "app.user_data.EmParamDifficulty2"
local PROB, RATE = DIFF .. ".cRandomProbabilityTable", DIFF .. ".cRandomRateTable"
local SETTINGS = "app.user_data.EnemyManagerSetting"
local NETWORK, SERVICE = "app.NetworkManager", "app.Net_SessionService"
local SESSION, SESSION_TYPE = "app.net_session_manager.SessionManager", "app.net_session_manager.SESSION_TYPE"
local PARAM = SESSION .. ".cSessionParam"
local QUEST, LOCAL = "app.net_quest_session.cQuestSession", "app.net_local_session.cLocalSession"
local SYNCTYPE, RANDOM, CATEGORY = "app.EnemyDef.SYNC_TYPE", "app.EnemyDef.DIFFICULTY_RANDOM_TYPE", "app.EnemyDef.CATEGORY"
local HEALTH = "app.cHealthManager"
local columns = {"M3", "M2", "M1", "0", "P1", "P2", "P3"}

local function invoke(o, k, ...)
    return o[k](o, ...)
end

local function call(o, k, ...)
    if o == nil then return nil end
    local ok, value = pcall(invoke, o, k, ...)
    if ok then return value end
    return nil
end

local function full(td)
    return call(td, "get_full_name")
end

local function need(value, key)
    if not value then error(key, 0) end
    return value
end

local function resolve(name)
    if not T[name] then
        local td = try(sdk.find_type_definition, name)
        need(td and full(td) == name, name)
        T[name] = td
    end
    return T[name]
end

local function matches(obj, owner)
    if not obj or not T[owner] then return false end
    local actual = call(obj, "get_type_definition")
    return actual ~= nil and (actual == T[owner] or call(actual, "is_a", T[owner]) == true)
end

local function managed(ptr, owner)
    if ptr == nil or try(sdk.is_managed_object, ptr) ~= true then return nil end
    local obj = try(sdk.to_managed_object, ptr)
    if matches(obj, owner) then return obj end
    return nil
end

local function thread_ready()
    local ptr = try(sdk.get_thread_context)
    local n = ptr ~= nil and try(sdk.to_int64, ptr)
    return type(n) == "number" and n ~= 0
end

local function field(alias, owner, name, target, static)
    local f = call(resolve(owner), "get_field", name)
    need(f and call(f, "get_name") == name and full(call(f, "get_declaring_type")) == owner
        and full(call(f, "get_type")) == target and call(f, "is_static") == (static == true),
        owner .. "." .. name)
    F[alias] = {field = f, owner = owner}
    return f
end

local function constant(alias, owner, name)
    local f = field(alias, owner, name, owner, true)
    local n = call(f, "get_data", nil)
    need(call(f, "is_literal") == true and type(n) == "number", owner .. "." .. name)
    E[alias] = n
end

local function read(o, key)
    local d = F[key]
    if not d or not matches(o, d.owner) then return nil end
    return call(d.field, "get_data", o)
end

local function address(m)
    local ptr = call(m, "get_function")
    local n = ptr ~= nil and try(sdk.to_int64, ptr)
    if type(n) == "number" and n ~= 0 then return n end
    return nil
end

local function method(alias, owner, name, result, static, args, hook)
    local td = resolve(owner)
    local proto = name .. "(" .. table.concat(args, ", ") .. ")"
    local m = call(td, "get_method", proto)
    local addr = address(m)
    local id = owner .. "." .. proto
    need(m and addr and full(call(m, "get_declaring_type")) == owner
        and call(m, "get_name") == name and call(m, "is_static") == static
        and full(call(m, "get_return_type")) == result and call(m, "get_num_params") == #args, id)
    local params = call(m, "get_param_types")
    need(params and #params == #args, id)
    for i, arg in ipairs(args) do need(full(params[i]) == arg, id) end
    if hook then
        local list = need(call(td, "get_methods"), id)
        local hits = 0
        for i = 1, #list do
            if address(list[i]) == addr then hits = hits + 1 end
        end
        need(hits == 1, id)
    end
    M[alias] = {method = m, owner = owner, static = static}
end

local function run(key, obj, ...)
    local m = M[key]
    if not m or (not m.static and not matches(obj, m.owner)) then return nil end
    return call(m.method, "call", obj, ...)
end

local function init_bindings()
    constant("health", RANDOM, "HEALTH")
    constant("attack", RANDOM, "ATTACK")
    constant("boss", CATEGORY, "BOSS")
    constant("small", CATEGORY, "ZAKO")
    constant("auto", SYNCTYPE, "AUTO")
    constant("master", SYNCTYPE, "ONLY_MASTER")
    constant("localOnly", SYNCTYPE, "ONLY_LOCAL")
    constant("keep", SYNCTYPE, "ONLY_MASTER_FOR_KEEP_QUEST")
    constant("quest", SESSION_TYPE, "QUEST")
    constant("inactive", SESSION .. ".SESSION_STATE", "INACTIVE")
    constant("active", SESSION .. ".SESSION_STATE", "ACTIVE")
    constant("none", QUEST .. ".LEAVE_STATE", "NONE")
    need(E.health == 0 and E.attack == 1 and E.quest == 2 and E.active ~= E.inactive, "enum layout")
    local offset = field("offset", "app.EnemyDef", "DifficultyRandomOffset", INT, true)
    E.offset = call(offset, "get_data", nil)
    need(E.offset == (#columns - 1) / 2, "grade layout")

    field("switching", NETWORK, "_IsSwitchingLocal", BOOL)
    field("isLocal", NETWORK, "_IsLocalNetwork", BOOL)
    field("users", NETWORK, "_UserInfoManager", "app.Net_UserInfoManager")
    field("service", NETWORK, "_SessionService", SERVICE)
    field("quest", SERVICE, "_QuestSession", QUEST)
    field("local", SERVICE, "_LocalSession", LOCAL)
    field("kind", SESSION, "_SessionType", SESSION_TYPE)
    field("param", SESSION, "SessionParam", PARAM)
    field("state", PARAM, "_SessionState", SESSION .. ".SESSION_STATE")
    field("self", PARAM, "_SelfMemberIndex", INT)
    field("host", PARAM, "_HostMemberIndex", INT)
    field("leave", QUEST, "_LeaveState", QUEST .. ".LEAVE_STATE")
    field("ending", QUEST, "_CallEndQuest", BOOL)
    field("joining", LOCAL, "IsQuestJoinWait", BOOL)
    field("localHost", LOCAL, "IsQuestHost", BOOL)
    local base = full(call(resolve(NETWORK), "get_parent_type"))
    need(base == "ace.GAElement`1<app.NetworkManager>", NETWORK .. " parent")
    T[base] = call(T[NETWORK], "get_parent_type")
    local getter = pcall(method, "network", base, "get_Instance", NETWORK, true, {})
    local slot = pcall(field, "networkInstance", base, "_Instance", NETWORK, true)
    need(getter or slot, NETWORK .. " instance")
    method("online", SERVICE, "isOnline", BOOL, false, {SESSION_TYPE})
    method("multi", SERVICE, "isMultiplay", BOOL, false, {SESSION_TYPE})
    method("questHost", SERVICE, "isQuestSessionHost", BOOL, false, {BOOL})
    method("sessionHost", SERVICE, "isSessionHost", BOOL, false, {SESSION_TYPE, BOOL})

    field("destroyed", "app.cGameContextHolder", "<IsDestroyed>k__BackingField", BOOL)
    field("em", HOLDER, "_Em", EM)
    field("remove", EM, "IsRequestRemoveContext", BOOL)
    field("basic", EM, "Basic", BASIC)
    field("category", BASIC, "Category", CATEGORY)
    field("emID", BASIC, "EmID", "app.EnemyDef.ID")
    field("uid", BASIC, "UniqueIndex", INT)
    field("net", EM, "NetInfo", NETINFO)
    field("authority", NETINFO, "_HostMemberIndex", INT)
    field("own", NETINFO, "_SelfMemberIndex", INT)
    field("rolls", EM, "DifficultyRandomArray", "System.Int32[]")
    field("range", ARG, "<DifficultyAdjustRange>k__BackingField", INT)
    field("received", ARG, "<DifficultyRandomArrayForReceiveNet>k__BackingField", "System.Int32[]")
    field("settings", MANAGER, "_Setting", SETTINGS)
    field("difficulty", SETTINGS, "_Difficulty2", DIFF)
    field("probabilities", DIFF, "_RandomProbabilityTblArray", PROB .. "[]")
    field("rates", DIFF, "_RandomRateTblArray", RATE .. "[]")
    for _, col in ipairs(columns) do
        field("p" .. col, PROB, "_Prob" .. col, INT)
        field("v" .. col, RATE, "_Value" .. col, FLOAT)
    end
    local direct = pcall(method, "get", "System.Int32[]", "Get", INT, false, {INT})
    local boxed = pcall(field, "boxedInt", INT, "m_value", INT)
    need(direct or boxed, "System.Int32[] read")
    method("set", "System.Int32[]", "Set", VOID, false, {INT, INT})
    method("sync", MANAGER, "setupNetSyncRandomValue", VOID, false, {HOLDER, ARG, SYNCTYPE}, true)
end

local function debug_bindings()
    field("chara", HOLDER, "_Chara", "app.cCharacterContext")
    field("healthMgr", "app.cCharacterContext", "<HealthManager>k__BackingField", HEALTH)
    field("maxBox", HEALTH, "_MaxHealth", "via.rds.DahliaFloatBox")
    field("players", EM, "PlayerCountWhenApplyDifficulty", INT)
    method("maxHp", HEALTH, "get_MaxHealth", FLOAT, false, {})
    method("apply", EM, "applyDifficulty_Health", VOID, false, {HOLDER}, true)
    need(address(M.apply.method) ~= address(M.sync.method), "shared hooks")
end

local function identity(obj)
    local ptr = call(obj, "get_address")
    if math.type(ptr) == "integer" and ptr ~= 0 then return ptr end
    return nil
end

local function session_snapshot()
    local net = run("network", nil)
    -- Same typed static slot as get_Instance(). Do not substitute a lobby manager.
    if not net and F.networkInstance then
        net = call(F.networkInstance.field, "get_data", nil)
    end
    if not matches(net, NETWORK) then return nil, "network" end
    if read(net, "switching") ~= false then return nil end
    local service, localNet = read(net, "service"), read(net, "isLocal")
    if not service or type(localNet) ~= "boolean" or not read(net, "users") then return nil end
    local q = read(service, "quest")
    if not q or read(q, "kind") ~= E.quest or read(q, "leave") ~= E.none
        or read(q, "ending") ~= false then return nil end
    local param = read(q, "param")
    local state, me, host = read(param, "state"), read(param, "self"), read(param, "host")
    if math.type(state) ~= "integer" or math.type(me) ~= "integer" or math.type(host) ~= "integer" then return nil end
    local localSession = localNet and read(service, "local")
    if localNet and (not localSession or read(localSession, "joining") ~= false) then return nil end
    local localHost = localNet and read(localSession, "localHost")
    if localNet and type(localHost) ~= "boolean" then return nil end
    -- SessionParam is a System.ValueType. REF allocates fresh storage on each
    -- field read. Its buffer address is unrelated to the lifetime of the quest.
    local nid, sid, qid = identity(net), identity(service), identity(q)
    local lid = localNet and identity(localSession)
    if not nid or not sid or not qid or (localNet and not lid) then return nil end
    local stamp = (":%d/%d/%d/%d/%d/%d/%d/%d"):format(
        nid, sid, qid, lid or 0, state, me, host, localHost and 1 or 0)
    return stamp, service, localNet, state, me, host, localHost
end

local function authority()
    local stamp, service, localNet, state, me, host, localHost = session_snapshot()
    if not stamp then return nil, service end
    local online = run("online", service, E.quest)
    local role
    if online == true then
        if localNet then
            if not localHost then return nil end
        elseif state ~= E.active or me < 0 or me ~= host then
            return nil
        end
        if run("questHost", service, true) == true and run("sessionHost", service, E.quest, true) == true then
            role = localNet and "local-host" or "quest-host"
        end
    elseif online == false and state == E.inactive and me == -1 and host == -1
        and run("multi", service, E.quest) == false then
        role = "solo"
    end
    if not role then return nil end
    -- A service call can reenter Lua or begin a transition before it returns.
    if session_snapshot() ~= stamp then return nil, "race" end
    return role .. stamp, nil, stamp
end

local function item(array, index, owner)
    local n = call(array, "get_size")
    if not n or index < 0 or index >= n then return nil end
    local row = call(array, "get_element", index)
    if matches(row, owner) then return row end
    return nil
end

-- The game draws in [0,99], subtracts the first six weights, then uses the remainder.
-- A bucket needs both a positive configured weight and a reachable interval.
local function minimum(probs, rates, old)
    local best, bestRate, original, count, covered = nil, nil, nil, 0, 0
    for index, suffix in ipairs(columns) do
        local p = read(probs, "p" .. suffix)
        if type(p) ~= "number" or not math.tointeger(p) or p < 0 then return nil end
        if p > 0 and covered < 100 then
            local value = read(rates, "v" .. suffix)
            if type(value) ~= "number" or value ~= value or value <= 0 or value == math.huge then return nil end
            local grade = index - 1 - E.offset
            count = count + 1
            if old == grade then original = value end
            if not bestRate or value < bestRate then best, bestRate = grade, value end
        end
        covered = covered + p
    end
    if not original or not bestRate then return nil end
    if count < 2 or original <= bestRate then best = old end
    return best, original, bestRate, count
end

local function local_roll(em, sync)
    if sync == E.localOnly then return true end
    if sync ~= E.auto and sync ~= E.master and sync ~= E.keep then return false end
    local info = read(em, "net")
    local leader, me = read(info, "authority"), read(info, "own")
    return math.type(me) == "integer" and me >= -1 and (leader == -1 or (me >= 0 and leader == me))
end

-- Check both sides of setup. Never assume a received array is still present on return.
local function no_received_array(arg)
    if not arg then return false end
    local ok, received = pcall(invoke, F.received.field, "get_data", arg)
    return ok and received == nil
end

local function element_grade(array)
    if not F.boxedInt then return nil end
    local box = call(array, "get_element", E.health)
    local value = type(box) == "number" and box or read(box, "boxedInt")
    if math.type(value) == "integer" then return value end
    return nil
end

local function grade(array)
    local value = run("get", array, E.health)
    if value == nil then return element_grade(array) end
    if math.type(value) == "integer" then return value end
    return nil
end

-- A singleton getter can itself trigger other callbacks after our last Get.
-- Prefer the independent SystemArray view on the final comparison.
local function unchanged(array, value)
    local live = element_grade(array)
    if live == nil then live = grade(array) end
    return live ~= nil and live == value
end

-- Keep scalar identity from entry. An address alone does not identify the
-- lifetime of a pooled monster. The game creates the roll array inside setup.
local function same_enemy(data, holder, em)
    if not armed or not cfg.enabled or data.generation ~= generation or not data.enemy
        or identity(em) ~= data.enemy or read(holder, "destroyed") ~= false
        or identity(read(holder, "em")) ~= data.enemy or read(em, "remove") ~= false then return false end
    local basic = read(em, "basic")
    return basic and identity(basic) == data.basic and read(basic, "uid") == data.uid
        and read(basic, "emID") == data.id and read(basic, "category") == data.category
end

local function finish(data)
    if not armed or not cfg.enabled or data.generation ~= generation or not thread_ready() then return end
    last = "context"
    local manager, holder, arg = managed(data.manager, MANAGER), managed(data.holder, HOLDER), managed(data.arg, ARG)
    if not manager or not holder or not arg then return end
    local em = read(holder, "em")
    if not same_enemy(data, holder, em) then last = "race" return end
    if not local_roll(em, data.sync) then last = "authority" return end
    local range, category = data.range, data.category
    if read(arg, "range") ~= range then last = "race" return end
    -- A received array belongs to the authoritative sender. A failed read is not an empty array.
    if not no_received_array(arg) then last = "received" return end
    last = "array"
    local array = read(em, "rolls")
    if not matches(array, "System.Int32[]") or (call(array, "get_size") or 0) <= E.attack then return end
    local old = grade(array)
    if type(old) ~= "number" then return end
    last = "race"
    local arrayPtr = identity(array)
    local function attached()
        return arrayPtr and same_enemy(data, holder, em) and local_roll(em, data.sync)
            and no_received_array(arg) and read(arg, "range") == range
            and identity(read(em, "rolls")) == arrayPtr
    end
    -- Manager calls and Get can reenter another mod. Read the current weights
    -- only after those calls, then verify the live references before Set.
    if not attached() or authority() ~= data.role or not attached() or grade(array) ~= old
        or session_snapshot() ~= data.session or not attached() or not unchanged(array, old) or not attached() then return end
    last = "table"
    local settings = read(read(manager, "settings"), "difficulty")
    local probs = item(read(settings, "probabilities"), range, PROB)
    local rates = item(read(settings, "rates"), E.health, RATE)
    if not probs or not rates then return end
    local best, before, after, count = minimum(probs, rates, old)
    if best == nil then return end
    last = "race"
    if not attached() then return end
    if best ~= old then
        local written = pcall(invoke, M.set.method, "call", array, E.health, best)
        if not attached() then return end
        local observed = grade(array)
        if observed == nil and attached() then observed = grade(array) end
        if session_snapshot() ~= data.session or not attached() then return end
        if observed ~= nil and (not unchanged(array, observed) or not attached()) then return end
        if not written or observed ~= best then
            if observed == best and authority() == data.role and attached() and grade(array) == best
                and session_snapshot() == data.session and attached() and unchanged(array, best) and attached() then
                pcall(invoke, M.set.method, "call", array, E.health, old)
            end
            last = "verify"
            fault("grade")
            return
        end
        changes = changes + 1
    end
    checked = checked + 1
    last = best ~= old and "changed" or (count == 1 and "fixed" or "minimum")
    if category == E.boss then
        bosses = bosses + 1
        if best ~= old then bossChanges = bossChanges + 1 end
    end
    if cfg.debug and category == E.boss then
        recent = {addr = identity(holder), enemy = data.enemy, uid = data.uid, id = data.id,
                  basic = data.basic, category = data.category, generation = data.generation,
                  old = old, best = best, before = before, after = after, count = count, range = range,
                  role = data.role, frame = frame, pending = true}
    end
end

local function prepare(args)
    if not armed or not cfg.enabled then return end
    local started = generation
    calls, last = calls + 1, "context"
    if not args or not thread_ready() then return end
    if args[5] == nil then return end
    local arg, holder = managed(args[4], ARG), managed(args[3], HOLDER)
    if not no_received_array(arg) then last = "received" return end
    local range = read(arg, "range")
    if math.type(range) ~= "integer" or range < 0 then last = "range" return end
    local em = read(holder, "em")
    local basic = read(em, "basic")
    local enemy, component = identity(em), identity(basic)
    local category, uid, id = read(basic, "category"), read(basic, "uid"), read(basic, "emID")
    if not enemy or not component or not uid or not id or (category ~= E.boss and category ~= E.small) then return end
    local role, why, session = authority()
    if not armed or not cfg.enabled or started ~= generation then return end
    if not role then last = why or "role" return end
    local raw = try(sdk.to_int64, args[5])
    if math.type(raw) ~= "integer" then return end
    last = "storage"
    local storage = thread.get_hook_storage()
    if storage then
        storage[KEY] = {manager = args[2], holder = args[3], arg = args[4], sync = raw & 0xffffffff,
                         role = role, session = session, generation = started, range = range,
                         enemy = enemy, basic = component, uid = uid, id = id, category = category}
    end
end

local function complete()
    if not armed then return end
    local storage = thread.get_hook_storage()
    if not storage then return end
    local data = storage[KEY]
    storage[KEY] = nil
    if data then finish(data) end
end

-- Optional telemetry observes only the first matching health application. No second lottery.
local function applied_grade(em)
    local array = read(em, "rolls")
    if matches(array, "System.Int32[]") and (call(array, "get_size") or 0) > E.health then
        return grade(array)
    end
end

local function before_health(args)
    local row = recent
    if not args or not row or not row.pending or not cfg.debug or not thread_ready() then return end
    local store = thread.get_hook_storage()
    local em = managed(args[2], EM)
    if store and row.enemy and identity(em) == row.enemy and read(em, "remove") == false then
        store[KEY] = {receiver=args[2], holder=args[3], row=row, before=applied_grade(em)}
    end
end

local function inspect_health()
    local row = recent
    if not row or not row.pending or not cfg.debug or frame - row.frame > 900 or not thread_ready() then return end
    local storage = thread.get_hook_storage()
    local sample = storage and storage[KEY]
    if not sample or sample.row ~= row or not row.enemy or not row.id
        or identity(managed(sample.receiver, EM)) ~= row.enemy then return end
    local holder = managed(sample.holder, HOLDER)
    if not holder or not row.addr or row.addr ~= identity(holder)
        or read(holder, "destroyed") ~= false then return end
    local em = read(holder, "em")
    if not same_enemy(row, holder, em) then return end
    row.pending = false
    if authority() ~= row.role or not same_enemy(row, holder, em) then row.apply = "session" return end
    local after = applied_grade(em)
    if sample.before == nil then row.apply = "unverified"
    elseif sample.before ~= row.best then row.apply = "before"
    elseif after == nil then row.apply = "unverified"
    elseif after ~= row.best then row.apply = "during"
    else row.apply = "stable" end
    local h = read(read(holder, "chara"), "healthMgr")
    if not read(h, "maxBox") then return end
    local hp = run("maxHp", h)
    if type(hp) == "number" and hp > 0 and hp < math.huge then
        row.hp = hp
        row.players = read(em, "players")
    end
end

local function install()
    need(reframework and call(reframework, "get_game_name") == "mhwilds", "wrong game")
    need(sdk and try(sdk.get_tdb_version) == 81 and sdk.hook and sdk.to_int64 and sdk.to_managed_object
         and sdk.is_managed_object and sdk.get_thread_context and thread and thread.get_hook_storage, "TDB or API")
    init_bindings()
    local ok, queued = pcall(sdk.hook, M.sync.method, function(args)
        if not pcall(prepare, args) then fault("enter") end
    end, function(retval)
        if not pcall(complete) then fault("exit") end
        return retval
    end)
    need(ok and queued ~= false, "creation hook")
    armed = true
    if pcall(debug_bindings) then
        local installed, accepted = pcall(sdk.hook, M.apply.method, function(args)
            if not cfg.debug or not recent or not recent.pending then return end
            if not pcall(before_health, args) then fault("before health") end
        end, function(retval)
            if not pcall(inspect_health) then fault("panel") end
            return retval
        end)
        debugHook = installed and accepted ~= false
    end
end

local function text(s) imgui.text(s) end
local function control(key, label)
    local changed, value = imgui.checkbox(label, cfg[key])
    if changed and type(value) == "boolean" then
        if key == "enabled" then
            generation = generation + 1
            calls, checked, changes, last, posted = 0, 0, 0, "waiting", nil
            bosses, bossChanges = 0, 0
        end
        cfg[key], dirty, recent = value, true, nil
        save()
    end
end
local function diagnostics()
    if try(imgui.button, "写入诊断日志##" .. NAME) then
        local blocked = readOnly and "config" or missing and "incompatible" or not cfg.enabled and "off"
        local apply = not cfg.debug and "off" or not debugHook and "missing" or not recent and "none"
            or recent.apply or (recent.timeout and "timeout" or "waiting")
        message(("CHECK v=%s state=%s code=%s calls=%d checked=%d changed=%d faults=%d debug=%s boss=%d bossChanged=%d apply=%s"):format(
            VERSION, blocked or (calls > 0 and "observed" or "queued"), blocked or last, calls, checked, changes,
            faults, tostring(cfg.debug), bosses, bossChanges, apply))
        posted = frame
    end
    if posted and frame - posted < 150 then text("已请求输出诊断，请在 REF 日志中搜索 CHECK。") end
end
local function draw()
    local state = readOnly and "配置异常" or missing and "未兼容"
        or saveError and "未保存" or not cfg.enabled and "已关闭"
        or (checked > 0 and ("已核对 " .. checked) or calls == 0 and "等待生成" or "尚未调整")
    if not imgui.collapsing_header("怪物血量 · 最低合法档  [" .. state .. "]  " .. VERSION .. "###" .. NAME) then return end
    if readOnly then
        text("配置无法读取，已保留文件并停用。")
        text("修复或移走 " .. CONFIG .. " 后重载脚本。")
        diagnostics()
        return
    end
    if missing then text(status) text("未匹配：" .. missing) diagnostics() return end
    control("enabled", "启用最低血量档##" .. NAME)
    text("仅影响单人或任务房主新生成的怪物。")
    if not cfg.enabled then text("已关闭，之后生成的怪物使用原版抽取。") end
    if saveError then
        text("配置读写失败，修改仅在本次运行生效。")
        if try(imgui.button, "重试保存##" .. NAME) then save() end
    end
    if not cfg.enabled then diagnostics() return end
    text((calls > 0 and "最近一次  ·  " or "") .. reasons[last])
    text(("生成回调 %d  ·  已核对 %d  ·  已调整 %d"):format(calls, checked, changes))
    text(("其中大型怪物  ·  已核对 %d  ·  已调整 %d"):format(bosses, bossChanges))
    diagnostics()
    control("debug", "显示最近生成记录##" .. NAME)
    if not cfg.debug then return end
    if not debugHook then text("未匹配血量应用方法，实测最大值不可用。") end
    text("接口异常次数  " .. faults)
    local row = recent
    if not row then text("等待符合条件的大型怪物。") return end
    local outcome = row.count == 1 and "固定档" or (row.old == row.best and "原档已最低" or "已调整")
    text(("%s  ·  怪物 %s   范围 %d   可达档 %d"):format(outcome, tostring(row.id or "?"), row.range, row.count))
    text(("原生档 %+d  × %.4f    最低档 %+d  × %.4f"):format(row.old, row.before, row.best, row.after))
    if row.apply == "session" then text("任务身份已变化，已停止本次观测。")
    elseif row.apply == "before" then text("结算前档位已变化，请检查同类模组。")
    elseif row.apply == "during" then text("结算期间档位已变化，无法确认目标档。")
    elseif row.apply == "unverified" then text("无法核实结算档位。")
    elseif row.apply == "stable" then text("结算前后均为目标档。") end
    local hp = row.hp and ("%.9g"):format(row.hp)
        or (row.pending and "等待首次结算" or row.timeout and "观测超时" or "未能读取")
    text("原生最大血量  " .. (row.old ~= row.best and "原档未结算，无法直接观测"
        or row.apply and row.apply ~= "stable" and "无法确认" or hp))
    text("实际初始最大血量  " .. hp .. "   结算人数  " .. tostring(row.players or "?"))
end

local nextFontTry = 0
local function load_font()
    if imgui and imgui.load_font and font == nil and frame >= nextFontTry then
        local id = try(imgui.load_font, NAME .. "/NotoSansSC-Regular.otf", 19)
        if math.type(id) == "integer" and id >= 0 then font = id end
        nextFontTry = frame + 300
    end
end

local function ui()
    if not imgui then return end
    load_font()
    local pushed = font and imgui.push_font and imgui.pop_font and pcall(imgui.push_font, font)
    local ok = pcall(draw)
    if pushed then pcall(imgui.pop_font) end
    if not ok then fault("UI") end
end

if not pcall(load_config) then cfg.enabled, readOnly = false, true end
if re then
    load_font()
    if re.on_draw_ui then pcall(re.on_draw_ui, ui) end
    if re.on_config_save then pcall(re.on_config_save, save) end
    if re.on_frame then
        pcall(re.on_frame, function()
            frame = frame + 1
            if recent and recent.pending and frame - recent.frame > 900 then
                recent.pending, recent.timeout = false, true
            end
            if recent and frame - recent.frame > 3600 then recent = nil end
        end)
    end
    if re.on_script_reset then
        pcall(re.on_script_reset, function()
            armed, recent = false, nil
            _G[KEY] = nil
            save()
        end)
    end
end
local ok, why = pcall(install)
if not ok then
    armed, status, missing = false, "版本或接口不匹配，保持原版。", tostring(why):sub(1, 160)
    message("Disabled: " .. missing)
else
    message(("BOOT v=%s state=%s hooks=%d"):format(VERSION, readOnly and "config" or cfg.enabled and "queued" or "off",
        debugHook and 2 or 1))
end
if dirty then save() end
