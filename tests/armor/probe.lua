-- Read-only harness. Method calls, SDK writes and post-return changes are test failures.
local script, test = arg[1], arg[2]
local product = "__MHWilds_UnlockAllLayeredArmor"
local types, hooks, frames, logbuf, ui = {}, {}, {}, {}, {}
local calls, addresses, count, tid, invalid, attempted = 0, 0, 0, 90, 0, 0
local tick, draw, reset
local function td(name)
    if not types[name] then
        local def={fields={}, methods={}, functions={}}
        function def:get_full_name() return name end
        function def:get_field(k) calls=calls+1 return self.fields[k] end
        function def:get_method(k) calls=calls+1 return self.methods[k] end
        function def:get_methods() calls=calls+1 return self.functions end
        function def:is_a(t) return t==self or (self.parent and self.parent:is_a(t)) or false end
        types[name]=def
    end
    return types[name]
end

local function banned()
    attempted=attempted+1
    error("unexpected call")
end

for line in io.lines() do
    local a={}
    for x in (line:gsub("\r$","") .. "\t"):gmatch("([^\t]*)\t") do a[#a+1]=x end
    local t, key=td(a[2]),a[3]
    if a[1]=="T" then
        if key~="" then t.parent=td(key) end
    elseif a[1]=="F" then
        local field={set_data=banned}
        function field:get_name() return key end
        function field:get_type() return td(a[4]) end
        function field:get_declaring_type() return t end
        function field:is_static() return a[5]=="1" end
        function field:is_literal() return a[6]=="1" end
        function field:get_data(obj)
            if self:is_static() then return tonumber(a[7]) end
            if obj.expired then invalid=invalid+1 error("expired") end
            assert(obj.cls:is_a(t))
            return obj.data[key]
        end
        if test=="enum" and key=="OUTER_ARMOR" then a[7]="0" end
        if test=="wrong_field" and key=="_CurrentFilterType" then a[4]="System.Object" end
        t.fields[key]=field
    elseif a[1]=="M" then
        local m={params={},call=banned}
        for i=9,#a do m.params[#m.params+1]=td(a[i]) end
        function m:get_name() return key end
        function m:get_declaring_type() return t end
        function m:get_function() return tonumber(a[7],16) end
        function m:get_return_type() return td(a[5]) end
        function m:get_num_params() return #self.params end
        function m:get_param_types() return self.params end
        function m:is_static() return a[6]=="1" end
        if test=="signature" and key=="isHaveOuterArmor" then m.params[1]=td("System.Guid") end
        t.methods[a[4]]=m
        if m:get_function()~=0 and not (test=="stub" and key=="decide") then
            t.functions[#t.functions+1]=m
            if test=="alias" and key=="decide" then t.functions[#t.functions+1]=m end
        end
    end
end

local function object(name, fields)
    local v={cls=assert(types["app." .. name],name), data=fields or {}, set_field=banned, call=banned}
    function v:get_type_definition()
        if self.expired then invalid=invalid+1 error("expired") end
        return self.cls
    end
    return v
end
local function array(items)
    local a={set_element=banned}
    function a:get_size() return #items end
    function a:get_element(i)
        if i<0 or i>=#items then invalid=invalid+1 error("index") end
        return items[i+1]
    end
    return a
end
local armor={}
for i=1,5 do armor[i]=object("savedata.cOuterArmorParam",{Series=0,Gender=-1}) end
local set=object("savedata.cOuterArmorSet",{_Armor=array(armor)})
local equip=object("savedata.cEquipParam",{_OuterArmorCurrent=set})
local user=object("savedata.cUserSaveParam",{_Equip=equip})
local save=object("SaveDataManager",{CurrentUserDataIndex=0,_UserSaveData=object("savedata.cUserSaveData",{_Data=array({user})})})
local myset=object("savedata.cAppearanceMySet",{_OuterArmor=set})
local list=object("GUI080200HunterOuterEquipList",{_ActivateSourcePart=2,_CurrentFilterType=1,
    _CurrentFilterAlphaBetaType=0,_IsPreviewAllowed=true})
local item=object("cGUIArmorSeriesListParts.ListDispInfo",{["<Series>k__BackingField"]=37,["<Gender>k__BackingField"]=0})
local preview=object("cGUIEquipPreviewParts")
local row=object("user_data.OuterArmorData.cData",{_Series=object("ArmorDef.SERIES_Serializable",{_Value=660577600}),
    _PartsType=object("ArmorDef.ARMOR_PARTS_Serializable",{_Value=2})})
local dlc=object("cGUISystemModuleDlc")
log={info=function(line) logbuf[#logbuf+1]=line end}
reframework={get_game_name=function() return test=="game" and "other" or "mhwilds" end}
re={
    on_frame=function(fn) tick=fn end,
    on_draw_ui=function(fn) draw=fn end,
    on_script_reset=function(fn) reset=fn end,
}
imgui={
    collapsing_header=function() return true end,
    text=function() end,
    button=function(name) return ui[name] end,
}
thread={
    get_id=function() return tid end,
    get_hook_storage=function()
        if test=="bad_storage" then error("absent") end
        return frames[#frames]
    end,
}
sdk={
    get_tdb_version=function() return test=="version" and 123 or 81 end,
    find_type_definition=function(name) calls=calls+1 return types[name] end,
    get_managed_singleton=function(name)
        addresses=addresses+1
        if name=="app.SaveDataManager" then return save end
    end,
    get_thread_context=function() return test=="thread" and 0 or tid+50 end,
    to_int64=function(v) return v end,
    is_managed_object=function(v) return type(v)=="table" and v.cls~=nil and not v.expired end,
    to_managed_object=function(v) assert(v.cls) return v end,
    hook=function(m, pre, post)
        if test=="partial" and count==6 then error("hook failure") end
        local name=m:get_name()
        if name=="checkUnowned" and m:get_declaring_type()==td("app.savedata.cAppearanceMySet") then name="myset" end
        assert(not hooks[name] and m:get_function()~=0)
        hooks[name]={pre,post}
        count=count+1
    end,
}

local function has(fragment)
    return table.concat(logbuf,"\n"):find(fragment,1,true)~=nil
end
local function requireLine(fragment)
    assert(has(fragment),"missing " .. fragment .. "\n" .. table.concat(logbuf,"\n"))
end
local function flush(n)
    for _=1,n or 300 do tick() end
end
local function run(name,args,retval,inner)
    local h=assert(hooks[name],name)
    local source={}
    for k,v in pairs(args) do source[k]=v end
    frames[#frames+1]={}
    assert(h[1](args)==nil)
    for k,v in pairs(source) do assert(args[k]==v,"argument changed") end
    for k,v in pairs(args) do assert(source[k]==v,"argument changed") args[k]=nil end
    if inner then inner() end
    assert(h[2](retval)==retval,"return changed " .. name)
    table.remove(frames)
end
local function have(value)
    run("isHaveOuterArmor",{1,37,2,0,0xffffffff},value or 0x76000000,function()
        run("getDlcItemState",{1,dlc,4,37},0xffffffff)
    end)
end
local function nativeWear()
    run("setCurrentOuterArmor",{1,2,37,0},0x7722,function()
        assert(armor[3].data.Series==0)
        armor[3].data.Series, armor[3].data.Gender=37,0
    end)
    assert(armor[3].data.Series==37 and armor[3].data.Gender==0)
end
local function sample()
    run("setupArmorSeriesCore",{1,list},0x99887766,have)
    run("isVisibleItem",{1,list,item,2},0xafff0001,function() have(0x445501) end)
    run("updatePreview",{1,list},0,function()
        run("setOuterArmor",{1,preview,row,0,1},0x70)
    end)
    run("decide",{1,list,16},0x6611,nativeWear)
    run("getOwnedOuterArmorCount",{1,-1},0)
    run("getOuterArmorFlag",{1,equip,2,37,0},0x88000000)
    run("getDlcItemState",{1,dlc,5,37},0)
end
local function status()
    ui["Log armor probe status"]=true
    draw()
    ui["Log armor probe status"]=false
end

local function exercise()
    if test=="product" then _G[product]=true end
    dofile(script)
    if has("BLOCKED") then
        if test=="partial" then
            assert(count==6)
            run("setupArmorSeriesCore",{1,list},0x3377)
            flush()
            assert(not has("BUILD#"))
        else
            local expected={product=true,game=true,version=true,signature=true,wrong_field=true,
                alias=true,stub=true,enum=true}
            assert(expected[test] and count==0,table.concat(logbuf,"\n"))
        end
        return
    end
    assert(count==13)
    requireLine("QUEUED queued=13/13")
    local lookups=calls
    if test=="normal" or test=="nested" then
        sample()
        assert(not has("HAVE#"),"synchronous log")
        flush()
        requireLine("BUILD#1 f=0 via=- part=2 filter=1 ab=0")
        requireLine("HAVE#2 f=0 via=BUILD#1 s=37 p=2 g=0 slot=-1 result=0")
        requireLine("DLC#3 f=0 via=HAVE#2 type=4 key=37 result=-1")
        requireLine("VISIBLE#4 f=0 via=- s=37 p=2 g=0 result=1")
        requireLine("via=VISIBLE#4 s=37 p=2 g=0 slot=-1 result=1")
        requireLine("allowed=1")
        requireLine("fixedS=660577600 fixedP=2 g=0 flag=1")
        requireLine("via=DECIDE#9 s=37 p=2 g=0 before=0/-1,0/-1,0/-1,0/-1,0/-1 after=0/-1,0/-1,37/0,0/-1,0/-1")
        requireLine("slot=-1 result=0")
        requireLine("FLAG#12 f=0 via=- s=37 p=2 g=0 result=0")
        assert(not has("type=5") and addresses==2)
        if test=="nested" then
            run("decide",{1,list,0},0,function()
                run("updatePreview",{1,list},0,have)
                have()
            end)
            flush()
            requireLine("via=PREVIEW#14 s=37")
            requireLine("via=DECIDE#13 s=37")
        end
    elseif test=="load" then
        run("setupForContinue",{1,equip},1,function()
            run("checkUnowned",{1,set,0,1,-1},1,function()
                have()
                armor[3].data.Series=37
                armor[3].data.Gender=1
            end)
        end)
        run("myset",{1,myset,0},0,function() run("checkUnowned",{1,set,5,0,0},0) end)
        flush()
        requireLine("via=CONTINUE#1 flag=1 slot=-1 before=0/-1")
        requireLine("after=0/-1,0/-1,37/1,0/-1,0/-1 result=1")
        requireLine("via=MYSET#5 flag=0 slot=0 before=")
        requireLine("via=CHECK#2")
    elseif test=="threads" then
        run("setupArmorSeriesCore",{1,list},0,function()
            tid=27
            have()
            tid=90
            have()
        end)
        flush()
        requireLine("HAVE#2 f=0 via=-")
        requireLine("HAVE#4 f=0 via=BUILD#1")
    elseif test=="limits" or test=="queue" then
        for i=1,1000 do run("isHaveOuterArmor",{1,37,0,1,-1},i) end
        status()
        requireLine("capped=995")
        requireLine("HAVE=1000")
        flush(4)
        assert(#logbuf==5)
        if test=="queue" then
            ui["Sample next armor actions"]=true
            for _=1,50 do
                draw()
                for i=1,6 do run("getOuterArmorFlag",{1,equip,2,37,1},i) end
            end
            status()
            requireLine("pending=128")
            assert(not has("dropped=0 BUILD=0 VISIBLE=0 PREVIEW=0 MODEL=0 DECIDE=0 WEAR=0 COUNT=0 HAVE=1000 FLAG=300"))
        else
            flush(1796)
            run("isHaveOuterArmor",{1,44,1,1,-1},0)
            flush()
            requireLine("f=1800 via=- s=44")
        end
    elseif test=="lost" then
        save.data.CurrentUserDataIndex=-1
        run("setCurrentOuterArmor",{1,2,37,0},0)
        flush()
        requireLine("before=? after=?")
    elseif test=="expired" then
        run("checkUnowned",{1,set,0,0,0},0,function() set.expired=true end)
        flush()
        requireLine("after=? result=0")
    elseif test=="invalid" then
        run("isVisibleItem",{1,set,item,2},0x3344)
        run("isVisibleItem",{1,list,nil,4},0x3322)
        flush()
        requireLine("GAP VISIBLE receiver")
        requireLine("s=? p=4 g=? result=?")
    elseif test=="bad_storage" or test=="thread" then
        sample()
        flush()
        requireLine("GAP hook context")
        assert(not has("WEAR#") and addresses==0)
    elseif test=="duplicate" then
        dofile(script)
        requireLine("ALREADY_LOADED")
        assert(count==13)
    elseif test=="reset" then
        reset()
        sample()
        flush()
        requireLine("RESET ")
        assert(not has("DECIDE#") and addresses==0)
    elseif test=="product_late" then
        _G[product]=true
        sample()
        flush()
        requireLine("BLOCKED gameplay mod loaded later")
        assert(not has("DECIDE#") and addresses==0)
    else
        error("expected rejection " .. test)
    end
    assert(calls==lookups, "metadata lookup inside probe")
end
exercise()
assert(invalid==0 and attempted==0)
print("PASS " .. test)
