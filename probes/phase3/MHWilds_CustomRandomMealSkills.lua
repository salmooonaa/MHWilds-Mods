-- Standalone read-only diagnostic. Keep it out of the release and do not load it alongside the mod.
local MOD = "__MHWilds_CustomRandomMealSkills"
local KEY = MOD .. "_probe"
local function info(s)
    local line = "[P3MEAL] " .. s
    if not log or not log.info or not pcall(log.info, line) then pcall(print, line) end
end
if _G[MOD] or _G[KEY] then info("BLOCKED duplicate or release present") return end
_G[KEY] = true

local INT, BOOL, VOID = "System.Int32", "System.Boolean", "System.Void"
local MAIN, QUICK = "app.GUI090200PartsMainList", "app.GUI090203PartsMainList"
local CONFIRM = "app.GUI090200.<>c__DisplayClass79_0"
local DINING, EFFECT, INFO = "app.FacilityDining", "app.cMealEffect", "app.cMealMySetUse"
local FOOD, ITEM = "app.user_data.FoodData.cData", "app.ItemDef.ID"
local SKILL, TABLE, BASE = "app.MealDef.SKILL", "app.MealDef.RANDOM_SKILL_TBL_Fixed", "app.MealDef.PORTABLE_FOOD"
local specs = {
    {"MAIN", MAIN, "<execute>b__85_1", {INT}},
    {"QUICK", QUICK, "<execute>b__46_1", {INT}},
    {"MYSET", CONFIRM, "<executeMyset>b__1", {INT}},
    {"ADD", EFFECT, "addParam", {FOOD, BOOL}},
    {"EXEC", DINING, "execute", {EFFECT, INT}},
}
local types, fields, seen = {}, {}, {}
local samples, scopes, problems = {}, {}, {}
local active, frame, serial, capped, hits = false, 0, 0, 0, 0

-- Every SDK call occurs under the startup, pre or post pcall. Cache only metadata.
local function resolve(name)
    if not types[name] then
        local t = sdk.find_type_definition(name)
        assert(t and t:get_full_name() == name, name)
        types[name] = t
    end
    return types[name]
end

local function address(m)
    local ptr = m:get_function()
    return ptr and math.tointeger(sdk.to_int64(ptr)) or 0
end

local function bind(spec)
    local owner, name, params = spec[2], spec[3], spec[4]
    local t = resolve(owner)
    local sig = name .. "(" .. table.concat(params, ", ") .. ")"
    local m = t:get_method(sig)
    assert(m and m:get_name() == name and m:is_static() == false
        and m:get_declaring_type():get_full_name() == owner
        and m:get_return_type():get_full_name() == VOID, sig)
    local args = m:get_param_types()
    assert(m:get_num_params() == #params and #args == #params, sig)
    for i, expected in ipairs(params) do assert(args[i]:get_full_name() == expected, sig) end
    local addr = address(m)
    assert(addr ~= 0 and not seen[addr], "stub/alias " .. sig)
    local list, count = t:get_methods(), 0
    for i = 1, #list do if address(list[i]) == addr then count = count + 1 end end
    assert(count == 1, "alias " .. sig)
    seen[addr], spec.method = true, m
end

local function cache(key, owner, name, kind)
    local f = resolve(owner):get_field(name)
    assert(f and f:get_name() == name and f:is_static() == false
        and f:get_declaring_type():get_full_name() == owner
        and f:get_type():get_full_name() == kind, owner .. "." .. name)
    fields[key] = {f, types[owner]}
end

local function prepare()
    for k, owner in pairs({MAIN=MAIN, QUICK=QUICK}) do
        cache(k.."Base", owner, "<_PortableFoodType>k__BackingField", BASE)
        cache(k.."Index", owner, "<_AddFoodsIndex>k__BackingField", INT .. "[]")
    end
    cache("use", QUICK, "<_UseAddFoods>k__BackingField", BOOL)
    cache("qty", QUICK, "<_AddFoodsNum>k__BackingField", INT)
    cache("preset", CONFIRM, "mysetData", INFO)
    cache("info", DINING, "<MealInfo>k__BackingField", INFO)
    cache("base", INFO, "<PortableFoodType>k__BackingField", BASE)
    cache("items", INFO, "<AddFoods>k__BackingField", ITEM .. "[]")
    cache("item", FOOD, "<ItemId>k__BackingField", ITEM)
    cache("main", FOOD, "_IsMain", BOOL)
    cache("innate", FOOD, "<MealSkill>k__BackingField", SKILL)
    cache("tables", FOOD, "_RandomTable", TABLE .. "[]")
    cache("skills", EFFECT, "_SkillEnum", SKILL .. "[]")
    for _, kind in ipairs({INT, SKILL, ITEM, TABLE}) do
        cache(kind, kind, kind == INT and "m_value" or "value__", INT)
    end
    for _, spec in ipairs(specs) do bind(spec) end
end

local function matches(obj, td)
    local actual = obj and obj:get_type_definition()
    return actual and (actual == td or actual:is_a(td) == true)
end

local function managed(raw, kind)
    assert(raw ~= nil and sdk.is_managed_object(raw) == true)
    local obj = sdk.to_managed_object(raw)
    assert(matches(obj, types[kind]))
    return obj
end

local function read(obj, key)
    local def = fields[key]
    assert(def and matches(obj, def[2]))
    local value = def[1]:get_data(obj)
    assert(value ~= nil)
    return value
end

local function vector(obj, key, kind)
    local arr = read(obj, key)
    local n, data = math.tointeger(arr:get_size()), {}
    assert(n and n >= 0 and n <= 16)
    for i = 0, n - 1 do
        local value = arr:get_element(i)
        if type(value) ~= "number" then
            value = read(value, matches(value, types[kind]) and kind or INT)
        end
        data[i+1] = tostring(assert(math.tointeger(value)))
    end
    return "[" .. table.concat(data, ",") .. "]"
end

local function recipe(obj)
    return " base=" .. read(obj, "base") .. " items=" .. vector(obj, "items", ITEM)
end

local function uint(raw)
    assert(raw ~= nil)
    return assert(math.tointeger(sdk.to_int64(raw))) & 0xffffffff
end

local function ready()
    local ctx = sdk.get_thread_context()
    assert(ctx ~= nil and (math.tointeger(sdk.to_int64(ctx)) or 0) ~= 0)
    return assert(math.tointeger(thread.get_id()))
end

local function gap(key)
    if not problems[key] then problems[key] = true info("GAP " .. key) end
end

local function budget(key, cap)
    if (samples[key] or 0) >= cap then capped = capped + 1 return false end
    samples[key] = (samples[key] or 0) + 1
    return true
end

local function before(spec, args)
    if not active or _G[MOD] or not args then return end
    local tag = spec[1]
    if tag == "ADD" and (uint(args[4]) & 0xff) ~= 1 then return end
    hits = hits + 1
    local tid = ready()
    local state = assert(thread.get_hook_storage())
    local parent = scopes[tid]
    local label = " f=" .. frame .. " t=" .. tid
    if tag ~= "ADD" and tag ~= "EXEC" then
        serial = serial + 1
        local token = {id=tag .. "#" .. serial, tid=tid, frame=frame, parent=parent}
        state[KEY], scopes[tid] = token, token
        if not budget(tag, 4) then return end
        local result = uint(args[3])
        token.sample = true
        local text = token.id .. label .. " result=" .. result
        if result == 0 then
            local receiver = managed(args[2], spec[2])
            if tag == "MYSET" then
                text = text .. recipe(read(receiver, "preset"))
            else
                text = text .. " base=" .. read(receiver, tag .. "Base")
                    .. " indices=" .. vector(receiver, tag .. "Index", INT)
                if tag == "QUICK" then
                    text = text .. " use=" .. tostring(read(receiver, "use")) .. " qty=" .. read(receiver, "qty")
                end
            end
        end
        info(text)
        return
    end

    if parent and not parent.sample then return end
    if not budget(tag .. (parent and "_in" or "_out"), parent and (tag == "ADD" and 24 or 12) or 4) then return end
    local prefix = (parent and parent.id or "OUT") .. " " .. tag .. label
    local receiver = managed(args[2], spec[2])
    if tag == "EXEC" then
        local effect = managed(args[3], EFFECT)
        info(prefix .. " count=" .. uint(args[4]) .. recipe(read(receiver, "info"))
            .. " native=" .. vector(effect, "skills", SKILL))
    else
        local food = managed(args[3], FOOD)
        local text = prefix .. " roll=1 item=" .. read(food, "item") .. " main=" .. tostring(read(food, "main"))
            .. " innate=" .. read(food, "innate") .. " tables=" .. vector(food, "tables", TABLE)
            .. " before=" .. vector(receiver, "skills", SKILL)
        state[KEY] = {raw=args[2], line=text, tid=tid}
    end
end

local function after(spec)
    if not active or spec[1] == "EXEC" then return end
    local state = assert(thread.get_hook_storage())
    local data = state[KEY]
    state[KEY] = nil
    if not data then return end
    if spec[1] == "ADD" then
        assert(data.tid == ready())
        info(data.line .. " after=" .. vector(managed(data.raw, EFFECT), "skills", SKILL))
    elseif scopes[data.tid] == data then
        scopes[data.tid] = data.parent
    end
end

local function start()
    assert(reframework:get_game_name() == "mhwilds" and sdk.get_tdb_version() == 81, "game or TDB")
    assert(thread and thread.get_id and thread.get_hook_storage and sdk.get_thread_context
        and sdk.is_managed_object and sdk.to_int64 and sdk.to_managed_object and sdk.hook
        and re.on_frame and re.on_script_reset, "missing API")
    prepare()
    re.on_frame(function()
        frame = frame + 1
        if frame % 1800 == 0 then samples = {} end
        for tid, scope in pairs(scopes) do
            if frame - scope.frame > 2 then scopes[tid] = nil end
        end
    end)
    re.on_script_reset(function()
        active, scopes = false, {}
        info("RESET hits=" .. hits .. " capped=" .. capped)
    end)
    for _, spec in ipairs(specs) do
        sdk.hook(spec.method, function(args)
            if not pcall(before, spec, args) then gap(spec[1] .. " pre") end
            -- No pre result. The game always calls its original method.
        end, function(retval)
            if not pcall(after, spec) then
                scopes = {}
                gap(spec[1] .. " post")
            end
            return retval
        end)
    end
    active = true
    info("QUEUED 5/5 read-only 0.1.0 TDB=81")
end

local ok, err = pcall(start)
if not ok then
    active = false
    info("BLOCKED " .. tostring(err):sub(1, 160))
end
