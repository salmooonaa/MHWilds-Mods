-- Original TDB signatures arrive on stdin. All objects and actions below are synthetic.
local script, test = arg[1], arg[2]
local NAME = "MHWilds_UnlockAllLayeredArmor"
local tdmap, managers, callbacks, logs, hooks, storage = {}, {}, {}, {}, {}, {}
local threadID, lookups, hookCount, serial = 11, 0, 0, 0
local nativeCalls, dressing, reads, invalidReads = 0, 0, 0, 0
local config, fontDepth, uiToggle, uiReload = nil, 0, nil, false
local permissions, paid, throwDlc, dlcCalls = {}, {}, false, 0
local tableReads, serviceReads = 0, 0
local afterLinked, afterStatus
local system = {}
local function td(name)
    local t = tdmap[name]
    if t then return t end
    t = {name=name, all={}, fields={}, methods={}, visible={}}
    tdmap[name] = t
    function t:get_name() return name end
    function t:get_full_name() return name end
    function t:is_a(parent) return parent == self or (self.parent and self.parent:is_a(parent)) or false end
    function t:get_parent_type() return self.parent end
    function t:get_method(prototype) lookups = lookups + 1 return self.methods[prototype] end
    function t:get_fields() lookups = lookups + 1 return self.all end
    function t:get_field(k) lookups = lookups + 1 return self.fields[k] end
    function t:get_methods() lookups = lookups + 1 return self.visible end
    return t
end

local function unpackRecord(cols)
    local t, name = td(cols[2]), cols[3]
    if cols[1] == "T" then
        if name ~= "" then t.parent = td(name) end
    elseif cols[1] == "F" then
        local f = {default=tonumber(cols[7])}
        if f.default and f.default >= 0x80000000 and f.default <= 0xffffffff then
            f.default = f.default - 0x100000000
        end
        function f:get_name() return name end
        function f:get_type() return td(cols[4]) end
        function f:get_declaring_type() return t end
        function f:is_static() return cols[5] == "1" end
        function f:is_literal() return cols[6] == "1" end
        function f:get_data(obj)
            if self:is_static() and name=="_Instance" and (test=="static_slot" or test=="no_manager_getter") then
                return managers[cols[4]]
            end
            if self:is_static() then return self.default end
            reads = reads + 1
            if name == "_Links" then serviceReads = serviceReads + 1 end
            if name == "_Values" or name == "_Series" or name == "_ArmorSeries_Fixed" then
                tableReads = tableReads + 1
            end
            if obj.invalid then invalidReads = invalidReads + 1 error("expired") end
            assert(obj.kind:is_a(t), t.name .. "." .. name)
            if (name=="_NameMale" or name=="_NameFemale") and obj.fields[name] then
                local guid=obj.fields[name]
                return {kind=guid.kind, fields=guid.fields, value=true, get_type_definition=guid.get_type_definition}
            end
            return obj.fields[name]
        end
        t.fields[name] = f
        t.all[#t.all + 1] = f
    elseif cols[1] == "M" then
        local proto = cols[4]
        local m = {addr=tonumber(cols[7], 16), params={}, ref=cols[8] == "1"}
        for i = 9, #cols do m.params[#m.params + 1] = td(cols[i]) end
        function m:get_name() return name end
        function m:get_function() return self.addr end
        function m:get_declaring_type() return t end
        function m:get_return_type() return td(cols[5]) end
        function m:is_static() return cols[6] == "1" end
        function m:get_num_params() return #self.params end
        function m:get_param_types() return self.params end
        function m:call(obj, ...)
            if name == "get_Instance" and self:is_static() and obj == nil then
                if test=="static_slot" then error("getter unavailable") end
                if test == "fallback" then return nil end
                return managers[cols[5]]
            end
            assert(obj.kind:is_a(t), t.name .. "." .. name)
            if name == "isDlcItem" or name == "getDlcItemState" then
                dlcCalls=dlcCalls+1
                local kind, s = ...
                assert(kind == 4 and t.name == "app.cGUISystemModuleDlc")
                if throwDlc then error("DLC module not ready") end
                if name == "isDlcItem" then
                    local result=paid[s] == true
                    if afterLinked then afterLinked() end
                    return result
                end
                local result=permissions[s] or -1
                if afterStatus then afterStatus() end
                return result
            end
            if name == "set" and t.name == "app.savedata.cOuterArmorParam" then
                if test == "setter_fail" then error("rejected") end
                assert(system.confirm and obj == system.confirm, "write outside confirmed slot")
                obj.fields.Series, obj.fields.Gender = ...
                dressing = dressing + 1
                return
            end
            error("unexpected call " .. t.name .. "." .. proto)
        end
        if test == "bad_method" and name == "isHaveOuterArmor" then m.params[1] = td("System.Object") end
        if test == "zero" and name == "setCurrentOuterArmor" then m.addr = 0 end
        if m.addr and m.addr ~= 0 and not (test == "stub" and name == "isHaveOuterArmor") then
            t.visible[#t.visible + 1] = m
            if test == "alias" and name == "isHaveOuterArmor" then t.visible[#t.visible + 1] = m end
        end
        t.methods[proto] = m
    end
end
for line in io.lines() do
    local cols = {}
    for token in (line:gsub("\r$", "") .. "\t"):gmatch("([^\t]*)\t") do cols[#cols + 1] = token end
    unpackRecord(cols)
end
local function object(name, fields)
    serial = serial + 1
    local obj = {kind=assert(tdmap[name], name), fields=fields or {}, addr=serial}
    function obj:get_type_definition()
        if self.invalid then error("expired") end
        return self.kind
    end
    function obj:get_address() return self.addr end
    return obj
end

local function array(name, values)
    local a = object(name, {})
    a.items = values or {}
    function a:get_size() return #self.items end
    function a:get_element(i)
        if i < 0 or i >= #self.items then invalidReads = invalidReads + 1 error("bounds") end
        return self.items[i+1]
    end
    return a
end

local function val(name, member)
    return assert(assert(tdmap[name], name).fields[member], member).default
end
local function boxed(i)
    return object("System.Int32", {m_value=i})
end
local function indices(n)
    local a = array("System.Int32[]")
    for i = 1, n do a.items[i] = boxed(-1) end
    return a
end
local function wrapped(t, v)
    return object("app.ArmorDef." .. t .. "_Serializable", {_Value=v})
end
local function guid(code)
    return object("System.Guid", {mData1=code, mData2=0, mData3=0, mData4L=0})
end
local function sheet(t)
    local a = array("ace.user_data.ExcelUserData.cData[]")
    return object("app.user_data." .. t, {_Values=a}), a.items
end

local S, F = "app.ArmorDef.SERIES", "app.ArmorDef.SERIES_Fixed"
local tags = {}
for _, f in ipairs(tdmap[S].all) do
    if f:get_name():match("^ID_") then tags[f.default] = f:get_name() end
end
local function fixed(id) return val(F, assert(tags[id], tostring(id))) end
local real = val(S, "ID_037")
local male, female, one = val(S, "ID_009"), val(S, "ID_011"), val(S, "ID_012")
local linked = val(S, "ID_155")
assert(fixed(male) ~= male and fixed(real) ~= real and fixed(linked) ~= linked)
local modelSheet, modelRows = sheet("ArmorSeriesData")
local outerSheet, outerRows = sheet("OuterArmorData")
local linksSheet, linkRows = sheet("DlcLinkDataOuterArmor")
local modelIndex, outerIndex = indices(val(S, "MAX")), array("System.Int32[][]")
for i = 1, val(S, "MAX") do outerIndex.items[i] = indices(6) end
local function model(id, style, isSet)
    local m = object("app.user_data.ArmorSeriesData.cData", {
        _Series=wrapped("SERIES",fixed(id)), _ModId=id, _SortId=id,
        _ModelVariety=wrapped("MODEL_VARIETY",style), _IsOneSet=isSet or false,
    })
    modelIndex.items[id+1] = boxed(#modelRows)
    modelRows[#modelRows+1] = m
    return m
end
local function piece(id, part)
    local r = object("app.user_data.OuterArmorData.cData", {
        _Index=#outerRows+99, _DataValue=#outerRows+1, _Series=wrapped("SERIES",fixed(id)),
        _PartsType=wrapped("ARMOR_PARTS",part), _NameMale=guid(12), _NameFemale=guid(3),
    })
    outerIndex.items[id+1].items[part+1] = boxed(#outerRows)
    outerRows[#outerRows+1] = r
    return r
end
local function group(id, style, set, last)
    local m = model(id, style, set)
    for p = 0, last or 4 do piece(id, p) end
    return m
end
local function blockDlc(id)
    linkRows[#linkRows + 1] = object("app.user_data.DlcLinkDataOuterArmor.cData", {_ArmorSeries_Fixed=fixed(id)})
end

local sample = {}
if test == "sample_shape" then
    -- Only the aggregate distribution is used, with permuted series and synthetic names.
    -- Each row gives multiplicity, model style, full set, DLC, and the occupied part numbers.
    local distribution = {
        {14,1,false,false,"0"}, {1,1,false,false,"1"}, {1,1,false,false,"2"}, {1,1,false,false,"3"},
        {3,1,false,true,"0"}, {1,1,false,true,"3"}, {2,1,false,false,"01"}, {1,1,false,false,"014"},
        {1,1,false,false,"0134"}, {5,1,false,false,"01234"}, {4,1,false,true,"01234"},
        {1,1,true,false,"01234"}, {100,0,false,false,"01234"}, {13,0,false,false,"0"},
        {2,0,false,false,"2"}, {3,0,false,false,"4"}, {3,0,false,false,"1"},
        {3,0,false,false,"3"}, {2,0,false,true,"0"}, {1,0,false,true,"0124"},
    }
    local ordinal = 0
    for _, spec in ipairs(distribution) do
        for _=1,spec[1] do
            ordinal = ordinal+1
            local id = (ordinal * 113) % 239 + 2
            model(id,spec[2],spec[3])
            if spec[4] then blockDlc(id) end
            for str in spec[5]:gmatch("%d") do
                local p=tonumber(str)
                piece(id,p)
                sample[#sample+1] = {id,p,spec[4] and 0 or 1, (spec[4] or spec[2]~=0) and 0 or 1}
            end
        end
    end
    assert(ordinal==162 and #sample==612 and #linkRows==11)
else
    group(real, 0)
    group(male, 1, false, 0)
    group(female, 2, false, 0)
    group(one, 0, true)
    group(13, 0, true, 3)
    group(14, 0, false, 0).fields._ModId = 0
    model(15, 0)
    piece(15, 0).fields._NameMale = guid(0)
    model(16, 0)
    piece(16, 0).fields._DataValue = 0
    group(17, 9, false, 0)
    group(18, 0, false, 0).fields._SortId = 0
    group(19, 0, false, 0)
    outerIndex.items[20].items[1] = boxed(8000)
    group(20, 0, false, 0).fields._Series = wrapped("SERIES",fixed(21))
    group(22, 0, false, 0)
    modelIndex.items[23] = boxed(9999)
    group(23, 0, false, 0)
    outerRows[#outerRows].fields._Index = -1
    group(24, 0, false, 0)
    outerRows[#outerRows].fields._Series = wrapped("SERIES",99999999)
    group(25, 0, false, 0)
    outerRows[#outerRows].fields._PartsType = wrapped("ARMOR_PARTS",99)
    group(1, 0)
    for i = linked, linked + 3 do group(i, 0) end
    blockDlc(linked)
    paid[linked+1] = true
    permissions[linked+2] = 0
    permissions[linked+3] = 1
    if test == "catalog" then
        for id = 2, 240 do
            if modelIndex.items[id + 1].fields.m_value == -1 then group(id, 0) end
        end
    end
end
local list = object("app.GUI080200HunterOuterEquipList")
local overview = object("app.GUI080200HunterOverview")
local linkType = tdmap["app.cGUISystemModuleDlc"].fields._Links:get_type()
local map = object(td("System.Collections.Generic.Dictionary`2<System.Int32,app.dlc.DlcProductId.ID[]>").name)
local links = array(linkType.name, {0,0,0,0,map})
local dlc = object("app.cGUISystemModuleDlc", {_Links=links})
local gui = object("app.GUIManager", {["<DLC>k__BackingField"]=dlc})
local eq = object("app.user_data.EquipDataSetting", {
    _ArmorSeriesData=modelSheet, ArmorSeriesDataIndex=modelIndex,
    _OuterArmorData=outerSheet, OuterArmorDataIndex=outerIndex,
})
local setting = object("app.user_data.VariousDataManagerSetting", {
    _EquipDatas=eq, _DlcLinkData=object("app.user_data.DlcLinkData", {_OuterArmor=linksSheet}),
})
local vdm = object("app.VariousDataManager",{_Setting=setting})
local function outfit()
    local a = array("app.savedata.cOuterArmorParam[]")
    for i=1,5 do a.items[i]=object("app.savedata.cOuterArmorParam",{Series=0, Gender=-1}) end
    return object("app.savedata.cOuterArmorSet",{_Armor=a})
end
local function user()
    return object("app.savedata.cUserSaveParam",{
        _Equip=object("app.savedata.cEquipParam",{_OuterArmorCurrent=outfit(), _OuterArmorFlags={}}),
    })
end
local players = array("app.savedata.cUserSaveParam[]", {user(), user(), user()})
local save = object("app.SaveDataManager", {
    CurrentUserDataIndex=0, _UserSaveData=object("app.savedata.cUserSaveData",{_Data=players}),
})
local function current()
    return players.items[save.fields.CurrentUserDataIndex + 1].fields._Equip.fields._OuterArmorCurrent
end
local function slot(p)
    return current().fields._Armor.items[p+1]
end
local function register(concrete, base, obj)
    managers[base], managers[concrete] = obj, obj
end
register("app.GUIManager", "ace.GUIManagerBase", gui)
register("app.SaveDataManager", "ace.SaveDataManagerBase", save)
register("app.VariousDataManager", "app.VariousDataManager", vdm)

if test == "bad_field" then tdmap["app.savedata.cOuterArmorParam"].fields.Series = nil end
if test == "bad_enum" then tdmap[S].fields.ID_000.default = 997 end
if test == "config" then config = {enabled=true, other=45} end
if test == "disabled" then config = {enabled=false} end
if test == "bad_option" then config = {enabled="false"} end
if test == "missing_option" then config = {other=12} end
if test == "throw" then throwDlc = true end
local function logHas(fragment)
    for _, msg in ipairs(logs) do if msg:find(fragment, 1, true) then return true end end
    return false
end
log = {info=function(msg) logs[#logs+1] = msg end}
reframework = {get_game_name=function() return test == "game" and "other" or "mhwilds" end}
re = {}
for _, event in ipairs({"on_draw_ui", "on_config_save", "on_frame", "on_script_reset"}) do
    re[event] = function(fn) callbacks[event] = fn end
end
local jsonWrites, fileLoads, parses, pushes = 0, 0, 0, 0
fs = {
    glob=function() return {} end,
    read=function(path)
        assert(path==NAME .. ".json")
        if test == "corrupt" then return "{invalid" end
        if test == "unreadable" then error("cannot read") end
        if test == "non_object" then return "[]" end
        if test == "missing_option" then return '{"other":12}' end
        if not config then return "" end
        return '{"enabled":' .. tostring(config.enabled) .. '}'
    end,
}
json = {
    load_file=function() fileLoads=fileLoads+1 error("unexpected file load") end,
    load_string=function(raw)
        parses=parses+1
        if raw=="{invalid" then return nil end
        if raw=="[]" then return {} end
        return {enabled=config.enabled,other=config.other}
    end,
    dump_file=function(path, prefs)
        assert(path == NAME .. ".json")
        jsonWrites = jsonWrites + 1
        config = {enabled=prefs.enabled, other=prefs.other}
        return test ~= "config"
    end,
}
local seenUI = {}
imgui = {
    load_font=function(path, px)
        assert(path == NAME .. "/NotoSansSC-Regular.otf" and px > 0)
        if test == "font" then error("unavailable") end
        if test == "font_negative" then return -1 end
        if test == "font_zero" then return 0 end
        return 22
    end,
    push_font=function(handle)
        pushes = pushes + 1
        assert(handle == 22 or (test == "font_zero" and handle==0))
        fontDepth = fontDepth + 1
    end,
    pop_font=function() fontDepth = fontDepth - 1 end,
    collapsing_header=function(label)
        assert(label:find("猎人防具幻化", 1, true) and label:find(NAME, 1, true))
        return true
    end,
    checkbox=function(_, previous)
        if uiToggle == nil then return false, previous end
        local v = uiToggle
        uiToggle = nil
        return true, v
    end,
    button=function(label)
        if label:find("写入诊断日志",1,true) then
            return test=="progress" or test=="overwritten" or test=="partial_set" or test=="native_wear"
        end
        local v = uiReload
        uiReload = false
        return v
    end,
    text=function(line) seenUI[#seenUI+1] = line end,
}
thread = {
    get_id=function() return threadID end,
    get_hook_storage=function()
        if test == "storage" then error("no storage") end
        return storage[#storage]
    end,
}
sdk = {
    get_tdb_version=function() return test == "tdb" and 80 or 81 end,
    get_thread_context=function() return test == "context" and 0 or 0x60000 + threadID end,
    to_int64=function(n) assert(math.type(n) == "integer") return n end,
    to_ptr=function(n) assert(n == 1, "unexpected output") if test~="no_ptr" then return n end end,
    is_managed_object=function(o) return type(o) == "table" and o.kind ~= nil and not o.invalid and not o.value end,
    to_managed_object=function(o) assert(o.kind and not o.invalid) return o end,
    find_type_definition=function(t) lookups = lookups + 1 return tdmap[t] end,
    get_managed_singleton=function(name)
        if test~="static_slot" and test~="no_manager_getter" then return managers[name] end
    end,
    hook=function(method, pre, post)
        if test == "registration" and hookCount == 5 then error("queue rejected") end
        assert(not method.ref and method.addr ~= 0)
        local name = method:get_name()
        assert(not hooks[name] and name ~= "set" and name ~= "getDlcItemState")
        hookCount = hookCount + 1
        hooks[name] = {pre=pre, post=post}
    end,
}
if test == "missing_api" then thread.get_id = nil end
if test == "no_manager_getter" then
    for _,t in pairs(tdmap) do t.methods["get_Instance()"]=nil end
end

local function run(name, args, body)
    local h = hooks[name]
    local before = {}
    for k, v in pairs(args) do before[k] = v end
    storage[#storage+1] = {}
    if h then assert(h.pre(args) == nil, "pre hook skipped " .. name) end
    for k, v in pairs(before) do assert(args[k] == v, "arg changed") end
    for k, v in pairs(args) do assert(before[k] == v, "arg changed") end
    for k in pairs(args) do args[k] = nil end -- REF recycles the argument table
    nativeCalls = nativeCalls + 1
    local ret = body and body() or 0
    if h then ret = h.post(ret) end
    for k in pairs(storage[#storage]) do storage[#storage][k] = nil end
    table.remove(storage)
    return ret
end
local function context(name, obj, inner, saveId)
    local args = {1, obj, 0, 1, saveId or -1}
    local function original() inner() return 0x11223344 end
    assert(run(name, args, original) == 0x11223344, "scope return altered")
end
local function own(id, p, gender, userId, result)
    return run("isHaveOuterArmor", {1, id, p, gender, userId or 0xffffffff},
        function() return result or 0 end)
end
local function query(id, p, g, wanted, tag, userId, result)
    local out
    context(tag or "isVisibleItem", list, function() out = own(id,p,g,userId,result) end)
    assert(out == wanted, ("%s item=%d part=%d g=%d got=%s want=%s"):format(
        tag or "isVisibleItem", id, p, g, tostring(out), tostring(wanted)))
end
local function wear(id, p, g, original)
    system.confirm = slot(p)
    local ret = run("setCurrentOuterArmor", {1,p,id,g},function()
        if original then original() end
        return 0x99887766
    end)
    system.confirm = nil
    assert(ret == 0x99887766, "setter return changed")
end
local function choose(id, p, g, original)
    context("decide", list, function() wear(id,p,g,original) end)
end
local function check(set, userId, flags)
    local changed = false
    context("checkUnowned", set, function()
        for p = 0, 4 do
            local o = set.fields._Armor.items[p+1].fields
            if o.Series ~= 0 and not (flags and flags[p]) then
                local result = permissions[o.Series] == 1 and 1 or 0
                if own(o.Series, p, o.Gender, userId, result) == 0 then
                    if flags then flags[p] = true else o.Series = 0 end
                    changed = true
                end
            end
        end
    end, userId)
    return changed
end
local function overviewCount(tag, value, requested)
    local out
    context(tag, overview, function()
        out = run("getOwnedOuterArmorCount", {1, requested or -1}, function() return value end)
    end)
    return out
end
local function ui()
    callbacks.on_draw_ui()
    assert(fontDepth == 0)
end
local function toggle(value)
    uiToggle = value
    ui()
    assert(config.enabled == value)
end
local function unload()
    callbacks.on_script_reset()
    query(real, 0, 1, 0)
    hooks, callbacks, hookCount = {}, {}, 0
end
local function boot()
    dofile(script)
    local blocked = logHas("Inactive:")
    if blocked then
        if test == "registration" then
            assert(hookCount == 5)
            query(real,0,0,0)
        else
            local expected = {game=true, tdb=true, bad_field=true, bad_enum=true, bad_method=true,
                alias=true, stub=true, zero=true, missing_api=true}
            assert(expected[test], table.concat(logs, "\n"))
            assert(hookCount == 0)
        end
        return false
    end
    assert(logHas("BOOT v=0.1.3") and hookCount == 12, table.concat(logs, "\n"))
    return true
end

local function exercise()
    if not boot() then return end
    local baseline = lookups
    if test == "list" then
        assert(own(real, 0, 0) == 0)
        assert(own(real, 0, 0, nil, 1) == 1)
        for _, tag in ipairs({"setupArmorSeriesCore","isVisibleItem","iconAddSetting",
                "getFirstHitEquip","updatePreview","decide"}) do
            for p=0,4 do
                query(real, p, 0, 1, tag)
                query(real, p, 1, 1, tag)
            end
        end
        query(real, 0, 1, 0x102, nil, nil, 0x102)
        query(real, 1, 0, 1, nil, nil, 0x149afe00)
        query(real, 1, 0, 0x101, nil, nil, 0x101)
        assert(slot(0).fields.Series == 0 and dressing == 0)
    elseif test == "wear" then
        wear(real, 1, 1)
        assert(slot(1).fields.Series == 0)
        context("updatePreview", list, function() wear(real,1,1) end)
        assert(slot(1).fields.Series == 0)
        choose(real, 1, 1)
        assert(slot(1).fields.Series == real and slot(1).fields.Gender == 1 and dressing == 1)
        choose(real, 1, 1)
        assert(dressing == 1)
        choose(1,1,0)
        assert(dressing == 1)
        assert(slot(0).fields.Series == 0 and slot(2).fields.Series == 0)
    elseif test == "faults" then
        local sweep=dofile("tests/native/faults.lua")
        for _,id in ipairs({real,linked+1,linked+2}) do
            sweep("armor_"..id,function()
                callbacks.on_frame()
                query(real,0,0,1)
                local piece=slot(0).fields
                piece.Series,piece.Gender=0,-1
                local before=dressing
                return function() choose(id,0,1) end,function(_,normal)
                    local ok=piece.Series==real and piece.Gender==1
                    assert((ok and id==real) or (piece.Series==0 and piece.Gender==-1))
                    if normal then assert(ok==(id==real)) end
                    assert(dressing==before+(ok and 1 or 0))
                    assert(#storage==0 and own(real,0,1)==0)
                    piece.Series,piece.Gender=0,-1
                    choose(real,0,1)
                    assert(piece.Series==real and piece.Gender==1,"did not recover")
                end
            end)
        end
    elseif test == "journey" then
        local enabled=true
        local expected={{},{},{}}
        for _,outfitState in ipairs(expected) do
            for part=0,4 do outfitState[part]={0,-1} end
        end
        local session=dofile("tests/play_session.lua")
        session("armor",function(_,pick,count,mayReload)
            if pick(10)==1 then
                enabled=not enabled
                toggle(enabled)
                count("toggle")
            end
            if pick(21)==1 and mayReload then
                unload()
                assert(boot())
                baseline=lookups
                count("reload")
            end
            if pick(6)==1 then
                save.fields.CurrentUserDataIndex=pick(3)-1
                count("switch")
            end
            for _=1,pick(5) do callbacks.on_frame() end
            local userId=save.fields.CurrentUserDataIndex
            local before=dressing
            local model=expected[userId+1]
            local p,g=pick(5)-1,pick(2)-1
            local old=model[p]
            local id=pick(4)==1 and 1+linked or real
            local granted=enabled and id==real
            local action=pick(13)
            local delta=0
            if action<=3 then
                choose(id,p,g)
                if granted then
                    if old[1]~=id or old[2]~=g then delta=1 end
                    model[p]={id,g}
                end
            elseif action==4 then
                context("updatePreview",list,function()
                    assert(own(id,p,g)==(granted and 1 or 0))
                    wear(id,p,g)
                end)
                count("preview")
            elseif action==5 then
                choose(id,p,g,function()
                    save.fields.CurrentUserDataIndex=(userId+1)%3
                end)
                count("handoff")
            elseif action==6 then
                local flags={}
                check(current(),userId,flags)
                for part=0,4 do
                    local series=model[part][1]
                    local denied=series~=0 and permissions[series]~=1 and not enabled
                    assert((flags[part]==true)==denied,"load disagreed with the current outfit")
                end
                count("load")
            elseif action==7 then
                choose(linked+3,p,g,function()
                    slot(p).fields.Series,slot(p).fields.Gender=linked+3,g
                end)
                model[p]={linked+3,g}
                count("native")
            elseif action==8 then
                dlc.fields._Links=nil
                query(id,p,g,0)
                choose(id,p,g)
                dlc.fields._Links=links
                query(id,p,g,granted and 1 or 0)
                count("service")
            elseif action==9 then
                context("decide",list,function()
                    for part=0,4 do
                        wear(one,part,g)
                        if enabled then
                            if model[part][1]~=one or model[part][2]~=g then delta=delta+1 end
                            model[part]={one,g}
                        end
                    end
                end)
                count("set")
            elseif action==10 then
                context("setupArmorSeriesCore",list,function()
                    assert(own(real,p,g)==(enabled and 1 or 0))
                    threadID=42
                    callbacks.on_frame()
                    assert(own(real,p,g)==0)
                    threadID=11
                    assert(own(linked,p,g)==0)
                    assert(own(real,p,g)==(enabled and 1 or 0))
                end)
                count("worker")
            elseif action==11 then
                choose(id,p,g,function()
                    if enabled then toggle(false) toggle(true) end
                end)
                count("interrupted")
            elseif action==12 then
                query(id,p,g,0,"isVisibleItem",(userId+1)%3)
                query(id,p,g,1,"isVisibleItem",userId,1)
                count("foreign")
            else
                choose(real,p,g,function()
                    permissions[real]=0
                end)
                permissions[real]=nil
                count("permission")
            end
            assert(dressing==before+delta and #storage==0 and baseline==lookups)
            count("pieces",delta)
            for i,u in ipairs(players.items) do
                local gear=u.fields._Equip.fields
                assert(next(gear._OuterArmorFlags)==nil)
                for part,o in ipairs(gear._OuterArmorCurrent.fields._Armor.items) do
                    local want=expected[i][part-1]
                    assert(o.fields.Series==want[1] and o.fields.Gender==want[2],
                        ("action=%d user=%d part=%d wrong outfit"):format(action,i,part))
                end
            end
        end)
    elseif test == "full_set" then
        context("decide", list, function()
            for p=0,4 do
                assert(own(one,p,0) == 1)
                wear(one,p,0)
            end
        end)
        for p=0,4 do
            assert(slot(p).fields.Series == one)
            query(13,p,0,0)
        end
        assert(dressing == 5)
        assert(not check(current(),0))
    elseif test == "original" then
        choose(real, 3, 1, function() slot(3).fields.Series, slot(3).fields.Gender = real,1 end)
        assert(dressing == 0 and slot(3).fields.Series == real)
        choose(real, 0, 1, function() slot(0).fields.Series = one end)
        assert(dressing == 0 and slot(0).fields.Series == one)
    elseif test == "count" then
        local hasAny = "getOwnedOuterArmorCount"
        for _, tag in ipairs({"setupDisplayCore","updateValuesCore"}) do
            assert(overviewCount(tag,0) == 1)
            assert(overviewCount(tag,13) == 13)
            assert(overviewCount(tag,0,1) == 0)
        end
        context("setupDisplayCore",overview,function() assert(own(real,0,0) == 0) end)
        assert(run(hasAny,{1,-1}) == 0)
    elseif test == "catalog" then
        context("setupArmorSeriesCore",list,function()
            local count=0
            for _,r in ipairs(outerRows) do
                local raw = r.fields._Series.fields._Value
                if raw == fixed(real) then count=count+1 end
            end
            assert(count == 5 and #outerRows > 1000)
            for id=26,240 do
                if id < linked or id > linked+3 then
                    for p=0,4 do assert(own(id,p,0) == 1 and own(id,p,1) == 1) end
                end
            end
        end)
        local after, priorTable, priorService, calls = reads, tableReads, serviceReads, dlcCalls
        for _=1, 500 do query(real,0,0,1) end
        assert(tableReads == priorTable, "catalog rebuilt for each ownership query")
        assert(dlcCalls-calls==1000, "each independent query must ask both predicates")
        -- The service and its dictionary are checked before, between and after the two
        -- native calls. The only remaining field access is the active character index.
        assert(serviceReads - priorService == 3*500, "incorrect number of service checks")
        assert(reads - after == (2*3+1)*500, "unexpected field reads")
        local idleReads = reads
        for _=1, 1000 do callbacks.on_frame() end
        assert(reads == idleReads, "idle frame accessed game data")
    elseif test == "sample_shape" then
        local granted=0
        context("setupArmorSeriesCore",list,function()
            for _,a in ipairs(sample) do
                for gender=0,1 do
                    local n=own(a[1],a[2],gender)
                    assert(n==a[3+gender])
                    granted=granted+n
                end
            end
        end)
        assert(granted==1106 and logHas("rows=612 choices=1106 excludedDlcSeries=11"))
    elseif test == "reload" or test == "uninstall" or test == "disabled" then
        if test == "disabled" then
            query(real, 1, 1, 0)
            choose(real, 1, 1)
            assert(dressing == 0)
            toggle(true)
        end
        choose(real, 1, 1)
        assert(slot(1).fields.Series == real)
        assert(not check(current(),0))
        dofile(script)
        assert(hookCount == 12)
        unload()
        if test == "uninstall" then
            assert(check(current(),0) and slot(1).fields.Series == 0)
        else
            assert(boot())
            baseline = lookups
            assert(not check(current(),0) and slot(1).fields.Series == real)
            toggle(false)
            assert(check(current(),0) and slot(1).fields.Series == 0)
            query(real, 1, 1, 0)
        end
    elseif test == "save_slot" then
        query(real,0,0,0,nil,2)
        query(real,0,0,1,nil,0)
        query(real,0,0,0,nil,-2)
        slot(0).fields.Series,slot(0).fields.Gender=real,0
        assert(check(current(),1))
        save.fields.CurrentUserDataIndex = 2
        callbacks.on_frame()
        choose(real,0,0)
        assert(slot(0).fields.Series == real and dressing == 1)
        assert(not check(current(),2))
        save.fields.CurrentUserDataIndex = 0
        assert(slot(0).fields.Series == 0)
    elseif test == "myset" then
        local combo, flags = outfit(), {[3]=true}
        for p=0,4 do
            local o = combo.fields._Armor.items[p+1].fields
            o.Series, o.Gender = real, 0
        end
        assert(not check(combo, 0, flags))
        combo.fields._Armor.items[3].fields.Series = linked
        assert(check(combo,0,flags))
        assert(not flags[0] and not flags[1] and flags[2] and flags[3] and not flags[4])
        assert(slot(0).fields.Series == 0)
    elseif test == "dlc" then
        for i=linked,linked+3 do
            query(i, 0, 0, 0)
            query(i, 0, 0, 1, nil, nil, 1)
            choose(i,0,0)
        end
        choose(linked,0,0,function() slot(0).fields.Series,slot(0).fields.Gender = linked,0 end)
        assert(slot(0).fields.Series == linked and dressing==0)
        permissions[linked]=1
        assert(not check(current(),0))
        permissions[linked]=0
        assert(check(current(),0) and slot(0).fields.Series == 0)
    elseif test == "dlc_not_ready" then
        gui.fields["<DLC>k__BackingField"] = nil
        query(real,0,0,0)
        choose(real,0,0)
        assert(dressing == 0)
        gui.fields["<DLC>k__BackingField"] = dlc
        query(real,0,0,1)
        linksSheet.fields._Values = array("ace.user_data.ExcelUserData.cData[]")
        query(real,0,0,0,"setupArmorSeriesCore")
        query(real,0,0,0)
        linksSheet.fields._Values.items=linkRows
        query(real,0,0,1,"setupArmorSeriesCore")
    elseif test == "dlc_startup" then
        dlc.fields._Links=nil
        query(real,0,0,0)
        choose(real,0,0)
        dlc.fields._Links=array(linkType.name,{0,0})
        query(real,0,0,0)
        dlc.fields._Links=links
        links.items[5]=gui
        query(real,0,0,0)
        assert(dlcCalls==0 and dressing==0)
        links.items[5]=map
        query(real,0,0,1)
        query(linked,0,0,0)
        assert(dlcCalls==2)
    elseif test == "roles" then
        query(male,0,0,1)
        query(male,0,1,0)
        query(female,0,1,1)
        query(female,0,0,0)
        query(male,1,0,0)
        query(15,0,0,0)
        query(15,0,1,1)
        for _,id in ipairs({0,1,-1,241,300,0x7fffffff,0xffffffff}) do query(id,0,0,0) end
        for _,p in ipairs({-1,5,6,1900}) do query(real,p,0,0) end
        for _,g in ipairs({-1,2,100}) do query(real,0,g,0) end
        assert(dressing == 0)
    elseif test == "malformed" then
        for _,id in ipairs({13,14,16,17,18,19,20,21,22,23,24,25}) do
            query(id,0,0,0)
            choose(id,0,0)
        end
        assert(dressing == 0)
        linkRows[1].fields._ArmorSeries_Fixed = 0x76543210
        callbacks.on_frame()
        uiReload = true
        ui()
        query(real,0,0,0)
    elseif test == "same_tick_ready" then
        vdm.fields._Setting=nil
        query(real,0,0,0)
        vdm.fields._Setting=setting
        query(real,0,0,1)
    elseif test == "missing" then
        vdm.fields._Setting=nil
        query(real,0,0,0,"setupArmorSeriesCore")
        choose(real,0,0)
        vdm.fields._Setting=setting
        query(real,0,0,1,"setupArmorSeriesCore")
        setting.fields._EquipDatas=nil
        query(real,0,0,0,"setupArmorSeriesCore")
        assert(dressing == 0)
    elseif test == "wrong_item" then
        outerRows[1] = object("app.user_data.ArmorSeriesData.cData")
        query(real,0,0,0)
        query(real,1,0,1)
        choose(real,0,0)
        assert(dressing == 0)
    elseif test == "index" then
        outerIndex.items[real+1].items[1] = boxed(20)
        query(real,0,0,0)
        query(real,1,0,1)
        outerIndex.items[real+1].items[2] = boxed(-1)
        uiReload = true
        ui()
        query(real,1,0,0)
    elseif test == "nested" then
        context("decide",list,function()
            assert(own(real,0,0) == 1)
            context("updatePreview", list, function()
                assert(own(real,1,1) == 1)
                wear(real,1,1)
            end)
            assert(dressing == 0)
            context("updateValuesCore",overview,function() assert(own(real,0,0) == 0) end)
            assert(own(real,0,0) == 1)
            wear(real,0,0)
        end)
        assert(dressing == 1 and own(real,0,0) == 0)
    elseif test == "threads" then
        context("decide",list,function()
            threadID=55
            assert(own(real,0,0) == 0)
            wear(real,0,0)
            query(real,0,0,1)
            assert(dressing == 0)
            threadID=11
            assert(own(real,0,0) == 1)
            wear(real,0,0)
        end)
        assert(dressing == 1)
    elseif test == "render" then
        context("setupArmorSeriesCore",list,function()
            for _=1,20 do
                threadID=202
                callbacks.on_frame()
                threadID=11
                assert(own(real,0,0) == 1, "interrupted by rendering on another thread")
            end
        end)
        assert(own(real,0,0) == 0)
        storage[1]={}
        hooks.decide.pre({1,list,10})
        threadID=202
        for _=1,10 do callbacks.on_frame() end
        threadID=11
        storage[1]=nil
        assert(own(real,0,0) == 0, "abandoned scope survived")
    elseif test == "transition" then
        query(real,0,0,1)
        local new = array("ace.user_data.ExcelUserData.cData[]", {outerRows[2]})
        outerSheet.fields._Values=new
        callbacks.on_frame()
        query(real,0,0,0)
        choose(real,0,0)
        assert(dressing == 0)
    elseif test == "user_switch" then
        choose(real,0,0,function() save.fields.CurrentUserDataIndex=1 end)
        assert(dressing == 0 and slot(0).fields.Series == 0)
        save.fields.CurrentUserDataIndex=0
        assert(slot(0).fields.Series == 0)
    elseif test == "ownership_switch" then
        context("checkUnowned",current(),function()
            assert(run("isHaveOuterArmor",{1,real,0,0,-1},function()
                save.fields.CurrentUserDataIndex=1
                return 0
            end)==0,"confirmation crossed characters")
        end)
        save.fields.CurrentUserDataIndex=0
        context("setupDisplayCore",overview,function()
            save.fields.CurrentUserDataIndex=-1
            assert(run("getOwnedOuterArmorCount",{1,-1})==0,"overview crossed characters")
        end)
    elseif test == "build_again" then
        query(real,0,0,1,"setupArmorSeriesCore")
        linkRows[1].fields._ArmorSeries_Fixed=fixed(real)
        query(real,0,0,0,"setupArmorSeriesCore")
        linkRows[1].fields._ArmorSeries_Fixed=fixed(linked)
        query(real,0,0,1,"setupArmorSeriesCore")
    elseif test == "reload_series" then
        outerRows[1].fields._NameFemale=guid(0)
        query(real,0,1,0,"setupArmorSeriesCore")
        outerRows[1].fields._NameFemale=guid(3)
        query(real,0,1,1,"setupArmorSeriesCore")
    elseif test == "late_dlc" or test == "late_disable" or test == "late_row" then
        choose(real,0,0,function()
            afterStatus=function()
                afterStatus=nil
                if test=="late_disable" then toggle(false) toggle(true)
                elseif test=="late_row" then outerRows[1].fields._DataValue=0
                else linkRows[1].fields._ArmorSeries_Fixed=fixed(real) end
            end
        end)
        assert(not afterStatus and dressing==0 and slot(0).fields.Series==0,"confirmed an obsolete selection")
        linkRows[1].fields._ArmorSeries_Fixed=fixed(linked)
        outerRows[1].fields._DataValue=1
        choose(real,0,0)
        assert(dressing==1 and slot(0).fields.Series==real)
    elseif test == "late_slot" then
        afterStatus=function() afterStatus=nil save.fields.CurrentUserDataIndex=2 end
        query(real,0,0,0)
        query(real,0,0,1)
    elseif test == "late_overview" then
        afterStatus=function() afterStatus=nil toggle(false) end
        assert(overviewCount("setupDisplayCore",0)==0)
        toggle(true)
        assert(overviewCount("setupDisplayCore",0)==1)
    elseif test == "late_map" or test == "partial_link" then
        local function detach() dlc.fields._Links=nil end
        if test=="late_map" then afterStatus=detach else afterLinked=detach end
        query(real,0,0,0)
        if test=="partial_link" then assert(dlcCalls==1,"used a service that lost its dictionary") end
        afterStatus,afterLinked=nil,nil
        dlc.fields._Links=links
        query(real,0,0,1)
    elseif test == "worker_dlc" or test == "late_permission" then
        context("setupArmorSeriesCore",list,function()
            assert(own(real,0,0)==1)
            if test=="worker_dlc" then
                threadID=202
                callbacks.on_frame()
                threadID=11
            end
            paid[real]=true
            assert(own(real,1,1)==0,"reused a positive result after a permission change")
            paid[real]=false
            assert(own(real,1,1)==1)
        end)
    elseif test == "preview_changed" then
        query(real,0,0,1)
        outerRows[1].fields._DataValue=0
        query(real,0,0,0,"updatePreview")
    elseif test == "late_reopen" then
        context("decide",list,function()
            context("setupArmorSeriesCore",list,function() assert(own(real,2,1)==1) end)
            wear(real,2,1)
        end)
        assert(dressing==1 and slot(2).fields.Series==real)
    elseif test == "swap_warning" then
        context("decide",list,function()
            wear(real,0,0)
            slot(0).fields.Series=0
        end)
        save.fields.CurrentUserDataIndex=2
        query(real,0,0,1,"setupArmorSeriesCore")
        ui()
        assert(not table.concat(seenUI):find("未能确认",1,true),"warning belongs to a different character")
    elseif test == "stale_decide" then
        choose(real,0,0,function()
            afterStatus=function()
                afterStatus=nil
                callbacks.on_frame()
            end
        end)
        assert(dressing==0 and slot(0).fields.Series==0,"wrote after the decision scope expired")
    elseif test == "changed_row" then
        query(real,0,0,1)
        choose(real,0,0,function() outerRows[1].fields._DataValue=0 end)
        assert(dressing==0 and slot(0).fields.Series==0,"outdated row")
        ui()
        assert(table.concat(seenUI):find("重新进入",1,true))
    elseif test == "changed_dlc" then
        query(real,0,0,1)
        choose(real,0,0,function() linkRows[1].fields._ArmorSeries_Fixed=fixed(real) end)
        assert(dressing==0 and slot(0).fields.Series==0,"outdated DLC data")
        query(real,0,0,0)
    elseif test == "changed_set" then
        query(one,0,0,1)
        choose(one,0,0,function() outerIndex.items[one+1].items[5]=boxed(-1) end)
        assert(dressing==0 and slot(0).fields.Series==0,"incomplete set")
    elseif test == "load_changed" then
        query(real,0,0,1)
        slot(0).fields.Series,slot(0).fields.Gender=real,0
        outerRows[1].fields._DataValue=0
        assert(check(current(),0),"load used a stale catalog")
        assert(slot(0).fields.Series==0 and dressing==0)
    elseif test == "load_linked" then
        query(real,0,0,1)
        slot(0).fields.Series,slot(0).fields.Gender=real,0
        linkRows[1].fields._ArmorSeries_Fixed=fixed(real)
        assert(check(current(),0),"load used an old DLC map")
        assert(slot(0).fields.Series==0 and dressing==0)
    elseif test == "orphan" then
        storage[1]={}
        hooks.decide.pre({1,list,10})
        callbacks.on_frame()
        storage[1]=nil
        assert(own(real,0,0) == 0)
        wear(real,0,0)
        assert(dressing == 0)
    elseif test == "late_check" then
        choose(real,0,0,function() permissions[real] = 0 end)
        assert(dressing == 0 and slot(0).fields.Series == 0)
        permissions[real] = nil
        choose(real,0,0,function() toggle(false) end)
        assert(dressing == 0)
    elseif test == "throw" or test == "storage" or test == "context" or test == "singleton" then
        if test == "singleton" then
            managers["ace.GUIManagerBase"]=nil
            managers["app.GUIManager"]=nil
        end
        query(real,0,0,0)
        choose(real,0,0)
        assert(dressing == 0)
    elseif test == "setter_fail" then
        query(real,0,0,1)
        choose(real,0,0)
        assert(dressing == 0 and slot(0).fields.Series == 0 and logHas("could not be verified"))
        ui()
        assert(table.concat(seenUI):find("未能确认",1,true))
    elseif test == "stale" then
        choose(real,0,0,function()
            current().fields._Armor.items[1] = object("app.savedata.cOuterArmorParam",{Series=0,Gender=-1})
        end)
        assert(dressing == 0)
        choose(real,0,0,function() slot(0).invalid=true end)
        assert(dressing == 0)
    elseif test == "invalid_receiver" then
        context("decide",overview,function() wear(real,0,0) end)
        list.invalid = true
        query(real,0,0,0)
        choose(real,0,0)
        assert(dressing == 0)
    elseif test == "ui" or test == "font" or test == "config" then
        query(real,0,0,1)
        ui()
        assert(#seenUI>0)
        toggle(false)
        query(real,0,0,0)
        toggle(true)
        assert(jsonWrites >= 2)
        assert(config.enabled)
        if test=="config" then assert(config.other == 45 and logHas("Cannot save")) end
        callbacks.on_config_save()
        query(real,0,0,1)
    elseif test=="idle_save" then
        query(real,0,0,1)
        for _=1,30 do callbacks.on_config_save() end
        assert(jsonWrites==1,"idle saves rewrote settings")
        toggle(false)
        callbacks.on_config_save()
        assert(jsonWrites==2)
    elseif test == "first_run" or test=="font_negative" or test=="font_zero" then
        assert(jsonWrites==1 and config.enabled and fileLoads==0 and parses==0)
        query(real,0,0,1)
        ui()
        assert(pushes == (test=="font_negative" and 0 or 1))
    elseif test=="corrupt" or test=="non_object" or test=="bad_option" or test=="unreadable" or test=="missing_option" then
        query(real,0,0,0)
        uiToggle=true
        ui()
        query(real,0,0,1)
        callbacks.on_config_save()
        assert(fileLoads==0 and jsonWrites==0 and logHas("configuration retained"))
        assert(table.concat(seenUI):find("保留原文件",1,true))
    elseif test=="progress" then
        ui()
        assert(logHas("CHECK v=0.1.3 state=queued code=waiting"))
        context("setupArmorSeriesCore",list,function() end)
        ui()
        assert(logHas("state=observed code=catalog"))
        gui.fields["<DLC>k__BackingField"]=nil
        query(real,0,0,0)
        ui()
        assert(logHas("state=observed code=service"))
        gui.fields["<DLC>k__BackingField"]=dlc
        query(real,0,0,1)
        ui()
        assert(logHas("state=observed code=extended"))
        choose(real,0,0)
        ui()
        assert(logHas("state=observed code=worn") and logHas("wear=1 confirmed=1"))
        assert(dressing==1)
    elseif test=="overwritten" then
        context("decide",list,function()
            wear(real,0,0)
            assert(slot(0).fields.Series==real)
            slot(0).fields.Series=0
        end)
        ui()
        assert(logHas("code=verify") and logHas("wear=1 confirmed=0"))
        assert(dressing==1 and slot(0).fields.Series==0 and table.concat(seenUI):find("保存前"))
    elseif test=="partial_set" then
        context("decide",list,function()
            for p=0,4 do wear(one,p,0) end
            slot(1).fields.Series=0
        end)
        ui()
        assert(dressing==5 and slot(1).fields.Series==0 and logHas("code=verify"))
        assert(logHas("wear=5 confirmed=4"))
    elseif test=="native_wear" then
        choose(real,1,1,function() slot(1).fields.Series,slot(1).fields.Gender=real,1 end)
        ui()
        assert(dressing==0 and logHas("code=native") and logHas("wear=1 confirmed=0 native=1"))
    elseif test=="no_ptr" then
        query(real,0,0,0)
        ui()
        assert(table.concat(seenUI):find("无法返回"))
        assert(dressing==0)
    elseif test == "fallback" or test=="static_slot" or test=="no_manager_getter" then
        query(real,0,0,1)
        choose(real,0,0)
        assert(dressing == 1)
    else
        error("expected a rejected boot: " .. test)
    end
    assert(nativeCalls > 0 and invalidReads==0)
    assert(lookups == baseline, "type / field / method lookup in hot path")
    for _,u in ipairs(players.items) do assert(next(u.fields._Equip.fields._OuterArmorFlags)==nil) end
    assert(not logHas("error"), table.concat(logs, "\n"))
end
local ok, err = xpcall(exercise, debug.traceback)
if not ok then error(table.concat(logs,"\n") .. "\n" .. tostring(err)) end
print("PASS " .. test)
