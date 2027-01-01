-- Read real declarations, parameter order, enum constants and function identities from Python.
local file, mode = arg[1], arg[2]
local NAME = "MHWilds_ReduceElementalVFX"
local HIT, COMMON = "app.EPVExpertHit", "app.EPVExpertCommon"
local HI, CI = HIT .. ".<getRequestInfo>d__8", COMMON .. ".<getRequestInfo>d__21"
local VI = "via.effect.script."
local PARAM = VI .. "EffectManager.Request"
local PARAM_BASE, OVER, ADD = PARAM .. "Param", PARAM .. "OverwriteParam", PARAM .. "AdditionalParam"
local MADE, OEM = VI .. "CreatedEffectContainer", VI .. "ObjectEffectManager"
local types, hooks, raw, logs, singleton, callbacks = {}, {}, {}, {}, {}, {}
local tid, frame, now, nextPtr, storage, paused, alias, writes, invocations = 1, 0, 0, 10000, nil, false, nil, 0, 0
local simulated, lookups, storageCalls = nil, 0, 0
local function td(name)
    if types[name] then return types[name] end
    local t = {name = name, fields = {}, all = {}, methods = {}, visible = {}}
    function t:get_full_name() return self.name end
    function t:get_methods() return self.visible end
    function t:get_method(proto) return self.methods[proto] end
    function t:get_field(n) return self.fields[n] end
    function t:get_fields() return self.all end
    function t:get_parent_type() return self.base end
    function t:is_enum() return self.base and self.base.name == "System.Enum" end
    function t:is_a(other) return self == other or (self.base and self.base:is_a(other)) or false end
    types[name] = t
    return t
end
for line in io.lines() do
    local f = {}
    for x in (line:gsub("\r$", "") .. "\t"):gmatch("([^\t]*)\t") do f[#f+1] = x end
    local kind, owner, label = f[1], td(f[2]), f[3]
    if kind == "T" then
        if label ~= "" then owner.base = td(label) end
    elseif kind == "F" then
        local field = {constant = tonumber(f[7])}
        function field:get_declaring_type() return owner end
        function field:get_type() return td(f[4]) end
        function field:get_name() return label end
        function field:is_static() return f[5] == "1" end
        function field:is_literal() return f[6] == "1" end
        function field:get_data(obj)
            if self:is_static() then
                if label == "_Instance" then return singleton[f[4]] end
                return self.constant
            end
            assert(obj and obj.kind:is_a(owner) and not obj.dead, owner.name .. "." .. label)
            if label=="<Object>k__BackingField" then return obj.fields.get_Object end
            if label=="<Character>k__BackingField" then return obj.fields.get_Character end
            if label=="<IsNpc>k__BackingField" then return obj.fields.get_IsNpc end
            if label=="_CurrentStage" then return obj.fields.get_CurrentStage end
            if label == "_HunterComp" and obj.fields[label] then
                local source = obj.fields[label]
                assert(source.kind.base.name=="System.ValueType")
                return {kind=source.kind, fields={Prepare=source.fields.Prepare}, value=true,
                    get_type_definition=function() return source.kind end}
            end
            return obj.fields[label]
        end
        owner.fields[label] = field
        owner.all[#owner.all+1] = field
    elseif kind == "M" then
        local m = {owner = owner.name, proto = f[4], fn = tonumber(f[7], 16), byref = f[8] == "1", args = {}}
        for i = 9, #f do m.args[#m.args+1] = td(f[i]) end
        function m:get_name() return label end
        function m:get_function() return self.fn end
        function m:get_declaring_type() return owner end
        function m:get_return_type() return td(f[5]) end
        function m:get_param_types() return self.args end
        function m:get_num_params() return #self.args end
        function m:is_static() return f[6] == "1" end
        function m:call(obj, ...)
            assert(select("#", ...) == #self.args, self.proto)
            if self:is_static() then assert(obj == nil)
            else assert(obj and not obj.dead and obj.kind:is_a(owner), self.proto) end
            invocations = invocations + 1
            if self:is_static() and label == "get_Instance" then
                if mode == "manager_field" or mode == "manager_type" then return nil end
                return singleton[f[5]]
            end
            return simulated(self, obj, ...)
        end
        owner.methods[f[4]] = m
        if m.fn ~= 0 then owner.visible[#owner.visible+1] = m end
    end
end

local function object(class, values)
    local o = {kind = assert(types[class], class), fields = values or {}, addr = nextPtr}
    nextPtr = nextPtr + 16
    raw[o.addr] = o
    function o:get_type_definition()
        assert(not self.dead)
        if mode == "wrappers" then
            local underlying = self.kind
            return {get_full_name = function() return underlying.name end,
                    is_a = function(_, candidate) return underlying:is_a(candidate) end}
        end
        return self.kind
    end
    function o:get_address() return self.addr end
    function o:get_reference_count() return self.localOnly and -1 or 3 end
    function o:set_field(key, value)
        assert(not self.dead)
        if mode == "setter_fail" then error("injected") end
        if key == "UniformScale" then
            assert(self.private and self.kind:is_a(td(PARAM_BASE)) and value >= 0)
        elseif key == "elements" then
            assert((class == HI or class == CI) and self.fields["<>1__state"] == 0 and value.private)
        else error("unexpected write " .. class .. "." .. key) end
        writes = writes + 1
        self.fields[key] = value
    end
    return o
end
local function listOf(element, entries)
    local result = object("System.Collections.Generic.List`1<" .. element .. ">")
    result.items = entries
    return result
end
local function param(scale, private)
    local obj = object(mode == "additive" and ADD or OVER, {UniformScale = scale, other = 701})
    obj.private = private
    return obj
end
local function component(kind)
    return object(kind, {go = object("via.GameObject")})
end
local weapon, offhand = component("app.Weapon"), component("app.Weapon")
local hunter = component("app.HunterCharacter")
local foreign = object("via.GameObject")
local controller = object("app.cEffectController")
local localCommon = component(COMMON)
localCommon.fields.go = hunter.fields.go
controller.fields._CommonEffect = localCommon
local hfx = object("app.cHunterEffect", {_Controller = controller})
local power = object("app.cHunterAttackPower", {_WeaponAttrType = 1})
local status = object("app.cHunterStatus", {get_AttackPower = power, get_IsNpc = false})
local function action(c, i)
    local id = object("ace.ACTION_ID", {_Category = c, _Index = i})
    id.value = true
    return object("ace.cActionController", {get_CurrentActionID = id})
end
local creation = object("app.cHunterCreateInfo", {_WpID=200})
local hctx = object("app.cHunterContext", {_IsUserControl=true, ["<HunterStatus>k__BackingField"]=status,
    ["<CreateInfo>k__BackingField"]=creation})
local builder = object("app.mcHunterWeaponBuilder", {_EquippedWeaponType=8, _Weapon=weapon, _SubWeapon=offhand})
local prep = object("app.HunterPrepare", {["<WeaponBuilder>k__BackingField"]=builder})
local components = object("app.HunterCharacter.COMPONENT_HOLDER", {Prepare=prep})
local contextMissing=false
hunter.fields._ContextHolder = {}
hunter.fields.get_HunterContext = hctx
hunter.fields._HunterComp = components
hunter.fields.get_HunterEffect = hfx
hunter.fields.get_BaseActionController, hunter.fields.get_SubActionController = action(3, 33), action(5, 55)
local playerInfo = object("app.cPlayerManageInfo", {
    get_CharacterValid = true, get_Character = hunter,
    get_Object = hunter.fields.go, _IsRequestedDestroy = false,
})
local control = object("app.cPlayerManageControl", {_PlayerInfo=playerInfo})
local players = {n=1, get_size=function(self) return self.n end,
    get_element=function(self,i) assert(i==0 and self.n>0) return control end}
local pm = object("app.PlayerManager", {getMasterPlayer = playerInfo, _PlayerList = players})
local fm = object("app.MasterFieldManager", {get_CurrentStage = 15})
singleton[pm.kind.name], singleton[fm.kind.name] = pm, fm
local oem = component(OEM .. "2")
oem.fields.go = hunter.fields.go
hfx.fields._OEM2 = oem

local serial, touches, masterCalls = 0, 0, 0
local intercept,loseStorage={},false
local function container(layers, loop)
    serial = serial + 1
    return object(MADE, {getSerialNo = serial, get_isFinished = false, get_isDisposing = false,
        get_isLoopEffect = loop == true, getEPVDataElement = listOf(VI .. "EPVDataElement", layers)})
end
local undispatched = {}
simulated = function(m, obj, a, b)
    local key = m:get_name()
    if intercept[key] then
        local callback=intercept[key]
        intercept[key]=nil
        callback(obj,a,b)
    end
    if key == "getMasterPlayer" then masterCalls = masterCalls + 1 end
    if key == "isTrainingStage" then return a == 15 end
    if key == "get_Valid" then return obj.invalid ~= true end
    if key == "get_GameObject" then return obj.fields.go end
    if key == "get_Count" then return #obj.items end
    if key == "get_Item" then return assert(obj.items[a+1]) end
    if key == "GetRange" then
        if mode == "copy_fail" then error("range") end
        local copy = object(obj.kind.name)
        copy.private, copy.items = true, {table.unpack(obj.items, a+1, a+b)}
        return copy
    end
    if key == "RemoveAt" then assert(obj.private) table.remove(obj.items, a+1) return end
    if key == "get_RequestParam" then
        local prior=obj.fields.override
        if intercept.afterGet then
            local callback=intercept.afterGet
            intercept.afterGet=nil
            callback(obj)
        end
        return prior
    end
    if key == "create" and m.owner == PARAM_BASE then return param(1, true) end
    if key == "set" and m.owner == PARAM_BASE then
        assert(obj.private)
        obj.fields.other = a.fields.other
        obj.fields.inherited = true
        return
    end
    if key == "set_RequestParam" then
        assert(a.private and obj.kind.name == PARAM .. "Info")
        assert(mode == "additive" or a.fields.inherited)
        assert(a.fields.other == 701)
        if mode ~= "ignored_attach" then obj.fields.override = a end
        return
    end
    if key == "setUniformScale" then
        assert(obj.kind.name == MADE and not obj.fields.get_isDisposing)
        touches = touches + 1
        obj.liveScale = a
        return
    end
    if mode == "getter" and key == "get_HunterContext" then error("getter failure") end
    if key == "get_Character" then return obj.fields[key] end
    if key == "get_HunterContext" and contextMissing then return nil end
    if mode == "owner_error" and key == "getActualAttackOwner" then error("owner unavailable") end
    if obj and obj.fields[key] ~= nil then return obj.fields[key] end
    if key == "getActualAttackOwner" then return nil end
    undispatched[#undispatched+1] = m.owner .. "." .. key
    return nil
end

local function has(fragment)
    for _, line in ipairs(logs) do if line:find(fragment, 1, true) then return true end end
    return false
end
local function expect(fragment)
    assert(has(fragment), "missing " .. fragment .. "\n" .. table.concat(logs, "\n"))
end
local function traceCount()
    local count = 0
    for _, text in ipairs(logs) do if text:find("TRACE #", 1, true) then count = count + 1 end end
    return count
end
local function clear()
    callbacks, hooks, storage = {}, {}, nil
end
os.clock = function() return now end
local elapsed = function(dt)
    now = now + (dt or 1/60)
    frame = frame + 1
    callbacks.frame()
end
thread = {
    get_id = function() return tid end,
    get_hook_storage = function()
        storageCalls=storageCalls+1
        if loseStorage then loseStorage=false return nil end
        if mode ~= "no_storage" then return storage end
    end,
}
log = {info = function(line) logs[#logs+1] = line end}
reframework = {get_game_name = function() return mode == "game" and "other" or "mhwilds" end}
re = {
    on_frame = function(f) callbacks.frame = f end,
    on_draw_ui = function(f) callbacks.ui = f end,
    on_script_reset = function(f) callbacks.reset = f end,
    on_config_save = function(f) callbacks.save = f end,
}
local sent, fontDepth, settings, fileText, written, uiLines = {}, 0, {}, "{}", 0, {}
local failSave = false
local function widget(key, v)
    if mode == "font" and key == "处理模式" then error("ui failure") end
    if sent[key] ~= nil then return true, sent[key] end
    return false, v
end
imgui = {
    load_font = function(path, size) assert(path == NAME .. "/NotoSansSC-Regular.otf" and size >= 14) return 2 end,
    push_font = function(value) assert(value == 2) fontDepth = fontDepth + 1 end,
    pop_font = function() fontDepth = fontDepth - 1 end,
    collapsing_header = function() return true end,
    checkbox = widget, combo = widget, slider_int = widget,
    same_line = function() end, text = function(s) uiLines[#uiLines+1] = s end,
    button = function(key) return sent[key] == true end,
}
fs = {read = function(path) assert(path == NAME .. ".json") return fileText end, glob = function() return {} end}
json = {
    load_string = function(raw) assert(raw == fileText) return settings end,
    dump_file = function(path, data)
        assert(path == NAME .. ".json")
        written = written + 1
        if failSave then return false end
        settings = {}
        for k, v in pairs(data) do settings[k] = v end
        return true
    end,
}
local function change(key, val)
    sent = {[key] = val}
    callbacks.ui()
    sent = {}
    assert(fontDepth == 0)
end
local captureLabel = "训练场实时抓包（本机，独立开关）"
sdk = {
    get_tdb_version = function() return mode == "tdb" and 0 or 81 end,
    get_thread_context = function() return mode == "no_context" and 0 or 123 end,
    is_managed_object = function(o)
        if type(o) == "number" then o = raw[o] end
        return type(o) == "table" and o.kind ~= nil and not o.dead and not o.value
    end,
    to_managed_object = function(o) if type(o) == "number" then return raw[o] end return o end,
    to_int64 = function(o) if type(o) == "table" then return o.addr end return o end,
    find_type_definition = function(n) lookups = lookups+1 return types[n] end,
    hook = function(m, pre, post)
        assert(not m.byref and m.fn > 0 and not hooks[m.fn], m.proto)
        if mode == "registration" and m.owner == HI then error("failure") end
        if mode == "reject" and m.owner == HI then return false end
        hooks[m.fn] = {before = pre, after = post}
    end,
}

local function lookup(owner, name, prefix)
    local t = td(owner)
    for _, m in ipairs(t.visible) do
        if m:get_name() == name and (not prefix or m.proto:sub(1,#prefix) == prefix) then return m end
    end
end
local function fire(owner, method, args, original, prefix)
    local m = lookup(owner, method, prefix)
    local h = m and hooks[m.fn]
    if not h then return original() end
    local prev = storage
    storage = {}
    local snapshot = {}
    for k,v in pairs(args) do snapshot[k] = v end
    local result = h.before(args)
    assert(result == nil, "pre-hook overrode native dispatch")
    for k,v in pairs(snapshot) do assert(args[k] == v, "arguments changed") end
    local expected = original()
    local actual = h.after(expected)
    assert(actual == expected, "native return changed")
    storage = prev
    return actual
end

local function enumValue(owner, key) return assert(td(owner).fields[key], key).constant end
local function layer(name, sub, sound, stop, prior)
    local common = name:find("PL_WP", 1, true)
    local class = common and COMMON or HIT
    local group = common and "Common" or "Hit"
    local item = object(class .. "Data.Element", {
        _ElementID = enumValue("app.EffectID_" .. group .. ".ELEMENT_ID", name), _Sub = sub == true,
        TriggerId = sound or 0xffffffff, StopTriggerId = stop or 0xffffffff, other = 701,
    })
    item.prior = prior
    return item
end

local FIRE = "PL_SLASH_FIRE"
local function hitInfo(element, remote)
    local go = remote and foreign or hunter.fields.go
    local attr = enumValue("app.HitDef.ATTR", element or "FIRE")
    local data = object("app.cAttackParamPl", {
        _IsNPC = false, _AttackAttr = attr, _WeaponType = builder.fields._EquippedWeaponType, _IsReserveShellHit = false,
    })
    local h = object("app.HitInfo", {
        get_AttackOwner = go, get_AttackObj = remote and foreign or weapon.fields.go,
        getActualAttackOwner = go, get_HitID = 956, get_AttackData = data,
    })
    return h
end
local function mark(h, inside)
    return fire("app.cEnemyStockDamage.mcEnemyHitMarkManager", "playHitMarkEffect",
        {123, 77, 99, h.addr}, function() inside() return 0 end)
end

local hitExpert = component(HIT)
local function play(label, values)
    values = values or {}
    local common = label:find("PL_WP", 1, true)
    local class, machine = common and COMMON or HIT, common and CI or HI
    local go = values.go or weapon.fields.go
    local expert = values.expert or (common and localCommon or hitExpert)
    local gameID = enumValue("app.EffectID_" .. (common and "Common" or "Hit") .. ".ID", label)
    local arguments = {123, expert.addr, gameID, go.addr, 0, 0, 0}
    if values.loop then arguments = {123, expert.addr, gameID, 9001, go.addr, 0, 0, 0} end
    if values.owner then arguments[values.loop and 8 or (common and 7 or 6)]=values.owner.addr end
    local layers = values.layers or {layer(label)}
    local original = listOf(class .. "Data.Element", layers)
    local size = #layers
    local it = object(machine, {elements=original, ["<>1__state"]=0, ["<>4__this"]=values.iterExpert or expert,
        Owner=values.iterOwner or values.owner or expert.fields.go, parent=go})
    local effective, instances, played, data = {}, {}, nil, {}
    local function run()
        if values.inside then values.inside() end
        if values.reuse then played = values.reuse return played.addr end
        local i = 0
        while true do
            local ok = fire(machine, "MoveNext", {123, it.addr}, function()
                i = i + 1
                local element = it.fields.elements.items[i]
                if not element then it.fields["<>1__state"] = -1 return 0 end
                local originalParam = element.prior and param(element.prior)
                local request = object(PARAM .. "Info", {Data = element, override = originalParam})
                request.original = originalParam
                it.fields["<>2__current"] = request
                it.fields["<>1__state"] = 1
            if values.beforePost then values.beforePost(it,request) end
                return 1
            end)
            if ok ~= 1 then break end
            local req = it.fields["<>2__current"].fields
            local element = req.Data
            if element.prior then
                assert(it.fields["<>2__current"].original.fields.UniformScale == element.prior)
            end
            effective[#effective+1] = req.override and req.override.fields.UniformScale or 1
            instances[#instances+1] = element
            data[#data+1] = {element.fields.TriggerId, element.fields.StopTriggerId}
        end
        assert(#original.items == size and original.items == layers, "template mutated")
        if #instances == 0 or values.noReturn then return 0 end
        played = values.container or container(instances, values.loop)
        if values.afterLayers then values.afterLayers(played) end
        return played.addr
    end
    fire(class, values.loop and "playEffectLoop" or "playEffect", arguments, run)
    return effective, played, data, instances
end
local function amount(label, expected, opts)
    local values, result = play(label, opts)
    if expected == nil then assert(#values == 0, label .. " should not have played") return end
    assert(#values == 1 and math.abs(values[1]-expected) < 1e-5,
        label .. " expected " .. expected .. " got " .. table.concat(values, ",") .. "\n" .. table.concat(logs, "\n"))
    return result
end
local function standard(cid, part, obj, params)
    params = params or {}
    local id = object(VI .. "EffectID", {
        ContainerID = cid, ElementID = part, DataContainerIndex = params.index or 2,
        IsContainerIDOnly = params.onlyC == true, IsElementIDOnly = params.onlyE == true,
        IsDataContainerIndexOnly = params.onlyI == true,
    })
    local args = {123, (params.manager or oem).addr, id.addr, 0, 0, 0, 0}
    if params.wrapped then
        local req = object(VI .. "RequestEffectParam", {_EffectId = id})
        args[3] = req.addr
    end
    local owner = params.manager and params.manager.kind.name or oem.kind.name
    fire(owner, params.wrapped and "requestEffect" or "requestEffectInternal", args,
        function() return obj and obj.addr or 0 end, params.wrapped and "requestEffect(via.effect.script.RequestEffectParam)" or nil)
end

if mode:match("^observe_") then
    local function observeHit(remote)
        local h = hitInfo("FIRE", remote)
        mark(h, function()
            local originalID = enumValue("app.EffectID_Hit.ID", FIRE)
            local id = fire("app.EnemyDef.Effect", "getHitEffectID", {123, 3, 1, 1},
                function() return originalID end, "getHitEffectID(app.HitDef.HIT_EFFECT_TYPE_PL, app.HitDef.ATTR, ")
            assert(id == originalID)
            amount(FIRE, 1.75, {layers = {layer(FIRE, true, 400, 401, 1.75)},
                go = remote and foreign or weapon.fields.go})
        end)
    end
    local function lines()
        local n = 0
        for _, value in ipairs(logs) do if value:find("[P4VFX] #", 1, true) then n = n + 1 end end
        return n
    end
    if mode == "observe_product" then _G["__" .. NAME] = true end
    if mode == "observe_no_tdb" then sdk.get_tdb_version = function() return 82 end end
    if mode == "observe_alias" then
        local pool = td(HI).visible
        pool[#pool+1] = assert(lookup(HI, "MoveNext"))
    end
    dofile(file)
    if mode == "observe_product" or mode == "observe_no_tdb" then
        assert(not next(hooks)) expect("BLOCKED")
    else
        if mode == "observe_alias" then
            expect("GAP shared hitLayer")
            expect("READY hooks=8/9 gaps=1")
            observeHit(false)
            elapsed()
            assert(not has(" hitLayer effect="))
        else
            expect("READY hooks=9/9 gaps=0")
            local bound = lookups
            if mode == "observe_hit" then
                observeHit(false)
                elapsed()
                expect("mark wp=8/200 hit=956 attr=1 actual=hunter owner=hunter obj=weapon")
                expect("choose hit=956 class=3 attr=1 flag=1 effect=16842759")
                expect("hitLayer effect=16842759 hit=956 part=7 sub=true trigger=400/401")
                expect("RequestOverwriteParam scale=1.75")
                expect("hit wp=8/200 hit=956 effect=16842759 obj=weapon last=- instance=1")
                assert(lines() == 4)
            elseif mode == "observe_common" then
                amount("PL_WP08_DISCHARGE_ELEM_FIRE", 1)
                amount("PL_WP08_AWAKE_ELEM_FIRE", 1,{loop=true})
                elapsed()
                standard(12, 901, container({},false))
                standard(52, 909, container({},false),{onlyE=true})
                elapsed()
                expect("commonLayer effect=") expect("common wp=8/200")
                expect("loop wp=8/200 hit=- effect=34472109")
                expect("oem2 wp=8/200 container=12 element=901 instance=3")
                expect("oem2 wp=8/200 container=- element=909 instance=4")
                assert(lines()==6)
            elseif mode == "observe_guard" then
                fm.fields.get_CurrentStage = 5
                observeHit(false)
                elapsed()
                fm.fields.get_CurrentStage = 15
                observeHit(true)
                elapsed()
                hunter.dead = true
                observeHit(false)
                elapsed()
                hunter.dead = false
                local before = masterCalls
                control.fields._PlayerInfo=nil
                observeHit(false)
                elapsed()
                assert(before==masterCalls)
                control.fields._PlayerInfo=playerInfo
                contextMissing=true
                observeHit(false)
                elapsed()
                contextMissing=false
                components.fields.Prepare=nil
                observeHit(false)
                elapsed()
                components.fields.Prepare=prep
                local ctx = sdk.get_thread_context
                sdk.get_thread_context = function() return 0 end
                observeHit(false)
                elapsed()
                sdk.get_thread_context = ctx
                assert(lines()==0)
                observeHit(false)
                elapsed()
                assert(lines()==4)
            elseif mode == "observe_limit" then
                for _ = 1, 35 do observeHit(false) elapsed() end
                expect("LIMIT 120") assert(lines()==120)
                local before = invocations
                observeHit(false) elapsed()
                assert(invocations==before and lines()==120)
            elseif mode == "observe_reload" then
                dofile(file)
                expect("BLOCKED")
                observeHit(false)
                callbacks.reset()
                expect("END samples=4 gaps=0")
                clear() dofile(file)
                bound = lookups
                observeHit(false)
                elapsed()
                assert(lines()==8)
            else error("unknown observer mode") end
            assert(lookups==bound)
            assert(not has("GAP "), table.concat(logs, "\n"))
        end
        callbacks.reset()
    end
    assert(writes==0 and touches==0 and written==0 and #undispatched==0, table.concat(undispatched, ","))
    print("PASS " .. mode) return
end
if mode == "probe_loaded" then
    _G["__" .. NAME .. "_probe"] = true
    dofile(file)
    assert(not next(hooks)) expect("blocked by diagnostic")
    print("PASS " .. mode) return
end
if mode == "game" or mode == "tdb" then
    dofile(file)
    assert(not next(hooks)) expect("mismatch")
    print("PASS " .. mode) return
end
if mode == "missing_api" then
    sdk.is_managed_object = nil
    dofile(file) assert(not next(hooks)) expect("mismatch")
    print("PASS " .. mode) return
end
if mode == "no_manager_getter" or mode == "no_manager" then
    for _,t in pairs(types) do t.methods["get_Instance()"]=nil end
    if mode == "no_manager" then td("ace.GAElement`1<app.PlayerManager>").fields._Instance=nil end
end
if mode == "enum" or mode == "no_manager" then
    if mode == "enum" then td("app.WeaponDef.ATTR").fields.ICE.constant = 4 end
    dofile(file) assert(not next(hooks)) expect("disabled at startup")
    print("PASS " .. mode) return
end
if mode == "stub" then
    td(HI).visible = {}
elseif mode == "alias" then
    local live = td(HI).visible
    live[#live+1] = lookup(HI, "MoveNext")
elseif mode == "signature" then
    lookup(HIT, "playEffect").args[1] = td("System.Int32")
elseif mode == "settings" then
    settings = {enabled = true, FIRE = false, scale = 47, charge = true, mode = 1, interval = 400}
elseif mode == "malformed" then
    settings = {scale = 104, interval = -500, mode = -1, FIRE = 12, ICE = "yes", chargeScale = 0/0}
elseif mode == "unreadable" then settings, fileText = nil, "{bad"
elseif mode == "wrong_switch" then settings = {enabled="false"}
elseif mode == "array_config" then fileText = "[]"
elseif mode == "future_config" then settings = {version=4, enabled=true}
end
dofile(file)
if mode == "stub" or mode == "alias" or mode == "signature" or mode == "registration" or mode=="reject" then
    amount(FIRE, 1)
    expect("pass-through")
    print("PASS " .. mode) return
end
expect("groups=3/3 issues=0")
local initial = lookups
local function matches()
    if #undispatched > 0 then error(table.concat(undispatched, ",")) end
    assert(fontDepth == 0)
    assert(not has("disabled at startup"))
    if not (mode == "getter" or mode == "setter_fail" or mode == "copy_fail" or mode == "font"
        or mode == "owner_error" or mode == "faults") then
        assert(not has("pass-through"), table.concat(logs, "\n"))
    end
end

if mode == "faults" then
    local sweep=dofile("tests/native/faults.lua")
    for _,remote in ipairs({false,true}) do
        sweep(remote and "vfx_other" or "vfx",function()
            elapsed()
            local h=hitInfo("FIRE",remote)
            return function()
                local out
                mark(h,function() out=play(FIRE,{layers={layer(FIRE,false,708,709,2)}}) end)
                return out
            end,function(out,normal)
                assert(#out==1 and (out[1]==2 or (not remote and math.abs(out[1]-0.7)<0.00001)))
                if normal and not remote then assert(out[1]<1) end
                elapsed()
                amount(FIRE,0.35)
            end
        end)
    end
    change("处理模式",4)
    sweep("vfx_silent",function()
        elapsed()
        local sound,physical=layer(FIRE,false,201,202),layer("PL_SLASH_CRITICAL")
        return function()
            local _,_,_,out=play(FIRE,{layers={layer(FIRE),sound,physical}})
            return out
        end,function(out,normal)
            assert((#out==2 or (#out==3 and not normal)) and out[#out]==physical and out[#out-1]==sound)
            assert(sound.fields.TriggerId==201 and sound.fields.StopTriggerId==202)
            elapsed()
            amount(FIRE,nil)
        end
    end)
elseif mode == "journey" then
    local elements={"FIRE","ICE","WATER","ELEC","DRAGON"}
    local typesOfHit={"SLASH","BLOW","STAB","SHOT","ARROW","PARRY"}
    local enabled,fire,policy,scale,interval=true,true,1,35,180
    local admitted={}
    local loopLabel="PL_WP08_AWAKE_ELEM_FIRE"
    change("单独减弱附魔光效",true)
    local session=dofile("tests/play_session.lua")
    session("vfx",function(step,pick,count,mayReload)
        elapsed((pick(56)-1)/1000)
        local choice=pick(24)
        if choice==1 then
            enabled=not enabled
            change("启用特效减弱",enabled)
            admitted={}
            count("toggle")
        elseif choice==2 then
            fire=not fire
            change("火##"..NAME.."FIRE",fire)
            admitted={}
        elseif choice<=5 then
            policy=(policy%4)+1
            change("处理模式",policy)
            admitted={}
            count("mode")
        elseif choice==6 and policy==1 then
            local s=({0,25,35,67,100})[pick(5)]
            if scale~=s then admitted={} end
            scale=s
            change("攻击与命中尺寸",scale)
        elseif choice==7 and policy==2 then
            interval=(interval+90)%450
            change("节流间隔",interval)
            admitted={}
        elseif choice==8 then
            creation.fields._WpID=creation.fields._WpID+1
            fm.fields.get_CurrentStage=pick(20)
            admitted={}
            count("swap")
        elseif choice==9 and mayReload then
            callbacks.reset()
            clear()
            dofile(file)
            initial=lookups
            admitted={}
            count("reload")
        end
        local action=pick(15)
        local element=pick(2)==1 and "FIRE" or elements[pick(5)]
        local label="PL_"..typesOfHit[pick(6)].."_"..element
        local sub,audio=pick(3)==1,pick(3)==1
        local base=({1,1,1.5,2})[pick(4)]
        local part=layer(label,sub,audio and 1200 or nil,audio and 1201 or nil,base)
        local opts={layers={part}}
        if action==1 then
            local active=enabled and fire
            local c=amount(loopLabel,active and 0.7 or 2,{loop=true,layers={layer(loopLabel,false,nil,nil,2)}})
            if active then
                change("启用特效减弱",false)
                assert(c.liveScale==2)
                change("启用特效减弱",true)
                assert(c.liveScale==0.7)
                admitted={}
            end
            c.fields.get_isFinished=true
            count("loop")
        elseif action==2 then
            mark(hitInfo(element,true),function() amount(label,base,opts) end)
            count("foreign")
        elseif action==3 then
            opts.iterExpert=component(HIT)
            amount(label,base,opts)
            count("other")
        elseif action==4 then
            amount("PL_SLASH_CRITICAL",1)
            count("physical")
        else
            local ratio=1
            if enabled and (element~="FIRE" or fire) then
                if policy==1 then
                    ratio=scale/100
                elseif policy==2 and interval>0 then
                    local t=math.floor(now*1000+0.5)
                    if admitted[element] and t-admitted[element]<interval then ratio=0
                    else admitted[element]=t end
                elseif (policy==3 and sub) or policy==4 then ratio=0 end
            end
            local sizes,played,sounds
            local function attack()
                sizes,played,sounds=play(label,opts)
            end
            if action==5 then
                mark(hitInfo(element,true),function()
                    tid=2
                    attack()
                    tid=1
                end)
                count("worker")
            elseif action==6 then
                opts.beforePost=function() elapsed(0.001) end
                mark(hitInfo(element),attack)
                count("boundary")
            else
                mark(hitInfo(element),attack)
            end
            if ratio==0 and not audio then
                assert(not played and #sizes==0 and #sounds==0,"silent layer was played")
                count("omitted")
            else
                if not played or #sizes~=1 or math.abs(sizes[1]-base*ratio)>=0.00001 then
                    change("写入诊断日志##"..NAME,true)
                    error(("step=%d choice=%d action=%d frame=%d mode=%d %s base=%s ratio=%s got=%s %s")
                        :format(step,choice,action,frame,policy,label,base,ratio,sizes[1],logs[#logs]))
                end
                count(ratio==1 and "original" or "scaled")
                if audio then
                    assert(sounds[1][1]==1200 and sounds[1][2]==1201,"sound trigger changed")
                    count("sound")
                end
            end
        end
        assert(storage==nil and lookups==initial)
    end)
    callbacks.reset()
elseif mode == "matrix" then
    for _, k in ipairs({"SLASH","BLOW","STAB","SHOT","ARROW","PARRY"}) do
        for _, elem in ipairs({"FIRE","WATER","ICE","ELEC","DRAGON"}) do
            local h = hitInfo(elem)
            mark(h, function() amount("PL_"..k.."_"..elem, 0.35) end)
            elapsed()
        end
    end
    assert(lookups == initial)
    amount("PL_SLASH_NON_ATTR", 1)
    amount("PL_SLASH_CRITICAL", 1)
    change("冰##" .. NAME .. "ICE", false)
    amount("PL_SLASH_ICE", 1)
    amount("PL_SLASH_ELEC", 0.35)
    change("雷##" .. NAME .. "ELEC", false)
    amount("PL_SLASH_ELEC", 1)
    change("冰##" .. NAME .. "ICE", true)
    amount("PL_SLASH_ICE", 0.35)
elseif mode == "ratio" or mode == "wrappers" then
    change("攻击与命中尺寸", 50)
    amount(FIRE, 0.75, {layers={layer(FIRE, false, nil, nil, 1.5)}})
    amount(FIRE, 0.5)
    change("攻击与命中尺寸", 80)
    amount(FIRE, 0.8)
elseif mode == "bad_scale" then
    local untouched = layer(FIRE, false, nil, nil, 1e25)
    amount(FIRE, 1e25, {layers={untouched}})
    assert(writes == 0)
elseif mode == "additive" then
    amount(FIRE, 0.35)
    amount(FIRE, 0.7, {layers={layer(FIRE, false, nil, nil, 2)}})
elseif mode == "endpoints" then
    change("攻击与命中尺寸", 100)
    amount(FIRE, 1) assert(writes == 0)
    change("攻击与命中尺寸", 0)
    amount(FIRE, nil)
    amount(FIRE, 0, {layers={layer(FIRE,false,12,30)}})
elseif mode == "status" then
    amount("PL_BLOW_BLAST", 1)
    change("异常状态", true)
    for _, k in ipairs({"POISON","BLAST","SLEEP","PARALYSE"}) do amount("PL_BLOW_"..k, 0.35) end
    amount("PL_SLASH_STUN", 1)
elseif mode == "rate" then
    change("处理模式", 2)
    change("节流间隔", 150)
    amount(FIRE, 1)
    elapsed(0.10) amount(FIRE, nil)
    amount("PL_SLASH_ICE", 1)
    elapsed(0.051) amount(FIRE, 1)
    amount(FIRE, nil)
    change("节流间隔", 0) amount(FIRE, 1) amount(FIRE, 1)
elseif mode == "throttle_empty" or mode == "throttle_unrelated" or mode == "throttle_restart"
    or mode == "throttle_main" then
    change("处理模式",2)
    if mode=="throttle_empty" then
        amount(FIRE,1,{noReturn=true})
    elseif mode=="throttle_unrelated" then
        amount(FIRE,1,{layers={layer("PL_SLASH_ICE")}})
    elseif mode=="throttle_main" then
        amount(FIRE,1)
        builder.fields._Weapon=component("app.Weapon")
        elapsed(0.01)
        weapon=builder.fields._Weapon
    else
        amount(FIRE,1,{iterExpert=component(HIT)})
    end
    amount(FIRE,1)
    amount(FIRE,nil)
elseif mode == "mid_get" then
    intercept.afterGet=function() change("启用特效减弱",false) end
    amount(FIRE,1)
    change("启用特效减弱",true)
    amount(FIRE,0.35)
elseif mode == "mid_list" or mode=="new_sound" then
    change("处理模式",4)
    local item=layer(FIRE)
    intercept.GetRange=function()
        if mode=="mid_list" then change("启用特效减弱",false)
        else item.fields.StopTriggerId=34 end
    end
    local sizes,_,audio=play(FIRE,{layers={item}})
    assert(#sizes==1,"late list replacement discarded a required layer")
    if mode=="new_sound" then
        assert(audio[1][2]==34 and sizes[1]==0)
    else assert(sizes[1]==1) end
elseif mode == "late_param" or mode == "late_request" then
    intercept.afterGet=function(request)
        if mode=="late_param" then request.fields.override=param(2)
        else request.fields.Data=layer("PL_SLASH_ICE") end
    end
    amount(FIRE,mode=="late_param" and 2 or 1)
    amount(FIRE,0.35)
elseif mode == "layer_cost" then
    for _,n in ipairs({1,4,8}) do
        local layers={}
        for i=1,n do layers[i]=layer(FIRE,false,nil,nil,1.5) end
        local before=invocations
        mark(hitInfo(),function()
            local sizes=play(FIRE,{layers=layers})
            assert(#sizes==n)
            for _,v in ipairs(sizes) do assert(math.abs(v-0.525)<0.00001) end
        end)
        local calls=invocations-before
        print(("layers=%d calls=%d"):format(n,calls))
        assert(calls<=32+10*n,"full player lookup repeated per layer")
        elapsed()
    end
elseif mode=="layer_handoff" then
    local newWeapon=component("app.Weapon")
    for _,swap in ipairs({
        {control.fields,"_PlayerInfo",nil},
        {playerInfo.fields,"_IsRequestedDestroy",true},
        {playerInfo.fields,"get_CharacterValid",false},
        {playerInfo.fields,"get_Object",foreign},
        {playerInfo.fields,"get_Character",nil},
        {hctx.fields,"_IsUserControl",false},
        {status.fields,"get_IsNpc",true},
        {builder.fields,"_Weapon",newWeapon},
        {builder.fields,"_SubWeapon",newWeapon},
        {weapon,"invalid",true},
        {weapon.fields,"go",foreign},
        {creation.fields,"_WpID",2003},
        {fm.fields,"get_CurrentStage",3},
    }) do
        local obj,key,value=table.unpack(swap)
        local old=obj[key]
        local n=0
        local sizes=play(FIRE,{layers={layer(FIRE),layer(FIRE)},beforePost=function()
            n=n+1
            if n==2 then obj[key]=value end
        end})
        assert(#sizes==2 and sizes[1]==0.35 and sizes[2]==1,"changed layer owner "..key)
        obj[key]=old
        elapsed()
    end
elseif mode == "fresh_attack" then
    amount(FIRE,0.35)
    creation.fields._WpID=501
    fm.fields.get_CurrentStage=6
    mark(hitInfo("ICE"),function() amount("PL_BLOW_ICE",0.35) end)
    creation.fields._WpID=502
    amount(FIRE,0.35)
elseif mode == "same_frame" then
    amount(FIRE,1,{beforePost=function() hctx.fields._IsUserControl=false end})
    hctx.fields._IsUserControl=true
    elapsed()
    amount(FIRE,1,{inside=function() creation.fields._WpID=333 end})
    elapsed()
    amount(FIRE,0.35)
elseif mode == "stale_stack" then
    amount(FIRE,1,{beforePost=function()
        callbacks.reset()
    end})
    assert(storage==nil and writes==0)
elseif mode == "boundary" then
    change("处理模式",2)
    now=0.821
    amount(FIRE,1)
    now=1.000
    amount(FIRE,nil)
    now=1.001
    amount(FIRE,1)
    now=-0.001
    amount(FIRE,1)
    amount(FIRE,1)
elseif mode == "age" then
    change("处理模式", 2)
    amount(FIRE, 1) amount(FIRE, nil)
    elapsed(0.01)
    creation.fields._WpID = 222
    amount(FIRE, 1)
    elapsed(0.01)
    fm.fields.get_CurrentStage = 6
    amount(FIRE, 1)
    elapsed(5) amount(FIRE, 1)
elseif mode == "sub" then
    change("处理模式", 3)
    local main, sub = layer(FIRE), layer(FIRE,true)
    local withSound = layer(FIRE,true,12,30)
    local values, _, triggers, instances = play(FIRE,{layers={main, sub, withSound}})
    assert(#values == 2 and instances[1] == main and instances[2] == withSound)
    assert(values[1] == 1 and values[2] == 0 and triggers[2][1] == 12 and triggers[2][2] == 30)
    amount("PL_WP08_DISCHARGE_ELEM_FIRE", 1)
elseif mode == "mixed" then
    change("处理模式", 4)
    local physical = layer("PL_SLASH_CRITICAL")
    local snd = layer(FIRE, false, 909)
    local stopOnly = layer(FIRE, true, nil, 811)
    local values, _, triggers, items = play(FIRE, {layers={layer(FIRE),snd,physical,stopOnly}})
    assert(#values == 3 and values[1] == 0 and values[2] == 1 and values[3] == 0)
    assert(items[2] == physical and triggers[1][1] == 909 and triggers[3][2] == 811)
elseif mode == "particles" then
    change("处理模式", 4)
    amount(FIRE, nil)
    amount("PL_WP08_DISCHARGE_HIT_ELEM_FIRE", nil)
    amount("PL_WP08_DISCHARGE_ELEM_FIRE", 1)
    amount("PL_WP08_AWAKE_ELEM_FIRE", 1)
    amount("PL_BLOW_NON_ATTR", 1)
elseif mode == "common" then
    amount("PL_WP08_DISCHARGE_ELEM_WATER", 0.35)
    amount("PL_WP08_DISCHARGE_HIT_ELEM_FIRE", 0.35)
    amount("PL_WP08_DISCHARGE_ELEM_ELEC", 0.35)
    change("雷##" .. NAME .. "ELEC", false)
    amount("PL_WP08_DISCHARGE_ELEM_ELEC", 1)
    amount("PL_WP08_DISCHARGE_ELEM_ICE", 0.35)
elseif mode == "charge" then
    amount("PL_WP08_COMPRESS_CHARGE_ELEM_FIRE", 1, {loop=true})
    change("单独减弱蓄力光效", true)
    amount("PL_WP08_COMPRESS_CHARGE_ELEM_FIRE", 0.4, {loop=true})
    amount("PL_WP08_AWAKE_ELEM_FIRE", 1, {loop=true})
    change("蓄力尺寸", 24)
    for wp,name in pairs({[0]="PL_WP00_CHARGE_2",[4]="PL_WP04_CHARGE_LV1",[10]="PL_WP10_CHARGE_KEEP",[11]="PL_WP11_CHARGE_LV3"}) do
        builder.fields._EquippedWeaponType = wp
        elapsed()
        amount(name,0.24,{loop=true})
    end
elseif mode == "enchant" then
    change("单独减弱附魔光效", true)
    change("附魔尺寸", 26)
    amount("PL_WP08_AWAKE_ELEM_WATER",0.26,{loop=true})
    amount("PL_WP08_COMPRESS_CHARGE_ELEM_FIRE",1,{loop=true})
    builder.fields._EquippedWeaponType = 9
    elapsed()
    amount("PL_WP09_SWORD_ENHANCED_ICE",0.26,{loop=true})
    change("冰##" .. NAME .. "ICE",false)
    amount("PL_WP09_SWORD_ENHANCED_ICE",1,{loop=true})
elseif mode == "phials" then
    change("单独减弱附魔光效",true)
    change("单独减弱蓄力光效",true)
    amount("PL_WP08_DISCHARGE_POWER",1)
    amount("PL_WP08_DISCHARGE_HIT_STAMINA",1)
    amount("PL_WP08_COMPRESS_CHARGE_POWER",1)
    amount("PL_WP08_AWAKE_POWER",1)
    builder.fields._EquippedWeaponType = 11
    elapsed()
    amount("PL_WP11_BOTTLE_CLOSE",1)
    amount("PL_WP11_BOTTLE_POISON",1)
    change("异常状态",true)
    amount("PL_WP11_BOTTLE_POISON",0.35)
elseif mode == "untracked" then
    local label = "PL_WP08_AWAKE_ELEM_FIRE"
    local existing = container({layer(label,false,nil,nil,2.5)},true)
    change("单独减弱附魔光效",true)
    play(label,{loop=true,reuse=existing})
    change("附魔尺寸",38)
    callbacks.reset()
    assert(touches == 0 and not existing.liveScale)
elseif mode == "restore" or mode == "swap" then
    local label = "PL_WP08_AWAKE_ELEM_FIRE"
    change("单独减弱附魔光效", true)
    local c = amount(label,0.7,{loop=true,layers={layer(label,false,nil,nil,2)}})
    change("附魔尺寸",25)
    assert(c.liveScale == 0.5)
    if mode == "swap" then
        builder.fields._EquippedWeaponType = 9
        for _ = 1,12 do elapsed() end
        assert(c.liveScale == 2)
    else
        play(label, {loop=true,reuse=c})
        assert(c.liveScale == 0.5)
        change("启用特效减弱",false)
        assert(c.liveScale == 2)
        change("启用特效减弱",true)
        local fresh = amount(label,0.25,{loop=true})
        callbacks.reset()
        assert(fresh.liveScale == 1)
    end
elseif mode=="loop_shared" then
    local label="PL_WP08_AWAKE_ELEM_FIRE"
    change("单独减弱附魔光效",true)
    local c=amount(label,0.35,{loop=true})
    table.insert(c.fields.getEPVDataElement.items,layer("PL_WP08_DISCHARGE_ELEM_WATER"))
    change("启用特效减弱",false)
    local calls=invocations
    for _=1,48 do elapsed() end
    assert(touches==0 and invocations==calls,"kept retrying an unsafe whole-container restoration")
elseif mode=="loop_capacity" then
    local label="PL_WP08_AWAKE_ELEM_FIRE"
    change("单独减弱附魔光效",true)
    local instances={}
    for i=1,17 do
        local ratios,c=play(label,{loop=true})
        assert(c and #ratios==1 and (i>16 or ratios[1]==0.35))
        instances[i]={ratio=ratios[1],obj=c}
    end
    callbacks.ui()
    local capacityNote=table.concat(uiLines):find("16/16",1,true)
    change("启用特效减弱",false)
    for _,it in ipairs(instances) do
        assert((it.obj.liveScale or it.ratio)==1,"orphaned a reduced loop at capacity")
    end
    assert(capacityNote,"missing capacity indicator")
    change("启用特效减弱",true)
    instances[1].obj.fields.get_isFinished=true
    local nextLoop=amount(label,0.35,{loop=true})
    change("启用特效减弱",false)
    assert(nextLoop.liveScale==1)
elseif mode == "dead_container" then
    local dead=container({layer(FIRE)},false)
    dead.fields.get_isDisposing=true
    amount(FIRE,0.35,{container=dead})
    change("写入诊断日志##"..NAME,true)
    expect("code=no_instance")
    change("处理模式",2)
    amount(FIRE,1,{container=dead})
    amount(FIRE,1)
    amount(FIRE,nil)
elseif mode == "loop_disable" or mode == "loop_resize" then
    local label="PL_WP08_AWAKE_ELEM_FIRE"
    change("单独减弱附魔光效",true)
    local c=amount(label,0.7,{loop=true,layers={layer(label,false,nil,nil,2)},afterLayers=function()
        if mode=="loop_disable" then change("启用特效减弱",false)
        else change("附魔尺寸",25) end
    end})
    assert(c.liveScale==(mode=="loop_disable" and 2 or 0.5),"a late toggle left a looping effect at the old size")
    if mode=="loop_disable" then change("启用特效减弱",true) end
    change("附魔尺寸",60)
    assert(c.liveScale==1.2)
    callbacks.reset()
    assert(c.liveScale==2)
elseif mode=="loop_rebind" or mode=="loop_idle" or mode=="loop_serial" then
    local label="PL_WP08_AWAKE_ELEM_FIRE"
    change("单独减弱附魔光效",true)
    local c=amount(label,0.35,{loop=true})
    if mode=="loop_rebind" then
        builder.fields._Weapon=component("app.Weapon")
        for _=1,12 do elapsed() end
        assert(c.liveScale==1,"old weapon instance still reduced")
        change("附魔尺寸",25)
        assert(c.liveScale==1,"old weapon responded to a new equipment setting")
    elseif mode=="loop_idle" then
        change("启用特效减弱",false)
        assert(c.liveScale==1)
        local start=invocations
        for _=1,240 do elapsed() end
        assert(invocations==start,"polled restored loops while disabled")
        change("启用特效减弱",true)
        assert(c.liveScale==0.35)
    else
        intercept.getEPVDataElement=function() c.fields.getSerialNo=50000 end
        change("附魔尺寸",20)
        assert(touches==0,"resized a recycled object")
    end
elseif mode == "toggle_loop" then
    local label = "PL_WP08_AWAKE_ELEM_FIRE"
    change("单独减弱附魔光效",true)
    local c=amount(label,0.7,{loop=true,layers={layer(label,false,nil,nil,2)}})
    change("附魔尺寸",100)
    assert(c.liveScale == 2)
    change("附魔尺寸",25)
    assert(c.liveScale == 0.5,"100% lost the baseline")
    change("启用特效减弱",false)
    assert(c.liveScale == 2)
    change("启用特效减弱",true)
    assert(c.liveScale == 0.5,"master toggle lost the baseline")
    change("火##" .. NAME .. "FIRE",false)
    assert(c.liveScale == 2)
    c.fields.getSerialNo=7000
    change("火##" .. NAME .. "FIRE",true)
    assert(c.liveScale == 2)
elseif mode == "ignored_attach" then
    change("单独减弱附魔光效",true)
    amount("PL_WP08_AWAKE_ELEM_FIRE",1,{loop=true})
    change("写入诊断日志##"..NAME,true)
    expect("state=observed code=apply")
    change("附魔尺寸",42)
    assert(touches==0,"silently ignored attachment counted as a changed loop")
elseif mode == "early_player" then
    pm.fields._PlayerList=nil
    amount(FIRE,1)
    elapsed()
    pm.fields._PlayerList=players
    players.n=0
    amount(FIRE,1)
    elapsed()
    players.n=1
    control.fields._PlayerInfo=nil
    amount(FIRE,1)
    assert(masterCalls==0,"unsafe master lookup while scene was incomplete")
    control.fields._PlayerInfo=object("app.cPlayerManageInfo")
    elapsed()
    amount(FIRE,1)
    control.fields._PlayerInfo=playerInfo
    elapsed()
    amount(FIRE,0.35)
elseif mode == "early_context" then
    contextMissing=true
    amount(FIRE,1)
    elapsed()
    contextMissing=false
    hctx.fields["<CreateInfo>k__BackingField"]=nil
    amount(FIRE,1)
    elapsed()
    hctx.fields["<CreateInfo>k__BackingField"]=creation
    amount(FIRE,0.35)
elseif mode == "early_weapon" then
    components.fields.Prepare=nil
    amount(FIRE,1)
    elapsed()
    components.fields.Prepare=prep
    prep.fields["<WeaponBuilder>k__BackingField"]=nil
    amount(FIRE,1)
    elapsed()
    prep.fields["<WeaponBuilder>k__BackingField"]=builder
    amount(FIRE,0.35)
elseif mode == "value_fields" then
    change(captureLabel,true)
    amount(FIRE,0.35)
    elapsed()
    expect("wp=SLASH_AXE/200")
    assert(traceCount()==1)
elseif mode == "manager_field" or mode == "no_manager_getter" then
    change(captureLabel,true)
    amount(FIRE,0.35)
    elapsed()
    assert(traceCount()==1)
elseif mode == "manager_type" then
    singleton[pm.kind.name]=fm
    amount(FIRE,1)
    assert(masterCalls==0)
elseif mode == "cross_move" then
    amount(FIRE,0.35,{inside=function()
        elapsed()
        mark(hitInfo("FIRE",true),function() amount(FIRE,1) end)
    end})
elseif mode == "common_owner" then
    local n="PL_WP08_DISCHARGE_ELEM_FIRE"
    amount(n,1,{owner=foreign})
    amount(n,1,{owner=foreign,loop=true})
    amount(n,0.35,{owner=hunter.fields.go})
    amount(n,0.35,{owner=weapon.fields.go,loop=true})
elseif mode == "target_parent" then
    local n="PL_WP08_DISCHARGE_ELEM_FIRE"
    amount(n,0.35,{go=foreign,owner=hunter.fields.go})
    amount(n,0.35,{go=foreign,owner=hunter.fields.go,loop=true})
    amount(n,1,{go=foreign,owner=hunter.fields.go,expert=component(COMMON)})
    amount(n,1,{go=foreign})
elseif mode == "foreign_iterator" then
    amount(FIRE,1,{iterExpert=component(HIT)})
    local n="PL_WP08_DISCHARGE_ELEM_FIRE"
    amount(n,1,{iterOwner=foreign})
    change("处理模式",4)
    amount(FIRE,1,{iterExpert=component(HIT)})
    assert(writes==0)
elseif mode == "nested_iterator" then
    amount(FIRE,0.35,{inside=function()
        local elem=layer(FIRE)
        local request=object(PARAM .. "Info",{Data=elem})
        local it=object(HI,{["<>4__this"]=component(HIT),["<>2__current"]=request,["<>1__state"]=1})
        fire(HI,"MoveNext",{123,it.addr},function() return 1 end)
        assert(not request.fields.override,"another iterator inherited a matching effect ID")
    end})
elseif mode == "cross_post" then
    amount(FIRE,0.35,{beforePost=function() elapsed() end})
elseif mode == "cross_shot" then
    local h=hitInfo()
    local shot=object("via.GameObject")
    h.fields.get_AttackObj=shot
    mark(h,function() elapsed() amount(FIRE,0.35,{go=shot}) end)
    amount(FIRE,1,{go=shot})
elseif mode == "cross_foreign" then
    mark(hitInfo("FIRE",true),function()
        elapsed()
        amount(FIRE,1)
        elapsed()
        amount(FIRE,1)
    end)
    amount(FIRE,0.35)
elseif mode == "cross_swap" then
    amount(FIRE,1,{inside=function() creation.fields._WpID=999 elapsed() end})
    amount(FIRE,1,{beforePost=function() fm.fields.get_CurrentStage=6 elapsed() end})
    amount(FIRE,1,{inside=function() builder.fields._SubWeapon=component("app.Weapon") elapsed() end})
    assert(writes==0)
elseif mode == "cross_old" then
    amount(FIRE,1,{inside=function() elapsed() elapsed() end})
    amount(FIRE,1,{inside=function() elapsed() end,beforePost=function() elapsed() end})
    assert(writes==0)
elseif mode == "no_container" then
    amount(FIRE,0.35,{noReturn=true})
    change("写入诊断日志##"..NAME,true)
    expect("state=observed code=no_instance")
    expect("reduced=0")
    expect("unconfirmed=1")
    change("处理模式",4)
    amount(FIRE,nil)
    change("写入诊断日志##"..NAME,true)
    expect("state=observed code=reduced")
    expect("omitted=1")
elseif mode == "diagnostics" then
    local function check(code)
        change("写入诊断日志##"..NAME,true)
        assert(logs[#logs]:find("CHECK v=0.1.3 state="..code,1,true),logs[#logs])
    end
    expect("BOOT v=0.1.3 state=queued hooks=10")
    check("queued code=waiting")
    amount(FIRE,1,{go=foreign})
    check("observed code=source")
    play(FIRE,{reuse=container({},false)})
    check("observed code=iterator")
    amount(FIRE,1,{layers={layer("PL_SLASH_CRITICAL")}})
    check("observed code=target")
    amount(FIRE,0.35)
    check("observed code=reduced")
    expect("reduced=1")
    change("攻击与命中尺寸",100)
    check("idle code=idle")
    change("启用特效减弱",false)
    check("off code=off")
    change("恢复推荐设置##"..NAME,true)
    check("queued code=waiting")
    assert(not has("TRACE #") and lookups==initial)
elseif mode == "owner_error" then
    mark(hitInfo(),function() amount(FIRE,1) end)
    assert(writes==0)
elseif mode == "source_conflict" then
    local other=hitInfo()
    other.fields.getActualAttackOwner=foreign
    mark(other,function() amount(FIRE,1) end)
    local uncertain=hitInfo("FIRE",true)
    uncertain.fields.getActualAttackOwner=nil
    uncertain.fields.get_AttackObj=weapon.fields.go
    mark(uncertain,function() amount(FIRE,1) end)
    assert(writes==0)
elseif mode == "stale_request" then
    amount(FIRE,1,{inside=function()
        change("启用特效减弱",false)
        change("启用特效减弱",true)
    end})
    amount(FIRE,1,{inside=function() change("火##" .. NAME .. "FIRE",false) end})
    assert(writes==0)
    change("火##" .. NAME .. "FIRE",true)
    amount(FIRE,0.35)
elseif mode == "idle" then
    local function passthrough()
        local start=invocations
        for _=1,120 do
            elapsed()
            mark(hitInfo(),function() amount(FIRE,1) end)
        end
        assert(invocations==start and writes==0,"disabled path still invoked the managed SDK")
    end
    change("攻击与命中尺寸",100)
    passthrough()
    change("处理模式",2)
    change("节流间隔",0)
    passthrough()
    change("处理模式",4)
    for key,zh in pairs({FIRE="火", WATER="水", ICE="冰", ELEC="雷", DRAGON="龙"}) do
        change(zh.."##"..NAME..key,false)
    end
    passthrough()
    change(captureLabel,true)
    amount(FIRE,1)
    elapsed()
    assert(traceCount()==1)
elseif mode == "lost_expert_post" then
    amount(FIRE,0.35,{afterLayers=function() loseStorage=true end})
    local req=object(PARAM .. "Info",{Data=layer(FIRE)})
    local it=object(HI,{["<>1__state"]=1,["<>2__current"]=req,["<>4__this"]=hitExpert})
    fire(HI,"MoveNext",{123,it.addr},function() return 1 end)
    assert(req.fields.override==nil,"abandoned playback changed a later unrelated iterator")
    amount(FIRE,0.35)
elseif mode == "lost_hit_post" then
    mark(hitInfo("FIRE",true),function() loseStorage=true end)
    elapsed()
    amount(FIRE,0.35)
elseif mode == "orphan_iterator" then
    local start=storageCalls
    for i=1,1500 do
        fire(HI,"MoveNext",{123,0},function() return 1 end)
        fire(CI,"MoveNext",{123,0},function() return 1 end)
    end
    assert(storageCalls==start and writes==0,"unrelated iterators entered Lua processing")
    amount(FIRE,0.35)
elseif mode == "nonlocal" then
    amount(FIRE,1,{go=foreign})
    mark(hitInfo("FIRE",true),function() amount(FIRE,1) end)
    local npc=hitInfo()
    npc.fields.get_AttackData.fields._IsNPC=true
    mark(npc,function() amount(FIRE,1) end)
    amount("PL_WP08_DISCHARGE_ELEM_FIRE",1,{go=foreign,expert=component(COMMON)})
    amount("PL_WP08_DISCHARGE_ELEM_FIRE",1,{go=foreign,expert=localCommon})
elseif mode == "root" then
    local root = object("via.GameObject")
    playerInfo.fields.get_Object = root
    amount(FIRE,0.35,{go=root})
    amount(FIRE,0.35,{go=hunter.fields.go})
    amount(FIRE,1,{go=foreign})
elseif mode == "blocked" then
    hctx.fields._IsUserControl=false
    amount(FIRE,1)
    elapsed()
    hctx.fields._IsUserControl=true
    status.fields.get_IsNpc=true
    amount(FIRE,1)
    elapsed()
    status.fields.get_IsNpc=false
    playerInfo.fields._IsRequestedDestroy=true
    amount(FIRE,1)
    assert(writes==0)
elseif mode == "wrong_wp" then
    amount("PL_WP09_SWORD_ENHANCED_ICE",1)
    mark(hitInfo("ELEC"),function() amount("PL_SLASH_ICE",1) end)
elseif mode == "projectile" then
    local h=hitInfo("WATER")
    local shot=object("via.GameObject")
    h.fields.get_AttackOwner=shot
    h.fields.get_AttackObj=shot
    h.fields.getActualAttackOwner=hunter.fields.go
    h.fields.get_AttackData.fields._IsReserveShellHit=true
    fire("app.mcShellPlWp11Arrow","callHitMarkEffect",{123,1,h.addr},function()
        amount("PL_ARROW_WATER",0.35,{go=shot})
        return 0
    end)
    amount("PL_ARROW_WATER",1,{go=shot})
elseif mode == "nested" then
    mark(hitInfo(),function()
        amount(FIRE,0.35,{inside=function()
            mark(hitInfo("FIRE",true),function() amount(FIRE,1) end)
            amount("PL_SLASH_ICE",1)
        end})
        amount(FIRE,0.35)
    end)
elseif mode == "threads" then
    mark(hitInfo("FIRE",true), function()
        amount(FIRE,1)
        tid=2
        amount(FIRE,0.35)
        mark(hitInfo("ICE"),function() amount("PL_SHOT_ICE",0.35) end)
        tid=1
        amount(FIRE,1)
    end)
elseif mode == "disabled" then
    change("启用特效减弱",false)
    local cost=invocations
    for _=1,50 do mark(hitInfo(),function() amount(FIRE,1) end) end
    assert(invocations==cost and lookups==initial and writes==0)
elseif mode == "capture" then
    change(captureLabel,true)
    mark(hitInfo(),function() amount(FIRE,0.35) end)
    local c=container({},false)
    standard(81,26,c)
    standard(82,15,container({},false),{wrapped=true})
    elapsed()
    expect("src=mark wp=SLASH_AXE/200 attr=FIRE act=3.33/5.55 hit=956")
    expect("effect=16842759 element=7 container=-")
    expect("effect=26 element=26 container=81 dataIndex=2")
    expect("effect=15 element=15 container=82")
    assert(traceCount()==3,table.concat(logs,"\n"))
elseif mode == "registry" then
    change(captureLabel,true)
    local function entry(obj,c,e)
        local id=object(VI.."EffectID", {ContainerID=c,ElementID=e,DataContainerIndex=5,
            IsContainerIDOnly=false,IsDataContainerIndexOnly=false,IsElementIDOnly=false})
        return object(OEM.."Base.CreatedEffectData",{id=id,list=listOf(MADE,{obj})})
    end
    local c=container({},false)
    oem.fields.CreatedEffectDataList=listOf(OEM.."Base.CreatedEffectData",{entry(c,12345,678)})
    standard(-1,678,c,{onlyE=true})
    elapsed()
    expect("element=678 container=12345 dataIndex=5")
    local mixed=container({},false)
    oem.fields.CreatedEffectDataList=listOf(OEM.."Base.CreatedEffectData",{entry(mixed,123,23),entry(mixed,456,23)})
    standard(-1,23,mixed,{onlyE=true})
    elapsed()
    expect("element=23 container=-")
    local same=container({},false)
    oem.fields.CreatedEffectDataList=nil
    play(FIRE,{container=same})
    standard(20,765,same)
    elapsed()
    expect("effect=16842759 element=765 container=20")
    assert(traceCount()==3)
elseif mode == "unrelated" then
    change(captureLabel,true)
    standard(33,98,container({},false),{manager=component(OEM)})
    amount(FIRE,1,{go=foreign})
    elapsed()
    assert(traceCount()==0)
elseif mode == "conflict" then
    change(captureLabel,true)
    local c=container({},false)
    standard(21,1,c,{onlyC=true})
    standard(21,2,c)
    elapsed()
    expect("effect=2 element=2 container=21 dataIndex=2")
    standard(30,3,c)
    standard(31,3,c)
    elapsed()
    expect("effect=- element=- container=-")
    assert(traceCount()==2)
elseif mode == "stop_log" then
    change(captureLabel,true)
    for i=1,6 do standard(888,987,container({},false)) end
    elapsed()
    assert(traceCount()==3)
    uiLines = {}
    callbacks.ui()
    local ui = table.concat(uiLines,"\n")
    assert(ui:find("已收到训练场事件") and ui:find("Effect 987  Container 888"))
    assert(ui:find("动作 3.33/5.55") and not ui:find("#1 "))
    change(captureLabel,false)
    assert(traceCount()==6)
    local before = invocations
    for i=1,80 do standard(42,6,container({},false)) end
    assert(invocations == before)
    elapsed()
    assert(traceCount() == 6)
elseif mode == "training" then
    fm.fields.get_CurrentStage=0
    change(captureLabel,true)
    amount(FIRE,0.35)
    standard(12,34,container({},false))
    elapsed()
    assert(traceCount()==0)
    fm.fields.get_CurrentStage=15
    amount(FIRE,0.35)
    elapsed()
    assert(traceCount()==1)
    fm.fields.get_CurrentStage=1
    amount(FIRE,0.35)
    elapsed()
    assert(traceCount()==1)
elseif mode == "limit" then
    change(captureLabel,true)
    for _=1,130 do amount(FIRE,0.35) end
    for _=1,50 do elapsed() end
    assert(traceCount()==120,traceCount())
    change(captureLabel,true)
    amount(FIRE,0.35)
    elapsed()
    assert(traceCount()==121)
elseif mode == "trace_result" then
    change(captureLabel,true)
    change("处理模式",4)
    play(FIRE,{layers={layer(FIRE),layer(FIRE,true,77)}})
    change("处理模式",1)
    amount(FIRE,0.35)
    elapsed()
    expect("omit=1 scale=0")
    uiLines={}
    callbacks.ui()
    local text=table.concat(uiLines)
    assert(text:find("省略 1 层",1,true) and text:find("缩放至 35%",1,true))
elseif mode == "trace_attribution" then
    change(captureLabel,true)
    local c=container({},false)
    standard(91,14,c)
    local h=hitInfo("WATER")
    h.fields.get_AttackData.fields._IsReserveShellHit=true
    h.fields.get_AttackData.fields._WeaponType=11
    mark(h,function() play("PL_ARROW_WATER",{container=c}) end)
    elapsed()
    expect("wp=BOW/-1 attr=WATER")
    expect("element=14 container=91")
    standard(21,1,c,{index=2})
    standard(21,1,c,{index=4})
    elapsed()
    expect("effect=- element=- container=- dataIndex=-")
    assert(traceCount()==2)
elseif mode == "last_merge" then
    change(captureLabel,true)
    for i=1,119 do standard(44,i,container({},false)) end
    local same=container({},false)
    standard(91,14,same)
    play(FIRE,{container=same})
    for _=1,45 do elapsed() end
    assert(traceCount()==120)
    expect("effect=16842759 element=14 container=91")
    callbacks.ui()
    assert(table.concat(uiLines):find("已达上限"))
elseif mode == "trace_reset" then
    change(captureLabel,true)
    amount(FIRE,0.35,{inside=function()
        change(captureLabel,false)
        change(captureLabel,true)
    end})
    elapsed()
    assert(traceCount()==0,"previous capture leaked")
    standard(12,123,container({},false))
    elapsed()
    assert(traceCount()==1)
    change("清除记录##"..NAME,true)
    uiLines={}
    callbacks.ui()
    assert(table.concat(uiLines):find("等待训练场事件"))
elseif mode == "controls" then
    change("启用特效减弱",false)
    change(captureLabel,true)
    amount(FIRE,1)
    elapsed()
    assert(traceCount()==1 and writes==0)
    change(captureLabel,false)
    amount(FIRE,1)
    elapsed()
    assert(traceCount()==1 and writes==0)
elseif mode == "stale" then
    hunter.dead=true
    amount(FIRE,1)
    hunter.dead=false
    elapsed()
    amount(FIRE,0.35)
    change("单独减弱附魔光效",true)
    local c=amount("PL_WP08_AWAKE_ELEM_FIRE",0.35,{loop=true})
    c.fields.getSerialNo=7000
    change("附魔尺寸",75)
    assert(touches==0)
elseif mode == "no_master" then
    singleton[pm.kind.name]=nil
    amount(FIRE,1)
    elapsed()
    singleton[pm.kind.name]=pm
    amount(FIRE,0.35)
elseif mode == "copy_fail" then
    change("处理模式",4)
    amount(FIRE,0)
elseif mode == "getter" or mode == "no_storage" or mode == "no_context" or mode == "setter_fail" then
    amount(FIRE,1)
    assert(writes==0)
elseif mode == "settings" then
    amount(FIRE,1)
    amount("PL_SLASH_ICE",0.47)
    change("攻击与命中尺寸",22)
    for _=1,22 do elapsed() end
    assert(written==1 and settings.scale==22 and settings.FIRE==false and settings.charge==true)
elseif mode == "malformed" then
    amount(FIRE,1)
    change("启用特效减弱",false)
    callbacks.save()
    assert(settings.interval==0 and settings.mode==1 and settings.scale==100 and settings.chargeScale==40)
    assert(settings.FIRE==true and settings.ICE==true)
elseif mode == "save_error" then
    failSave=true
    change("攻击与命中尺寸",21)
    for _=1,600 do elapsed() end
    assert(written==1,"failed write retried "..written.." times")
    uiLines={}
    callbacks.ui()
    assert(table.concat(uiLines):find("写入失败"))
    failSave=false
    change("重试保存##"..NAME,true)
    uiLines={}
    callbacks.ui()
    assert(written==2 and settings.scale==21 and not table.concat(uiLines):find("写入失败"))
elseif mode == "unreadable" or mode=="wrong_switch" or mode=="future_config" or mode=="array_config" then
    amount(FIRE,1)
    callbacks.save()
    assert(written==0)
    change("启用特效减弱",true)
    change("攻击与命中尺寸",42)
    amount(FIRE,0.42)
    change("恢复推荐设置##"..NAME,true)
    for _=1,35 do elapsed() end
    callbacks.save()
    callbacks.reset()
    assert(written==0 and table.concat(uiLines):find("保留原文件"))
elseif mode == "reload" then
    change("攻击与命中尺寸",27)
    dofile(file)
    callbacks.reset()
    assert(settings.scale==27)
    clear()
    dofile(file)
    amount(FIRE,0.27)
    callbacks.reset()
elseif mode == "font" then
    callbacks.ui()
    assert(fontDepth==0)
    amount(FIRE,0.35)
else
    error("unknown test "..mode)
end
matches()
print("PASS "..mode.." writes="..writes.." lookups="..lookups)
