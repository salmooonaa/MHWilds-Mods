-- Real TDB declarations from Python, simulated objects. No game or network access.
local script, mode = arg[1], arg[2]
local types, singleton, hooks, messages, storage = {}, {}, {}, {}, {}
local onFrame, onReset, onUi
local invalidReads, lookups, hookCount, getterCalls = 0, 0, 0, 0
local function td(name)
    if not types[name] then
        local t = {name=name, methods={}, fields={}, visible={}}
        function t:get_full_name() return self.name end
        function t:get_parent_type() return self.parent end
        function t:get_method(proto) return self.methods[proto] end
        function t:get_field(key) return self.fields[key] end
        function t:get_methods() return self.visible end
        function t:is_a(other) return self == other or (self.parent and self.parent:is_a(other)) or false end
        types[name] = t
    end
    return types[name]
end

for line in io.lines() do
    local cols = {}
    for token in (line:gsub("\r$", "") .. "\t"):gmatch("([^\t]*)\t") do
        cols[#cols+1] = token
    end
    local t, name = td(cols[2]), cols[3]
    if cols[1] == "T" then
        if name ~= "" then t.parent = td(name) end
    elseif cols[1] == "F" then
        local f = {value=tonumber(cols[7])}
        function f:get_name() return name end
        function f:get_type() return td(cols[4]) end
        function f:get_declaring_type() return t end
        function f:is_static() return cols[5]=="1" end
        function f:is_literal() return cols[6]=="1" end
        function f:get_data(obj)
            if self:is_static() then return self.value end
            assert(obj and obj.kind:is_a(t))
            if mode=="throw" and name=="Basic" then error("read failure") end
            return obj.fields[name]
        end
        t.fields[name]=f
    elseif cols[1] == "M" then
        local proto=cols[4]
        local m = {addr=tonumber(cols[7],16), params={}, byref=cols[8]=="1"}
        for param in proto:match("%((.*)%)$"):gmatch("[^, ]+") do
            m.params[#m.params+1]=td(param)
        end
        function m:get_name() return name end
        function m:get_function() return self.addr end
        function m:get_declaring_type() return t end
        function m:get_return_type() return td(cols[5]) end
        function m:is_static() return cols[6]=="1" end
        function m:get_num_params() return #self.params end
        function m:get_param_types() return self.params end
        function m:call(obj)
            getterCalls = getterCalls + 1
            if name=="get_Instance" and self:is_static() and not obj then return singleton[cols[5]] end
            assert(name=="get_MaxHealth" or name=="get_Health", "unexpected call " .. name)
            return obj.fields[name:sub(4)].fields.testValue
        end
        if mode=="signature" and name=="getDifficultyRateRandom" then m.params[1]=td("System.Object") end
        t.methods[proto]=m
        if m.addr~=0 and not (mode=="stub" and name=="setupNetSyncRandomValue") then
            t.visible[#t.visible+1]=m
            if mode=="alias" and name=="setupNetSyncRandomValue" then t.visible[#t.visible+1]=m end
        end
    end
end
if mode=="enum" then td("app.EnemyDef.DIFFICULTY_RANDOM_TYPE").fields.HEALTH.value=2 end
if mode=="field" then td("app.cEnemyContextHolder").fields._Em=nil end

local function has(fragment)
    for _, s in ipairs(messages) do if s:find(fragment, 1, true) then return true end end
    return false
end
local function expect(fragment)
    assert(has(fragment), fragment .. " NOT FOUND\n" .. table.concat(messages, "\n"))
end
log={info=function(s) messages[#messages+1]=s end}
reframework={
    get_game_name=function() return mode=="game" and "other" or "mhwilds" end,
    get_commit_hash=function() return "f9bd6498" end,
}
re={
    on_frame=function(f) onFrame=f end,
    on_script_reset=function(f) onReset=f end,
    on_draw_ui=function(f) onUi=f end,
}
if mode=="callback" then re.on_frame=nil end
imgui={collapsing_header=function() return true end, text=function() end, button=function() return true end}
thread={
    get_id=function() return 22 end,
    get_hook_storage=function()
        if mode=="no_storage" then error("storage missing") end
        return storage[#storage]
    end,
}
sdk={
    get_tdb_version=function() return mode=="tdb" and 1 or 81 end,
    find_type_definition=function(name) lookups=lookups+1 return types[name] end,
    get_thread_context=function() return mode=="thread" and 0 or 3 end,
    is_managed_object=function(obj) return type(obj)=="table" and obj.kind~=nil and not obj.invalid end,
    to_managed_object=function(obj) assert(obj.kind) return obj end,
    to_float=function(raw) return string.unpack("<f",string.pack("<I4",raw & 0xffffffff)) end,
    to_int64=function(raw) return raw end,
    hook=function(method, pre, post)
        if mode=="queue" and hookCount==2 then error("queue failure") end
        assert(not method.byref and method.addr~=0)
        hookCount=hookCount+1
        hooks[method:get_name()]={pre,post}
    end,
}

local function run(name,args,raw,inner)
    local copy={}
    for k,v in pairs(args) do copy[k]=v end
    storage[#storage+1]={}
    local h=assert(hooks[name],"missing " .. name)
    assert(h[1](args)==nil)
    for k,v in pairs(args) do assert(copy[k]==v) end
    for k,v in pairs(copy) do assert(args[k]==v) end
    if inner then inner() end
    assert(h[2](raw)==raw, "return bits changed")
    table.remove(storage)
end
local addr = 0
local function obj(name,fields)
    addr=addr+1
    local o={kind=assert(types[name], name), fields=fields or {}, addr=addr}
    function o:get_type_definition()
        if self.invalid then invalidReads=invalidReads+1 error("expired object") end
        return self.kind
    end
    function o:get_address() return self.addr end
    return o
end
local function array(name,entries)
    local a=obj(name.."[]",entries)
    function a:get_size() return #entries end
    function a:get_element(i)
        assert(i>=0 and i<#entries)
        return entries[i+1]
    end
    return a
end
local function flush()
    if onFrame then for _=1, 260 do onFrame() end end
end
local function test()
    dofile(script)
    expect("BOOT")
    if has("BLOCKED") then
        local reasons={game="game, TDB", tdb="game, TDB", callback="game, TDB",
            field="required metadata",enum="required metadata",signature="signature",stub="signature",alias="signature"}
        if mode=="queue" then
            expect("BLOCKED queue")
            assert(hookCount==2)
            run("getDifficultyRateRandom",{3,0,0},0)
            assert(not has("RATE#"))
        else
            assert(hookCount==0 and reasons[mode],table.concat(messages,"\n"))
            expect(reasons[mode])
        end
        return
    end
    assert(hookCount==7)
    expect("QUEUED queued=7/7 gaps=0")
    local n=lookups
    local base=obj("app.cEmModuleBasic",{EmID=18,UniqueIndex=37,LegendaryID=1,IsHardLegendary=false})
    local mapped=array("System.Int32",{obj("System.Int32",{m_value=-2}),obj("System.Int32",{m_value=1})})
    local em=obj("app.cEnemyContext",{Basic=base,DifficultyRandomArray=mapped,PlayerCountWhenApplyDifficulty=1,
        IsMainTarget=true,IsRequestRemoveContext=false})
    local health=obj("app.cHealthManager",{_MaxHealth=obj("via.rds.DahliaFloatBox",{testValue=4000}),
        _Health=obj("via.rds.DahliaFloatBox",{testValue=3980})})
    local hunter=obj("app.cCharacterContext",{["<HealthManager>k__BackingField"]=health})
    local holder=obj("app.cEnemyContextHolder",{_Em=em,_Chara=hunter,["<GameReady>k__BackingField"]=true,
        ["<IsDestroyed>k__BackingField"]=false})
    local sessionParam=obj("app.net_session_manager.SessionManager.cSessionParam",
        {_SessionState=6,_SelfMemberIndex=4,_HostMemberIndex=7})
    local session=obj("app.net_quest_session.cQuestSession",{_SessionType=2,SessionParam=sessionParam,
        _IsInitialized=true,_LeaveState=0,_CallEndQuest=false})
    local service=obj("app.Net_SessionService",{_QuestSession=session})
    singleton["app.NetworkManager"]=obj("app.NetworkManager",{_SessionService=service})
    local mission=obj("app.cActiveQuestData",{_MissionId=17,_MissionType=2,_QuestData=obj("app.user_data.QuestData",{_QuestLv=3})})
    singleton["app.MissionManager"]=obj("app.MissionManager",{_QuestDirector=obj("app.cQuestDirector",{_QuestData=mission})})
    local diff="app.user_data.EmParamDifficulty2"
    local prob=obj(diff..".cRandomProbabilityTable",{_ProbM3=0,_ProbM2=12,_Prob0=100})
    local rate=obj(diff..".cRandomRateTable",{_ValueM3=0.5,_ValueM2=0.75,_Value0=1})
    local info=obj(diff,{_RandomProbabilityTblArray=array(prob.kind.name,{prob}),_RandomRateTblArray=array(rate.kind.name,{rate})})
    local manager=obj("app.EnemyManager",{_Setting=obj("app.user_data.EnemyManagerSetting",{_Difficulty2=info})})
    local create=obj("app.cContextCreateArg_Enemy",{["<EmID>k__BackingField"]=18,["<StageNo>k__BackingField"]=51,
        ["<DifficultyAdjustRange>k__BackingField"]=2})
    local function observe()
        run("setupNetSyncRandomValue",{3,manager,holder,create,1},0x11223344,function()
            run("lottery",{3,prob,12},0xfffffffe)
        end)
        run("isQuestSessionHost",{3,service,0},0)
        run("applyDifficulty_Health",{3,em,holder},0x5566,function()
            run("getMaxHealth_Difficulty",{3,holder,1},0x457a0000,function()
                run("getDifficultyRateRandom",{3,holder,0},0x3f400000,function()
                    run("getValue",{3,rate,0xfffffffe},0x3f400000)
                end)
                run("getDifficultyRateRandom",{3,holder,1},0)
            end)
        end)
        flush()
    end
    if mode=="natural" then
        observe()
        for _,s in ipairs({"SYNC#1","spawn=18 stage=51 range=2 sync=1","DRAW#2","TABLE P[0]",
            "0,12,?,100","arg=12 result=-2","flag=0 session=2 state=6 init=1 leave=0 end=0 self=4 host=7 result=0",
            "kind=HEALTH(0)","kind=ATTACK(1)","roll=[-2,1]","em=18 uid=37","result=0.75","result=4000",
            "hp=3980 max=4000","mission=17 type=2 lv=3","ready=1 main=1 legend=1 hard=0"}) do expect(s) end
        assert(getterCalls==8 and not has("GAP"))
        expect("ctx=1 enter em=18 uid=37 roll=[-2,1] players=1 hp=3980 max=4000")
        assert(mapped.fields[1].fields.m_value==-2 and mapped.fields[2].fields.m_value==1)
    elseif mode=="table" then
        local many={}
        for i=1,17 do many[i]=prob end
        info.fields._RandomProbabilityTblArray=array(prob.kind.name,many)
        run("setupNetSyncRandomValue",{3,manager,holder,create,1},0)
        run("setupNetSyncRandomValue",{3,manager,holder,create,1},0)
        run("lottery",{3,prob,20},1)
        flush()
        expect("GAP table P length=17")
        expect("arg=20 cols=0,12,?,100,?,?,? result=1")
    elseif mode=="lifetime" then
        holder.fields["<GameReady>k__BackingField"]=false
        run("applyDifficulty_Health",{3,em,holder},88,function() holder.invalid=true end)
        flush()
        expect("hp=? max=? ready=0")
        expect("exit invalidHolder")
        assert(invalidReads==0 and getterCalls==2)
    elseif mode=="invalid" then
        for _=1,114 do run("getDifficultyRateRandom",{3,0,0},0) end
        run("getDifficultyRateRandom",{3,service,0},0)
        run("applyDifficulty_Health",{3,obj("app.cEnemyContext"),holder},0)
        holder.fields["<IsDestroyed>k__BackingField"]=true
        run("getDifficultyRateRandom",{3,holder,1},0x7fc00000)
        flush()
        expect("GAP RATE holder")
        expect("receiver/holder mismatch")
        expect("invalidHolder result=?")
        assert(getterCalls==0)
    elseif mode=="reload" then
        dofile(script)
        assert(hookCount==7)
        expect("ALREADY_LOADED")
        for _=1,1000 do run("getDifficultyRateRandom",{3,holder,0},0) end
        for _=1,300 do run("getMaxHealth_Difficulty",{3,holder,0},0) end
        for _=1,300 do run("getValue",{3,rate,0},0) end
        run("setupNetSyncRandomValue",{3,manager,holder,create,1},0)
        run("applyDifficulty_Health",{3,em,holder},0)
        run("isQuestSessionHost",{3,service,0},0)
        flush()
        onUi()
        expect("RATE=1000/96")
        expect("MAX=300/4")
        expect("VALUE=300/4")
        expect("APPLY=1/2")
        expect("SYNC=1/2")
        expect("HOST=1/1")
        expect("TABLE P[0]")
        assert(#messages<120)
        for _=1,1800 do onFrame() end
        run("getDifficultyRateRandom",{3,holder,0},0x3f400000)
        flush()
        expect("result=0.75")
        onReset()
        expect("RESET")
        local before=#messages
        run("getDifficultyRateRandom",{3,holder,0},0)
        flush()
        assert(before==#messages)
    elseif mode=="no_storage" then
        observe()
        expect("GAP SYNC pre")
        assert(not has("SYNC#"))
    elseif mode=="thread" then
        observe()
        expect("GAP thread context")
        assert(getterCalls==0)
    elseif mode=="throw" then
        observe()
        expect("GAP access get_data")
        expect("em=? uid=?")
    else error("Expected a blocked run for "..mode) end
    assert(n==lookups,"metadata lookup in callbacks")
end
test()
print("PASS "..mode)
