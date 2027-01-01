-- Offline fixture only. Input metadata comes from the full indexed export; every object below is simulated.
local script, scenario = arg[1], arg[2]
local handle = assert(io.open(script, "rb"))
local source = handle:read("a")
handle:close()
local name = "MHWilds_CustomRandomMealSkills"
local file = name .. ".json"
local guard = "__" .. name
local function load_mod()
    -- Only the numerical tests need to enumerate internal probability masses.
    -- All UI, lifecycle and submission tests run the release file verbatim.
    if scenario~="math" and scenario~="combinations" and scenario~="matrix" then
        return dofile(script)
    end
    return assert(load(source .. [=[
return {plan=plan, reason=reason, product=product, choose=choose, masses=masses,
        random_point=random_point, stage=stage, view=function() return view end}
]=], "@meal"))()
end

if scenario == "combinations" then
    local mod = load_mod()
    math.randomseed(883, 12)
    -- Directly enumerate legal ordered pairs from the source rows, independently
    -- of the mod's mass calculations and its menu's cached compatibility tables.
    for trial = 1, 400 do
        local allowed, groups = {[1]=true, [2]=true}, {}
        for i = 3, 19 do
            allowed[i] = math.random(0, 5) ~= 0
            if math.random(0, 1) == 1 then groups[i] = math.random(1, 6) end
        end
        groups[1], groups[2] = 1, 2
        local pools = {{}, {}}
        for _, pool in ipairs(pools) do
            for i = 1, math.random(0, 50) do
                pool[i] = {id=math.random(0, 20), weight=math.random(0, 7)}
            end
        end
        local legal = {[0]=true}
        local function usable(row)
            return row.weight > 0 and allowed[row.id] and row.id > 2
                and groups[row.id] ~= 1 and groups[row.id] ~= 2
        end
        for _, x in ipairs(pools[1]) do
            for _, y in ipairs(pools[2]) do
                if usable(x) and usable(y) and x.id ~= y.id
                    and (not groups[x.id] or groups[x.id] ~= groups[y.id]) then
                    legal[21*x.id+y.id], legal[21*x.id], legal[y.id] = true, true, true
                end
            end
        end
        local view = mod.plan(1, 2, pools, allowed, groups)
        for x = 0, 20 do
            for y = 0, 20 do
                local ok = mod.reason(view,x,y,groups) == nil
                assert(ok == (legal[21*x+y] == true), ("case=%d x=%d y=%d"):format(trial,x,y))
                if ok and (x ~= 0 or y ~= 0) then
                    local pair=mod.choose(view,x,y,math.random)
                    assert(legal[21*pair.a+pair.b] and (x==0 or x==pair.a) and (y==0 or y==pair.b))
                end
            end
        end
    end
    print("PASS combinations")
    return
end

if scenario == "math" then
    local a = load_mod()
    local U = 0x100000000
    local function product(x, y, h, l)
        local hi, lo = a.product(x, y)
        assert(h == hi and l == lo)
    end
    product(U, U, U, 0)
    product(U-1, U-1, U-2, 1)
    product(U, 0, 0, 0)
    product(1, U-1, 0, U-1)
    local function pool(...)
        local values, rows = {...}, {}
        for i = 1, #values, 2 do rows[#rows+1] = {id=values[i], weight=values[i+1]} end
        return rows
    end
    local eligible = {[1]=true,[2]=true,[3]=true,[4]=true,[5]=true,[6]=true,[7]=true,[8]=true,[9]=true}
    local family = {[1]="A",[9]="A",[6]="B",[7]="B"}
    local one = pool(3,3, 1,23, 4,5, 3,3, 5,0, 6,7, 9,2, 99,4)
    local two = pool(3,17, 4,3, 2,99, 5,5, 3,7, 7,1, 8,2, 99,6)
    local view = a.plan(1,2,{one,two},eligible,family)
    for _, pair in ipairs(view.outcomes) do
        print("PAIR", pair.a, pair.b, pair.hi, pair.lo)
    end
    assert(not view.seen[1][1] and not view.seen[1][5] and not view.seen[1][9] and not view.seen[1][99])
    assert(a.reason(view,1,5,family):find("食材"))
    assert(a.reason(view,9,5,family):find("互斥"))
    assert(a.reason(view,3,3,family):find("重复"))
    assert(a.reason(view,6,7,family):find("同一组"))
    assert(a.reason(view,5,3,family):find("交换"))
    assert(a.reason(view,5,8,family):find("只能出现在槽位 2"))
    assert(a.reason(view,nil,5,family):find("旧版"))
    assert(not a.reason(view,3,4,family))
    assert(not a.reason(nil,0,0,family))
    assert(not pcall(a.choose,view,0,0,math.random))
    assert(not pcall(a.choose,view,6,7,math.random))
    local fixed = a.choose(view,3,4,function() error("dual lock used RNG") end)
    assert(fixed.a==3 and fixed.b==4)
    local sparse = a.plan(1,2,{pool(4,0),pool(3,5)},eligible,family)
    assert(#sparse.outcomes == 0 and a.reason(sparse,4,0,family))
    assert(not pcall(a.masses,pool(3,-1),{}))
    assert(not pcall(a.masses,pool(3,0x7fffffff,4,1),{}))
    local only = a.plan(1,2,{pool(3,1),pool(4,1)},eligible,family)
    assert(only.outcomes[1].hi==U and only.outcomes[1].lo==0)
    local h,l = a.random_point(U,0,function(_,n) return n end)
    assert(h == U-1 and l == U-1)
    h,l = a.random_point(0,17,function(_,n) return n end)
    assert(h==0 and l==16)
    local stream = {1,99, 0,123}
    h,l = a.random_point(1,99,function() return table.remove(stream,1) end)
    assert(h==0 and l==123)
    assert(not pcall(a.random_point,1,1,function(_,n) return n end))
    math.randomseed(276,1931)
    for _, lock in ipairs({{3,0},{0,5}}) do
        local counts = {}
        for _ = 1,50000 do
            local pair = a.choose(view,lock[1],lock[2],math.random)
            assert((lock[1]==0 or pair.a==lock[1]) and (lock[2]==0 or pair.b==lock[2]))
            local free = lock[1]==0 and pair.a or pair.b
            counts[free] = (counts[free] or 0)+1
        end
        for id,n in pairs(counts) do print("FREQ",lock[1],lock[2],id,n) end
    end
    print("PASS math")
    return
end

local types, constants, methods = {}, {}, {}
local manager, playerManager
local lookup_count, cooking, create, edits, faults, draws = 0, false, 0, 0, {}, 0
local on_frame, on_ui, on_reset, on_save
local hooks, stack, messages, disk = {}, {}, {}
local thread_id, depth, fonts, pushed, interactions, options = 1, 0, 0, 0, {}, {}
local MAIN, QUICK = "app.GUI090200PartsMainList", "app.GUI090203PartsMainList"
local MYSET = "app.GUI090200PartsMysetList"
local CONTENT = "app.GUI090200PartsMysetContents"
local CONFIRM, EXEC = "app.GUI090200.<>c__DisplayClass79_0", "app.FacilityDining"
local EFFECT, BITSET = "app.cMealEffect", "ace.Bitset`1<app.MealDef.SKILL>"
local SKILL, TABLE, BASE = "app.MealDef.SKILL", "app.MealDef.RANDOM_SKILL_TBL_Fixed", "app.MealDef.PORTABLE_FOOD"
local function clone(t)
    if type(t) ~= "table" then return t end
    local out = {}
    for k,v in pairs(t) do out[k] = clone(v) end
    return out
end

local function td(name)
    assert(name and name~="", "empty class")
    if not types[name] then
        local t = {name=name, visible={}, fields={}, methods={}}
        function t:get_full_name() return self.name end
        function t:get_parent_type() return self.parent end
        function t:is_a(other) return self == other or (self.parent and self.parent:is_a(other)) or false end
        function t:is_enum() return self.parent == types["System.Enum"] end
        function t:get_method(sig) return self.methods[sig] end
        function t:get_field(key) return self.fields[key] end
        function t:get_fields()
            local list = {}
            for _,f in pairs(self.fields) do list[#list+1]=f end
            return list
        end
        function t:get_methods() return self.visible end
        types[name] = t
    end
    return types[name]
end

for line in io.lines() do
    local c = {}
    for token in (line:gsub("\r$","") .. "\t"):gmatch("([^\t]*)\t") do c[#c+1]=token end
    local t, n = td(c[2]), c[3]
    if c[1]=="T" then
        if n~="" then t.parent = td(n) end
    elseif c[1]=="F" then
        local f = {value=tonumber(c[7])}
        function f:get_name() return n end
        function f:get_declaring_type() return t end
        function f:get_type() return td(c[4]) end
        function f:is_static() return c[5]=="1" end
        function f:is_literal() return c[6]=="1" end
        function f:get_data(obj)
            if self:is_static() and n=="_Instance" then
                if c[4]=="app.VariousDataManager" and (scenario=="manager_slot" or scenario=="no_manager_getter") then
                    return manager
                end
                if c[4]=="app.PlayerManager" and scenario=="reader_slot" then return playerManager end
            end
            if self:is_static() then return self.value end
            assert(obj and obj.kind:is_a(t),t.name.."."..n)
            if n == faults.field then error("access denied") end
            return obj.fields[n]
        end
        if f:is_static() and f:is_literal() and f.value then
            constants[t.name] = constants[t.name] or {}
            constants[t.name][n] = f.value
        end
        t.fields[n]=f
    elseif c[1]=="M" then
        local sig, params = c[4], {}
        for p in c[9]:gmatch("[^;]+") do params[#params+1]=td(p) end
        local m = {owner=t, name=n, sig=sig, address=tonumber(c[7],16), byref=c[8]=="1"}
        function m:get_name() return n end
        function m:get_declaring_type() return t end
        function m:get_function() return self.address end
        function m:get_return_type() return td(c[5]) end
        function m:is_static() return c[6]=="1" end
        function m:get_num_params() return #params end
        function m:get_param_types() return params end
        function m:call(obj,...)
            assert((self:is_static() and obj == nil) or (obj and obj.kind:is_a(t)),sig)
            assert(select("#",...) == #params,sig)
            return assert(methods[t.name.."."..sig],sig)(obj,...)
        end
        if scenario=="signature" and t.name==EXEC and n=="execute" then params[2]=td("System.Single") end
        t.methods[sig]=m
        if m.address~=0 and not (scenario=="stub" and t.name==EXEC and n=="execute") then
            t.visible[#t.visible+1]=m
            if scenario=="alias" and t.name==EXEC and n=="execute" then t.visible[#t.visible+1]=m end
        end
    end
end

local next_address=100
local function obj(k, fields)
    next_address=next_address+1
    local v={kind=td(k), fields=fields or {},addr=next_address}
    function v:get_type_definition() assert(not self.expired) return self.kind end
    function v:get_address() return self.addr end
    function v:add_ref() assert(self.draft) self.retained=true return self end
    return v
end

local function array(kind,values)
    local v=obj(kind.."[]")
    v.values=values
    function v:get_size() return #self.values end
    function v:get_element(i)
        assert(i>=0 and i<#self.values,"bad array index")
        local value=self.values[i+1]
        if type(value)~="number" then return value end
        if faults.numeric then return value end
        if kind:match("^System%.") then return obj(kind,{m_value=value}) end
        return obj(kind,{value__=value})
    end
    return v
end

local function excel(name, rows)
    return obj("app.user_data."..name,{_Values=array("ace.user_data.ExcelUserData.cData",rows)})
end
local function code(id)
    return "SKILL_"..string.format("%03d", id+2)
end
local function fixed_id(id)
    return constants[SKILL.."_Fixed"][code(id)] or 0
end
local function meal_row(base)
    return obj("app.user_data.MealData.cData", {
        ["<PortableFoodType>k__BackingField"]=base,["<MealSkill>k__BackingField"]=array(SKILL,{0,0}),
        _RandomTable=array(TABLE,{0,0})})
end
local function food_row(item,main,fixed,key)
    return obj("app.user_data.FoodData.cData", {
        ["<ItemId>k__BackingField"]=item,_IsMain=main,["<MealSkill>k__BackingField"]=fixed,
        _MealSkill=fixed_id(fixed),_RandomTable=array(TABLE,{key,0})})
end
local function random_row(key,id,weight)
    return obj("app.user_data.MealSkillRandomTable.cData", {
        _RandomTable=key,["<MealSkill>k__BackingField"]=id,_MealSkill=fixed_id(id),_RandomValue=weight,
        _Attack=200+id,_Defence=300+id,_Health=id,_Stamina=id,_AttrResist=id})
end
local food = {food_row(100,true,4,2),food_row(101,false,11,1),food_row(102,true,6,1)}
local base = {meal_row(0),meal_row(1),meal_row(2)}
local pool = {
    random_row(2,4,6),random_row(2,3,7),random_row(2,5,11),random_row(2,22,10),
    random_row(2,23,9),random_row(2,5,2),random_row(2,25,0),random_row(2,40,2),
    random_row(1,22,10),random_row(1,23,10),random_row(1,24,15),random_row(1,11,10),
    random_row(1,25,10),random_row(4,17,99),random_row(2,33,1)
}
local skill_rows = {}
for i=1,39 do
    skill_rows[i]=obj("app.user_data.MealSkillData.cData",{["<MealSkill>k__BackingField"]=i,
        _MealSkill=fixed_id(i),_Name=obj("System.Guid",{id=i})})
end
if scenario=="matrix" then
    -- Synthetic permutations of the two pools. 12 skills are shared, four
    -- families can conflict with the first ingredient, one skill is unique.
    food,pool={},{}
    for i=1,10 do food[i]=food_row(300+i,true,i,1+(i+1)%2) end
    for i=11,16 do food[i]=food_row(300+i,false,i,1) end
    for i=1,13 do pool[#pool+1]=random_row(1,19+i,i) end
    for i=1,12 do pool[#pool+1]=random_row(2,19+i,21-i) end
    for i=1,4 do pool[#pool+1]=random_row(2,2*i,7) end
end
local setting=obj("app.user_data.FacilityDiningSetting",{
    _MealData=excel("MealData",base), _FoodData=excel("FoodData",food),
    _MealSkill=excel("MealSkillData",skill_rows), _MealSkillRandomTable=excel("MealSkillRandomTable",pool)})
manager=obj("app.VariousDataManager",{
    _Setting=obj("app.user_data.VariousDataManagerSetting",{
        _FacilitySetting=obj("app.user_data.FacilitySetting",{_FacilityDiningSetting=setting})})})
methods["ace.GAElement`1<app.VariousDataManager>.get_Instance()"]=function()
    if scenario=="manager_slot" then error("invoke unavailable") end
    return manager
end
methods["app.MealUtil.getFoodDataFromItemId(app.ItemDef.ID)"]=function(_,id)
    for _,f in ipairs(food) do if f.fields["<ItemId>k__BackingField"]==id then return f end end
end
methods["app.ItemDef.isValid(app.ItemDef.ID)"]=function(_,id) return id>=0 and id<974 end
methods["app.MealDef.isValid(app.MealDef.SKILL)"]=function(_,id) return id>=1 and id<=39 end
methods["via.gui.message.get(System.Guid, via.Language)"]=function(_,guid,lang)
    assert(lang==13)
    if faults.names then return nil end
    return "技能"..guid.fields.id
end

local flag_keys={"<SkillFlag>k__BackingField","<SkillEnabeFlag>k__BackingField"}
local function empty_bits()
    return obj(BITSET,{_Value=array("System.UInt32",{0,0})})
end
local function add_skill(v,id)
    for i,x in ipairs(v.fields._SkillEnum.values) do
        if x==0 then
            v.fields._SkillEnum.values[i]=id
            for j,key in ipairs(flag_keys) do
                if not faults.bits or j~=2 or not v.draft then
                    local words=v.fields[key].fields._Value.values
                    local idx=1+(id >> 5)
                    words[idx]=words[idx] | (1 << (id & 31))
                end
            end
            return
        end
    end
end
local function effect(skills)
    local e=obj(EFFECT,{_SkillEnum=array(SKILL,{0,0,0,0,0}),_AttrResistAdd=array("System.Single",{1,2,3,4,5,6}),
        _MaxHealthAdd=50,_MaxStaminaAdd=25,_AttackAdd=4,_DefenceAdd=7,_DurationTimer=70.0,
        ["<DurationSec>k__BackingField"]=85.125,
        [flag_keys[1]]=empty_bits(),[flag_keys[2]]=empty_bits()})
    for _,sk in ipairs(skills) do add_skill(e,sk) end
    return e
end
td(EFFECT).create_instance=function(self,simplify)
    assert(not simplify)
    create=create+1
    if faults.create then return nil end
    local e=effect({})
    e.draft=true
    e.fields["<DurationSec>k__BackingField"]=0
    return e
end
methods[EFFECT..".copyFrom(app.cMealEffect)"]=function(e,original)
    assert(e.draft and e.retained and e~=original and not original.draft)
    if faults.during_copy then faults.during_copy() end
    for _,k in ipairs({"_MaxHealthAdd","_MaxStaminaAdd","_AttackAdd","_DefenceAdd","_DurationTimer"}) do
        e.fields[k]=original.fields[k]
    end
    e.fields._AttrResistAdd.values=clone(original.fields._AttrResistAdd.values)
    e.fields._SkillEnum.values=clone(original.fields._SkillEnum.values)
    for _,k in ipairs(flag_keys) do e.fields[k].fields._Value.values=clone(original.fields[k].fields._Value.values) end
    if faults.alias then e.fields._SkillEnum=original.fields._SkillEnum end
    if faults.cross_alias then e.fields[flag_keys[1]]=original.fields[flag_keys[2]] end
    if faults.shared_bits then e.fields[flag_keys[2]].fields._Value=e.fields[flag_keys[1]].fields._Value end
    if faults.shared_resists then e.fields._AttrResistAdd=original.fields._AttrResistAdd end
    if faults.copy then e.fields._AttackAdd=e.fields._AttackAdd+1 end
    if faults.resist then e.fields._AttrResistAdd.values[5]=100 end
end
methods[EFFECT..".setDurationSec(System.Single)"]=function(e,t)
    assert(e.draft)
    if not faults.duration then e.fields["<DurationSec>k__BackingField"]=t end
end
methods[EFFECT..".resetMealSkill()"]=function(e)
    assert(e.draft)
    e.fields._SkillEnum.values={0,0,0,0,0}
    for _,k in ipairs(flag_keys) do e.fields[k].fields._Value.values={0,0} end
end
methods[EFFECT..".addSkill(app.MealDef.SKILL)"]=function(e,id)
    assert(e.draft)
    if faults.add then error("add failed") end
    add_skill(e,id)
    if faults.after_add then faults.after_add(e,id) end
end
local function signature(v)
    local e=v.fields
    return table.concat({e._MaxHealthAdd,e._MaxStaminaAdd,e._AttackAdd,e._DefenceAdd,e._DurationTimer,
        e["<DurationSec>k__BackingField"],table.concat(e._AttrResistAdd.values,",")},"|")
end
local function skills(v)
    local e=v.fields
    return table.concat(e._SkillEnum.values,",").."|"..table.concat(e[flag_keys[1]].fields._Value.values,",")
        .."|"..table.concat(e[flag_keys[2]].fields._Value.values,",")
end

local menu=obj(MAIN,{["<_PortableFoodType>k__BackingField"]=0,["<_AddFoodsIndex>k__BackingField"]=array("System.Int32",{0,1})})
local quick=obj(QUICK,{["<_PortableFoodType>k__BackingField"]=0,["<_AddFoodsIndex>k__BackingField"]=array("System.Int32",{0,1}),
    ["<_UseAddFoods>k__BackingField"]=true,["<_AddFoodsNum>k__BackingField"]=2})
local info=obj("app.cMealMySetUse",{["<PortableFoodType>k__BackingField"]=0,["<AddFoods>k__BackingField"]=array("app.ItemDef.ID",{100,101})})
local myset=obj(MYSET,{["<_MysetData>k__BackingField"]=info})
local shown=obj(CONTENT,{["<_PortableFoodType>k__BackingField"]=0,["<_AddFoods>k__BackingField"]=array("System.Int32",{0,1})})
local confirm=obj(CONFIRM,{mysetData=info})
local dining=obj(EXEC,{["<MealInfo>k__BackingField"]=info})
local configs_written, texts, inside = 0, {}, 0
local function has(items,fragment)
    for _,s in ipairs(items) do if s:find(fragment,1,true) then return true end end
    return false
end

log={info=function(s) messages[#messages+1]=s end}
reframework={get_game_name=function() return scenario=="game" and "other" or "mhwilds" end}
re={
    on_frame=function(cb) on_frame=cb end,
    on_script_reset=function(cb) on_reset=cb end,
    on_draw_ui=function(cb) on_ui=cb end,
    on_config_save=function(cb) on_save=cb end,
}
thread={
    get_id=function() return thread_id end,
    get_hook_storage=function() if not faults.storage then return stack[#stack] end end,
}
sdk={
    get_tdb_version=function() return scenario=="tdb" and 82 or 81 end,
    find_type_definition=function(n) lookup_count=lookup_count+1 return types[n] end,
    get_thread_context=function() return faults.thread and 0 or 123 end,
    to_int64=function(p) return p end,
    to_managed_object=function(o) assert(o.kind and not o.expired) return o end,
    is_managed_object=function(o) return type(o)=="table" and o.kind~=nil and not o.expired end,
    to_ptr=function(o)
        assert(o.draft and o.retained)
        if faults.on_ptr then faults.on_ptr(o) end
        if not faults.ptr then return o end
    end,
    hook=function(m,pre,post)
        assert(m.address~=0 and not m.byref)
        local key=m.owner.name.."."..m.name
        assert(not hooks[key],"double hook")
        if scenario=="queue" and key==EXEC..".execute" then error("queue failure") end
        if scenario=="rejected" and key==EXEC..".execute" then return false end
        hooks[key]={pre,post}
    end,
}
fs={glob=function() return {} end,read=function(path) assert(path==file) return disk and "saved" or "" end}
json={
    load_string=function(data) assert(data=="saved") return clone(disk) end,
    dump_file=function(path,value)
        assert(path==file)
        configs_written=configs_written+1
        if faults.io then return false end
        disk=clone(value)
        return true
    end,
}
imgui={
    load_font=function(path,sz) assert(path==name.."/NotoSansSC-Regular.otf" and sz>=14) return 0 end,
    push_font=function(h) assert(h==0) fonts=fonts+1 end,
    pop_font=function() fonts=fonts-1 end,
    push_id=function(id) assert(id==name) pushed=pushed+1 end,
    pop_id=function() pushed=pushed-1 end,
    collapsing_header=function(_) return true end,
    checkbox=function(k,v)
        if interactions[k]~=nil then return true,interactions[k] end
        return false,v
    end,
    input_text=function(k,v) return interactions[k]~=nil,interactions[k] or v end,
    is_item_active=function() return interactions.typing==true end,
    text=function(s) if faults.ui then error("draw error") end texts[#texts+1]=s end,
    button=function(k) return interactions[k]==true end,
    separator=function() end,
    combo=function(k,c,values)
        assert(values[c],"bad combo preview")
        options[k]=clone(values)
        local action=interactions[k]
        if action then
            if type(action)=="number" then return true,action end
            for i,v in ipairs(values) do
                local visible = v:match("^(.-)##") or v
                if visible==action or visible:match("^(.-)（") == action then return true,i end
            end
            error("unavailable choice "..tostring(action))
        end
        return false,c
    end,
}

local function ui(changes)
    interactions,options,texts=changes or {},{},{}
    on_ui()
    assert(pushed==0 and fonts==0,"unbalanced GUI")
    return texts
end
local function event(owner,n,args,retval,inside)
    local callbacks=assert(hooks[owner.."."..n],owner.."."..n)
    local originals={}
    for i,v in pairs(args) do originals[i]=v end
    stack[#stack+1]={}
    assert(callbacks[1](args)==nil,"original skipped")
    for i,v in pairs(originals) do
        if i==3 and owner==EXEC and not arg[3] then
            if args[i]~=v then assert(args[i].draft) end
        else
            assert(args[i]==v,"unrelated argument changed")
        end
    end
    if inside then inside(args) end
    assert(callbacks[2](retval)==retval,"return value changed")
    assert(not next(stack[#stack]),"hook storage retained objects")
    table.remove(stack)
end
local function refresh(obj)
    event(obj.kind.name,"getCurrentMealEffect",{123,obj,0},0xabcd)
end
local function apply(orig,level)
    local actual=orig
    local before,values=skills(orig),signature(orig)
    event(EXEC,"execute",{123,dining,orig,level or 2},0x9675,function(args)
        actual=args[3]
        if actual~=orig then
            local held=stack[#stack][guard]
            assert(actual.draft and actual.retained and held and held:get_address()==actual:get_address())
            assert(signature(actual)==values,"non-skill effects changed")
            edits=edits+1
        end
    end)
    cooking=cooking or true
    assert(skills(orig)==before and signature(orig)==values,"modified native meal")
    return actual
end
local wrappers={
    [MAIN]="<execute>b__85_1",[QUICK]="<execute>b__46_1",[CONFIRM]="<executeMyset>b__1"
}
local function cooking_event(ev,inner,index)
    return event(ev.kind.name,wrappers[ev.kind.name],{123,ev,index or 0},0x12345678,inner)
end
local function cook(ev,orig,index,level)
    local out
    cooking_event(ev,function() out=apply(orig,level) end,index)
    return out
end
local function check(out,want)
    assert(skills(out)==skills(effect(want)),skills(out).." expected "..table.concat(want,","))
end

-- The optional probe exercises these same indexed declarations and simulated game objects.
if arg[3] then
    assert(loadfile(arg[3]))({
        load=function() assert(load(source, "@probe"))() end,
        messages=messages, has=has, hooks=hooks, guard=guard,
        scenario=scenario, cooking=cooking_event, event=event, apply=apply, effect=effect,
        add=add_skill, menu=menu, quick=quick, confirm=confirm, food=food, faults=faults,
        frame=function() on_frame() end, reset=function() on_reset() end,
        tid=function(v) thread_id=v end,
        lookups=function() return lookup_count end,
    })
    assert(create==0 and edits==0 and configs_written==0 and not on_ui)
    print("PASS "..scenario)
    return
end

if scenario=="corrupt" then disk={version=901} end
if scenario=="missing_reader" then types["app.cHunterMealEffect"]=nil end
if scenario=="reader_slot" then td("ace.GAElement`1<app.PlayerManager>").methods["get_Instance()"]=nil end
if scenario=="no_manager_getter" or scenario=="no_manager" then
    local baseType=td("ace.GAElement`1<app.VariousDataManager>")
    baseType.methods["get_Instance()"]=nil
    if scenario=="no_manager" then baseType.fields._Instance=nil end
end
if scenario=="shuffled" then
    -- UI slots index the array. Source _Index values are not a sorted sequence.
    food[1],food[3]=food[3],food[1]
    food[1].fields._Index,food[2].fields._Index,food[3].fields._Index=0,10,5
    menu.fields["<_AddFoodsIndex>k__BackingField"].values[1]=2
end
if scenario=="sparse" or scenario=="extra" then
    disk={version=1,current=3,enabled=true,presets={}}
    for i=1,5 do disk.presets[i]={name="P"..i,slot1=0,slot2=0} end
    if scenario=="sparse" then disk.presets[3]=nil else disk.presets[8]=disk.presets[5] end
end
if scenario=="names" then faults.names=true end
local mod=load_mod()
if scenario=="game" or scenario=="tdb" or scenario=="alias" or scenario=="stub" or scenario=="no_manager"
    or scenario=="signature" or scenario=="corrupt" or scenario=="sparse" or scenario=="extra" then
    assert(not next(hooks),table.concat(messages,"\n"))
    ui()
    if scenario=="sparse" or scenario=="extra" then assert(configs_written==0 and has(texts,"保留原文件"))
    elseif scenario=="corrupt" then assert(configs_written==0 and disk.version==901 and has(texts,"保留原文件"))
    else assert(has(texts,"保留原版流程")) end
    print("PASS "..scenario)
    return
end
if scenario=="queue" or scenario=="rejected" then
    assert(not hooks[EXEC..".execute"] and has(messages,"未启用"))
    cooking_event(menu,function() refresh(menu) end)
    assert(not has(ui(),"食材技能    ") and create==0 and edits==0)
    print("PASS "..scenario)
    return
end
assert(hooks[EXEC..".execute"],table.concat(messages,"\n"))
local before_lookup=lookup_count
local native=effect({4,22,11,23})
local A,B="随机技能槽位 1","随机技能槽位 2"
local function select_pair(a,b)
    local function label(n) return n==0 and "保持原版随机" or ("技能"..n) end
    ui({[A]=label(a),[B]=label(b)})
    assert(not has(messages,"[string"),table.concat(messages,"\n"))
end

if scenario=="matrix" then
    local plans, possibilities = 0, 0
    for b=0,2 do
        for i=1,10 do
            for j=11,16 do
                info.fields["<PortableFoodType>k__BackingField"]=b
                info.fields["<AddFoods>k__BackingField"].values={300+i,300+j}
                for _,v in ipairs({menu,quick}) do
                    v.fields["<_PortableFoodType>k__BackingField"]=b
                    v.fields["<_AddFoodsIndex>k__BackingField"].values={i-1,j-1}
                end
                refresh(menu)
                local choices=assert(mod.view()).outcomes
                local n=#choices
                local expected=i%2==1 and 13*12 or (i<=8 and 15 or 16)*13-12
                assert(n==expected and mod.view().fixed[1]==i and mod.view().fixed[2]==j)
                plans,possibilities=plans+1,possibilities+n
                local x,y=choices[1],choices[n]
                local orig=effect({i,x.a,j,x.b})
                for _,entry in ipairs({menu,quick,confirm}) do
                    refresh(entry==confirm and myset or entry)
                    select_pair(y.a,y.b)
                    local result=cook(entry,orig)
                    assert(result~=orig,table.concat(ui()," "))
                    check(result,{i,y.a,j,y.b})
                end
            end
        end
    end
    assert(plans==180 and possibilities==30744 and edits==540)
    print("PASS "..scenario)
    return
end

refresh(menu)
ui()
assert(has(texts,"食材技能    "),table.concat(texts,"\n")..table.concat(messages,"\n"))
if scenario=="names" then
    assert(has(options[A],"SKILL_007") and has(options[B],"SKILL_026"))
    print("PASS names")
    return
end
assert(has(options[A],"技能5##") and not has(options[B],"技能5##"))
assert(has(options[B],"技能24##") and not has(options[A],"技能24##"))
for _,bad in ipairs({3,4,11,17,40}) do
    assert(not has(options[A],"技能"..bad.."##") and not has(options[B],"技能"..bad.."##"))
end
assert(not has(options[A],"技能25##"))
assert(has(options[A],"技能33##") and not has(options[B],"技能33##"))

if scenario=="faults" then
    select_pair(5,24)
    local sweep=dofile("tests/native/faults.lua")
    sweep("meal",function()
        on_frame()
        refresh(menu)
        return function() return cook(menu,native) end,function(out,normal)
            if normal then assert(out~=native) end
            if out~=native then check(out,{4,5,11,24}) end
            assert(#stack==0 and apply(native)==native,"authorization leaked")
            check(cook(quick,native),{4,5,11,24})
        end
    end)
elseif scenario=="journey" then
    local presets={{5,24},{0,0},{33,25},{5,0},{0,24}}
    for i,p in ipairs(presets) do
        ui({["当前预设"]=i})
        select_pair(p[1],p[2])
    end
    local enabled,number=true,5
    local session=dofile("tests/play_session.lua")
    session("meal",function(step,pick,count,mayReload)
        local route=pick(3)
        local entry=({menu,quick,confirm})[route]
        local screen=({menu,quick,myset})[route]
        if pick(9)==1 then
            enabled=not enabled
            ui({["启用自选技能"]=enabled})
            count("toggle")
        end
        if pick(3)==1 then
            number=pick(5)
            ui({["当前预设"]=number})
            count("preset")
        end
        if pick(17)==1 and mayReload then
            on_reset()
            assert(cook(entry,native)==native)
            hooks={}
            load_mod()
            before_lookup=lookup_count
            count("reload")
        end
        for _=1,pick(8) do on_frame() end
        faults.numeric=pick(2)==1
        refresh(screen)
        if enabled then
            assert(has(ui(),"食材技能"),"selection missing after reload or toggle")
        end
        local p=presets[number]
        local action=pick(15)
        local expect=enabled and number~=2 and action>8
        local out
        if action==1 then
            out=cook(entry,native,1)
        elseif action==2 then
            out=apply(native)
        elseif action==3 then
            out=cook(entry,native,0,1)
        elseif action==4 then
            cooking_event(entry,function()
                local items=info.fields["<AddFoods>k__BackingField"].values
                items[1]=102
                out=apply(native)
                items[1]=100
                assert(apply(native)==native,"late retry used an interrupted confirmation")
            end)
        elseif action==5 then
            cooking_event(entry,function()
                for _=1,4 do on_frame() end
                out=apply(native)
            end)
        elseif action==6 then
            faults.ptr=true
            out=cook(entry,native)
            faults.ptr=nil
        elseif action==7 then
            faults.during_copy=function() pool[11].fields._RandomValue=0 end
            out=cook(entry,native)
            faults.during_copy=nil
            pool[11].fields._RandomValue=15
        elseif action==8 then
            cooking_event(entry,function()
                if enabled then
                    ui({["启用自选技能"]=false})
                    ui({["启用自选技能"]=true})
                end
                out=apply(native)
            end)
        elseif action==9 then
            cooking_event(entry,function()
                cooking_event(quick,function() assert(apply(native)==native) end,1)
                thread_id=7
                assert(apply(native)==native)
                thread_id=1
                out=apply(native)
                assert(apply(native)==native,"duplicate application")
            end)
            count("nested")
        else
            out=cook(entry,native)
        end
        if expect then
            local values=out.fields._SkillEnum.values
            local a,b=values[2],values[4]
            assert(out~=native and (p[1]==0 or a==p[1]) and (p[2]==0 or b==p[2]))
            assert((a==5 or a==22 or a==23 or a==33) and (b==22 or b==23 or b==24 or b==25) and a~=b)
            check(out,{4,a,11,b})
            count("submitted")
        else
            assert(out==native,("step %d action %d overwrote the original meal"):format(step,action))
            count("preserved")
        end
        if pick(4)==1 then
            event("app.GUI090200","onClose",{123,nil},1)
            count("close")
        end
        assert(disk.enabled==enabled and disk.current==number)
        for i,pair in ipairs(presets) do
            for slot,id in ipairs(pair) do
                assert(disk.presets[i]["slot"..slot]==(id==0 and "random" or code(id)))
            end
        end
        count(({"main","quick","favorite"})[route])
        assert(#stack==0 and before_lookup==lookup_count)
    end)
elseif scenario=="all_modes" then
    local real_random=math.random
    math.random=function(lo,hi) draws=draws+1 return real_random(lo,hi) end
    for _, entry in ipairs({menu,quick,confirm}) do
        refresh(entry==confirm and myset or entry)
        local initial=draws
        select_pair(0,0)
        assert(cook(entry,native)==native and draws==initial)
        select_pair(5,0)
        local one=cook(entry,native)
        local s=one.fields._SkillEnum.values
        assert(s[2]==5 and (s[4]==22 or s[4]==23 or s[4]==24 or s[4]==25))
        check(one,{4,5,11,s[4]})
        select_pair(0,24)
        local two=cook(entry,native)
        s=two.fields._SkillEnum.values
        assert(s[4]==24 and (s[2]==22 or s[2]==23 or s[2]==5 or s[2]==33))
        check(two,{4,s[2],11,24})
        local prior=draws
        assert(prior>initial)
        select_pair(33,25)
        check(cook(entry,native),{4,33,11,25})
        assert(draws==prior,"double lock consumed RNG")
        select_pair(22,23)
        assert(cook(entry,native)==native,"matching native roll should pass through")
    end
    assert(edits==9 and #stack==0)
    assert(lookup_count==before_lookup)
elseif scenario=="shuffled" or scenario=="manager_slot" or scenario=="no_manager_getter" then
    select_pair(5,24)
    check(cook(menu,native),{4,5,11,24})
elseif scenario=="missing_execution" then
    select_pair(5,24)
    cooking_event(menu,function() end)
    assert(has(ui(),"未收到结算回调"))
    ui({["写入诊断日志"]=true})
    assert(has(messages,"CHECK v=0.1.3 state=observed code=no_execute"))
    check(cook(menu,native),{4,5,11,24})
elseif scenario=="missing_reader" then
    select_pair(5,24)
    check(cook(menu,native),{4,5,11,24})
    assert(has(ui(),"核对接口不可用"))
elseif scenario=="readback" or scenario=="reader_slot" or scenario=="late_readback" or scenario=="lost_master" then
    local PM="app.PlayerManager"
    local live=obj("app.cHunterMealEffect",{_MealEffect=native,_IsEffectActive=true})
    local hunterStatus=obj("app.cHunterStatus",{_MealEffect=live})
    local hctx=obj("app.cHunterContext",{_IsUserControl=true,["<HunterStatus>k__BackingField"]=hunterStatus})
    local hunter=obj("app.HunterCharacter",{_ContextHolder={}})
    local player=obj("app.cPlayerManageInfo",{_IsRequestedDestroy=false,["<Character>k__BackingField"]=hunter})
    local control=obj("app.cPlayerManageControl",{_PlayerInfo=player})
    local entries=array("app.cPlayerManageControl",{control})
    playerManager=obj(PM,{_PlayerList=entries})
    local reads=0
    methods["ace.GAElement`1<app.PlayerManager>.get_Instance()"]=function() reads=reads+1 return playerManager end
    methods[PM..".getMasterPlayer()"]=function()
        assert(playerManager.fields._PlayerList and control.fields._PlayerInfo,"unready master")
        return player
    end
    methods["app.cPlayerManageInfo.get_CharacterValid()"]=function() return true end
    methods["app.HunterCharacter.get_HunterContext()"]=function() return hctx end
    methods["app.cHunterStatus.get_IsNpc()"]=function() return false end
    local function verify(fragment)
        local before=reads
        ui({["核对当前餐效"]=true})
        assert(reads==before)
        on_frame()
        assert(has(ui(),fragment),fragment.." missing from "..table.concat(texts,","))
    end
    select_pair(5,24)
    local result=cook(menu,native)
    check(result,{4,5,11,24})
    assert(reads==0 and not has(ui(),"四项一致"))
    if scenario=="late_readback" or scenario=="lost_master" then
        live.fields._MealEffect=result
        local nested
        methods[PM..".getMasterPlayer()"]=function()
            if scenario=="lost_master" then
                control.fields._PlayerInfo=nil
            else
                select_pair(33,25)
                nested=cook(quick,native)
            end
            return player
        end
        ui({["核对当前餐效"]=true})
        on_frame()
        ui()
        if scenario=="lost_master" then
            assert(has(texts,"暂不可用") and not has(texts,"四项一致"),"verified stale player")
        else
            check(nested,{4,33,11,25})
            assert(has(texts,"技能33") and not has(texts,"上次核对"),"published a previous read on a newer meal")
        end
        print("PASS "..scenario)
        return
    end
    verify("与上次提交不一致")
    live.fields._MealEffect=result
    verify("四项一致")
    assert(has(texts,"两槽均已启用"))
    local count=reads
    for i=1,240 do on_frame() end
    assert(reads==count,"polled player without a request")
    result.fields[flag_keys[2]].fields._Value.values[1]=0
    verify("未全部启用")
    live.fields._IsEffectActive=false
    verify("没有生效中的餐效")
    live.fields._IsEffectActive=true
    player.fields._IsRequestedDestroy=true
    verify("暂不可用")
    player.fields._IsRequestedDestroy=false
    hctx.fields._IsUserControl=false
    verify("暂不可用")
    hctx.fields._IsUserControl=true
    local retained=hctx
    hctx=nil
    verify("暂不可用")
    hctx=retained
    control.fields._PlayerInfo=nil
    verify("暂不可用")
    control.fields._PlayerInfo=player
    playerManager.fields._PlayerList=nil
    verify("暂不可用")
    playerManager.fields._PlayerList=entries
    faults.thread=true
    verify("暂不可用")
    faults.thread=nil
    assert(edits==1 and create==1,"readback wrote another meal")
    ui({["写入诊断日志"]=true})
    assert(has(messages,"CHECK v=0.1.3 state=observed code=submitted"))
    assert(lookup_count==before_lookup)
elseif scenario=="gate" then
    select_pair(5,24)
    assert(apply(native)==native,"non-cooking event changed")
    ui({["写入诊断日志"]=true})
    assert(has(messages,"state=observed code=outside") and has(messages,"dining=1"))
    assert(cook(menu,native,1)==native,"cancel changed")
    assert(cook(menu,native,0,1)==native,"incomplete meal changed")
    assert(cook(quick,native,0,0)==native)
    local indices=menu.fields["<_AddFoodsIndex>k__BackingField"].values
    indices[2]=-1
    refresh(menu)
    assert(not has(ui(),"食材技能    ") and has(texts,"需要基础食材"))
    assert(cook(menu,native)==native)
    indices[2]=1
    quick.fields["<_UseAddFoods>k__BackingField"]=false
    assert(cook(quick,native)==native)
    quick.fields["<_UseAddFoods>k__BackingField"]=true
    quick.fields["<_AddFoodsNum>k__BackingField"]=1
    assert(cook(quick,native)==native)
    quick.fields["<_AddFoodsNum>k__BackingField"]=2
    cooking_event(menu,function()
        info.fields["<AddFoods>k__BackingField"].values[1]=102
        assert(apply(native)==native,"different selection accepted")
        info.fields["<AddFoods>k__BackingField"].values[1]=100
        assert(apply(native)==native,"same confirmation used twice")
    end)
    cooking_event(menu,function()
        local original_thread=thread_id
        thread_id=2
        assert(apply(native)==native)
        thread_id=original_thread
        cooking_event(quick,function() assert(apply(native)==native) end,2)
        check(apply(native),{4,5,11,24})
        assert(apply(native)==native)
    end)
    cooking_event(menu,function()
        for _=1,5 do on_frame() end
        assert(apply(native)==native,"stale scope")
    end)
    assert(apply(native)==native)
    assert(edits==1)
elseif scenario=="preview_updated" or scenario=="preview_ready" then
    local indices=menu.fields["<_AddFoodsIndex>k__BackingField"].values
    if scenario=="preview_ready" then indices[1]=-1 end
    event(MAIN,"getCurrentMealEffect",{123,menu,0},0xabcd,function() indices[1]=2 end)
    assert(has(ui(),"食材技能    技能6  /  技能11"),"preview ignored the final selection")
elseif scenario=="late_recipe" or scenario=="late_pool" then
    select_pair(5,24)
    local invoked=false
    faults.during_copy=function()
        invoked=true
        if scenario=="late_recipe" then
            info.fields["<AddFoods>k__BackingField"].values[1]=102
        else
            pool[3].fields._RandomValue=0
            pool[6].fields._RandomValue=0
        end
    end
    local actual=cook(menu,native)
    assert(invoked and actual==native and edits==0,"submitted an obsolete recipe or a removed skill")
    faults.during_copy=nil
    info.fields["<AddFoods>k__BackingField"].values[1]=100
    pool[3].fields._RandomValue,pool[6].fields._RandomValue=11,2
    check(cook(quick,native),{4,5,11,24})
elseif scenario=="late_stats" or scenario=="broken_draft" then
    select_pair(5,24)
    local out,oldAttack=nil,native.fields._AttackAdd
    if scenario=="late_stats" then
        faults.after_add=function(_,id)
            if id==24 then native.fields._AttackAdd=oldAttack+7 end
        end
    else
        faults.on_ptr=function(draft) draft.fields[flag_keys[2]].fields._Value.values[1]=0 end
    end
    cooking_event(menu,function()
        event(EXEC,"execute",{123,dining,native,2},0x123,function(args) out=args[3] end)
    end)
    assert(out==native,"submitted a stale or incomplete meal")
    if scenario=="late_stats" then assert(out.fields._AttackAdd==oldAttack+7) end
    faults.after_add,faults.on_ptr=nil,nil
    check(cook(menu,native),{4,5,11,24})
elseif scenario=="aborted_preview" then
    event(MAIN,"getCurrentMealEffect",{123,menu,0},0xabcd,function()
        event("app.GUI090200","onClose",{123,nil},1)
    end)
    assert(has(ui(),"上次配方"))
    quick.fields["<_AddFoodsIndex>k__BackingField"].values[1]=2
    event(MAIN,"getCurrentMealEffect",{123,menu,0},0xabcd,function() refresh(quick) end)
    assert(has(ui(),"食材技能    技能6  /  技能11"),"older menu overwrote the newer preview")
elseif scenario=="invalidated_preview" then
    select_pair(5,24)
    pool[3].fields._RandomValue=-1
    assert(cook(menu,native)==native)
    assert(not has(ui(),"食材技能    "),"stale candidates after the live table failed validation")
    pool[3].fields._RandomValue=11
    refresh(menu)
    check(cook(menu,native),{4,5,11,24})
elseif scenario=="confirmation_ui_error" then
    select_pair(5,24)
    cooking_event(menu,function()
        faults.ui=true
        ui()
        faults.ui=false
        ui()
        assert(apply(native)==native)
    end)
    ui({["写入诊断日志"]=true})
    assert(has(messages,"code=fallback") and has(texts,"沿用原版"),"stuck after interrupted menu")
    check(cook(menu,native),{4,5,11,24})
elseif scenario=="stale_failure" then
    local newer
    select_pair(5,24)
    faults.during_copy=function()
        faults.during_copy=nil
        newer=cook(quick,native)
        error("interrupted older draft")
    end
    assert(cook(menu,native)==native)
    check(newer,{4,5,11,24})
    assert(has(ui(),"（已提交）") and not has(texts,"本餐沿用原版"),"older error overwrote the newer result")
elseif scenario=="preset_changed" then
    select_pair(5,24)
    cooking_event(menu,function()
        ui({["当前预设"]=2})
        assert(apply(native)==native)
    end)
    ui({["写入诊断日志"]=true})
    assert(has(messages,"code=fallback") and has(texts,"沿用原版"),"confirmation stuck after switching presets")
elseif scenario=="nested_expiry" or scenario=="cook_expiry" then
    select_pair(5,24)
    local function wait_frames() for _=1,4 do on_frame() end end
    if scenario=="cook_expiry" then
        faults.during_copy=wait_frames
        assert(cook(menu,native)==native)
    else
        cooking_event(menu,function()
            cooking_event(quick,wait_frames,1)
            assert(apply(native)==native)
        end)
    end
    ui({["写入诊断日志"]=true})
    assert(has(messages,"code=expired") and has(texts,"确认已超时"),"stuck waiting for an expired confirmation")
    faults.during_copy=nil
    check(cook(menu,native),{4,5,11,24})
elseif scenario=="expired" then
    select_pair(5,24)
    cooking_event(menu,function()
        for _=1,3 do on_frame() end
        assert(apply(native)==native)
    end)
    ui({["写入诊断日志"]=true})
    assert(has(texts,"确认已超时") and has(messages,"code=expired"))
    check(cook(menu,native),{4,5,11,24})
elseif scenario=="late_toggle" then
    select_pair(5,24)
    cooking_event(menu,function()
        event(EXEC,"execute",{123,dining,native,2},0x9675,function(args)
            assert(args[3]~=native)
            ui({["启用自选技能"]=false})
            ui({["启用自选技能"]=true})
        end)
    end)
    ui({["写入诊断日志"]=true})
    assert(not has(texts,"上次提交") and has(messages,"code=waiting") and has(messages,"submitted=0"))
    faults.during_copy=function()
        ui({["启用自选技能"]=false})
        ui({["启用自选技能"]=true})
    end
    assert(cook(menu,native)==native,"in-flight preparation ignored toggle")
    faults.during_copy=nil
    check(cook(menu,native),{4,5,11,24})
elseif scenario=="late_confirmation" then
    select_pair(5,24)
    cooking_event(menu,function()
        event(EXEC,"execute",{123,dining,native,2},0x9675,function()
            cooking_event(quick,function() end)
        end)
    end)
    assert(has(ui(),"未收到结算回调") and not has(texts,"（已提交）"))
    check(cook(menu,native),{4,5,11,24})
elseif scenario=="interrupted" then
    select_pair(5,24)
    cooking_event(menu,function()
        ui({["启用自选技能"]=false})
        ui({["启用自选技能"]=true})
        assert(apply(native)==native,"re-enabled after confirmation")
    end)
    cooking_event(menu,function()
        faults.storage=true
        cooking_event(quick,function()
            faults.storage=false
            assert(apply(native)==native,"lost cancellation reused outer recipe")
        end,1)
    end)
    check(cook(menu,native),{4,5,11,24})
elseif scenario=="closed" then
    select_pair(5,24)
    event("app.GUI090200","onClose",{123,nil},1)
    assert(has(ui(),"上次配方"))
    pool[3].fields._RandomValue=0
    pool[6].fields._RandomValue=0
    refresh(menu)
    assert(has(ui(),"不可达") and has(options[A],"已保留"))
    assert(cook(menu,native)==native and disk.presets[1].slot1==code(5))
elseif scenario=="isolation" then
    select_pair(5,24)
    for _,key in ipairs({"cross_alias","shared_bits","shared_resists"}) do
        faults[key]=true
        assert(cook(menu,native)==native,key)
        faults[key]=nil
    end
    assert(edits==0)
elseif scenario=="ux" then
    select_pair(22,0)
    assert(has(ui(),"可搭配") and has(options[B],"技能22（冲突）"))
    select_pair(22,22)
    assert(has(ui(),"重复"))
    ui({["仅槽位 2 恢复随机"]=true})
    assert(disk.presets[1].slot2=="random" and disk.presets[1].slot1==code(22))
    on_reset()
    hooks={}
    disk.presets[1].slot1,disk.presets[1].slot2=code(24),code(5)
    mod=load_mod()
    refresh(menu)
    assert(has(ui(),"交换") and cook(menu,native)==native)
    ui({["交换两槽"]=true})
    check(cook(menu,native),{4,5,11,24})
    assert(disk.presets[1].slot1==code(5) and disk.presets[1].slot2==code(24))
    assert(disk.presets[2].slot1=="random")
elseif scenario=="editing" then
    local before=configs_written
    for i=1,12 do
        ui({["预设名称"]="自定义"..i,typing=true})
        on_frame()
    end
    assert(configs_written==before,"each keystroke wrote the file")
    for _=1,30 do on_frame() end
    assert(configs_written==before+1 and disk.presets[1].name=="自定义12")
    assert(has(ui({["预设名称"]=string.rep("名",33)}),"过长"))
    faults.io=true
    ui({["当前预设"]=2})
    faults.io=false
    ui({["重试保存"]=true})
    assert(disk.current==2)
    faults.ui=true
    ui()
    faults.ui=false
    ui()
    select_pair(5,24)
    check(cook(menu,native),{4,5,11,24})
elseif scenario=="fallbacks" then
    select_pair(5,24)
    for _,failure in ipairs({"storage","thread","ptr","alias","duration","add","bits","copy","resist","create"}) do
        faults[failure]=true
        assert(cook(menu,native)==native,failure)
        faults[failure]=nil
    end
    for _,k in ipairs({"_RandomValue","<MealInfo>k__BackingField","_RandomTable","_MealSkill","_SkillEnum",
        "<SkillEnabeFlag>k__BackingField","_AttrResistAdd","_DurationTimer","_Values"}) do
        faults.field=k
        assert(cook(menu,native)==native,k)
    end
    faults.field=nil
    for _,v in ipairs({{4,22,11},{4,11,22,23},{4,22,11,23,33},{4,17,11,23},{4,22,11,22}}) do
        local x=effect(v)
        assert(cook(menu,x)==x)
    end
    base[1].fields._RandomTable.values[2]=4
    assert(cook(menu,native)==native)
    base[1].fields._RandomTable.values[2]=0
    food[1].fields._RandomTable.values[2]=4
    assert(cook(menu,native)==native)
    food[1].fields._RandomTable.values[2]=0
    pool[3].fields._RandomValue=-1
    assert(cook(menu,native)==native)
    pool[3].fields._RandomValue=11
    food[1].fields._IsMain=false
    assert(cook(menu,native)==native)
    food[1].fields._IsMain=true
    menu.expired=true
    assert(cook(menu,native)==native)
    menu.expired=false
    native.expired=true
    assert(cook(menu,native)==native)
    native.expired=false
    assert(edits==0)
    faults.numeric=true
    check(cook(menu,native),{4,5,11,24})
elseif scenario=="presets" then
    select_pair(5,24)
    assert(disk.current==1 and disk.presets[1].slot1==code(5) and disk.presets[1].slot2==code(24))
    ui({["当前预设"]=2,["预设名称"]="第二套"})
    select_pair(23,22)
    assert(disk.current==2 and disk.presets[2].name=="第二套")
    check(cook(menu,native),{4,23,11,22})
    ui({["当前预设"]=1})
    check(cook(menu,native),{4,5,11,24})
    local idem=create
    load_mod()
    assert(create==idem and lookup_count==before_lookup)
    on_reset()
    assert(cook(menu,native)==native)
    hooks={}
    _G[guard]=nil
    mod=load_mod()
    refresh(shown)
    check(cook(confirm,native),{4,5,11,24})
    ui({["启用自选技能"]=false})
    assert(not disk.enabled and cook(menu,native)==native)
    ui({["启用自选技能"]=true})
    check(cook(quick,native),{4,5,11,24})
    ui({["两槽恢复原版随机"]=true})
    assert(disk.presets[1].slot1=="random" and disk.presets[2].slot1==code(23))
    assert(cook(menu,native)==native)
    faults.io=true
    ui({["当前预设"]=2})
    assert(has(texts,"写入失败") and disk.current==1)
    faults.io=false
    on_save()
    assert(disk.current==2)
elseif scenario=="conflicts" then
    select_pair(22,22)
    assert(cook(menu,native)==native)
    assert(has(ui(),"重复"))
    select_pair(5,24)
    menu.fields["<_AddFoodsIndex>k__BackingField"].values[1]=2
    info.fields["<AddFoods>k__BackingField"].values[1]=102
    local other=effect({6,22,11,23})
    refresh(menu)
    assert(has(ui(),"同类"))
    assert(cook(menu,other)==other)
    assert(disk.presets[1].slot1==code(5),"old choice discarded")
    menu.fields["<_AddFoodsIndex>k__BackingField"].values[1]=0
    info.fields["<AddFoods>k__BackingField"].values[1]=100
    check(cook(menu,native),{4,5,11,24})
    for _,old in ipairs({{24,5,"交换"},{24,25,"只能出现在槽位 2"},{5,33,"只能出现在槽位 1"},
                         {11,0,"食材"},{3,24,"同类"},{17,0,"不可达"},{40,0,"无效"}}) do
        on_reset()
        hooks={}
        _G[guard]=nil
        disk.presets[1].slot1=code(old[1])
        disk.presets[1].slot2=old[2]==0 and "random" or code(old[2])
        mod=load_mod()
        refresh(menu)
        assert(cook(menu,native)==native)
        assert(has(ui(),old[3]),table.concat(texts,"\n"))
        assert(disk.presets[1].slot1==code(old[1]))
    end
else
    error("unknown scenario "..scenario)
end
print("PASS "..scenario)
