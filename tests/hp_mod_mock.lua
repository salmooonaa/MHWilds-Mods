-- Isolated REFramework-like host. All descriptors come from the inspected game's catalog.
local path, scenario = arg[1], arg[2]
local name = "MHWilds_LowestLegalMonsterHP"
local th, data, events, hooks, logLines, ui = {}, {}, {}, {}, {}, {}
local network, session, param, localSession, service, roster, context
local copies, addressReads = 0, 0
local writes, queries, reads, hooksAdded, nextObject = 0, 0, 0, 0, 0
local lastConfig, config, click, saveFails, fontDepth = nil, nil, nil, false, 0
local function typeOf(n)
    if not data[n] then
        local t={name=n, fields={}, methods={}, visible={}}
        function t:get_full_name() return self.name end
        function t:get_parent_type() return self.parent end
        function t:get_method(p) return self.methods[p] end
        function t:get_field(k) return self.fields[k] end
        function t:get_methods() return self.visible end
        function t:is_a(t2) return self==t2 or (self.parent and self.parent:is_a(t2)) or false end
        data[n]=t
    end
    return data[n]
end

local function dispatch(m, obj, a, b)
    local n=m.name
    assert(not m.byref)
    if m.static then
        assert(obj==nil and n=="get_Instance" and m.ret=="app.NetworkManager")
        if scenario=="manager_fallback" or scenario=="wrong_fallback" then error("invoke unavailable") end
        if context and context.onNetwork then context.onNetwork() end
        return network
    end
    assert(obj and obj.t:is_a(m.owner) and not obj.expired)
    if n=="Get" then
        assert(a==0 or a==1)
        if scenario=="boxed" or scenario=="wrong_box" then error("array invoke unavailable") end
        if context.onGet then context.onGet() end
        return obj.items[a+1]
    elseif n=="Set" then
        assert(a==0 and math.type(b)=="integer")
        if context.rejected then error("engine refused operation") end
        obj.items[a+1]=b
        writes=writes+1
        if context.afterSet then context.afterSet() end
        if context.replaceWrite then
            obj.items[a+1],context.replaceWrite=0,false
        elseif context.throwAfterWrite then
            context.throwAfterWrite=false
            error("interrupted after writing")
        end
        return
    elseif n=="get_MaxHealth" then
        reads=reads+1
        return obj.maximum
    end
    assert(obj==service)
    if n=="isQuestSessionHost" then assert(a==true) return roster.host end
    assert(a==2, "lobby or other session queried")
    if n=="isOnline" then
        if context and context.onRoleRead then context.onRoleRead() end
        return roster.online
    end
    if n=="isMultiplay" then return roster.multi end
    if n=="isSessionHost" then assert(b==true) return roster.confirm end
    error("unexpected game call "..n)
end

for line in io.lines() do
    local c={}
    for token in (line:gsub("\r$","").."\t"):gmatch("([^\t]*)\t") do c[#c+1]=token end
    local t,n=typeOf(c[2]),c[3]
    if c[1]=="T" then
        if n~="" then t.parent=typeOf(n) end
    elseif c[1]=="F" then
        local f={}
        function f:get_name() return n end
        function f:get_declaring_type() return t end
        function f:get_type() return typeOf(c[4]) end
        function f:is_static() return c[5]=="1" end
        function f:is_literal() return c[6]=="1" end
        function f:get_data(o)
            if self:is_static() and n=="_Instance" then
                if scenario=="manager_fallback" or scenario=="no_manager_getter" then return network end
                if scenario=="wrong_fallback" then return service end
                return nil
            end
            if self:is_static() then return tonumber(c[7]) end
            assert(o and o.t:is_a(t) and not o.expired)
            if context and context.badField==n then error("injected SDK read error") end
            if n=="SessionParam" and o[n] then
                -- Sdk.cpp parse_data copies a non-primitive System.ValueType into a new buffer.
                local v=o[n]
                assert(v.t:get_parent_type():get_full_name()=="System.ValueType")
                copies=copies+1
                local temp={t=v.t,addr=0x100000000+copies*64,get_type_definition=v.get_type_definition,
                    _SessionState=v._SessionState,_HostMemberIndex=v._HostMemberIndex,_SelfMemberIndex=v._SelfMemberIndex}
                function temp:get_address() addressReads=addressReads+1 return self.addr end
                return temp
            end
            return o[n]
        end
        t.fields[n]=f
    elseif c[1]=="M" then
        local proto=c[4]
        local m={name=n,owner=t,ret=c[5],static=c[6]=="1",addr=tonumber(c[7],16),byref=c[8]=="1",params={}}
        for p in proto:match("%((.*)%)$"):gmatch("[^, ]+") do m.params[#m.params+1]=typeOf(p) end
        function m:get_function() return self.addr end
        function m:get_name() return self.name end
        function m:get_param_types() return self.params end
        function m:get_num_params() return #self.params end
        function m:is_static() return self.static end
        function m:get_declaring_type() return self.owner end
        function m:get_return_type() return typeOf(self.ret) end
        m.call=dispatch
        t.methods[proto]=m
        if m.addr~=0 then t.visible[#t.visible+1]=m end
        if n=="setupNetSyncRandomValue" and scenario=="shared" then t.visible[#t.visible+1]=m end
    end
end

log={info=function(s) logLines[#logLines+1]=s end}
reframework={get_game_name=function() return "mhwilds" end}
fs={glob=function() return {} end,read=function(f)
    assert(f==name..".json")
    if scenario=="broken" then return "{" end
    if scenario=="array" then return "[]" end
    return config and '{"enabled":true}' or ""
end}
json={
    load_string=function(raw) if raw=="[]" then return {} end return config end,
    dump_file=function(f,t)
        assert(f==name..".json")
        if saveFails then return false end
        lastConfig={enabled=t.enabled,debug=t.debug,other=t.other}
        return true
    end,
}
thread={get_hook_storage=function() return th[#th] end}
re={
    on_frame=function(f) events.frame=f end, on_draw_ui=function(f) events.ui=f end,
    on_script_reset=function(f) events.reset=f end, on_config_save=function(f) events.save=f end
}
imgui={
    load_font=function(p,size) assert(p==name.."/NotoSansSC-Regular.otf" and size>0) return 77 end,
    push_font=function(f) assert(f==77) fontDepth=fontDepth+1 end,
    pop_font=function() fontDepth=fontDepth-1 end,
    collapsing_header=function() return true end,
    button=function(label) return click=="snapshot" and label:find("写入诊断日志",1,true)~=nil end,
    text=function(s) if click=="throw" then error("UI failure") end ui[#ui+1]=s end,
    checkbox=function(label,value)
        if click and label:find(click,1,true) then return true,not value end
        return false,value
    end,
}
sdk={
    find_type_definition=function(n) queries=queries+1 return data[n] end,
    get_tdb_version=function() return scenario=="wrong" and 88 or 81 end,
    get_thread_context=function() return context and context.noThread and 0 or 7 end,
    to_int64=function(v) return v end,
    is_managed_object=function(o) return type(o)=="table" and o.t~=nil and not o.expired end,
    to_managed_object=function(o) return o end,
    hook=function(m,pre,post)
        assert(not hooks[m.name] and not m.byref and m.addr~=0)
        if scenario=="rejected_hook" then return false end
        hooks[m.name]={pre,post}
        hooksAdded=hooksAdded+1
    end
}
if scenario=="noapi" then sdk.get_thread_context=nil end
local function object(n, values)
    nextObject=nextObject+1
    local o=values or {}
    o.addr=nextObject
    o.t=assert(data[n], n)
    function o:get_type_definition() assert(not self.expired) return self.t end
    function o:get_address() return self.addr end
    return o
end
local function array(n,items)
    local a=object(n.."[]",{items=items})
    function a:get_size() return #self.items end
    function a:get_element(i) assert(i>=0 and i<#self.items) return self.items[i+1] end
    return a
end
local function fire(n,args,inner)
    local pair=assert(hooks[n],table.concat(logLines,"\n"))
    local original={table.unpack(args)}
    th[#th+1]={}
    assert(pair[1](args)==nil, "pre suppressed the game")
    for i=1,#args do assert(args[i]==original[i]) end
    if inner then inner() end
    assert(pair[2](527)==527,"post replaced the game result")
    table.remove(th)
end
local function state(online,isHost)
    roster={online=online, multi=online, host=isHost, confirm=isHost}
    param=object("app.net_session_manager.SessionManager.cSessionParam",
        {_SessionState=online and 6 or 0, _HostMemberIndex=online and 8 or -1,
         _SelfMemberIndex=online and (isHost and 8 or 3) or -1})
    session=object("app.net_quest_session.cQuestSession",
        {_SessionType=2,_LeaveState=0,_CallEndQuest=false,SessionParam=param})
    localSession=object("app.net_local_session.cLocalSession",{IsQuestHost=isHost,IsQuestJoinWait=false})
    service=object("app.Net_SessionService",{_QuestSession=session,_LocalSession=localSession})
    network=object("app.NetworkManager",{_IsLocalNetwork=false,_IsSwitchingLocal=false,
        _SessionService=service,_UserInfoManager=object("app.Net_UserInfoManager")})
end
local probs={{0,0,0,100,0,0,0},{0,0,25,50,25,0,0},{0,10,20,40,20,10,0},{2,10,20,36,20,10,2}}
local rates={0.94,0.96,0.98,1,1.02,1.04,1.06}
local suffix={"M3","M2","M1","0","P1","P2","P3"}
local function row(t,prefix,values)
    local o=object(t)
    for i,v in ipairs(values) do o[prefix..suffix[i]]=v end
    return o
end
local function spawn(range,original,weights,values)
    local diff="app.user_data.EmParamDifficulty2"
    local p,r=diff..".cRandomProbabilityTable",diff..".cRandomRateTable"
    local columns={}
    for i,x in ipairs(probs) do columns[i]=row(p,"_Prob",x) end
    if weights then columns[range+1]=row(p,"_Prob",weights) end
    local difficulty=object(diff,{_RandomProbabilityTblArray=array(p,columns),
        _RandomRateTblArray=array(r,{row(r,"_Value",values or rates), row(r,"_Value",{7,6,5,4,3,2,1})})})
    local manager=object("app.EnemyManager",{_Setting=object("app.user_data.EnemyManagerSetting",{_Difficulty2=difficulty})})
    local arg=object("app.cContextCreateArg_Enemy",{["<DifficultyAdjustRange>k__BackingField"]=range})
    local basic=object("app.cEmModuleBasic",{Category=0,UniqueIndex=nextObject,EmID=99,LegendaryID=2,IsHardLegendary=true})
    local rolls=array("System.Int32",{original,2})
    if scenario=="boxed" or scenario=="wrong_box" or scenario=="no_array_getter" then
        function rolls:get_element(i)
            if scenario=="wrong_box" then return object("app.EnemyManager",{m_value=0}) end
            return object("System.Int32",{m_value=self.items[i+1]})
        end
    end
    local em=object("app.cEnemyContext",{Basic=basic,IsRequestRemoveContext=false,PlayerCountWhenApplyDifficulty=3,
        DifficultyRandomArray=rolls,NetInfo=object("app.cEnemyNetMemberInfo",{_HostMemberIndex=-1,_SelfMemberIndex=-1})})
    local hm=object("app.cHealthManager",{_MaxHealth=object("via.rds.DahliaFloatBox"),maximum=12345})
    local chara=object("app.cCharacterContext",{["<HealthManager>k__BackingField"]=hm})
    local h=object("app.cEnemyContextHolder",{_Em=em,_Chara=chara,["<IsDestroyed>k__BackingField"]=false})
    local c={em=em,holder=h,arg=arg,manager=manager,rolls=rolls,mode=0,hm=hm,difficulty=difficulty}
    function c:go(expect,inner)
        context=self
        local before=writes
        fire("setupNetSyncRandomValue",{7,self.manager,self.holder,self.arg,self.mode},inner)
        assert(self.rolls.items[1]==expect,"range "..tostring(range).." expected "..expect.." got "..tostring(self.rolls.items[1]).." "..table.concat(logLines))
        assert(self.rolls.items[2]==2)
        if not inner and not self.rejected then assert(writes-before==(original==expect and 0 or 1)) end
    end
    return c
end
local function draw(action)
    ui={}
    click=action
    events.ui()
    click=nil
    assert(fontDepth==0)
    return table.concat(ui,"\n")
end
if scenario=="off" then config={enabled=false} end
if scenario=="ui" then config={enabled=true,debug=true,other=45} end
if scenario=="bad_option" then config={enabled="false",debug=true} end
if scenario=="bad_debug" then config={enabled=true,debug=1} end
if scenario=="telemetry" or scenario=="settlement" then config={enabled=true,debug=true} end
state(false,false)
local parent=typeOf("ace.GAElement`1<app.NetworkManager>")
if scenario=="no_manager_getter" or scenario=="no_manager" then parent.methods["get_Instance()"]=nil end
if scenario=="no_manager" then parent.fields._Instance=nil end
if scenario=="no_array_getter" or scenario=="no_array_read" then
    typeOf("System.Int32[]").methods["Get(System.Int32)"]=nil
end
if scenario=="no_array_read" then typeOf("System.Int32").fields.m_value=nil end
if scenario=="no_set" then typeOf("System.Int32[]").methods["Set(System.Int32, System.Int32)"]=nil end
dofile(path)
local initialQueries=queries
if scenario=="wrong" or scenario=="shared" or scenario=="noapi" or scenario=="rejected_hook"
    or scenario=="no_manager" or scenario=="no_array_read" or scenario=="no_set" then
    assert(hooksAdded==0 and table.concat(logLines):find("Disabled"))
else
    assert(hooksAdded==2, table.concat(logLines,"\n"))
    if scenario=="ranges" then
        for i=0,3 do spawn(i,i):go(-i) end
        spawn(1,-1):go(-1)
        spawn(3,1,{0,0,0,0,1,99,0},{0.2,0.1,0.5,1,1.1,0.9,1.2}):go(2)
        spawn(2,0,{0,0,0,100,2,0,0},{1,1,1,1,0.1,1,1}):go(0)
        spawn(0,0,{0,0,0,20,80,0,0},{1,1,1,1,1,1,1}):go(0)
        assert(reads==0)
    elseif scenario=="faults" then
        local sweep=dofile("tests/native/faults.lua")
        for _,guest in ipairs({false,true}) do
            sweep(guest and "hp_guest" or "hp",function()
                state(guest,false)
                local c=spawn(3,1)
                context=c
                local start=writes
                return function()
                    fire("setupNetSyncRandomValue",{7,c.manager,c.holder,c.arg,c.mode})
                end,function(_,normal)
                    local got=c.rolls.items[1]
                    assert(got==1 or (not guest and got==-3))
                    if normal then assert(got==(guest and 1 or -3)) end
                    assert(c.rolls.items[2]==2 and writes-start==(got==1 and 0 or 1))
                    assert(#th==0)
                    state(false,false)
                    spawn(3,1):go(-3)
                end
            end)
        end
    elseif scenario=="journey" then
        local enabled,debug,role=true,false,1
        local function changeRole(nextRole)
            role=nextRole
            state(role~=1,role==2 or role==4)
            network._IsLocalNetwork=role==4
        end
        local run=dofile("tests/play_session.lua")
        run("hp",function(step,pick,count,mayReload)
            if pick(9)==1 then
                enabled=not enabled
                draw("启用最低")
                assert(lastConfig.enabled==enabled)
                count("toggle")
            end
            if pick(11)==1 and enabled then
                debug=not debug
                draw("显示最近")
                assert(lastConfig.debug==debug)
            end
            if pick(20)==1 and mayReload then
                events.reset()
                spawn(2,1):go(1)
                config=lastConfig
                hooks,events,hooksAdded={},{},0
                dofile(path)
                initialQueries=queries
                assert(hooksAdded==2)
                count("reload")
            end
            for _=1,pick(15) do events.frame() end
            if pick(5)==1 then changeRole(pick(4)) count("transfer") end
            local range=pick(4)-1
            local old=pick(range*2+1)-range-1
            local c=spawn(range,old)
            if pick(3)==1 then c.em.Basic.Category=1 end
            local kind=pick(16)
            local apply=enabled and role~=3
            local middle
            if kind==1 then
                c.arg["<DifficultyRandomArrayForReceiveNet>k__BackingField"]=c.rolls
                middle=function() c.arg["<DifficultyRandomArrayForReceiveNet>k__BackingField"]=nil end
            elseif kind==2 then
                middle=function() changeRole(pick(4)) end
            elseif kind==3 then
                middle=function() c.em.Basic.UniqueIndex=step+1000000 end
            elseif kind==4 then
                middle=function() c.holder["<IsDestroyed>k__BackingField"]=true end
            elseif kind==5 then
                c.em.NetInfo._HostMemberIndex=9
                c.em.NetInfo._SelfMemberIndex=4
            elseif kind==6 then
                c.rejected=true
            elseif kind==7 then
                middle=function() draw("启用最低") draw("启用最低") end
            elseif kind==8 then
                network._IsSwitchingLocal=true
                middle=function() network._IsSwitchingLocal=false end
            elseif kind==9 then
                c.em.DifficultyRandomArray=nil
                middle=function() c.em.DifficultyRandomArray=c.rolls end
            elseif kind==10 then
                middle=function()
                    spawn(3,3):go(apply and -3 or 3)
                    context=c
                    count("nested")
                end
            end
            apply=apply and kind>8
            local before=writes
            c:go(apply and -range or old,middle)
            local changed=apply and old~=-range
            assert(writes==before+(changed and 1 or 0)+((kind==10 and apply) and 1 or 0))
            count(changed and "lowered" or "preserved")
            if debug and apply and c.em.Basic.Category==0 then
                local n=reads
                fire("applyDifficulty_Health",{7,c.em,c.holder})
                assert(reads==n+1,("kind=%d role=%d range=%d old=%s"):format(kind,role,range,old))
                count("observed")
            end
            assert(#th==0 and initialQueries==queries)
        end)
    elseif scenario=="property" then
        math.randomseed(42380)
        for _=1,200 do
            local w,v={0,0,0,0,0,0,0},{}
            for _=1,100 do local i=math.random(1,7) w[i]=w[i]+1 end
            for i=1,7 do v[i]=math.random(1,99)/70 end
            local low=math.huge
            for i=1,7 do if w[i]>0 then low=math.min(low,v[i]) end end
            for i=1,7 do
                if w[i]>0 then
                    local best=i
                    if v[i]~=low then for j=1,7 do if v[j]==low and w[j]>0 then best=j break end end end
                    spawn(2,i-4,w,v):go(best-4)
                end
            end
        end
    elseif scenario=="reachability" then
        math.randomseed(704,38)
        for trial=1,500 do
            local w,v,reachable={},{},{}
            for i=1,7 do
                w[i]=math.random(1,4)==1 and 0 or math.random(0,trial%2==0 and 70 or 17)
                v[i]=math.random(1,12)/10
            end
            -- Model the game's six subtractions and final remainder for every draw.
            local least=math.huge
            for roll=0,99 do
                local n, index=roll,1
                while index<7 and n>=w[index] do
                    n,index=n-w[index],index+1
                end
                if w[index]>0 then
                    reachable[index]=true
                    least=math.min(least,v[index])
                end
            end
            for i=1,7 do
                local expected=i
                if reachable[i] and v[i]>least then
                    for j=1,7 do
                        if reachable[j] and v[j]==least then expected=j break end
                    end
                end
                spawn(1,i-4,w,v):go(expected-4)
            end
        end
    elseif scenario=="role" then
        state(true,true) spawn(1,0):go(-1)
        state(true,false) spawn(1,0):go(0)
        roster.host=true roster.confirm=true spawn(1,0):go(0)
        param._SelfMemberIndex=8 roster.confirm=false spawn(1,0):go(0)
        state(true,true) param._SessionState=9 spawn(2,1):go(1)
        state(false,false) roster.multi=true spawn(2,0):go(0)
        state(false,false) param._SessionState=7 spawn(2,0):go(0)
        state(false,false) session._SessionType=1 spawn(2,0):go(0)
        state(false,false) network._IsSwitchingLocal=true spawn(2,0):go(0)
        state(false,false) network._SessionService=nil spawn(2,0):go(0)
        state(false,false) roster.online=nil spawn(2,0):go(0)
        state(true,true) session._LeaveState=1 spawn(3,3):go(3)
        state(true,true) network._IsLocalNetwork=true spawn(3,3):go(-3)
        localSession.IsQuestHost=false spawn(3,3):go(3)
        localSession.IsQuestHost=true localSession.IsQuestJoinWait=true spawn(3,3):go(3)
        state(true,true) spawn(3,3):go(3,function() state(true,false) end)
        state(false,false) spawn(2,1):go(1,function() state(true,true) end)
    elseif scenario=="multiple" then
        local one,two=spawn(1,0),spawn(3,1)
        one:go(-1,function() two:go(-3) context=one end)
        assert(one.em.PlayerCountWhenApplyDifficulty==3 and two.em.Basic.LegendaryID==2)
        for _,mode in ipairs({0,1,2,3,4,77}) do
            local c=spawn(2,1) c.mode=mode c:go(mode<4 and -2 or 1)
        end
        local c=spawn(3,1) c.em.NetInfo._HostMemberIndex=4 c.em.NetInfo._SelfMemberIndex=5 c:go(1)
        c.em.NetInfo._SelfMemberIndex=4 c:go(-3)
        c=spawn(3,1) c.em.Basic.Category=2 c:go(1)
        c=spawn(3,1) c.em.Basic.Category=1 c:go(-3)
    elseif scenario=="invalid" then
        spawn(-1,1):go(1)
        spawn(4,1):go(1)
        spawn(1,0,{0,0,0,0,0,0,0}):go(0)
        spawn(2,0,{0,10,-1,90,0,0,0}):go(0)
        spawn(1,0,nil,{1,1,0,1,1,1,1}):go(0)
        spawn(1,0,nil,{1,1,0/0,1,1,1,1}):go(0)
        spawn(1,3):go(3)
        local c=spawn(2,1) c.arg["<DifficultyRandomArrayForReceiveNet>k__BackingField"]=c.rolls c:go(1)
        c=spawn(2,1) c.badField="<DifficultyRandomArrayForReceiveNet>k__BackingField" c:go(1)
        c=spawn(2,1) c.badField="_HostMemberIndex" c:go(1)
        c=spawn(2,1) c.em.IsRequestRemoveContext=true c:go(1)
        c=spawn(2,1) c.noThread=true c:go(1)
        c=spawn(2,1) c.holder.expired=true c:go(1)
        c=spawn(2,1) c.holder["<IsDestroyed>k__BackingField"]=true c:go(1)
        c=spawn(2,1) c.manager._Setting=nil c:go(1)
        c=spawn(2,1) c.rejected=true c:go(1)
        assert(writes==0)
    elseif scenario=="race" then
        local c=spawn(3,2)
        c:go(2,function() c.holder.expired=true end)
        c=spawn(2,0) c:go(0,function() draw("启用最低") end)
        assert(writes==0)
    elseif scenario=="manager_fallback" or scenario=="boxed"
        or scenario=="no_manager_getter" or scenario=="no_array_getter" then
        spawn(3,2):go(-3)
        state(true,false)
        spawn(2,2):go(2)
        assert(writes==1)
    elseif scenario=="wrong_fallback" or scenario=="wrong_box" then
        spawn(3,2):go(2)
        assert(writes==0)
    elseif scenario=="live_status" then
        assert(draw():find("未收到生成回调"))
        spawn(0,0):go(0)
        assert(draw():find("固定档"))
        spawn(3,1):go(-3)
        assert(draw("snapshot"):find("已调整"))
        assert(logLines[#logLines]:find("CHECK v=0.1.3 state=observed code=changed",1,true))
        assert(logLines[#logLines]:find("calls=2 checked=2 changed=1",1,true))
        local last=#logLines
        state(true,false)
        spawn(3,1):go(1)
        assert(#logLines==last,"guest should not emit logs")
        draw("启用最低") draw("启用最低")
        assert(draw():find("未收到生成回调"))
        state(false,false)
        local c=spawn(2,1)
        c.manager._Setting=nil
        c:go(1)
        assert(draw("snapshot"):find("难度表"))
        assert(logLines[#logLines]:find("state=observed code=table",1,true))
    elseif scenario=="value_copy" then
        spawn(3,2):go(-3)
        state(true,true)
        spawn(2,2):go(-2)
        state(true,false)
        spawn(3,1):go(1)
        state(true,true)
        spawn(2,1):go(1,function() param._HostMemberIndex=9 param._SelfMemberIndex=9 end)
        state(true,true)
        network._IsLocalNetwork=true
        spawn(3,1):go(-3)
        spawn(3,2):go(2,function() param._SessionState=5 end)
        assert(copies>=8 and addressReads==0 and writes==3)
    elseif scenario=="late_role" then
        state(false,false)
        local c=spawn(2,1)
        c:go(1,function() c.onRoleRead=function() session._CallEndQuest=true end end)
        state(true,true)
        c=spawn(2,1)
        c:go(1,function() c.onRoleRead=function() param._HostMemberIndex=6 end end)
        state(true,true)
        c=spawn(2,1)
        c:go(1,function() c.onRoleRead=function() state(true,true) end end)
        assert(writes==0)
    elseif scenario=="handoff" then
        state(true,true)
        spawn(3,1):go(1,function() state(true,true) end)
        state(false,false)
        local c=spawn(2,1)
        local received="<DifficultyRandomArrayForReceiveNet>k__BackingField"
        c.arg[received]=c.rolls
        c:go(1,function() c.arg[received]=nil end)
        c=spawn(2,1)
        c:go(1,function() draw("启用最低") draw("启用最低") end)
        c=spawn(2,1)
        c.em.NetInfo._SelfMemberIndex=nil
        c:go(1)
        assert(writes==0)
        spawn(2,1):go(-2)
    elseif scenario=="concurrent_change" then
        local c=spawn(3,1)
        c:go(0,function() c.onRoleRead=function() c.rolls.items[1]=0 end end)
        c=spawn(3,1)
        c:go(1,function() c.onRoleRead=function() c.em.DifficultyRandomArray=array("System.Int32",{1,2}) end end)
        c=spawn(3,1)
        c:go(1,function() c.onRoleRead=function() c.em.IsRequestRemoveContext=true end end)
        assert(writes==0)
        c=spawn(3,1)
        c.replaceWrite=true
        c:go(0)
        assert(writes==1,"clobbered another writer during rollback")
        c=spawn(3,1)
        c.throwAfterWrite=true
        c:go(1,function() end)
        assert(writes==3,"failed to restore a verified partial write")
    elseif scenario=="holder_swap" then
        local a,b=spawn(3,1),spawn(3,1)
        a:go(1,function() a.holder._Em=b.em end)
        assert(b.rolls.items[1]==1 and writes==0,"post wrote to a different monster")
        b:go(-3)
    elseif scenario=="recycled_id" then
        local c=spawn(3,1)
        c:go(1,function() c.em.Basic.UniqueIndex=c.em.Basic.UniqueIndex+1 end)
        c=spawn(2,1)
        c:go(1,function() c.onRoleRead=function() c.em.Basic.EmID=77 end end)
        c=spawn(2,1)
        c:go(1,function() c.arg["<DifficultyAdjustRange>k__BackingField"]=3 end)
        assert(writes==0)
    elseif scenario=="late_table" then
        local c=spawn(3,1)
        c:go(1,function() c.onRoleRead=function()
            local entry=c.difficulty._RandomProbabilityTblArray.items[4]
            for _,key in ipairs(suffix) do entry["_Prob"..key]=key=="P1" and 100 or 0 end
        end end)
        c=spawn(1,1)
        c:go(1,function() c.onRoleRead=function()
            c.difficulty._RandomRateTblArray.items[1]._ValueP1=0.75
        end end)
        assert(writes==0,"committed a stale table")
    elseif scenario=="late_get" then
        local c=spawn(3,1)
        c:go(1,function()
            c.onRoleRead=function()
                c.onGet=function() c.em.DifficultyRandomArray=array("System.Int32",{1,2}) end
            end
        end)
        assert(writes==0,"wrote a detached array")
    elseif scenario=="detached" then
        local c=spawn(3,1)
        c.afterSet=function() c.em.DifficultyRandomArray=array("System.Int32",{0,2}) end
        c:go(-3)
        draw("snapshot")
        assert(c.em.DifficultyRandomArray.items[1]==0 and writes==1)
        assert(logLines[#logLines]:find("checked=0 changed=0"),"reported a superseded assignment as effective")
    elseif scenario=="detached_access" then
        local accesses=0
        local function watch(c)
            c.em.DifficultyRandomArray=array("System.Int32",{1,2})
            c.onGet=function() accesses=accesses+1 end
        end
        local a,b=spawn(3,1),spawn(3,1)
        a:go(1,function() a.onRoleRead=function() watch(a) end end)
        b.afterSet=function() watch(b) end
        b:go(-3)
        assert(accesses==0,"read from a retired array")
    elseif scenario=="last_grade" then
        local c=spawn(3,1)
        c:go(0,function()
            c.onRoleRead=function()
                c.onGet=function()
                    c.onNetwork=function()
                        c.onNetwork=nil
                        c.rolls.items[1]=0
                    end
                end
            end
        end)
        assert(writes==0,"last manager read displaced the selected grade")
    elseif scenario=="last_singleton" then
        local c=spawn(3,1)
        c:go(1,function()
            c.onRoleRead=function()
                c.onGet=function()
                    c.onNetwork=function()
                        c.difficulty._RandomRateTblArray.items[1]._ValueP1=0.5
                    end
                end
            end
        end)
        assert(writes==0)
    elseif scenario=="pre_toggle" then
        local c=spawn(3,1)
        c.onRoleRead=function()
            c.onRoleRead=nil
            draw("启用最低")
            draw("启用最低")
        end
        c:go(1)
        assert(writes==0)
        spawn(3,1):go(-3)
    elseif scenario=="stale_telemetry" then
        draw("显示最近")
        local c=spawn(3,1)
        c:go(-3)
        state(false,false)
        fire("applyDifficulty_Health",{7,c.em,c.holder})
        assert(reads==0 and not draw():find("12345"),"old health record crossed sessions")
        local d=spawn(3,2)
        d:go(-3)
        fire("applyDifficulty_Health",{7,d.em,d.holder},function() state(true,false) end)
        assert(reads==0 and not draw():find("12345"),"late health callback crossed sessions")
    elseif scenario=="settlement" then
        local function verify(entry, stage, callback)
            local before=writes
            fire("applyDifficulty_Health",{7,entry.em,entry.holder},callback)
            local panel=draw("snapshot")
            assert(writes==before and logLines[#logLines]:find("apply="..stage,1,true),table.concat(logLines))
            return panel
        end
        local c=spawn(3,1)
        c:go(-3)
        c.rolls.items[1]=1
        assert(verify(c,"before"):find("结算前档位已变化"))
        assert(c.rolls.items[1]==1)
        c=spawn(2,1)
        c:go(-2)
        assert(verify(c,"during",function() c.rolls.items[1]=0 end):find("结算期间档位已变化"))
        assert(c.rolls.items[1]==0)
        c=spawn(1,1)
        c:go(-1)
        assert(verify(c,"stable"):find("结算前后均为目标档"))
        local small=spawn(1,1)
        small.em.Basic.Category=1
        small:go(-1)
        draw("snapshot")
        assert(logLines[#logLines]:find("boss=3 bossChanged=3") and logLines[#logLines]:find("checked=4 changed=4"))
        c=spawn(0,0)
        c:go(0)
        c.em.DifficultyRandomArray=nil
        assert(verify(c,"unverified"):find("无法核实结算档位"))
    elseif scenario=="telemetry" then
        local c, other=spawn(1,1),spawn(2,1)
        c:go(-1)
        fire("applyDifficulty_Health",{7,other.em,c.holder})
        assert(reads==0 and not draw():find("12345"))
        fire("applyDifficulty_Health",{7,c.em,c.holder})
        assert(reads==1 and draw():find("12345") and draw():find("已调整"))
        other:go(-2)
        for _=1,901 do events.frame() end
        fire("applyDifficulty_Health",{7,other.em,other.holder})
        assert(reads==1 and draw():find("超时"))
        draw("启用最低")
        assert(not draw():find("等待符合条件"))
    elseif scenario=="broken" or scenario=="bad_option" or scenario=="bad_debug" or scenario=="array" then
        spawn(3,1):go(1)
        assert(draw("启用最低"):find("无法读取"))
        events.save() events.reset()
        assert(not lastConfig and writes==0)
    elseif scenario=="off" then
        spawn(2,1):go(1)
        draw("启用最低") assert(lastConfig.enabled)
        spawn(2,1):go(-2)
    elseif scenario=="ui" then
        local c=spawn(3,0) c:go(-3)
        fire("applyDifficulty_Health",{7,c.em,c.holder})
        assert(reads==1 and draw():find("12345") and draw():find("未结算"))
        c.hm.maximum=12000
        fire("applyDifficulty_Health",{7,c.em,c.holder})
        assert(reads==1 and draw():find("12345"))
        draw("throw")
        draw("显示最近") assert(not lastConfig.debug and lastConfig.other==45)
        saveFails=true draw("启用最低") assert(draw():find("配置读写失败"))
        saveFails=false events.save() assert(not lastConfig.enabled)
        dofile(path) assert(hooksAdded==2)
        draw("启用最低") events.reset() spawn(2,1):go(1)
    else error(scenario) end
    assert(initialQueries==queries,"runtime descriptor lookup")
end
print("PASS "..scenario)
