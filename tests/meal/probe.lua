-- Driven by meal_mock.lua with the local indexed export. The script under test runs verbatim.
local t = ...
local function logged(s)
    return t.has(t.messages, "[P3MEAL] " .. s)
end
local function check(s)
    assert(logged(s), "missing " .. s .. "\n" .. table.concat(t.messages, "\n"))
end

local scenario = t.scenario
if scenario == "duplicate" then _G[t.guard] = true end
t.load()
if scenario == "queue" then
    check("BLOCKED")
    assert(next(t.hooks))
    local n = #t.messages
    t.cooking(t.menu)
    assert(#t.messages == n)
    return
elseif scenario ~= "paths" and scenario ~= "limits" and scenario ~= "bad" then
    check("BLOCKED")
    assert(not next(t.hooks))
    return
end

check("QUEUED 5/5")
local lookups = t.lookups()
local native = t.effect({4,22,11,23})
local function append(effect, slot, innate, roll, flag, inside)
    t.event("app.cMealEffect", "addParam", {123,effect,t.food[slot],flag or 1}, 0x7842, function(args)
        assert(args[2]==effect and args[3]==t.food[slot])
        t.add(effect,innate)
        t.add(effect,roll)
        if inside then inside() end
    end)
end

if scenario == "paths" then
    t.load()
    check("BLOCKED duplicate or release present")
    for _, entry in ipairs({t.menu,t.quick,t.confirm}) do
        local meal = t.effect({})
        t.cooking(entry,function()
            append(meal,1,4,22)
            append(meal,2,11,23)
            assert(t.apply(meal)==meal)
        end)
    end
    check("MAIN#1 f=0 t=1 result=0 base=0 indices=[0,1]")
    check("QUICK#2 f=0 t=1 result=0 base=0 indices=[0,1] use=true qty=2")
    check("MYSET#3 f=0 t=1 result=0 base=0 items=[100,101]")
    for _, id in ipairs({"MAIN#1","QUICK#2","MYSET#3"}) do
        check(id.." ADD f=0 t=1 roll=1 item=100 main=true innate=4 tables=[2,0] before=[0,0,0,0,0] after=[4,22,0,0,0]")
        check(id.." ADD f=0 t=1 roll=1 item=101 main=false innate=11 tables=[1,0] before=[4,22,0,0,0] after=[4,22,11,23,0]")
        check(id.." EXEC f=0 t=1 count=2 base=0 items=[100,101] native=[4,22,11,23,0]")
    end
    t.cooking(t.menu,function()
        t.cooking(t.quick,nil,1)
        t.tid(2)
        t.apply(native)
        t.tid(1)
        t.apply(native,1)
        for _ = 1,3 do t.frame() end
        t.apply(native)
    end)
    check("QUICK#5 f=0 t=1 result=1")
    check("OUT EXEC f=0 t=2 count=2")
    check("MAIN#4 EXEC f=0 t=1 count=1")
    check("OUT EXEC f=3 t=1 count=2")
    assert(not logged("GAP"))
elseif scenario == "limits" then
    for _ = 1,2000 do
        append(t.effect({}),1,4,22,0)
    end
    assert(#t.messages==1)
    for _ = 1,100 do
        t.cooking(t.menu,function()
            append(t.effect({}),1,4,22)
            t.apply(native)
        end)
        t.apply(native)
    end
    assert(#t.messages == 1+4*3+4, table.concat(t.messages,"\n"))
    for _ = 1,1800 do t.frame() end
    t.apply(native)
    check("OUT EXEC f=1800")
    local n = #t.messages
    t.reset()
    check("RESET hits=401 capped=192")
    t.cooking(t.menu,function() t.apply(native) end)
    assert(#t.messages == n+1)
else
    t.faults.thread=true
    t.apply(native)
    t.faults.thread=nil
    t.faults.storage=true
    t.apply(native)
    t.faults.storage=nil
    t.faults.field="_SkillEnum"
    t.apply(native)
    t.faults.field=nil
    t.event("app.FacilityDining","execute",{123,t.menu,native,2},0x1234)
    check("GAP EXEC pre")
    assert(#t.messages==2)
    local broken=t.effect({})
    append(broken,1,4,22,1,function() broken.expired=true end)
    check("GAP ADD post")
    t.faults.numeric=true
    t.apply(native)
    check("OUT EXEC f=0 t=1 count=2 base=0 items=[100,101] native=[4,22,11,23,0]")
end
assert(t.lookups()==lookups)
