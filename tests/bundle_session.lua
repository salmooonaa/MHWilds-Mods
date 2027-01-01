-- Load the real four scripts into one restricted Lua state. The game is never started.
local types, store = {}, {}
local lookups, lookupOwner = {}, nil
local function observe(kind, owner, value)
    if not lookupOwner then return end
    local line = table.concat({"LOOKUP", lookupOwner, kind, owner, value}, "\t")
    if not lookups[line] then print(line) lookups[line] = true end
end
local function td(name)
    local t = types[name]
    if t then return t end
    t = {name=name, methods={}, fields={}, all_fields={}, all_methods={}}
    function t:get_full_name() return self.name end
    function t:get_method(sig)
        observe("methods",self.name,sig)
        return self.methods[sig]
    end
    function t:get_field(key)
        observe("fields",self.name,key)
        return self.fields[key]
    end
    function t:get_fields()
        if self:is_enum() then observe("enum",self.name,"*") end
        return self.all_fields
    end
    function t:get_methods() return self.all_methods end
    function t:get_parent_type() return self.parent end
    function t:is_enum() return self.parent and self.parent.name == "System.Enum" or false end
    function t:is_a(other) return self==other or (self.parent and self.parent:is_a(other)) or false end
    types[name] = t
    return t
end
for line in io.lines() do
    local c = {}
    for v in (line:gsub("\r$", "").."\t"):gmatch("([^\t]*)\t") do c[#c+1] = v end
    local t, n = td(c[2]), c[3]
    if c[1]=="T" and n~="" then
        t.parent = td(n)
    elseif c[1]=="F" then
        local f = {}
        function f:get_name() return n end
        function f:get_declaring_type() return t end
        function f:get_type() return td(c[4]) end
        function f:is_static() return c[5]=="1" end
        function f:is_literal() return c[6]=="1" end
        function f:get_data(o) assert(self:is_static() and not o) return tonumber(c[7]) end
        t.fields[n], t.all_fields[#t.all_fields+1] = f, f
    elseif c[1]=="M" then
        local m = {params={}, sig=c[4], addr=tonumber(c[7],16)}
        for i=8,#c do m.params[#m.params+1] = td(c[i]) end
        function m:get_name() return n end
        function m:get_return_type() return td(c[5]) end
        function m:is_static() return c[6]=="1" end
        function m:get_function() return self.addr end
        function m:get_param_types() return self.params end
        function m:get_num_params() return #self.params end
        function m:get_declaring_type() return t end
        function m:call() error("unexpected native call at startup: "..self.sig) end
        t.methods[m.sig], t.all_methods[#t.all_methods+1] = m, m
    end
end
local function copy(o)
    if type(o) ~= "table" then return o end
    local v = {}
    for k, x in pairs(o) do v[k] = copy(x) end
    return v
end
local function identity(x) return x end
local function empty() end
local function ignore(_, v) return false, v end
local packages, counts, registered = {}, {2,12,10,10}, {}
for i=1,4 do
    local name = assert(arg[i]:match("([^/\\]+)%.lua$"))
    packages[i] = {path=arg[i],name=name,config=name..".json",count=counts[i]}
end
local sessions = 0
local function boot(order, turn, capture, unreadable, previous, startup)
    sessions = sessions + 1
    local font, current, action, depth, ids, open, clicks = {}, nil, nil, 0, 0, true, 0
    local reports, failures, hooks, callbacks, pushed, headers, summaries = {}, {}, {}, {}, {}, {}, {}
    local attempts, loading = {}, true
    local function check(test, why)
        if not test then failures[#failures+1] = tostring(why) end
        return test
    end
    local function count()
        local n = 0
        for _ in pairs(hooks) do n = n + 1 end
        return n
    end
    local function cfg(f)
        check(f == current.config, "crossed config "..tostring(f))
        return copy(store[f])
    end
    local env = {
        math=math, table=table, string=string, utf8=utf8, os={clock=os.clock},
        assert=assert, error=error, tonumber=tonumber, tostring=tostring, type=type,
        pcall=pcall, xpcall=xpcall, pairs=pairs, ipairs=ipairs, next=next, select=select,
        rawget=rawget, rawset=rawset, setmetatable=setmetatable, getmetatable=getmetatable,
        log={info=function(s) reports[#reports+1]=s end},
        fs={
            read=function(f) return not unreadable and cfg(f) and ('{"file":"'..f..'"}') or "" end,
            glob=function(pattern)
                local matches = "^"..pattern.."$"
                check(current.config:match(matches) and not (current.name.."0json"):match(matches),
                      "bad config lookup "..pattern)
                if unreadable=="case" then
                    local other=current.config:upper()
                    return other:match(matches) and {other} or {}
                end
                if unreadable=="error" then error("cannot enumerate data") end
                if unreadable then return {current.config} end
                return {}
            end,
        },
        json={load_file=cfg,load_string=function(raw) return cfg(raw:match('^{"file":"(.-)"}$')) end,
          dump_file=function(f,data)
            check(f==current.config,"write crossed config "..tostring(f))
            check(not unreadable, "overwrote unreadable "..f)
            store[f] = copy(data)
            return true
        end},
        re={}, reframework={get_game_name=function() return "mhwilds" end},
        thread={get_id=function() return 1 end,get_hook_storage=function() return {} end},
        sdk={
            find_type_definition=function(n) return types[n] end,
            get_tdb_version=function() return 81 end, get_thread_context=function() return 1 end,
            to_int64=identity, to_ptr=identity, to_managed_object=identity,
            is_managed_object=function() return false end, get_managed_singleton=empty,
            hook=function(m,pre,post)
                check(m.addr and m.addr~=0 and not hooks[m.addr], "duplicate entry "..m.sig)
                check(type(pre)=="function" and type(post)=="function","incomplete hook "..m.sig)
                hooks[m.addr] = current.name
                if not registered[m.addr] then
                    registered[m.addr] = current.name
                    print(("HOOK\t%x\t%s\t%s\t%s"):format(m.addr, current.name,
                        m:get_declaring_type():get_full_name(),m.sig))
                else
                    check(registered[m.addr]==current.name, "conflicting hook "..m.sig)
                end
            end,
        },
        imgui={
            load_font=function(f,s)
                check(f==current.name.."/NotoSansSC-Regular.otf" and s>0,"font path "..f)
                attempts[current.name]=(attempts[current.name] or 0)+1
                if startup=="retry" and loading then return -1 end
                local id=font[0] and #font+1 or 0
                font[id]=current.name
                return id
            end,
            push_font=function(id)
                check(font[id]==current.name and depth==0,"crossed font")
                pushed[current.name]=true
                depth=depth+1
            end,
            pop_font=function() depth=depth-1 end,
            push_id=function() ids=ids+1 end, pop_id=function() ids=ids-1 end,
            collapsing_header=function(label)
                check(label:find(current.name, 1, true) and depth==(loading and startup=="retry" and 0 or 1),
                      "menu identity "..label)
                if not previous then
                    check(label:match("###(.+)$")==current.name,"unstable header ID "..label)
                    local visible=label:match("^(.-)###") or ""
                    check(visible:find("0.1.3",1,true), "version missing from "..label)
                    summaries[current.name]=visible
                end
                headers[current.name]=(headers[current.name] or 0)+1
                return open
            end,
            checkbox=function(label,v)
                check(type(v)=="boolean","untyped switch "..label)
                if action and label:find(action,1,true) then
                    clicks=clicks+1
                    action=nil
                    return true,not v
                end
                return false,v
            end,
            button=function(label) return action=="snapshot" and label:find("写入诊断日志",1,true)~=nil end,
            combo=ignore,input_text=ignore,slider_int=ignore,
            separator=empty,same_line=empty,text=empty,
        }
    }
    if unreadable=="missing" then env.fs.glob=nil end
    local ui=env.imgui
    if startup=="late" then env.imgui=nil end
    env._G = env
    for _, event in ipairs({"on_frame","on_draw_ui","on_script_reset","on_config_save"}) do
        callbacks[event]={}
        env.re[event]=function(f)
            check(callbacks[event][current.name]==nil,"duplicate "..event)
            callbacks[event][current.name]=f
        end
    end
    for _,i in ipairs(order) do
        current=packages[i]
        lookupOwner=current.name
        local before=count()
        local chunk=assert(loadfile(previous and assert(arg[4+i]) or current.path,"t",env))
        chunk()
        chunk()
        local expected = unreadable and i==3 and 0 or current.count
        check(count()-before==expected, current.name.." hooks "..(count()-before))
        check(env["__"..current.name],"unregistered "..current.name)
    end
    local function fire(event)
        for _,i in ipairs(order) do
            current=packages[i]
            lookupOwner=current.name
            local f=callbacks[event][current.name]
            if check(f,current.name.." missing "..event) then f() end
            check(depth==0 and ids==0,current.name.." unbalanced stack")
        end
    end
    env.imgui=ui
    if startup=="retry" then
        for _=1,10 do fire("on_draw_ui") end
        for _,i in ipairs(order) do
            check(attempts[packages[i].name]==1,"failed font retried on every draw")
        end
        for _=1,300 do fire("on_frame") end
    end
    loading=false
    open=false
    fire("on_draw_ui")
    open=true
    fire("on_draw_ui")
    if turn then
        local before=clicks
        for _,i in ipairs(turn) do
            action=({"启用最低血量档","启用常规防具幻化","启用自选技能","启用特效减弱"})[i]
            fire("on_draw_ui")
            check(not action,"missing checkbox "..tostring(action))
        end
        check(clicks-before==#turn,"missing clicks")
    end
    if capture then
        local before=count()
        for i=1,4 do
            action="训练场实时抓包"
            fire("on_draw_ui")
        end
        check(count()-before==8,"optional capture hooks "..(count()-before))
    end
    for _=1,125 do fire("on_frame") end
    if not previous then
        local baseline, logStart = count(), #reports
        action = "snapshot"
        fire("on_draw_ui")
        action = nil
        check(count()==baseline,"diagnostics added hooks")
        check(#reports==logStart+#order,"missing diagnostic or noisy UI")
        for n, i in ipairs(order) do
            local pkg=packages[i]
            local state=unreadable and "config" or not store[pkg.config].enabled and "off" or "queued"
            local expected="["..pkg.name.."] CHECK v=0.1.3 state="..state
            check((reports[logStart+n] or ""):find(expected,1,true),"wrong diagnostic, expected "..expected)
        end
    end
    open=false
    fire("on_draw_ui")
    fire("on_config_save")
    fire("on_script_reset")
    for _,i in ipairs(order) do
        current=packages[i]
        check(attempts[current.name]==(startup=="retry" and 2 or 1),"font never recovered "..current.name)
        check(headers[current.name] and headers[current.name]>=2 and pushed[current.name],
              "missing UI "..current.name)
        check(store[current.config] and type(store[current.config].enabled)=="boolean",
              "missing config "..current.name)
        if unreadable then
            check(summaries[current.name]:find("配置异常",1,true), "missing config warning "..current.name)
        elseif not previous and store[current.config] then
            check((summaries[current.name]:find("已关闭",1,true) ~= nil) == (not store[current.config].enabled),
                  "wrong closed-header state "..summaries[current.name])
        end
    end
    for _,msg in ipairs(reports) do
        check(not msg:find("pass%-through") and not msg:find("Disabled") and not msg:find("Inactive")
            and not msg:find("未启用") and not msg:find("issues=[1-9]") and not msg:find("UI unavailable"), msg)
    end
    assert(#failures==0, table.concat(failures,"\n").."\n"..table.concat(reports,"\n"))
end

local all = {1,2,3,4}
for i=1,4 do boot({i}) end
local function verify(changed)
    for i,p in ipairs(packages) do
        assert(store[p.config].enabled==(i~=changed),p.name.." changed another setting")
    end
end
verify(nil)
boot(all,nil,true)
for i=1,4 do
    boot(all,{i})
    verify(i)
    local keep={}
    for j=4,1,-1 do if j~=i then keep[#keep+1]=j end end
    boot(keep)
    verify(i)
    boot({4,3,2,1},{i})
    verify(nil)
end
boot(all)
verify(nil)
boot(all,nil,nil,"empty")
boot(all,nil,nil,"error")
boot(all,nil,nil,"missing")
boot(all,nil,nil,nil,false,"late")
boot(all,nil,nil,nil,false,"retry")
boot(all,nil,nil,"case")
verify(nil)

-- Exercise populated 0.1.0 settings, not just first-run defaults. Four optional
-- additional paths run the first leg with the archived release instead.
local function prefs(i) return store[packages[i].config] end
prefs(1).debug=true
prefs(2).other=71
prefs(3).current=5
prefs(3).presets[5]={name="测试 · 双锁",slot1="SKILL_007",slot2="SKILL_026"}
prefs(4).mode,prefs(4).scale,prefs(4).interval,prefs(4).FIRE=2,44,301,false
local function verifyPrefs(enabled)
    for i=1,4 do assert(prefs(i).enabled==enabled, "toggle lost on reload") end
    assert(prefs(1).debug and prefs(2).other==71)
    local preset=prefs(3).presets[5]
    assert(prefs(3).current==5 and #prefs(3).presets==5 and preset.name=="测试 · 双锁")
    assert(preset.slot1=="SKILL_007" and preset.slot2=="SKILL_026")
    assert(prefs(4).mode==2 and prefs(4).scale==44 and prefs(4).interval==301 and prefs(4).FIRE==false)
end
boot(all,all,nil,nil,arg[5]~=nil)
verifyPrefs(false)
boot({4,3,2,1},all)
verifyPrefs(true)
print("PASS sessions="..sessions)
