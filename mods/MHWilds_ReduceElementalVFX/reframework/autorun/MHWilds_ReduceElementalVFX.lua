-- MHWilds_ReduceElementalVFX | Steam 1.043.00.0, TDB 81
-- Keep the game's hit, sound, and damage paths. Only edit an individual EPV request.
local NAME, VERSION = "MHWilds_ReduceElementalVFX", "0.1.3"
local KEY, CONFIG = "__" .. NAME, NAME .. ".json"
if rawget(_G, KEY) then return end

local function attempt(fn, ...)
    if not fn then return nil end
    local ok, value = pcall(fn, ...)
    if ok then return value end
    return nil
end

local function message(line)
    if not log or not log.info or not pcall(log.info, "[" .. NAME .. "] " .. line) then
        pcall(print, "[" .. NAME .. "] " .. line)
    end
end

if rawget(_G, KEY .. "_probe") then
    message("blocked by diagnostic; unload the probe and Reset scripts")
    return
end

local warned, problems, firstProblem = {}, 0, nil
local function warn(label)
    if warned[label] then return end
    warned[label], problems = true, problems + 1
    firstProblem = firstProblem or label
    if problems <= 8 then message("pass-through: " .. label) end
end

local function dispatch(obj, member, ...)
    return obj[member](obj, ...)
end

local function read(obj, member, ...)
    if obj == nil then return nil end
    local ok, result = pcall(dispatch, obj, member, ...)
    if ok then return result end
    warn("access " .. member)
    return nil
end

local function finite(n)
    return type(n) == "number" and n == n and math.abs(n) < math.huge
end

local defaults = {
    enabled = true, mode = 1, scale = 35, interval = 180,
    FIRE = true, WATER = true, ELEC = true, ICE = true, DRAGON = true, status = false,
    enchant = false, charge = false, enchantScale = 35, chargeScale = 40,
}
local function normalized(input)
    local out = {}
    for k, initial in pairs(defaults) do
        local value = type(input) == "table" and input[k] or nil
        if type(initial) == "number" then
            local low = k == "mode" and 1 or 0
            local high = k == "mode" and 4 or (k == "interval" and 2000 or 100)
            out[k] = finite(value) and math.max(low, math.min(high, math.floor(value))) or initial
        elseif type(input) == "table" and type(input[k]) == "boolean" then
            out[k] = input[k]
        else
            out[k] = initial
        end
    end
    return out
end

local cfg, dirty, readonly, savedAt, saveError = normalized(nil), false, false, 0, false
local function loadConfig()
    local text = attempt(fs and fs.read, CONFIG)
    if text == "" then
        -- REF uses a case-sensitive regex. Windows can open the same file under a different case.
        local pattern = (NAME .. "[.]json"):gsub("%a", function(c) return "[" .. c:lower() .. c:upper() .. "]" end)
        local files = attempt(fs.glob, pattern)
        if type(files) == "table" and not next(files) then dirty = true return end
    end
    if type(text) == "string" then text = text:gsub("^\239\187\191", "") end
    local loaded = type(text) == "string" and text:match("^%s*{") and attempt(json and json.load_string, text)
    if type(loaded) == "table" and loaded.version == nil
        and (loaded.enabled == nil or type(loaded.enabled) == "boolean") then
        cfg = normalized(loaded)
    else
        -- Controls remain available for this session, but never replace an unreadable file.
        readonly, cfg.enabled = true, false
    end
end

local function save()
    if not dirty or readonly then return end
    local failed = attempt(json and json.dump_file, CONFIG, cfg) ~= true
    if failed and not saveError then message("Cannot save " .. CONFIG) end
    dirty, saveError, savedAt = failed, failed, nil
end

local T, F, M = {}, {}, {}
local INT, UINT, BOOL, FLOAT, VOID = "System.Int32", "System.UInt32", "System.Boolean", "System.Single", "System.Void"
local GO, COMPONENT, HUNTER, INFO = "via.GameObject", "via.Component", "app.HunterCharacter", "app.HitInfo"
local PM, PMINFO, FM = "app.PlayerManager", "app.cPlayerManageInfo", "app.MasterFieldManager"
local WP, ATTR, ATTACK, PL = "app.WeaponDef.TYPE", "app.WeaponDef.ATTR", "app.cAttackParamBase", "app.cAttackParamPl"
local STATUS, POWER = "app.cHunterStatus", "app.cHunterAttackPower"
local CTX, CREATE = "app.cHunterContext", "app.cHunterCreateInfo"
local COMPONENTS, PREPARE, BUILDER = HUNTER .. ".COMPONENT_HOLDER", "app.HunterPrepare", "app.mcHunterWeaponBuilder"
local VIA = "via.effect.script."
local MADE, OEM, EID = VIA .. "CreatedEffectContainer", VIA .. "ObjectEffectManager", VIA .. "EffectID"
local DATA, STANDARD = VIA .. "EPVDataElement", VIA .. "EPVStandardData.Element"
local EM = VIA .. "EffectManager"
local REQUEST, PARAM = EM .. ".RequestInfo", EM .. ".RequestParam"
local OVER, EXTRA = EM .. ".RequestOverwriteParam", EM .. ".RequestAdditionalParam"
local ENTRY, ARG = OEM .. "Base.CreatedEffectData", VIA .. "RequestEffectParam"
local HIT, COMMON, OW = "app.EPVExpertHit", "app.EPVExpertCommon", "app.cEffectOverwriteParams"
local lanes = {
    {key = "hit", owner = HIT, iter = HIT .. ".<getRequestInfo>d__8", id = "app.EffectID_Hit.ID"},
    {key = "common", owner = COMMON, iter = COMMON .. ".<getRequestInfo>d__21", id = "app.EffectID_Common.ID"},
}
local function listOf(item) return "System.Collections.Generic.List`1<" .. item .. ">" end
local function full(td) return read(td, "get_full_name") end
local function resolve(name)
    if T[name] == nil then
        local td = attempt(sdk.find_type_definition, name)
        T[name] = full(td) == name and td or false
        if not T[name] then warn("type " .. name) end
    end
    return T[name] or nil
end

local function definition(obj, name, value)
    if obj == nil or not T[name] then return false end
    if not value and attempt(sdk.is_managed_object, obj) ~= true then return false end
    local actual = read(obj, "get_type_definition")
    return actual ~= nil and (actual == T[name] or read(actual, "is_a", T[name]) == true)
end

local function ref(raw, name)
    if raw == nil or attempt(sdk.is_managed_object, raw) ~= true then return nil end
    local obj = attempt(sdk.to_managed_object, raw)
    if definition(obj, name) then return obj end
end

local function number(raw)
    if raw == nil then return nil end
    local n = attempt(sdk.to_int64, raw)
    if math.type(n) == "integer" then return n end
end
local function address(obj)
    local n = read(obj, "get_address")
    if math.type(n) == "integer" and n ~= 0 then return n end
end
local function ready()
    local ctx = number(attempt(sdk.get_thread_context))
    return ctx ~= nil and ctx ~= 0
end

local function field(key, owner, name, kind, static, value)
    local f = read(resolve(owner), "get_field", name)
    if not f or read(f, "get_name") ~= name or full(read(f, "get_type")) ~= kind
        or full(read(f, "get_declaring_type")) ~= owner or read(f, "is_static") ~= (static == true) then
        warn("field " .. owner .. "." .. name)
        return
    end
    F[key] = {f = f, name = name, owner = owner, static = static, value = value}
end

local function get(obj, key)
    local f = F[key]
    if f and (f.static or definition(obj, f.owner, f.value)) then
        return read(f.f, "get_data", obj)
    end
    return nil
end

-- Only these private request fields are ever written. A provider or a shared template is never a target.
local function put(obj, key, value)
    local f = F[key]
    if not f or value == nil or not definition(obj, f.owner) then return false end
    local ok = pcall(dispatch, obj, "set_field", f.name, value)
    if not ok then warn("write " .. key) end
    return ok
end

local function method(key, owner, name, ret, static, ...)
    local params = {...}
    local signature = name .. "(" .. table.concat(params, ", ") .. ")"
    local m = read(resolve(owner), "get_method", signature)
    local ptr = number(read(m, "get_function"))
    local types = read(m, "get_param_types")
    local valid = ptr and ptr ~= 0 and read(m, "get_name") == name
        and read(m, "is_static") == static and full(read(m, "get_declaring_type")) == owner
        and full(read(m, "get_return_type")) == ret and read(m, "get_num_params") == #params
        and types ~= nil and #types == #params
    if valid then
        for i, expected in ipairs(params) do
            if full(types[i]) ~= expected then valid = false break end
        end
    end
    if valid then
        M[key] = {m = m, owner = owner, ptr = ptr, static = static, void = ret == VOID}
    else
        warn("method " .. owner .. "." .. signature)
    end
end

local function call(obj, key, ...)
    local m = M[key]
    if not m or (not m.static and not definition(obj, m.owner)) then return nil end
    local ok, value = pcall(dispatch, m.m, "call", obj, ...)
    if not ok then warn("invoke " .. key) return nil end
    if m.void then return true end
    return value
end

local function bindList(element, filter)
    local list = listOf(element)
    method(list .. ".n", list, "get_Count", INT, false)
    method(list .. ".at", list, "get_Item", element, false, INT)
    if filter then
        method(list .. ".copy", list, "GetRange", list, false, INT, INT)
        method(list .. ".remove", list, "RemoveAt", VOID, false, INT)
    end
    return list
end

local function length(obj, list, limit)
    local n = call(obj, list .. ".n")
    if math.type(n) == "integer" and n >= 0 and n <= limit then return n end
end

local function enum(owner, use)
    local all = {}
    local td = resolve(owner)
    if not td or read(td, "is_enum") ~= true then return all end
    local fields = read(td, "get_fields")
    for i = 1, fields and #fields or 0 do
        local f = fields[i]
        local name = read(f, "get_name")
        if type(name) == "string" and use(name) and read(f, "is_literal") == true
            and read(f, "is_static") == true and full(read(f, "get_type")) == owner
            and full(read(f, "get_declaring_type")) == owner then
            local v = read(f, "get_data", nil)
            if math.type(v) == "integer" then all[name] = v end
        end
    end
    return all
end

local ELEMENTS = {FIRE = "火", WATER = "水", ELEC = "雷", ICE = "冰", DRAGON = "龙"}
local ABNORMAL = {POISON = true, PARALYSE = true, SLEEP = true, BLAST = true}
local weaponAttr, hitAttr, weaponName = {}, {}, {}
local function reverse(dest, owner, use)
    for k, v in pairs(enum(owner, use)) do dest[v] = k end
end
local function elemental(name) return ELEMENTS[name] ~= nil or ABNORMAL[name] == true end
local function commonKind(s, attr)
    -- Axe power/exhaust phials and non-elemental bow coatings are not elemental VFX.
    if not attr and (s:match("^PL_WP08_") or s:match("^PL_WP11_BOTTLE_")) then return nil end
    if s:match("^PL_WP08_DISCHARGE_HIT_") then return "hit" end
    if s:match("^PL_WP08_DISCHARGE_") or s:match("^PL_WP03_IAI_KIJIN_SLASH$")
        or s:match("^PL_WP03_KABUTOWARI_SLASH$") or s == "PL_WP02_RANBU" then return "attack" end
    if s:find("CHARGE", 1, true) or s:find("CHARGING", 1, true) then return "charge" end
    if s:match("^PL_WP08_AWAKE_") or s:match("^PL_WP09_SWORD_ENHANCED")
        or s == "PL_WP02_KIJIN_ENHANCEMENT" or s == "PL_WP02_KIJIN_ON"
        or s:match("^PL_WP03_KIJIN_GAUGE_") or s:match("^PL_WP11_BOTTLE_") then return "enchant" end
end

local function readEnums()
    reverse(weaponAttr, ATTR, elemental)
    reverse(hitAttr, "app.HitDef.ATTR", elemental)
    reverse(weaponName, WP, function(s) return s ~= "INVALID" and s ~= "MAX" end)
    if weaponAttr[3] ~= "ICE" or weaponAttr[4] ~= "ELEC" or hitAttr[3] ~= "ELEC"
        or hitAttr[4] ~= "ICE" then error("element layout") end
    for _, lane in ipairs(lanes) do
        local hit = lane.key == "hit"
        local function eligible(name)
            return (hit and name:match("^PL_")) or name:match("^PL_WP%d%d_")
        end
        local ids = enum(lane.id, eligible)
        local parts = enum(lane.id:gsub("%.ID$", ".ELEMENT_ID"), eligible)
        lane.ids = {}
        for label, id in pairs(ids) do
            local attr = label:match("_([A-Z]+)$")
            if not elemental(attr) then attr = nil end
            local kind = hit and attr and "hit" or (not hit and commonKind(label, attr) or nil)
            -- Both Expert classes compare the low 16 bits to the element's own _ElementID.
            if parts[label] ~= nil and (id & 0xffff) == parts[label] then
                lane.ids[id] = {name = label, attr = attr, kind = kind, part = parts[label],
                    wp = tonumber(label:match("^PL_WP(%d%d)_"))}
            end
        end
        if hit then
            if ids.PL_SLASH_FIRE ~= 16842759 or not lane.ids[16842759] then error("hit IDs") end
        elseif ids.PL_WP08_AWAKE_ELEM_FIRE ~= 34472109 or not lane.ids[34472109] then
            error("weapon IDs")
        end
    end
end

local REGISTERED, CONTAINERS, PROVIDERS = listOf(ENTRY), listOf(MADE), listOf(DATA)
local CHAREFFECT, CONTROLLER = "app.cHunterEffect", "app.cEffectController"
local STAGE = "app.FieldDef.STAGE"
local trainingID, silentID
local function bindTypes()
    resolve(GO)
    resolve("app.Weapon")
    resolve(OVER)
    resolve(EXTRA)
    resolve(STANDARD)
    resolve(CHAREFFECT)
    for _, item in ipairs({{PM, "players"}, {FM, "field"}}) do
        local base = "ace.GAElement`1<" .. item[1] .. ">"
        local td = read(resolve(item[1]), "get_parent_type")
        if full(td) == base then
            T[base] = td
            if read(td, "get_method", "get_Instance()") then
                method(item[2], base, "get_Instance", item[1], true)
            end
            if read(td, "get_field", "_Instance") then
                field(item[2] .. "Store", base, "_Instance", item[1], true)
            end
        end
        if not M[item[2]] and not F[item[2] .. "Store"] then
            if item[1] == PM then error("no player manager access") end
            warn("manager " .. item[1])
        end
    end
    method("master", PM, "getMasterPlayer", PMINFO, false)
    field("playerList", PM, "_PlayerList", "app.cPlayerManageControl[]")
    field("firstInfo", "app.cPlayerManageControl", "_PlayerInfo", PMINFO)
    method("valid", PMINFO, "get_CharacterValid", BOOL, false)
    method("hunter", PMINFO, "get_Character", HUNTER, false)
    method("playerObject", PMINFO, "get_Object", GO, false)
    field("hunterRef", PMINFO, "<Character>k__BackingField", HUNTER)
    field("rootRef", PMINFO, "<Object>k__BackingField", GO)
    field("destroying", PMINFO, "_IsRequestedDestroy", BOOL)
    field("holder", HUNTER, "_ContextHolder", "app.IHunterContextHolder")
    method("context", HUNTER, "get_HunterContext", CTX, false)
    field("user", CTX, "_IsUserControl", BOOL)
    field("creation", CTX, "<CreateInfo>k__BackingField", CREATE)
    field("status", CTX, "<HunterStatus>k__BackingField", STATUS)
    field("wpId", CREATE, "_WpID", INT)
    field("components", HUNTER, "_HunterComp", COMPONENTS)
    field("prepare", COMPONENTS, "Prepare", PREPARE, false, true)
    field("builder", PREPARE, "<WeaponBuilder>k__BackingField", BUILDER)
    field("wp", BUILDER, "_EquippedWeaponType", WP)
    field("main", BUILDER, "_Weapon", "app.Weapon")
    field("off", BUILDER, "_SubWeapon", "app.Weapon")
    method("npc", STATUS, "get_IsNpc", BOOL, false)
    field("npcFlag", STATUS, "<IsNpc>k__BackingField", BOOL)
    method("power", STATUS, "get_AttackPower", POWER, false)
    field("attribute", POWER, "_WeaponAttrType", ATTR)
    method("hunterEffect", HUNTER, "get_HunterEffect", CHAREFFECT, false)
    field("controller", CHAREFFECT, "_Controller", CONTROLLER)
    field("commonExpert", CONTROLLER, "_CommonEffect", COMMON)
    field("oem2", CHAREFFECT, "_OEM2", OEM .. "2")
    method("go", COMPONENT, "get_GameObject", GO, false)
    method("componentValid", COMPONENT, "get_Valid", BOOL, false)
    method("goValid", GO, "get_Valid", BOOL, false)
    method("stage", FM, "get_CurrentStage", STAGE, false)
    field("currentStage", FM, "_CurrentStage", STAGE)
    method("isTraining", "app.FieldUtil", "isTrainingStage", BOOL, true, STAGE)
    trainingID = enum(STAGE, function(n) return n == "ST503" end).ST503
    if trainingID ~= 15 then trainingID = nil warn("training area ID") end
    method("action", "app.CharacterBase", "get_BaseActionController", "ace.cActionController", false)
    method("subaction", "app.CharacterBase", "get_SubActionController", "ace.cActionController", false)
    method("current", "ace.cActionController", "get_CurrentActionID", "ace.ACTION_ID", false)
    field("category", "ace.ACTION_ID", "_Category", INT, false, true)
    field("index", "ace.ACTION_ID", "_Index", INT, false, true)
    method("actual", INFO, "getActualAttackOwner", GO, false)
    method("attacker", INFO, "get_AttackOwner", GO, false)
    method("attackObj", INFO, "get_AttackObj", GO, false)
    method("attack", INFO, "get_AttackData", ATTACK, false)
    method("hitId", INFO, "get_HitID", INT, false)
    field("hitAttr", ATTACK, "_AttackAttr", "app.HitDef.ATTR")
    field("weapon", PL, "_WeaponType", WP)
    field("npcAttack", PL, "_IsNPC", BOOL)
    field("reserve", PL, "_IsReserveShellHit", BOOL)

    for _, lane in ipairs(lanes) do
        local k = lane.key
        lane.data = lane.owner .. "Data.Element"
        lane.list = bindList(lane.data, true)
        field(k .. "Part", lane.data, "_ElementID", INT)
        field(k .. "State", lane.iter, "<>1__state", INT)
        field(k .. "List", lane.iter, "elements", lane.list)
        field(k .. "Current", lane.iter, "<>2__current", REQUEST)
        method(k .. "Next", lane.iter, "MoveNext", BOOL, false)
    end
    field("hitExpert", lanes[1].iter, "<>4__this", HIT)
    field("commonOwner", lanes[2].iter, "Owner", GO)
    field("commonParent", lanes[2].iter, "parent", GO)
    field("sub", HIT .. "Data.Element", "_Sub", BOOL)
    field("trigger", DATA, "TriggerId", UINT)
    field("stop", DATA, "StopTriggerId", UINT)
    field("invalid", VIA .. "EPVSoundParam", "InvalidId", UINT, true)
    if F.invalid and read(F.invalid.f, "is_literal") == true and get(nil, "invalid") == 0xffffffff then
        silentID = 0xffffffff
    else
        warn("sound trigger sentinel")
    end
    field("data", REQUEST, "Data", "via.effect.ProviderData")
    field("uniform", PARAM, "UniformScale", FLOAT)
    method("create", PARAM, "create", PARAM, true)
    method("inherit", PARAM, "set", VOID, false, STANDARD)
    method("copy", PARAM, "set", VOID, false, PARAM)
    method("param", REQUEST, "get_RequestParam", PARAM, false)
    method("attach", REQUEST, "set_RequestParam", VOID, false, PARAM)
    method("serial", MADE, "getSerialNo", INT, false)
    method("finished", MADE, "get_isFinished", BOOL, false)
    method("disposing", MADE, "get_isDisposing", BOOL, false)
    method("loop", MADE, "get_isLoopEffect", BOOL, false)
    method("scale", MADE, "setUniformScale", VOID, false, FLOAT)
    method("providers", MADE, "getEPVDataElement", PROVIDERS, false)
    bindList(DATA)

    method("mark", "app.cEnemyStockDamage.mcEnemyHitMarkManager", "playHitMarkEffect", VOID, false,
        "app.cEnemyStockDamage.cCalcDamage", INFO)
    method("animal", "app.cEnemyStockDamage.mcAnimalHitMarkManager", "playHitMarkEffect", VOID, false,
        "app.cEnemyStockDamage.cCalcDamage", INFO)
    method("shell", "app.mcShellCallEffect", "callShellHitMarkEffect", MADE, false, INFO, "via.vec3", "via.Quaternion")
    method("arrow", "app.mcShellPlWp11Arrow", "callHitMarkEffect", VOID, false, INFO)
    method("gun", "app.mcShellPlGun", "callHitMarkEffect", VOID, false, INFO,
        "System.Nullable`1<via.vec3>", "System.Nullable`1<via.Quaternion>")
    method("hitFx", HIT, "playEffect", MADE, false, lanes[1].id, GO, OW, GO)
    method("commonFx", COMMON, "playEffect", MADE, false, lanes[2].id, GO, OW, UINT, GO)
    method("commonLoop", COMMON, "playEffectLoop", MADE, false, lanes[2].id, "System.UInt64", GO, OW, UINT, GO)
end

local frame, running, revision, canReduce = 0, false, 0, false
local actor, actorFrame, times = nil, -1, {}
local capture = {enabled = false, lines = {}, pending = {}, next = 1, limit = 120, session = 0}
local function newCounts()
    return {experts=0, context=0, candidates=0, players=0, owned=0, matched=0, iterators=0,
        targets=0, reduced=0, omitted=0, preserved=0, reused=0, unconfirmed=0}
end
local counters = newCounts()
local function actionText(hunter, key)
    local id = call(call(hunter, key), "current")
    local cat, idx = get(id, "category"), get(id, "index")
    if cat ~= nil and idx ~= nil then return tostring(cat) .. "." .. tostring(idx) end
    return "?"
end

local function liveGO(obj)
    if call(obj, "goValid") == true then return address(obj) end
end
local function componentGO(component)
    if call(component, "componentValid") == true then return liveGO(call(component, "go")) end
end

local function manager(key, name)
    local obj = call(nil, key)
    if definition(obj, name) then return obj end
    obj = get(nil, key .. "Store")
    if definition(obj, name) then return obj end
end
local function firstPlayer(pm)
    -- getMasterPlayer reads slot zero. During scene changes the list or its first
    -- control may not exist yet, even with a valid PlayerManager.
    local list = get(pm, "playerList")
    local size = read(list, "get_size")
    if math.type(size) ~= "integer" or size < 1 or size > 256 then return nil end
    local first = get(read(list, "get_element", 0), "firstInfo")
    if definition(first, PMINFO) and address(first) then return first end
end

local function masterInfo()
    local pm = manager("players", PM)
    local first = firstPlayer(pm)
    if not first then return nil end
    local info = call(pm, "master")
    if address(info) == address(first) and get(info, "destroying") == false
        and call(info, "valid") == true then return info end
end

-- The frame cache is scalar only. Local control, player identity and weapon ownership are
-- independent of quest host status. Never infer the caster from an enemy's effect manager.
local function player(fresh)
    if not fresh and actorFrame == frame then return actor end
    actorFrame, actor = frame, nil
    local info = masterInfo()
    if not info then return nil end
    local hunter = call(info, "hunter")
    local root, go = liveGO(call(info, "playerObject")), componentGO(hunter)
    if not root or not go or not get(hunter, "holder") then return nil end
    -- The public weapon getters dereference intermediate objects without a
    -- null check. A valid character can outlive its context and weapon builder.
    local context = call(hunter, "context")
    if get(context, "user") ~= true then return nil end
    local status = get(context, "status")
    if call(status, "npc") ~= false then return nil end
    local prepare = get(get(hunter, "components"), "prepare")
    local builder = get(prepare, "builder")
    local wp, id = get(builder, "wp"), get(get(context, "creation"), "wpId")
    if not weaponName[wp] or math.type(id) ~= "integer" then return nil end
    local effect = call(hunter, "hunterEffect")
    local stage = call(manager("field", FM), "stage")
    local main, off = get(builder, "main"), get(builder, "off")
    local p = {
        go = go, root = root, wp = wp, id = id, stage = stage, frame = frame,
        info = address(info), builder = address(builder), context = address(context),
        hunter = address(hunter), status = address(status), mainRef = address(main), offRef = address(off),
        main = componentGO(main), off = componentGO(off),
        expert = address(get(get(effect, "controller"), "commonExpert")), oem = address(get(effect, "oem2")),
        attr = weaponAttr[get(call(status, "power"), "attribute")],
    }
    if capture.enabled and trainingID and stage == trainingID and call(nil, "isTraining", stage) == true then
        p.training = true
        p.action = actionText(hunter, "action") .. "/" .. actionText(hunter, "subaction")
    end
    actor = p
    return p
end

-- An active call can span a render tick. Only carry scalar identity across one
-- boundary, on the original thread and inside the same nested call.
local function sameActor(p, live)
    return p and live and live.go == p.go and live.root == p.root and live.stage == p.stage
        and live.wp == p.wp and live.id == p.id and live.main == p.main and live.off == p.off
        and live.expert == p.expert and live.info == p.info and live.builder == p.builder
        and live.context == p.context and live.hunter == p.hunter and live.status == p.status
        and live.mainRef == p.mainRef and live.offRef == p.offRef
end

local function current(p, fresh)
    if p.frame == frame and not fresh then return true end
    if p.frame ~= frame and (p.frame ~= frame - 1 or p.stage == nil) then return false end
    return sameActor(p, player(fresh))
end

local function belongs(p, ptr)
    return p ~= nil and ptr ~= nil and ptr ~= 0
        and (ptr == p.go or ptr == p.root or ptr == p.main or ptr == p.off)
end

local function findHit(raw, source)
    local h = ref(raw, INFO)
    local data = call(h, "attack")
    if not definition(data, PL) or get(data, "npcAttack") ~= false then return nil end
    local p = player(true)
    if not p then return nil end
    local owner = liveGO(call(h, "attacker"))
    local object = liveGO(call(h, "attackObj"))
    if not M.actual then return nil end
    local ok, actual = pcall(dispatch, M.actual.m, "call", h)
    if not ok then warn("invoke actual") return nil end
    -- An attack object may be a shell. Its actual owner takes precedence even when
    -- another field happens to point at our hunter or weapon.
    if actual then
        if not belongs(p, liveGO(actual)) then return nil end
    elseif not belongs(p, owner) then return nil end
    local wp = get(data, "weapon")
    return {
        player = p, source = source, attr = hitAttr[get(data, "hitAttr")],
        hit = call(h, "hitId"), object = object, attackOwner = owner,
        wp = weaponName[wp] and wp or p.wp, reserve = get(data, "reserve") == true,
    }
end

local function permitted(attr)
    return cfg.enabled and ((ELEMENTS[attr] ~= nil and cfg[attr]) or (ABNORMAL[attr] and cfg.status))
end

local function factor(event)
    if not permitted(event.attr) then return 1 end
    if event.kind == "charge" then return cfg.charge and cfg.chargeScale / 100 or 1 end
    if event.kind == "enchant" then return cfg.enchant and cfg.enchantScale / 100 or 1 end
    if event.kind ~= "hit" and event.kind ~= "attack" then return 1 end
    if cfg.mode == 1 then return cfg.scale / 100 end
    if cfg.mode == 2 and cfg.interval > 0 then
        -- Windows' C runtime clock is in seconds as exposed to Lua. Admit the first request;
        -- only an admitted request starts a new window. Sibling layers share the decision.
        local t = attempt(os and os.clock)
        if not finite(t) or t < 0 then return 1 end
        -- Compare integer Windows clock ticks. 1.001s - 0.821s must admit a 180ms event.
        t = math.floor(t * 1000 + 0.5)
        local key = table.concat({event.wp, event.id, event.attr, event.kind}, "/")
        local previous = times[key]
        if previous and sameActor(previous.player, event.player)
            and t >= previous.at and t - previous.at < cfg.interval then return 0 end
        -- Only start the interval after a matching layer produced an instance.
        event.window, event.at = key, t
        return 1
    end
    if cfg.mode == 3 and event.lane == lanes[1] then event.secondary = true return 0 end
    if cfg.mode == 4 and event.kind == "hit" then return 0 end
    return 1
end

local function eventFor(lane, loop, args, hit)
    local bits = number(args[3])
    if bits == nil then return nil end
    local id = bits & 0xffffffff
    local item = lane.ids[id]
    if not item or (not item.kind and not capture.enabled) then return nil end
    if item.kind then counters.candidates = counters.candidates + 1 end
    -- A loop update or a previous attack can precede a weapon switch on the
    -- same render tick. Only a currently enclosing hit supplies a snapshot.
    local p = player(not hit)
    if not p then return nil end
    if item.kind then counters.players = counters.players + 1 end
    local origin = number(args[loop and 5 or 4])
    local fallback = number(args[loop and 8 or (lane == lanes[1] and 6 or 7)])
    local expert = number(args[2])
    if not expert or expert == 0 or not origin then return nil end
    -- Common effects have a separate attachment parent and owner. A local
    -- attachment alone must never override an explicitly foreign owner.
    if lane == lanes[2] and (not fallback or (fallback ~= 0 and not belongs(p, fallback))) then return nil end
    local source
    if hit then
        if not hit.data or not current(hit.data.player) or not sameActor(hit.data.player, p) then return nil end
        hit = hit.data
        if origin and origin ~= 0 and not belongs(p, origin) and origin ~= hit.object
            and origin ~= hit.attackOwner then return nil end
        if item.attr and hit.attr and ELEMENTS[item.attr] and item.attr ~= hit.attr then return nil end
        source = hit.source
    elseif belongs(p, origin) then
        source = "direct"
    elseif lane == lanes[2] and ((belongs(p, fallback) and (origin == 0 or expert == p.expert))
        or (origin == 0 and fallback == 0 and expert == p.expert)) then
        source = "weapon"
    else
        return nil
    end
    local wp = hit and hit.wp or p.wp
    if item.wp and item.wp ~= wp then return nil end
    if item.kind then counters.owned = counters.owned + 1 end
    local attr = item.attr or (hit and hit.attr) or p.attr
    local event = {
        lane = lane, loop = loop, source = source, go = p.go, root = p.root, stage = p.stage,
        attr = attr, kind = item.kind, wp = wp, id = (hit and (hit.reserve or wp ~= p.wp)) and -1 or p.id,
        label = item.name, effect = id, part = item.part, hit = hit and hit.hit,
        logging = p.training and capture.enabled, session = capture.session,
        action = p.action, removed = 0, scaled = 0, player = hit and hit.player or p,
        expert = expert, parent = origin, owner = fallback, revision = revision,
    }
    event.ratio = factor(event)
    if event.ratio == 1 and not event.logging and not event.window then return nil end
    if event.ratio ~= 1 then counters.matched = counters.matched + 1 end
    return event
end

local function target(data, ev)
    if get(data, ev.lane.key .. "Part") ~= ev.part then return false end
    return not ev.secondary or get(data, "sub") == true
end

-- MoveNext can also run for unrelated requests nested on this same thread.
local function related(it, ev)
    if ev.lane == lanes[1] then return address(get(it, "hitExpert")) == ev.expert end
    local owner = address(get(it, "commonOwner"))
    return belongs(ev.player, owner) and (ev.owner == 0 or ev.owner == owner)
        and (ev.parent == 0 or address(get(it, "commonParent")) == ev.parent)
end

-- Recheck the live slot and owner at commit. No per-layer name, action,
-- attribute or master-player method lookup. Fall back to the original chain
-- when the fast fields could not be bound on this build.
local function sameSource(ev)
    local p = ev.player
    if p.frame ~= frame or not (F.hunterRef and F.rootRef and F.npcFlag and F.currentStage) then
        return current(p, true)
    end
    local pm = get(nil, "playersStore") or manager("players", PM)
    local info = firstPlayer(pm)
    if not info or address(info) ~= p.info or get(info, "destroying") ~= false
        or call(info, "valid") ~= true or address(get(info, "rootRef")) ~= p.root then return false end
    local hunter = get(info, "hunterRef")
    if not hunter or address(hunter) ~= p.hunter or not get(hunter, "holder") then return false end
    local ctx = call(hunter, "context")
    if not ctx or address(ctx) ~= p.context or get(ctx, "user") ~= true
        or get(get(ctx, "creation"), "wpId") ~= p.id then return false end
    local status = get(ctx, "status")
    if address(status) ~= p.status or get(status, "npcFlag") ~= false then return false end
    local builder = get(get(get(hunter, "components"), "prepare"), "builder")
    local main, off = get(builder, "main"), get(builder, "off")
    if not builder or address(builder) ~= p.builder or get(builder, "wp") ~= p.wp
        or address(main) ~= p.mainRef or address(off) ~= p.offRef then return false end
    if p.main and (ev.parent == p.main or ev.owner == p.main)
        and (call(main, "componentValid") ~= true or address(call(main, "go")) ~= p.main) then return false end
    if p.off and (ev.parent == p.off or ev.owner == p.off)
        and (call(off, "componentValid") ~= true or address(call(off, "go")) ~= p.off) then return false end
    if ev.lane == lanes[2] then
        local controller = get(call(hunter, "hunterEffect"), "controller")
        if address(get(controller, "commonExpert")) ~= p.expert then return false end
    end
    local fm = get(nil, "fieldStore") or manager("field", FM)
    return get(fm, "currentStage") == p.stage and p.frame == frame
end

local function writable(it, ev)
    return running and ev.revision == revision and sameSource(ev)
        and ev.revision == revision and running and related(it, ev)
end

-- The two expert iterators consume one per-call list. Replace only the iterator's working
-- copy, once at state 0. Never filter a template, a general engine list or a Wwise call.
local function filterSilent(it, ev)
    if ev.loop or ev.kind == "enchant" or ev.kind == "charge" or ev.ratio ~= 0 or not silentID then return end
    local lane = ev.lane
    local state, listName = lane.key .. "State", lane.key .. "List"
    if get(it, state) ~= 0 then return end
    local list = get(it, listName)
    local count = length(list, lane.list, 32)
    if not count or count == 0 then return end
    local drop, entries = {}, {}
    for i = count - 1, 0, -1 do
        local data = call(list, lane.list .. ".at", i)
        if not definition(data, lane.data) then return end
        entries[i] = address(data)
        if not entries[i] then return end
        if target(data, ev) and get(data, "trigger") == silentID and get(data, "stop") == silentID then
            drop[#drop + 1] = i
        end
    end
    if #drop == 0 then return end
    local copy = call(list, lane.list .. ".copy", 0, count)
    local src, dst = address(list), address(copy)
    if not src or not dst or dst == src or length(copy, lane.list, 32) ~= count then return end
    for _, index in ipairs(drop) do
        if not call(copy, lane.list .. ".remove", index) then return end
    end
    if length(copy, lane.list, 32) ~= count - #drop or length(list, lane.list, 32) ~= count
        or not writable(it, ev) then return end
    local removed = #drop
    for i = 0, count - 1 do
        local data = call(list, lane.list .. ".at", i)
        if address(data) ~= entries[i] then return end
        if drop[removed] == i then
            if not target(data, ev) or get(data, "trigger") ~= silentID or get(data, "stop") ~= silentID then return end
            removed = removed - 1
        end
    end
    if ev.revision == revision and running and get(it, state) == 0 and related(it, ev)
        and address(get(it, listName)) == src and put(it, listName, copy)
        and address(get(it, listName)) == dst then
        ev.removed = ev.removed + #drop
        counters.omitted = counters.omitted + #drop
    end
end

-- RequestInfo itself is recycled on the current game thread. Install a private, typed
-- replacement after MoveNext and before consumption. The native clear() retires it.
local function scaleCurrent(it, ev)
    local req = get(it, ev.lane.key .. "Current")
    local data = get(req, "data")
    if not target(data, ev) then return end
    ev.seen = (ev.seen or 0) + 1
    if ev.ratio == 1 then return end
    counters.targets = counters.targets + 1
    local getter = M.param
    if not getter or not definition(req, REQUEST) then return end
    local ok, previous = pcall(dispatch, getter.m, "call", req)
    if not ok or ev.revision ~= revision or not running then return end
    local nextParam = call(nil, "create")
    if not definition(nextParam, PARAM) then return end
    local ptr = address(nextParam)
    if not ptr then return end
    local concrete = full(read(nextParam, "get_type_definition"))
    if concrete ~= OVER and concrete ~= EXTRA then return end
    local base
    if previous then
        if not definition(previous, PARAM) or not address(previous) or ptr == address(previous)
            or full(read(previous, "get_type_definition")) ~= concrete then return end
        base = get(previous, "uniform")
        if not call(nextParam, "copy", previous) then return end
    else
        -- Overwrite composition would otherwise replace the asset's scale axes with a unit vector.
        if concrete == OVER and (not definition(data, STANDARD) or not call(nextParam, "inherit", data)) then return end
        base = get(nextParam, "uniform")
    end
    if not finite(base) or base < 0 or base > 10000 then return end
    if address(get(it, ev.lane.key .. "Current")) ~= address(req)
        or address(get(req, "data")) ~= address(data) or not target(data, ev) then return end
    local readOK, observed = pcall(dispatch, getter.m, "call", req)
    if not readOK or (previous == nil and observed ~= nil)
        or (previous and (address(observed) ~= address(previous) or get(observed, "uniform") ~= base))
        or not writable(it, ev)
        or address(get(it, ev.lane.key .. "Current")) ~= address(req)
        or address(get(req, "data")) ~= address(data) or not target(data, ev) then return end
    local desired = base * ev.ratio
    if not put(nextParam, "uniform", desired) then return end
    local check = get(nextParam, "uniform")
    if not finite(check) or math.abs(check - desired) > 0.00001 * math.max(1, desired) then return end
    if not call(req, "attach", nextParam) or address(call(req, "param")) ~= ptr then return end
    ev.scaled = ev.scaled + 1
    if ev.base and ev.base ~= base then ev.mixed = true end
    ev.base = base
    if ev.ratio == 0 then counters.preserved = counters.preserved + 1 end
end

local function dedicated(container, ev)
    local entries = call(container, "providers")
    local n = length(entries, PROVIDERS, 32)
    if not n or n == 0 or (ev.layers and n ~= ev.layers) then return false end
    for i = 0, n - 1 do
        if not target(call(entries, PROVIDERS .. ".at", i), ev) then return false end
    end
    return true
end

-- Only globally referenced active loops are retained, never a local request, its iterator or its
-- owner. Serial numbers guard against container reuse. User changes restore the captured baseline.
local loops, loopCount, pendingRestore = {}, 0, false
local LOOP_LIMIT = 16
local function validContainer(obj, serial)
    return definition(obj, MADE) and call(obj, "serial") == serial
        and call(obj, "disposing") == false and call(obj, "finished") == false
end
local function updateLoops(restore)
    if loopCount == 0 then return end
    if not ready() then pendingRestore = true return end
    local version, p = revision, not restore and player(true)
    if revision ~= version then return end
    pendingRestore = false
    for key, item in pairs(loops) do
        local valid = validContainer(item.container, item.serial)
        local keep = valid and sameActor(item.player, p)
        local wanted = keep and factor(item) or 1
        if valid and wanted ~= item.ratio then
            -- Reading the providers can reenter game code and recycle this container.
            valid = dedicated(item.container, item) and validContainer(item.container, item.serial)
            if version ~= revision or loops[key] ~= item then return end
            if valid and call(item.container, "scale", item.base * wanted) then item.ratio = wanted end
        end
        if version ~= revision or loops[key] ~= item then return end
        -- Keep the baseline for reversible comparisons, including 100% and toggling off.
        if not keep or not valid then
            loops[key], loopCount = nil, loopCount - 1
        elseif not cfg.enabled and item.ratio ~= 1 then
            pendingRestore = true
        end
    end
end

local function finishEffect(ev, container, resync)
    if container and (call(container, "disposing") ~= false or call(container, "finished") ~= false) then
        container = nil
    end
    if ev.window and ev.seen and container and ev.revision == revision then
        times[ev.window] = {player = ev.player, at = ev.at}
    end
    if ev.ratio == 1 then return end
    local changed = ev.scaled > 0 or ev.removed > 0
    local resident = ev.kind == "charge" or ev.kind == "enchant"
    local ptr = container and address(container)
    local serial = ptr and call(container, "serial")
    if resident and ptr and math.type(serial) == "integer" and serial >= 0 and validContainer(container, serial)
        and (ev.loop or call(container, "loop") == true) then
        local prior = loops[ptr]
        if prior and prior.serial ~= serial then
            prior, loops[ptr], loopCount = nil, nil, loopCount - 1
        end
        -- Pre-existing loops have no known baseline unless we saw this exact instance being made.
        if not changed and not ev.seen and prior and sameActor(prior.player, ev.player) and prior.wp == ev.wp
            and prior.id == ev.id and prior.stage == ev.stage and prior.part == ev.part
            and prior.lane == ev.lane and prior.attr == ev.attr and prior.kind == ev.kind
            and dedicated(container, prior) and validContainer(container, serial)
            and ev.revision == revision and loops[ptr] == prior then
            ev.base = prior.base
            changed = prior.ratio == ev.ratio or call(container, "scale", ev.base * ev.ratio) == true
            if changed then
                ev.reused = true
                counters.reused = counters.reused + 1
            end
        end
        local refs = read(container, "get_reference_count")
        if changed and not ev.mixed and ev.base and finite(refs) and refs > 0
            and validContainer(container, serial) and loops[ptr] == prior then
            -- A nested creation can take the last slot after this request began.
            if not prior and loopCount >= LOOP_LIMIT then
                if dedicated(container, ev) and validContainer(container, serial) then
                    call(container, "scale", ev.base)
                end
                return
            end
            if not prior then loopCount = loopCount + 1 end
            loops[ptr] = {
                container = container, serial = serial, go = ev.go, wp = ev.wp, id = ev.id, stage = ev.stage,
                kind = ev.kind, attr = ev.attr, base = ev.base, ratio = ev.ratio, part = ev.part, lane = ev.lane,
                player = ev.player, layers = ev.reused and prior.layers or ev.scaled,
            }
            if resync or ev.revision ~= revision then updateLoops(false) end
        end
    end
    if resync or ev.revision ~= revision then return end
    if ev.scaled > 0 and not ptr then
        -- An accepted parameter alone is no evidence that the game returned an effect.
        ev.unconfirmed = true
        counters.unconfirmed = counters.unconfirmed + 1
        changed = ev.removed > 0
    end
    if changed then counters.reduced = counters.reduced + 1 end
end

local function display(v) return v ~= nil and tostring(v) or "-" end
local function resultText(ev, ui)
    local result = {}
    if ev.removed > 0 then
        result[#result + 1] = ui and ("省略 %d 层"):format(ev.removed) or "omit=" .. ev.removed
    end
    if ev.scaled > 0 or ev.reused then
        result[#result + 1] = ui and ("缩放至 %.0f%%"):format(ev.ratio * 100) or "scale=" .. ev.ratio
        if ev.unconfirmed then result[#result + 1] = ui and "未返回实例" or "noInstance=true" end
    end
    if #result == 0 then return ui and "未改动" or "original" end
    return table.concat(result, " ")
end
local function lineFor(ev)
    return ("#%d src=%s wp=%s/%s attr=%s act=%s hit=%s effect=%s element=%s container=%s dataIndex=%s instance=%s %s %s"):format(
        ev.seq, ev.source, weaponName[ev.wp] or "?", display(ev.id), ev.attr or "NONE",
        ev.action or "?", display(ev.hit), display(ev.effect), display(ev.element or ev.part),
        display(ev.cid), display(ev.dataIndex), display(ev.serial), ev.label or "",
        resultText(ev, false))
end

local function stopCapture()
    capture.enabled, actorFrame, capture.lastFrame = false, -1, nil
end
local function record(ev, obj)
    if not ev.logging or not capture.enabled or ev.session ~= capture.session then return end
    capture.lastFrame = frame
    local serial = obj and call(obj, "serial")
    if math.type(serial) == "integer" and serial >= 0 and address(obj) then
        ev.serial = serial
        -- Join only exact, simultaneous returned instances. No guessed IDs from names or timestamps.
        local k = string.format("%x/%d", address(obj), serial)
        local last = capture.pending[k]
        if last and last.frame == frame then
            if not last.ambiguous and ((last.cid and ev.cid and last.cid ~= ev.cid)
                or (last.element and ev.element and last.element ~= ev.element)
                or (last.dataIndex and ev.dataIndex and last.dataIndex ~= ev.dataIndex)
                or (last.lane and ev.lane and last.effect ~= ev.effect)) then
                last.ambiguous = true
                last.cid, last.element, last.dataIndex = nil, nil, nil
                if not last.lane then last.effect = nil end
            elseif not last.ambiguous then
                last.cid, last.element = last.cid or ev.cid, last.element or ev.element
                if ev.cid and ev.element then last.dataIndex = ev.dataIndex end
                if not last.lane then last.effect = last.element end
            end
            if ev.lane and not last.lane then
                last.lane, last.label, last.part, last.effect = ev.lane, ev.label, ev.part, ev.effect
                last.wp, last.id = ev.wp, ev.id
                last.attr, last.source = ev.attr, ev.source .. "+" .. last.source
                last.hit, last.scaled, last.removed, last.ratio = ev.hit, ev.scaled, ev.removed, ev.ratio
                last.reused = ev.reused
            end
            return
        end
        if #capture.lines < capture.limit then capture.pending[k] = ev end
    end
    -- Let the remaining callbacks of this frame complete the last entry, without
    -- admitting a 121st entry or retaining other container addresses.
    if #capture.lines >= capture.limit then return end
    ev.seq, ev.frame = #capture.lines + 1, frame
    capture.lines[ev.seq] = ev
end

local function flush(count)
    local last = math.min(#capture.lines, capture.next + count - 1)
    for i = capture.next, last do
        message("TRACE " .. lineFor(capture.lines[i]))
        capture.next = i + 1
    end
end

-- OEM requests use an independent namespace. A serial number is not a Container ID.
local function ids(id)
    if not definition(id, EID) then return nil end
    local c, e, d = get(id, "cid"), get(id, "eid"), get(id, "dataIndex")
    if not (math.type(c) == "integer" and math.type(e) == "integer" and math.type(d) == "integer") then return nil end
    local indexOnly, elementOnly, containerOnly = get(id, "onlyIndex"), get(id, "onlyElement"), get(id, "onlyContainer")
    if type(indexOnly) ~= "boolean" or type(elementOnly) ~= "boolean" or type(containerOnly) ~= "boolean" then return nil end
    if indexOnly then return nil, nil, d end
    if c < 0 or elementOnly then c = nil end
    if e < 0 or containerOnly then e = nil end
    return c, e, d
end

local function completeIds(ev, manager, obj)
    if ev.cid and ev.element then return end
    local rows = get(manager, "registered")
    local n, ptr = length(rows, REGISTERED, 64), address(obj)
    if not n or not ptr then return end
    local cid, element, index
    local left = 80
    for i = n - 1, 0, -1 do
        local row = call(rows, REGISTERED .. ".at", i)
        local list = get(row, "instances")
        local count = length(list, CONTAINERS, 32)
        if not count or count > left then return end
        left = left - count
        for j = count - 1, 0, -1 do
            if address(call(list, CONTAINERS .. ".at", j)) == ptr then
                local c, e, d = ids(get(row, "registeredID"))
                if c and e then
                    if (cid and (cid ~= c or element ~= e or index ~= d))
                        or (ev.cid and ev.cid ~= c) or (ev.element and ev.element ~= e) then return end
                    cid, element, index = c, e, d
                end
            end
        end
    end
    if cid then ev.cid, ev.element, ev.dataIndex = cid, element, index end
end

local hitStack, effectStack, hooks = {}, {}, {}
local traceInstalled, queued = false, 0
local function updatePolicy()
    revision, actorFrame, times = revision + 1, -1, {}
    counters = newCounts()
    local any = cfg.FIRE or cfg.WATER or cfg.ELEC or cfg.ICE or cfg.DRAGON or cfg.status
    local combat = (cfg.mode == 1 and cfg.scale < 100) or (cfg.mode == 2 and cfg.interval > 0) or cfg.mode >= 3
    canReduce = cfg.enabled and any and (combat or (cfg.enchant and cfg.enchantScale < 100)
        or (cfg.charge and cfg.chargeScale < 100))
end
local function bodyOn()
    return running and (canReduce or capture.enabled)
end

local function install(key, pre, post, captureOnly)
    local m = M[key]
    local iterator = key == "hitNext" or key == "commonNext"
    local expert = key == "hitFx" or key == "commonFx" or key == "commonLoop"
    if not m or hooks[m.ptr] then warn("unavailable " .. key) return false end
    local all = read(T[m.owner], "get_methods")
    local found = 0
    for i = 1, all and #all or 0 do
        if number(read(all[i], "get_function")) == m.ptr then found = found + 1 end
    end
    if found ~= 1 then warn("alias/stub " .. key) return false end

    local function abandon()
        if iterator or captureOnly then return end
        local tid = attempt(thread.get_id)
        if not tid then return end
        local stack = expert and effectStack or hitStack
        stack[tid] = nil
    end
    local function before(args)
        if expert then counters.experts = counters.experts + 1 end
        local storage, tid = thread.get_hook_storage(), thread.get_id()
        if not storage or not tid then return end
        local token = {tid = tid, frame = frame, key = key, revision = revision}
        storage[KEY] = token
        pre(token, args)
    end
    local function after(retval)
        local storage = thread.get_hook_storage()
        local token = storage and storage[KEY]
        if not token or token.key ~= key then
            if not storage or bodyOn() then abandon() end
            return
        end
        storage[KEY] = nil
        if token.stack and token.stack[token.tid] == token then
            token.stack[token.tid] = token.previous
        end
        local ev = token.data
        if expert and ev and token.revision ~= revision and ev.scaled > 0
            and (ev.kind == "charge" or ev.kind == "enchant") and ready() and current(ev.player, true) then
            -- A layer was consumed before a setting changed. The returned loop
            -- still needs its baseline, even if the master switch is now off.
            finishEffect(ev, ref(retval, MADE), true)
            return
        end
        if post and token.revision == revision and token.data and bodyOn() and ready()
            and (captureOnly and token.frame == frame or not captureOnly and current(token.data.player)) then
            post(token, retval)
        end
    end
    local ok, accepted = pcall(sdk.hook, m.m, function(args)
        if iterator and not next(effectStack) then return end
        if bodyOn() and (not captureOnly or capture.enabled) then
            if not pcall(before, args) then warn("pre " .. key) end
        end
        -- No mutation of arguments, no SKIP_ORIGINAL.
    end, function(retval)
        if iterator and not next(effectStack) then return retval end
        if running and (not captureOnly or capture.enabled) and (canReduce or capture.enabled
            or next(hitStack) or next(effectStack)) and not pcall(after, retval) then
            abandon()
            warn("post " .. key)
        end
        return retval
    end)
    if not ok or accepted == false then warn("queue " .. key) return false end
    hooks[m.ptr], queued = key, queued + 1
    return true
end

local function push(stack, token)
    local old = stack[token.tid]
    if old and old.frame < frame - 1 then old.previous = nil end
    token.previous = old
    token.stack, stack[token.tid] = stack, token
end

local function hitHooks()
    for _, spec in ipairs({{"mark", 4}, {"animal", 4}, {"shell", 3}, {"arrow", 3}, {"gun", 3}}) do
        local tag, index = spec[1], spec[2]
        install(tag, function(token, args)
            push(hitStack, token)
            if ready() then token.data = findHit(args[index], tag) end
        end)
    end
end

local function moveHook(lane)
    return install(lane.key .. "Next", function(token, args)
        local parent = effectStack[token.tid]
        local ev = parent and parent.revision == revision and parent.data
        if not ev or (ev.ratio == 1 and not ev.window) or ev.lane ~= lane or not ready() or not current(ev.player) then return end
        local it = ref(args[2], lane.iter)
        if not it or not related(it, ev) then return end
        counters.iterators = counters.iterators + 1
        token.data, token.raw = ev, args[2]
        filterSilent(it, ev)
    end, function(token, retval)
        local b = number(retval)
        if b ~= nil and (b & 0xff) == 1 then
            local it = ref(token.raw, lane.iter)
            if it and related(it, token.data) then scaleCurrent(it, token.data) end
        end
    end)
end

local function expertHook(lane, loop)
    return install(lane.key .. (loop and "Loop" or "Fx"), function(token, args)
        push(effectStack, token)
        if not ready() then return end
        counters.context = counters.context + 1
        local hit = hitStack[token.tid]
        if hit and hit.revision ~= revision then return end
        local ev = eventFor(lane, loop, args, hit)
        if ev and ev.ratio ~= 1 and (ev.kind == "charge" or ev.kind == "enchant")
            and loopCount >= LOOP_LIMIT then
            updateLoops(false)
            -- Never start reducing a persistent effect we cannot later restore.
            if loopCount >= LOOP_LIMIT then ev.ratio = 1 end
        end
        token.data = ev
    end, function(token, retval)
        local ev = token.data
        local container = ref(retval, MADE)
        finishEffect(ev, container)
        if ev.logging and container and capture.enabled and ev.session == capture.session then
            local info = masterInfo()
            if liveGO(call(info, "playerObject")) == ev.root then
                local manager = get(call(call(info, "hunter"), "hunterEffect"), "oem2")
                if manager then completeIds(ev, manager, container) end
            end
        end
        record(ev, container)
    end)
end

-- Installed on first explicit capture only. The OFF path does not resolve an SDK object.
local function installTrace()
    if traceInstalled then return end
    traceInstalled = true
    field("registered", OEM .. "Base", "CreatedEffectDataList", REGISTERED)
    field("registeredID", ENTRY, "id", EID)
    field("instances", ENTRY, "list", CONTAINERS)
    field("wrappedID", ARG, "_EffectId", EID)
    field("cid", EID, "ContainerID", INT)
    field("eid", EID, "ElementID", INT)
    field("dataIndex", EID, "DataContainerIndex", INT)
    field("onlyIndex", EID, "IsDataContainerIndexOnly", BOOL)
    field("onlyElement", EID, "IsElementIDOnly", BOOL)
    field("onlyContainer", EID, "IsContainerIDOnly", BOOL)
    bindList(ENTRY)
    bindList(MADE)
    local wwise, vec, rot = EM .. ".WwiseTriggerInfo", "via.vec3", "via.Quaternion"
    for _, suffix in ipairs({"", "2"}) do
        local owner, label = OEM .. suffix, "OEM" .. suffix
        method(label .. "core", owner, "requestEffectInternal", MADE, false, EID, GO, INT, wwise, PARAM)
        method(label .. "pos", owner, "requestEffect", MADE, false, EID, vec, rot, GO, "System.String", wwise)
        method(label .. "mat", owner, "requestEffect", MADE, false, EID, vec, rot, "via.mat4", GO, "System.String", wwise)
        method(label .. "param", owner, "requestEffect", MADE, false, ARG)
        for _, variant in ipairs({"core", "pos", "mat", "param"}) do
            local k = label .. variant
            install(k, function(token, args)
                if not ready() then return end
                local p = player()
                if not p or not p.training then return end
                local manager = ref(args[2], owner)
                if not manager or (not belongs(p, componentGO(manager))
                    and (not p.oem or p.oem ~= address(manager))) then return end
                local id
                if variant == "param" then id = get(ref(args[3], ARG), "wrappedID")
                else id = ref(args[3], EID) end
                if not id then return end
                local c, e, d = ids(id)
                token.raw = args[2]
                token.data = {source = label, logging = true, session = capture.session, wp = p.wp, id = p.id, attr = p.attr,
                    action = p.action, element = e, cid = c, dataIndex = d, removed = 0, scaled = 0}
            end, function(token, retval)
                local obj = ref(retval, MADE)
                if obj then completeIds(token.data, ref(token.raw, owner), obj) end
                token.data.effect = token.data.element
                record(token.data, obj)
            end, true)
        end
    end
end

local function clearCapture()
    flush(capture.limit)
    capture.lines, capture.pending, capture.next = {}, {}, 1
    capture.session, actorFrame, capture.lastFrame = capture.session + 1, -1, nil
end

local function newCapture()
    clearCapture()
    capture.enabled = true
    installTrace()
end

local function tick()
    frame = frame + 1
    actor = nil
    if capture.enabled and #capture.lines >= capture.limit then stopCapture() end
    if next(capture.pending) then capture.pending = {} end
    if capture.next <= #capture.lines then flush(3) end
    if dirty and savedAt and frame - savedAt >= 20 then save() end
    if loopCount > 0 and (cfg.enabled or pendingRestore) and frame % 12 == 0 then updateLoops(false) end
    if frame % 120 == 0 then
        for _, stack in ipairs({hitStack, effectStack}) do
            for id, token in pairs(stack) do
                if token.frame < frame - 1 then stack[id] = nil end
            end
        end
        local now = attempt(os and os.clock)
        for key, entry in pairs(times) do
            if not finite(now) or now * 1000 - entry.at > 2000 then times[key] = nil end
        end
    end
end

local font, nextFontTry = nil, 0
local function loadFont()
    if imgui and imgui.load_font and not font and frame >= nextFontTry then
        local id = attempt(imgui.load_font, NAME .. "/NotoSansSC-Regular.otf", 18)
        if math.type(id) == "integer" and id >= 0 then font = id end
        nextFontTry = frame + 300
    end
end
local modes = {"按比例缩放", "按时间间隔节流", "屏蔽次要爆发层", "仅关闭属性命中粒子"}
local function applySettings()
    if not readonly then dirty, savedAt = true, frame end
    updatePolicy()
    updateLoops(false)
end
local function changed(key, modified, value)
    if modified and value ~= nil and value ~= cfg[key] then
        cfg[key] = value
        cfg = normalized(cfg)
        applySettings()
    end
end
local function check(key, label)
    changed(key, imgui.checkbox(label, cfg[key]))
end
local function percent(key, label)
    changed(key, imgui.slider_int(label, cfg[key], 0, 100, "%d%%"))
end
local function progress()
    if not running then return "incompatible", "incompatible", "当前构建或接口不匹配，已保留原效果。" end
    if readonly and not cfg.enabled then return "config", "config", "减弱已关闭，原配置受保护。" end
    if not cfg.enabled then return "off", "off", "减弱已关闭，仍可单独开启训练场记录。" end
    if not canReduce then return "idle", "idle", "当前设置保留原效果，请检查分类和参数。" end
    if counters.experts == 0 then return "queued", "waiting", "等待特效回调，试用属性武器命中目标。" end
    if counters.context == 0 then return "observed", "context", "已收到回调，暂时无法读取游戏状态。" end
    if counters.candidates == 0 then return "observed", "category", "尚未遇到可识别的属性效果。" end
    if counters.players == 0 then return "observed", "player", "等待本机猎人与武器就绪。" end
    if counters.owned == 0 then return "observed", "source", "尚未确认属性效果来自本机猎人。" end
    if counters.matched == 0 then return "observed", "filter", "已识别本机效果，当前分类或模式保留原样。" end
    if counters.reduced > 0 then return "observed", "reduced", "已处理特效请求，实际显示请对照画面。" end
    if counters.unconfirmed > 0 then return "observed", "no_instance", "已提交缩放，未核实返回的特效实例。" end
    if counters.iterators == 0 then return "observed", "iterator", "已匹配请求，尚未收到对应的分层回调。" end
    if counters.targets == 0 then return "observed", "target", "尚未找到可单独处理的目标层。" end
    return "observed", "apply", "找到目标层，暂未确认尺寸写入。"
end
local posted
local function diagnostics()
    local state, code, hint = progress()
    imgui.text(hint)
    if imgui.button("写入诊断日志##" .. NAME) then
        message(("CHECK v=%s state=%s code=%s experts=%d matched=%d iterators=%d targets=%d reduced=%d omitted=%d unconfirmed=%d issues=%d"):format(
            VERSION, state, code, counters.experts, counters.matched, counters.iterators, counters.targets,
            counters.reduced, counters.omitted, counters.unconfirmed, problems))
        posted = frame
    end
    if posted and frame - posted < 150 then imgui.text("已请求输出诊断，请在 REF 日志中搜索 CHECK。") end
end

local function draw()
    local summary = not running and "未兼容" or saveError and "未保存"
        or readonly and (cfg.enabled and "仅本次启用" or "配置异常")
        or not cfg.enabled and "已关闭" or not canReduce and "原效果"
        or (cfg.mode == 1 and ("尺寸 " .. cfg.scale .. "%") or modes[cfg.mode])
    if capture.enabled then summary = summary .. " · 记录 " .. #capture.lines end
    if not imgui.collapsing_header("属性武器特效减弱  [" .. summary .. "]  " .. VERSION .. "###" .. NAME) then return end
    if not running then diagnostics() return end
    if readonly then
        imgui.text("配置无法读取，已保留原文件。本次调整仅在当前会话生效。")
        imgui.text("修复或移走 " .. CONFIG .. " 后重载脚本。")
    end
    if saveError then
        imgui.text("配置写入失败，修改仅在本次运行生效。")
        if imgui.button("重试保存##" .. NAME) then save() end
    end
    check("enabled", "启用特效减弱")
    changed("mode", imgui.combo("处理模式", cfg.mode, modes))
    if cfg.mode == 1 then
        percent("scale", "攻击与命中尺寸")
        imgui.text("100% 保留原尺寸。0% 优先省略独立无声层。")
    elseif cfg.mode == 2 then
        changed("interval", imgui.slider_int("节流间隔", cfg.interval, 0, 2000, "%d ms"))
        imgui.text("每种属性和武器保留首次触发。0 ms 不节流。")
    end
    if cfg.mode == 3 then imgui.text("按游戏主副层标记筛选，不影响主层。") end
    if cfg.mode == 4 then imgui.text("只处理属性命中层，附魔与蓄力由下方独立开关控制。") end
    for _, key in ipairs({"FIRE", "WATER", "ELEC", "ICE", "DRAGON"}) do
        check(key, ELEMENTS[key] .. "##" .. NAME .. key)
        imgui.same_line()
    end
    check("status", "异常状态")
    check("enchant", "单独减弱附魔光效")
    if cfg.enchant then percent("enchantScale", "附魔尺寸") end
    check("charge", "单独减弱蓄力光效")
    if cfg.charge then percent("chargeScale", "蓄力尺寸") end
    if loopCount > 0 then
        imgui.text(("记录的循环光效  %d/%d"):format(loopCount, LOOP_LIMIT))
        if loopCount == LOOP_LIMIT then imgui.text("记录已满，新增循环暂时保留原尺寸。") end
    end
    if imgui.button("恢复推荐设置##" .. NAME) then
        cfg = normalized(nil)
        applySettings()
    end
    imgui.text(("当前设置  ·  回调 %d  目标请求 %d  已处理 %d"):format(
        counters.experts, counters.matched, counters.reduced))
    imgui.text(("省略 %d 层  ·  零尺寸 %d 层  ·  复用循环 %d 次"):format(
        counters.omitted, counters.preserved, counters.reused))
    if counters.unconfirmed > 0 then imgui.text(("缩放后未核实实例 %d 次"):format(counters.unconfirmed)) end
    if firstProblem then imgui.text("有接口未通过核验，相关效果已放行。请查看 REF 日志。") end
    diagnostics()
    local toggle, on = imgui.checkbox("训练场实时抓包（本机，独立开关）", capture.enabled)
    if toggle and on then newCapture() elseif toggle then stopCapture() flush(capture.limit) end
    local recent = capture.lastFrame and frame - capture.lastFrame < 180
    local state = #capture.lines >= capture.limit and "已达上限，重新开启可开始新记录"
        or (capture.enabled and (recent and "已收到训练场事件" or "等待训练场事件") or "已停止")
    imgui.text(("记录 %d / %d  ·  %s"):format(#capture.lines, capture.limit, state))
    if #capture.lines > 0 then
        imgui.text("完整记录见 REF 日志。- 表示暂无可核实的 ID。")
        for i = #capture.lines, math.max(1, #capture.lines - 4), -1 do
            local ev = capture.lines[i]
            imgui.text(("#%d  %s/%s  %s  %s"):format(i, weaponName[ev.wp] or "?", display(ev.id),
                ELEMENTS[ev.attr] or ev.attr or "-", resultText(ev, true)))
            imgui.text("  来源 " .. ev.source)
            imgui.text(("  动作 %s   命中 %s"):format(ev.action or "?", display(ev.hit)))
            imgui.text(("  Effect %s  Container %s"):format(display(ev.effect), display(ev.cid)))
            if ev.label then imgui.text("  " .. ev.label) end
        end
        if imgui.button("清除记录##" .. NAME) then
            clearCapture()
        end
    end
end

local function interface()
    if not imgui then return end
    loadFont()
    local pushed = font and imgui.push_font and imgui.pop_font and pcall(imgui.push_font, font)
    local scoped = imgui.push_id and imgui.pop_id and pcall(imgui.push_id, NAME)
    local ok = pcall(draw)
    if scoped then pcall(imgui.pop_id) end
    if pushed then pcall(imgui.pop_font) end
    if not ok then warn("menu") end
end
local function reset()
    running = false
    stopCapture()
    pcall(updateLoops, true)
    pcall(flush, capture.limit)
    save()
    loops, loopCount, actor, hitStack, effectStack, times = {}, 0, nil, {}, {}, {}
    rawset(_G, KEY, nil)
end

local function start()
    if not re or not re.on_frame or not re.on_script_reset or not re.on_draw_ui then
        warn("REFramework callbacks")
        return
    end
    loadConfig()
    updatePolicy()
    loadFont()
    re.on_script_reset(reset)
    re.on_draw_ui(interface)
    re.on_frame(function() if not pcall(tick) then warn("frame") end end)
    if re.on_config_save then re.on_config_save(save) end
    rawset(_G, KEY, true)
    if not sdk or not sdk.hook or not sdk.get_thread_context or not sdk.is_managed_object
        or not sdk.to_managed_object or not sdk.to_int64 or not thread or not thread.get_hook_storage
        or not thread.get_id or read(reframework, "get_game_name") ~= "mhwilds"
        or attempt(sdk.get_tdb_version) ~= 81 then warn("game/TDB/API mismatch") return end
    readEnums()
    bindTypes()
    hitHooks()
    local working = 0
    for _, lane in ipairs(lanes) do
        if moveHook(lane) then
            if expertHook(lane, false) then working = working + 1 end
            if lane == lanes[2] and expertHook(lane, true) then working = working + 1 end
        end
    end
    running = working > 0
    local state = readonly and "config" or progress()
    message(("BOOT v=%s state=%s hooks=%d groups=%d/3 issues=%d"):format(VERSION, state, queued, working, problems))
end

local ok, reason = pcall(start)
if not ok then
    running = false
    message("disabled at startup: " .. tostring(reason):sub(1, 160))
end
