-- Optional observer for Wilds TDB 81. Do not load with the release script.
local MOD, PREFIX = "__MHWilds_ReduceElementalVFX", "[P4VFX] "
local GUARD = MOD .. "_probe"
local function info(s)
    if not log or not log.info or not pcall(log.info, PREFIX .. s) then pcall(print, PREFIX .. s) end
end
if _G[GUARD] or _G[MOD] then info("BLOCKED duplicate or release present") return end

local active, frame, tickCount, samples, queued, issues = false, 0, 0, 0, 0, 0
local queue, head, seen, counts, scopes = {}, 1, {}, {}, {}
local function gap(what)
    if seen[what] then return end
    seen[what], issues = true, issues + 1
    if issues <= 12 then info("GAP " .. what) end
end
local function sample(tag, text)
    if samples >= 120 or tickCount >= 10 or (counts[tag] or 0) >= 36 then return end
    counts[tag] = (counts[tag] or 0) + 1
    samples, tickCount = samples + 1, tickCount + 1
    queue[samples] = ("#%d f=%d %s %s"):format(samples, frame, tag, text)
end
local function flush(limit)
    while head <= samples and limit > 0 do
        info(queue[head])
        queue[head], head, limit = nil, head + 1, limit - 1
    end
    if samples >= 120 and head > samples and active then active = false info("LIMIT 120") end
end

local function safe(fn, ...)
    if not fn then return nil end
    local ok, result = pcall(fn, ...)
    if ok then return result end
    return nil
end
local function invoke(o, k, ...) return o[k](o, ...) end
local function read(o, k, ...)
    if not o then return nil end
    return safe(invoke, o, k, ...)
end
local function int(raw)
    local n = raw and safe(sdk.to_int64, raw)
    if math.type(n) == "integer" then return n end
end
local function low(raw)
    local n = int(raw)
    return n and (n & 0xffffffff)
end
local function show(v) return v ~= nil and tostring(v) or "-" end
local function full(t) return read(t, "get_full_name") end
local types, methods, fields, installed = {}, {}, {}, {}
local function resolve(name)
    if types[name] == nil then
        local t = safe(sdk.find_type_definition, name)
        types[name] = full(t) == name and t or false
        if not types[name] then gap("type " .. name) end
    end
    return types[name] or nil
end
local function isa(o, owner, value)
    if not o or not types[owner] or (not value and safe(sdk.is_managed_object, o) ~= true) then return false end
    return read(read(o, "get_type_definition"), "is_a", types[owner]) == true
end
local function object(raw, owner)
    if not raw or safe(sdk.is_managed_object, raw) ~= true then return nil end
    local o = safe(sdk.to_managed_object, raw)
    if isa(o, owner) then return o end
end
local function field(key, owner, name, kind, value)
    local h = read(resolve(owner), "get_field", name)
    if not h or read(h, "get_name") ~= name or read(h, "is_static") ~= false
        or full(read(h, "get_declaring_type")) ~= owner or full(read(h, "get_type")) ~= kind then
        gap("field " .. key) return
    end
    fields[key] = {h = h, owner = owner, value = value}
end
local function get(o, key)
    local f = fields[key]
    if f and isa(o, f.owner, f.value) then return read(f.h, "get_data", o) end
end
local function method(key, owner, name, result, static, ...)
    local params = {...}
    local h = read(resolve(owner), "get_method", name .. "(" .. table.concat(params, ", ") .. ")")
    local ptr, args = int(read(h, "get_function")), read(h, "get_param_types")
    local valid = ptr and ptr ~= 0 and args and #args == #params and read(h, "get_num_params") == #params
        and read(h, "is_static") == static and full(read(h, "get_declaring_type")) == owner
        and full(read(h, "get_return_type")) == result and read(h, "get_name") == name
    if valid then
        for i, typ in ipairs(params) do
            if full(args[i]) ~= typ then valid = false break end
        end
    end
    if not valid then gap("method " .. key) return end
    methods[key] = {h = h, owner = owner, ptr = ptr, static = static}
end
local function call(o, key, ...)
    local m = methods[key]
    if m and (m.static or isa(o, m.owner)) then return read(m.h, "call", o, ...) end
end

local INT, BOOL, UINT, VOID = "System.Int32", "System.Boolean", "System.UInt32", "System.Void"
local GO, COMPONENT = "via.GameObject", "via.Component"
local PLAYER, MANAGE, HUNTER, FIELD = "app.PlayerManager", "app.cPlayerManageInfo", "app.HunterCharacter", "app.MasterFieldManager"
local INFO, HIT, COMMON = "app.HitInfo", "app.EPVExpertHit", "app.EPVExpertCommon"
local ATTR, ID, CID = "app.HitDef.ATTR", "app.EffectID_Hit.ID", "app.EffectID_Common.ID"
local DATA, ATTACK, OVER = "app.cAttackParamBase", "app.cAttackParamPl", "app.cEffectOverwriteParams"
local VI = "via.effect.script."
local MADE, EM, EID = VI .. "CreatedEffectContainer", VI .. "EffectManager", VI .. "EffectID"
local REQUEST, PARAM = EM .. ".RequestInfo", EM .. ".RequestParam"
local HIT_ITER, COMMON_ITER = HIT .. ".<getRequestInfo>d__8", COMMON .. ".<getRequestInfo>d__21"
local function bind()
    for _, pair in ipairs({{PLAYER, "players"}, {FIELD, "field"}}) do
        local base = "ace.GAElement`1<" .. pair[1] .. ">"
        local td = read(resolve(pair[1]), "get_parent_type")
        if full(td) ~= base then gap("parent " .. base) return end
        types[base] = td
        method(pair[2], base, "get_Instance", pair[1], true)
    end
    local STAGE = "app.FieldDef.STAGE"
    method("stage", FIELD, "get_CurrentStage", STAGE, false)
    method("training", "app.FieldUtil", "isTrainingStage", BOOL, true, STAGE)
    method("master", PLAYER, "getMasterPlayer", MANAGE, false)
    field("playerList", PLAYER, "_PlayerList", "app.cPlayerManageControl[]")
    field("firstInfo", "app.cPlayerManageControl", "_PlayerInfo", MANAGE)
    method("valid", MANAGE, "get_CharacterValid", BOOL, false)
    method("hunter", MANAGE, "get_Character", HUNTER, false)
    method("context", HUNTER, "get_HunterContext", "app.cHunterContext", false)
    field("user", "app.cHunterContext", "_IsUserControl", BOOL)
    field("creation", "app.cHunterContext", "<CreateInfo>k__BackingField", "app.cHunterCreateInfo")
    field("weaponId", "app.cHunterCreateInfo", "_WpID", INT)
    field("components", HUNTER, "_HunterComp", HUNTER .. ".COMPONENT_HOLDER")
    field("prepare", HUNTER .. ".COMPONENT_HOLDER", "Prepare", "app.HunterPrepare", true)
    field("builder", "app.HunterPrepare", "<WeaponBuilder>k__BackingField", "app.mcHunterWeaponBuilder")
    field("weaponType", "app.mcHunterWeaponBuilder", "_EquippedWeaponType", "app.WeaponDef.TYPE")
    field("weapon", "app.mcHunterWeaponBuilder", "_Weapon", "app.Weapon")
    field("off", "app.mcHunterWeaponBuilder", "_SubWeapon", "app.Weapon")
    method("comp", COMPONENT, "get_Valid", BOOL, false)
    method("go", COMPONENT, "get_GameObject", GO, false)
    method("goValid", GO, "get_Valid", BOOL, false)
    method("owner", INFO, "getActualAttackOwner", GO, false)
    method("source", INFO, "get_AttackObj", GO, false)
    method("attacker", INFO, "get_AttackOwner", GO, false)
    method("attack", INFO, "get_AttackData", DATA, false)
    method("hitId", INFO, "get_HitID", INT, false)
    field("attr", DATA, "_AttackAttr", ATTR)
    field("npc", ATTACK, "_IsNPC", BOOL)
    field("destroy", MANAGE, "_IsRequestedDestroy", BOOL)
    field("holder", HUNTER, "_ContextHolder", "app.IHunterContextHolder")
    method("mark", "app.cEnemyStockDamage.mcEnemyHitMarkManager", "playHitMarkEffect", VOID, false,
        "app.cEnemyStockDamage.cCalcDamage", INFO)
    method("choose", "app.EnemyDef.Effect", "getHitEffectID", ID, true, "app.HitDef.HIT_EFFECT_TYPE_PL", ATTR, BOOL)
    method("hit", HIT, "playEffect", MADE, false, ID, GO, OVER, GO)
    method("common", COMMON, "playEffect", MADE, false, CID, GO, OVER, UINT, GO)
    method("loop", COMMON, "playEffectLoop", MADE, false, CID, "System.UInt64", GO, OVER, UINT, GO)
    method("hitLayer", HIT_ITER, "MoveNext", BOOL, false)
    method("commonLayer", COMMON_ITER, "MoveNext", BOOL, false)
    field("hitLayer", HIT_ITER, "<>2__current", REQUEST)
    field("commonLayer", COMMON_ITER, "<>2__current", REQUEST)
    field("hitPart", HIT .. "Data.Element", "_ElementID", INT)
    field("sub", HIT .. "Data.Element", "_Sub", BOOL)
    field("commonPart", COMMON .. "Data.Element", "_ElementID", INT)
    field("trigger", VI .. "EPVDataElement", "TriggerId", UINT)
    field("stop", VI .. "EPVDataElement", "StopTriggerId", UINT)
    field("data", REQUEST, "Data", "via.effect.ProviderData")
    field("scale", PARAM, "UniformScale", "System.Single")
    method("param", REQUEST, "get_RequestParam", PARAM, false)
    method("serial", MADE, "getSerialNo", INT, false)
    field("container", EID, "ContainerID", INT)
    field("element", EID, "ElementID", INT)
    field("onlyElement", EID, "IsElementIDOnly", BOOL)
    field("onlyContainer", EID, "IsContainerIDOnly", BOOL)
    field("onlyIndex", EID, "IsDataContainerIndexOnly", BOOL)
    for _, suffix in ipairs({"", "2"}) do
        method("oem" .. suffix, VI .. "ObjectEffectManager" .. suffix, "requestEffectInternal", MADE, false,
            EID, GO, INT, EM .. ".WwiseTriggerInfo", PARAM)
    end
end
local cached, checked = nil, -1
local function gameObject(go)
    if call(go, "goValid") == true then return read(go, "get_address") end
end
local function component(c)
    if call(c, "comp") == true then return gameObject(call(c, "go")) end
end
local function localPlayer()
    if checked == frame then return cached end
    checked, cached = frame, nil
    local stage = call(call(nil, "field"), "stage")
    if stage ~= 15 or call(nil, "training", stage) ~= true then return nil end
    local pm = call(nil, "players")
    local list = get(pm, "playerList")
    local n = read(list, "get_size")
    if math.type(n) ~= "integer" or n < 1 or n > 256 then return nil end
    local first = get(read(list, "get_element", 0), "firstInfo")
    local ptr = read(first, "get_address")
    if not isa(first, MANAGE) or not ptr or ptr == 0 then return nil end
    local info = call(pm, "master")
    if ptr ~= read(info, "get_address") or get(info, "destroy") ~= false or call(info, "valid") ~= true then return nil end
    local hunter = call(info, "hunter")
    local go = component(hunter)
    if not go or not get(hunter, "holder") then return nil end
    local ctx = call(hunter, "context")
    if get(ctx, "user") ~= true then return nil end
    local builder = get(get(get(hunter, "components"), "prepare"), "builder")
    local weaponType, weaponId = get(builder, "weaponType"), get(get(ctx, "creation"), "weaponId")
    if weaponType == nil or weaponId == nil then return nil end
    cached = {go = go, main = component(get(builder, "weapon")), off = component(get(builder, "off")),
        weapon = show(weaponType) .. "/" .. show(weaponId)}
    return cached
end
local function relation(p, a)
    if not a or a == 0 then return "-" end
    if p.go == a then return "hunter" end
    if p.main == a then return "weapon" end
    if p.off == a then return "off" end
    return "other"
end
local function localTo(p, a)
    return a and a ~= 0 and (p.go == a or p.main == a or p.off == a)
end
local function context()
    local ptr = int(safe(sdk.get_thread_context))
    return ptr and ptr ~= 0
end
local function before(tag, args)
    local storage, tid = thread.get_hook_storage(), thread.get_id()
    if not storage or not tid or not context() then return end
    local p = localPlayer()
    if not p then return end
    local prev = scopes[tid]
    if prev and prev.frame ~= frame then prev = nil end
    local t = {tag = tag, tid = tid, frame = frame, previous = prev}
    storage[GUARD], scopes[tid] = t, t
    if tag == "mark" then
        local h = object(args[4], INFO)
        local data = call(h, "attack")
        if get(data, "npc") ~= false then return end
        local actual = gameObject(call(h, "owner"))
        local owner = gameObject(call(h, "attacker"))
        local origin = gameObject(call(h, "source"))
        if not localTo(p, actual or owner or origin) then return end
        t.hit = call(h, "hitId")
        t.object, t.owner = origin, owner
        sample(tag, "wp=" .. p.weapon .. " hit=" .. show(t.hit) .. " attr=" .. show(get(data, "attr"))
            .. " actual=" .. relation(p, actual) .. " owner=" .. relation(p, owner) .. " obj=" .. relation(p, origin))
    elseif tag == "choose" then
        if prev and prev.tag == "mark" and prev.hit then
            t.note = "hit=" .. prev.hit .. " class=" .. show(low(args[2])) .. " attr=" .. show(low(args[3]))
                .. " flag=" .. show(low(args[4]) and (low(args[4]) & 0xff))
        end
    elseif tag == "hit" or tag == "common" or tag == "loop" then
        local origin = int(args[tag == "loop" and 5 or 4])
        local fallback = int(args[tag == "loop" and 8 or (tag == "hit" and 6 or 7)])
        if prev and prev.tag == "mark" then
            if not prev.hit then return end
            if origin and origin ~= 0 and not localTo(p, origin) and origin ~= prev.object and origin ~= prev.owner then return end
            t.hit = prev.hit
        elseif not localTo(p, origin) and not (origin == 0 and localTo(p, fallback)) then
            return
        end
        t.id = low(args[3])
        t.note = "wp=" .. p.weapon .. " hit=" .. show(t.hit) .. " effect=" .. show(t.id)
            .. " obj=" .. relation(p, origin) .. " last=" .. relation(p, fallback)
    elseif tag == "hitLayer" or tag == "commonLayer" then
        if not prev or not prev.id or (tag == "hitLayer") ~= (prev.tag == "hit") then return end
        t.raw, t.note = args[2], "effect=" .. prev.id .. " hit=" .. show(prev.hit)
    else
        local manager = object(args[2], methods[tag].owner)
        if not localTo(p, component(manager)) then return end
        local id = object(args[3], EID)
        if not id or get(id, "onlyIndex") ~= false then return end
        local container, element = get(id, "container"), get(id, "element")
        if get(id, "onlyElement") ~= false or (container and container < 0) then container = nil end
        if get(id, "onlyContainer") ~= false or (element and element < 0) then element = nil end
        t.note = "wp=" .. p.weapon .. " container=" .. show(container) .. " element=" .. show(element)
    end
end

local function after(tag, retval)
    local storage = thread.get_hook_storage()
    local t = storage and storage[GUARD]
    if not t or tag ~= t.tag then return end
    storage[GUARD] = nil
    if scopes[t.tid] == t then scopes[t.tid] = t.previous end
    if not active or not t.note or t.frame ~= frame or not context() then return end
    if tag == "choose" then
        sample(tag, t.note .. " effect=" .. show(low(retval)))
    elseif t.raw then
        local result = low(retval)
        if not result or (result & 0xff) ~= 1 then return end
        local it = object(t.raw, methods[tag].owner)
        local req = get(it, tag)
        local data = get(req, "data")
        local param = call(req, "param")
        local part = get(data, tag == "hitLayer" and "hitPart" or "commonPart")
        sample(tag, t.note .. " part=" .. show(part) .. " sub=" .. show(get(data, "sub"))
            .. " trigger=" .. show(get(data, "trigger")) .. "/" .. show(get(data, "stop"))
            .. " param=" .. show(full(read(param, "get_type_definition"))) .. " scale=" .. show(get(param, "scale")))
    else
        sample(tag, t.note .. " instance=" .. show(call(object(retval, MADE), "serial")))
    end
end
local function hook(tag)
    local m = methods[tag]
    if not m or installed[m.ptr] then gap("unavailable " .. tag) return end
    local list = read(types[m.owner], "get_methods")
    local count = 0
    for i = 1, list and #list or 0 do
        if int(read(list[i], "get_function")) == m.ptr then count = count + 1 end
    end
    if count ~= 1 then gap("shared " .. tag) return end
    local ok = pcall(sdk.hook, m.h, function(args)
        if active and samples < 120 and tickCount < 10 and not pcall(before, tag, args) then gap("pre " .. tag) end
    end, function(retval)
        if active and not pcall(after, tag, retval) then gap("post " .. tag) end
        return retval
    end)
    if not ok then gap("install " .. tag) return end
    installed[m.ptr], queued = true, queued + 1
end
local function reset()
    active = false
    flush(120)
    scopes, cached, _G[GUARD] = {}, nil, nil
    info(("END samples=%d gaps=%d"):format(samples, issues))
end
local function start()
    if not sdk or not sdk.hook or not sdk.to_int64 or not sdk.is_managed_object or not sdk.to_managed_object
        or not sdk.get_thread_context or not thread or not thread.get_hook_storage or not thread.get_id
        or not re or not re.on_frame or not re.on_script_reset or read(reframework, "get_game_name") ~= "mhwilds"
        or safe(sdk.get_tdb_version) ~= 81 then info("BLOCKED game/TDB/API mismatch") return end
    bind()
    re.on_script_reset(reset)
    re.on_frame(function()
        frame, tickCount, cached = frame + 1, 0, nil
        if next(scopes) then scopes = {} end
        flush(4)
    end)
    _G[GUARD] = true
    for _, tag in ipairs({"mark", "choose", "hit", "common", "loop", "hitLayer", "commonLayer", "oem", "oem2"}) do
        hook(tag)
    end
    active = queued > 0
    info(("READY hooks=%d/9 gaps=%d stage=15 max=120"):format(queued, issues))
end
if not pcall(start) then active = false info("BLOCKED initialization failed") end
