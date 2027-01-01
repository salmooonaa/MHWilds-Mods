-- MHWilds 1.043.00.0, Steam 26623353, TDB 81. No inventory, save or player-status writes.
local MOD, VERSION = "MHWilds_CustomRandomMealSkills", "0.1.3"
local FILE, GUARD = MOD .. ".json", "__" .. MOD
if _G[GUARD] or _G[GUARD .. "_probe"] then return end
_G[GUARD] = true

local function need(ok, message)
    if not ok then error(message, 0) end
    return ok
end

local function emit(message)
    if log and log.info then pcall(log.info, "[" .. MOD .. "] " .. tostring(message)) end
end

local function invoke(obj, key, ...)
    return obj[key](obj, ...)
end

local function call(obj, key, ...)
    need(obj ~= nil, "对象未就绪 " .. key)
    local ok, value = pcall(invoke, obj, key, ...)
    need(ok, "读取失败 " .. key)
    return value
end

local function api(fn, ...)
    need(fn, "缺少所需的 REFramework 接口")
    local ok, value = pcall(fn, ...)
    need(ok, "REFramework 接口调用失败")
    return value
end

local function integer(n)
    return type(n) == "number" and math.tointeger(n) or nil
end

local function uint_arg(raw)
    if raw == nil then return nil end
    local n = integer(api(sdk.to_int64, raw))
    return n and n & 0xffffffff
end

-- The lottery divides an unsigned 32-bit draw by the candidate total. Remainders
-- 0 .. (2^32 % total)-1 each have one extra preimage. Preserve row order.
local U = 0x100000000
local function masses(rows, excluded)
    local sum = 0
    for _, row in ipairs(rows) do
        if not excluded[row.id] then
            need(integer(row.weight) and row.weight >= 0 and row.weight <= 0x7fffffff, "随机表权重异常")
            sum = sum + row.weight
            need(sum <= 0x7fffffff, "随机表总权重超出范围")
        end
    end
    local mass, order, start = {}, {}, 0
    if sum == 0 then return mass, order end
    local q, r = U // sum, U % sum
    for _, row in ipairs(rows) do
        if not excluded[row.id] and row.weight > 0 then
            local w = row.weight
            local count = q * w + math.max(0, math.min(w, r - start))
            if not mass[row.id] then order[#order + 1] = row.id end
            mass[row.id] = (mass[row.id] or 0) + count
            start = start + w
        end
    end
    return mass, order
end

-- A complete ordered outcome can have 2^64 preimages, one more than uint64.
-- Use two base-2^32 limbs (high may equal 2^32) and never round a joint mass.
local function product(x, y)
    local x0, y0, x1, y1 = x & 0xffff, y & 0xffff, x >> 16, y >> 16
    local cross = x0 * y1 + x1 * y0
    local bottom = x0 * y0 + ((cross & 0xffff) << 16)
    return x1 * y1 + (cross >> 16) + (bottom >> 32), bottom & 0xffffffff
end

local function add(hi, lo, h, l)
    local sum = lo + l
    return hi + h + (sum >> 32), sum & 0xffffffff
end

local function below(hi, lo, h, l)
    return hi < h or (hi == h and lo < l)
end

local function random_point(hi, lo, rng)
    if hi == 0 then return 0, rng(0, lo - 1) end
    local max_hi = lo == 0 and hi - 1 or hi
    for _ = 1, 64 do
        local h, l = rng(0, max_hi), rng(0, U - 1)
        if below(h, l, hi, lo) then return h, l end
    end
    error("未取得有效随机点", 0)
end

local function incompatible(groups, a, b)
    return a == b or (groups[a] ~= nil and groups[a] == groups[b])
end

local function plan(f1, f2, pools, allowed, groups)
    need(allowed[f1] and allowed[f2] and not incompatible(groups, f1, f2), "食材技能无效或同类冲突")
    local view = {fixed = {f1, f2}, ids = {{}, {}}, seen = {{}, {}}, outcomes = {}, raw = {}}
    local function include(slot, id, partner)
        if not view.seen[slot][id] then
            view.seen[slot][id] = {count = 0}
            table.insert(view.ids[slot], id)
        end
        local accepted = view.seen[slot][id]
        accepted[partner], accepted.count = true, accepted.count + 1
    end
    local function usable(x)
        return allowed[x] and not incompatible(groups, f1, x) and not incompatible(groups, f2, x)
    end
    -- Native append order: ingredient A, draw A, ingredient B, draw B.
    -- Keep each original denominator. Apply stricter family rules only to the joint outcomes.
    local first, first_order = masses(pools[1], {[f1] = true})
    for _, a in ipairs(first_order) do
        local second, second_order = masses(pools[2], {[f1] = true, [a] = true, [f2] = true})
        view.raw[a] = second
        if usable(a) then
            for _, b in ipairs(second_order) do
                if usable(b) and not incompatible(groups, a, b) then
                    local h, l = product(first[a], second[b])
                    table.insert(view.outcomes, {a = a, b = b, hi = h, lo = l})
                    include(1, a, b)
                    include(2, b, a)
                end
            end
        end
    end
    return view
end

local function reason(view, a, b, groups)
    if a == 0 and b == 0 then return nil end
    if not view then return "请先在烹饪菜单选齐三种食材" end
    if a == nil or b == nil then return "预设含旧版或无效技能，请重新选择" end
    if a ~= 0 and b ~= 0 and incompatible(groups, a, b) then
        return a == b and "两槽不能重复同一技能" or "两槽技能属于同一组，不能同时启用"
    end
    for slot, id in ipairs({a, b}) do
        if id ~= 0 then
            for _, fixed in ipairs(view.fixed) do
                if id == fixed then return "槽位 " .. slot .. " 与食材自带技能重复" end
                if incompatible(groups, id, fixed) then return "槽位 " .. slot .. " 与食材技能同类互斥" end
            end
        end
    end
    local accepted = view.seen[1][a]
    if (a == 0 and view.seen[2][b]) or (accepted and (b == 0 or accepted[b])) then return nil end
    if view.seen[1][b] and view.seen[1][b][a] then return "只有交换槽位才可达，不会自动交换" end
    if a ~= 0 and b ~= 0 then
        for i = 1, 2 do
            if view.seen[i][a] and view.seen[i][b] and not view.seen[3-i][a] and not view.seen[3-i][b] then
                return "两个技能都只能出现在槽位 " .. i
            end
        end
    end
    if a ~= 0 and not view.seen[1][a] then return "槽位 1 的预设技能在该配方不可达" end
    if b ~= 0 and not view.seen[2][b] then return "槽位 2 的预设技能在该配方不可达" end
    return "此顺序的技能组合不可达"
end

local function choose(view, a, b, rng)
    need(a ~= 0 or b ~= 0, "双随机无需抽选")
    local hi, lo, options = 0, 0, {}
    for _, pair in ipairs(view.outcomes) do
        if (a == 0 or pair.a == a) and (b == 0 or pair.b == b) then
            hi, lo = add(hi, lo, pair.hi, pair.lo)
            options[#options + 1] = {pair = pair, hi = hi, lo = lo}
        end
    end
    need(#options > 0, "当前配方没有匹配的技能组合")
    if #options == 1 then return options[1].pair end
    local h, l = random_point(hi, lo, rng)
    for _, item in ipairs(options) do
        if below(h, l, item.hi, item.lo) then return item.pair end
    end
    error("抽选结果越界", 0)
end

-- Resolve once. The exported addresses are not used in game.
local INT, BOOL, FLOAT, VOID = "System.Int32", "System.Boolean", "System.Single", "System.Void"
local EFFECT, DINING, INFO = "app.cMealEffect", "app.FacilityDining", "app.cMealMySetUse"
local MAIN, QUICK = "app.GUI090200PartsMainList", "app.GUI090203PartsMainList"
local MYSET, CONTENT = "app.GUI090200PartsMysetList", "app.GUI090200PartsMysetContents"
local CONFIRM = "app.GUI090200.<>c__DisplayClass79_0"
local VM = "app.VariousDataManager"
local EXCEL = "ace.user_data.ExcelUserData"
local DATA = "app.user_data."
local SETTINGS = DATA .. "FacilityDiningSetting"
local MEAL, FOOD, ROLL, META = DATA .. "MealData.cData", DATA .. "FoodData.cData",
    DATA .. "MealSkillRandomTable.cData", DATA .. "MealSkillData.cData"
local SKILL, BASE = "app.MealDef.SKILL", "app.MealDef.PORTABLE_FOOD"
local ITEM, TABLE = "app.ItemDef.ID", "app.MealDef.RANDOM_SKILL_TBL_Fixed"
local BITSET = "ace.Bitset`1<app.MealDef.SKILL>"
local types, fields, methods, hook_targets = {}, {}, {}, {}
local symbols, ids, fixed, groups, bases, tables = {}, {}, {}, {}, {}, {}
local labels = {}
local function typename(td)
    return call(td, "get_full_name")
end

local function resolve(name)
    if not types[name] then
        local td = api(sdk.find_type_definition, name)
        need(td and typename(td) == name, "缺少类型 " .. name)
        types[name] = td
    end
    return types[name]
end

local function vector_size(v)
    local ok, n = pcall(function() return #v end)
    need(ok and integer(n) and n >= 0, "方法或字段列表不可读")
    return n
end

local function at(v, i)
    local ok, item = pcall(function() return v[i] end)
    need(ok and item ~= nil, "缺少元数据项")
    return item
end

local function matches(obj, name)
    if not obj or not types[name] then return false end
    local actual = call(obj, "get_type_definition")
    return actual ~= nil and (actual == types[name] or call(actual, "is_a", types[name]) == true)
end

local function managed(raw, name)
    need(raw ~= nil and api(sdk.is_managed_object, raw) == true, "对象已失效 " .. name)
    local obj = api(sdk.to_managed_object, raw)
    need(matches(obj, name), "实际对象类型不符 " .. name)
    return obj
end

local function address(m)
    local ptr = call(m, "get_function")
    if ptr == nil then return nil end
    return integer(api(sdk.to_int64, ptr))
end

local function bind_method(key, owner, name, result, params, static, hook)
    local td = resolve(owner)
    local sig = name .. "(" .. table.concat(params, ", ") .. ")"
    local m = call(td, "get_method", sig)
    local bad = "签名不符 " .. owner .. "." .. sig
    need(m and call(m, "get_name") == name and call(m, "is_static") == (static == true), bad)
    need(typename(call(m, "get_declaring_type")) == owner and typename(call(m, "get_return_type")) == result, bad)
    local args = call(m, "get_param_types")
    need(call(m, "get_num_params") == #params and vector_size(args) == #params, bad)
    for i, expected in ipairs(params) do need(typename(at(args, i)) == expected, bad) end
    local addr = address(m)
    need(addr and addr ~= 0, "方法无有效入口 " .. sig)
    if hook then
        local visible, count = call(td, "get_methods"), 0
        for i = 1, vector_size(visible) do
            if address(at(visible, i)) == addr then count = count + 1 end
        end
        need(count == 1 and not hook_targets[addr], "方法入口共享或为占位 " .. sig)
        hook_targets[addr] = true
    end
    methods[key] = {owner = owner, method = m, static = static}
end

local function method(key, obj, ...)
    local def = need(methods[key], "方法未绑定 " .. key)
    need(def.static or matches(obj, def.owner), "方法对象不符 " .. key)
    return call(def.method, "call", obj, ...)
end

local function bind_field(key, owner, name, kind, static)
    local f = call(resolve(owner), "get_field", name)
    need(f and call(f, "get_name") == name and call(f, "is_static") == (static == true)
        and typename(call(f, "get_declaring_type")) == owner and typename(call(f, "get_type")) == kind,
        "字段不符 " .. owner .. "." .. name)
    fields[key] = {owner = owner, field = f}
end

local function field(obj, key)
    local def = need(fields[key], "字段未绑定 " .. key)
    need(matches(obj, def.owner), "字段对象不符 " .. key)
    local value = call(def.field, "get_data", obj)
    need(value ~= nil, "数据未就绪 " .. key)
    return value
end

local function enum_map(owner)
    local td, values = resolve(owner), {}
    need(call(td, "is_enum") == true, "枚举类型不符 " .. owner)
    local list = call(td, "get_fields")
    for i = 1, vector_size(list) do
        local f = at(list, i)
        if call(f, "is_static") and call(f, "is_literal") and typename(call(f, "get_type")) == owner then
            local number = integer(call(f, "get_data", nil))
            if number then values[call(f, "get_name")] = number end
        end
    end
    return values
end

local function bind_manager(key, owner)
    local parent = call(resolve(owner), "get_parent_type")
    local base = "ace.GAElement`1<" .. owner .. ">"
    need(typename(parent) == base, "管理器版本不符 " .. owner)
    types[base] = parent
    local getter = pcall(bind_method, key, base, "get_Instance", owner, {}, true)
    local slot = pcall(bind_field, key .. "Slot", base, "_Instance", owner, true)
    need(getter or slot, "管理器暂不可用 " .. owner)
end

local function bind_core()
    local normal, stable = enum_map(SKILL), enum_map(SKILL .. "_Fixed")
    need(normal.NONE == 0 and stable.NONE == 0, "技能空值不符")
    for name, id in pairs(normal) do
        if name:match("^SKILL_%d+$") and id > 0 and stable[name] and stable[name] > 0 then
            symbols[id], ids[name], fixed[id] = name, id, stable[name]
        end
    end
    -- Five separate Lo/Hi families, keyed by the game's names, never by icon or a translated prefix.
    for _, pair in ipairs({
        {"SKILL_003", "SKILL_004"}, {"SKILL_005", "SKILL_006"}, {"SKILL_007", "SKILL_008"},
        {"SKILL_009", "SKILL_010"}, {"SKILL_011", "SKILL_012"},
    }) do
        for _, name in ipairs(pair) do groups[need(ids[name], "技能组版本不符")] = pair[1] end
    end
    local table_ids = enum_map(TABLE)
    need(table_ids.INVALID == 0, "随机表空值不符")
    for name, v in pairs(table_ids) do if name:match("^TBL%d+$") then tables[v] = true end end
    for name, v in pairs(enum_map(BASE)) do if name:match("^TYPE_%d+$") then bases[v] = true end end

    bind_manager("manager", VM)
    bind_field("settings", VM, "_Setting", DATA .. "VariousDataManagerSetting")
    bind_field("facility", DATA .. "VariousDataManagerSetting", "_FacilitySetting", DATA .. "FacilitySetting")
    bind_field("dining", DATA .. "FacilitySetting", "_FacilityDiningSetting", SETTINGS)
    bind_field("meals", SETTINGS, "_MealData", DATA .. "MealData")
    bind_field("foods", SETTINGS, "_FoodData", DATA .. "FoodData")
    bind_field("skills", SETTINGS, "_MealSkill", DATA .. "MealSkillData")
    bind_field("rolls", SETTINGS, "_MealSkillRandomTable", DATA .. "MealSkillRandomTable")
    bind_field("values", EXCEL, "_Values", EXCEL .. ".cData[]")
    bind_field("info", DINING, "<MealInfo>k__BackingField", INFO)
    bind_field("base", INFO, "<PortableFoodType>k__BackingField", BASE)
    bind_field("items", INFO, "<AddFoods>k__BackingField", ITEM .. "[]")
    bind_field("mealBase", MEAL, "<PortableFoodType>k__BackingField", BASE)
    bind_field("mealSkills", MEAL, "<MealSkill>k__BackingField", SKILL .. "[]")
    bind_field("mealTables", MEAL, "_RandomTable", TABLE .. "[]")
    bind_field("foodItem", FOOD, "<ItemId>k__BackingField", ITEM)
    bind_field("foodMain", FOOD, "_IsMain", BOOL)
    bind_field("foodTables", FOOD, "_RandomTable", TABLE .. "[]")
    bind_field("poolTable", ROLL, "_RandomTable", TABLE)
    bind_field("weight", ROLL, "_RandomValue", INT)
    bind_field("label", META, "_Name", "System.Guid")
    for key, owner in pairs({food = FOOD, row = ROLL, meta = META}) do
        bind_field(key .. "Skill", owner, "<MealSkill>k__BackingField", SKILL)
        bind_field(key .. "Fixed", owner, "_MealSkill", SKILL .. "_Fixed")
    end
    for _, kind in ipairs({INT, FLOAT, "System.UInt32", SKILL, ITEM, TABLE}) do
        local primitive = kind:sub(1, 7) == "System."
        bind_field(kind, kind, primitive and "m_value" or "value__", primitive and kind or INT)
    end
    bind_field("skillArray", EFFECT, "_SkillEnum", SKILL .. "[]")
    bind_field("flags", EFFECT, "<SkillFlag>k__BackingField", BITSET)
    bind_field("enabledFlags", EFFECT, "<SkillEnabeFlag>k__BackingField", BITSET)
    bind_field("words", "ace.Bitset", "_Value", "System.UInt32[]")
    bind_field("resists", EFFECT, "_AttrResistAdd", FLOAT .. "[]")
    for _, name in ipairs({"_MaxHealthAdd", "_MaxStaminaAdd", "_AttackAdd", "_DefenceAdd",
                             "_DurationTimer", "<DurationSec>k__BackingField"}) do
        bind_field(name, EFFECT, name, FLOAT)
    end
    bind_method("byItem", "app.MealUtil", "getFoodDataFromItemId", FOOD, {ITEM}, true)
    bind_method("validItem", "app.ItemDef", "isValid", BOOL, {ITEM}, true)
    bind_method("validSkill", "app.MealDef", "isValid", BOOL, {SKILL}, true)
    bind_method("copy", EFFECT, "copyFrom", VOID, {EFFECT})
    bind_method("reset", EFFECT, "resetMealSkill", VOID, {})
    bind_method("add", EFFECT, "addSkill", VOID, {SKILL})
    bind_method("seconds", EFFECT, "setDurationSec", VOID, {FLOAT})
    bind_method("execute", DINING, "execute", VOID, {EFFECT, INT}, false, true)
end

local function bind_names()
    local langs = enum_map("via.Language")
    need(langs.SimplelifiedChinese, "缺少简体中文语言枚举")
    bind_method("text", "via.gui.message", "get", "System.String", {"System.Guid", "via.Language"}, true)
    return langs.SimplelifiedChinese
end

local language
local function count(arr, cap)
    local n = integer(call(arr, "get_size"))
    need(n and n >= 0 and n <= cap, "数组长度不符")
    return n
end

local function element(arr, i, size)
    need(i >= 0 and i < size, "食材索引越界")
    return call(arr, "get_element", i)
end

-- REF's SystemArray is zero-based. GetValue may box a numeric or enum element.
local function numbers(arr, kind, cap)
    local n, out = count(arr, cap), {}
    for i = 0, n - 1 do
        local value = element(arr, i, n)
        if type(value) ~= "number" then
            local box = kind
            if not matches(value, kind) and kind ~= FLOAT and matches(value, INT) then box = INT end
            value = field(value, box)
        end
        need(type(value) == "number" and value == value and math.abs(value) < math.huge, "无效数组元素")
        out[i + 1] = kind == FLOAT and value or need(integer(value), "技能或索引格式不符")
    end
    return out
end

local function list(setting, key, cap)
    local arr = field(field(setting, key), "values")
    local n = count(arr, cap)
    need(n > 0, "烹饪表未就绪 " .. key)
    return arr, n
end

local function instance(key, owner)
    local ok, mgr
    if methods[key] then ok, mgr = pcall(method, key, nil) end
    local slot = fields[key .. "Slot"]
    if not ok or mgr == nil then mgr = slot and call(slot.field, "get_data", nil) end
    need(matches(mgr, owner), "管理器暂不可用 " .. owner)
    return mgr
end

local function setting()
    local mgr = instance("manager", VM)
    return field(field(field(mgr, "settings"), "facility"), "dining")
end

local function item_pair(info)
    local base = field(info, "base")
    local list = numbers(field(info, "items"), ITEM, 8)
    need(bases[base] and #list == 2 and list[1] > 0 and list[2] > 0, "需要基础食材、追加食材和佐料")
    return {base, list[1], list[2]}
end

local function same_recipe(x, y)
    return x[1] == y[1] and x[2] == y[2] and x[3] == y[3]
end

local function selection(route, receiver)
    if route == "myset" then return item_pair(field(receiver, "myset")) end
    if route == "confirmMyset" then return item_pair(field(receiver, "confirmedSet")) end
    if route == "quick" then
        need(field(receiver, "quickUse") == true and field(receiver, "quickCount") == 2,
            "推荐菜单尚未选齐两项附加食材")
    end
    local base = field(receiver, route .. "Base")
    local idx = numbers(field(receiver, route .. "Indices"), INT, 8)
    need(bases[base] and #idx == 2 and idx[1] >= 0 and idx[2] >= 0, "需要基础食材、追加食材和佐料")
    local foods, n = list(setting(), "foods", 1024)
    local a = field(element(foods, idx[1], n), "foodItem")
    local b = field(element(foods, idx[2], n), "foodItem")
    return {base, a, b}
end

local function fetch_name(data, id)
    if labels[id] or not language then return end
    local ok, text = pcall(function()
        return method("text", nil, field(data, "label"), language)
    end)
    if ok and type(text) == "string" and #text > 0 then
        local clean = text:gsub("<.->", ""):gsub("[%c#]", "")
        if clean:find("%S") then labels[id] = clean end
    end
end

local function read_meta(data)
    local skills, n = list(data, "skills", 512)
    local allowed = {}
    for i = 0, n - 1 do
        local row = element(skills, i, n)
        if row then
            local id = field(row, "metaSkill")
            if symbols[id] and field(row, "metaFixed") == fixed[id] and method("validSkill", nil, id) == true then
                allowed[id] = true
                fetch_name(row, id)
            end
        end
    end
    return allowed
end

local function table_key(food)
    local key
    for _, value in ipairs(numbers(field(food, "foodTables"), TABLE, 16)) do
        if value ~= 0 then
            need(tables[value] and not key, "食材随机表不是已核对的单槽结构")
            key = value
        end
    end
    return need(key, "该食材没有随机技能表")
end

local function inspect(recipe)
    local data = setting()
    local meals, n = list(data, "meals", 128)
    local meal = element(meals, recipe[1], n)
    need(bases[recipe[1]] and field(meal, "mealBase") == recipe[1], "基础食材对照失败")
    for _, v in ipairs(numbers(field(meal, "mealSkills"), SKILL, 16)) do
        need(v == 0, "基础食材带额外技能，无法确认随机槽序")
    end
    for _, v in ipairs(numbers(field(meal, "mealTables"), TABLE, 16)) do
        need(v == 0, "基础食材带额外抽选，无法确认随机槽序")
    end

    local keys, innate, pools = {}, {}, {{}, {}}
    for i = 1, 2 do
        local item = recipe[i + 1]
        need(integer(item) and item > 0 and method("validItem", nil, item) == true, "食材 ID 无效")
        local food = method("byItem", nil, item)
        need(field(food, "foodItem") == item and field(food, "foodMain") == (i == 1), "食材位置不符")
        innate[i], keys[i] = field(food, "foodSkill"), table_key(food)
        need(fixed[innate[i]] == field(food, "foodFixed"), "食材技能 ID 映射不符")
    end

    local allowed = read_meta(data)
    local pool, length = list(data, "rolls", 4096)
    for i = 0, length - 1 do
        local row = element(pool, i, length)
        if row then
            local key = field(row, "poolTable")
            if key == keys[1] or key == keys[2] then
                local id, weight = integer(field(row, "rowSkill")), integer(field(row, "weight"))
                need(id and weight and weight >= 0, "烹饪抽选行格式异常")
                if allowed[id] and weight > 0 then
                    need(fixed[id] == field(row, "rowFixed"), "随机技能 ID 映射不符")
                end
                local entry = {id = id, weight = weight}
                for slot = 1, 2 do
                    if keys[slot] == key then table.insert(pools[slot], entry) end
                end
            end
        end
    end
    local view = plan(innate[1], innate[2], pools, allowed, groups)
    view.recipe = recipe
    return view
end

local stats = {"_MaxHealthAdd", "_MaxStaminaAdd", "_AttackAdd", "_DefenceAdd",
               "_DurationTimer", "<DurationSec>k__BackingField"}
local function original_data(effect)
    local record = numbers(field(effect, "resists"), FLOAT, 32)
    local resist_count = #record
    need(resist_count > 0, "抗性数组为空")
    for _, key in ipairs(stats) do
        local v = field(effect, key)
        need(type(v) == "number" and v == v and math.abs(v) < math.huge, "餐效数值异常")
        record[#record + 1] = v
    end
    return record
end

local function compare(actual, expected, message)
    need(#actual == #expected, message)
    for i, v in ipairs(expected) do need(actual[i] == v, message) end
end

local function verify_flags(effect, skills)
    for _, key in ipairs({"flags", "enabledFlags"}) do
        local bits = numbers(field(field(effect, key), "words"), "System.UInt32", 32)
        local expected = {}
        for i, word in ipairs(bits) do
            bits[i], expected[i] = word & 0xffffffff, 0
        end
        for _, id in ipairs(skills) do
            if id ~= 0 then
                local idx = (id >> 5) + 1
                need(idx > 0 and idx <= #expected, "技能状态位越界")
                expected[idx] = expected[idx] | (1 << (id & 31))
            end
        end
        compare(bits, expected, "技能状态位不一致")
    end
end

-- A shallow copy can share a different bitset or its backing array. Check all mutable
-- objects across both meals, including cross-links, before calling any mutating method.
local function isolated(original, draft)
    local used = {}
    local function own(obj)
        local address = integer(call(obj, "get_address"))
        need(address and address ~= 0 and not used[address], "餐效副本与原件未隔离")
        used[address] = true
    end
    for _, effect in ipairs({original, draft}) do
        own(effect)
        own(field(effect, "skillArray"))
        own(field(effect, "resists"))
        for _, key in ipairs({"flags", "enabledFlags"}) do
            local flags = field(effect, key)
            own(flags)
            own(field(flags, "words"))
        end
    end
end

local function stage(original, view, pair)
    local skills = numbers(field(original, "skillArray"), SKILL, 16)
    need(#skills >= 4 and skills[1] == view.fixed[1] and skills[3] == view.fixed[2]
        and symbols[skills[2]] and symbols[skills[4]] and view.raw[skills[2]]
        and view.raw[skills[2]][skills[4]], "原生槽序或技能池已变化")
    for i = 5, #skills do need(skills[i] == 0, "当前餐效含额外技能") end
    verify_flags(original, skills)
    if skills[2] == pair.a and skills[4] == pair.b then return nil end

    -- Only a private object receives writes. The game's own copy routine leaves
    -- DurationSec out; preserve its explicit override as well as DurationTimer.
    local before, nativeSkills = original_data(original), {table.unpack(skills)}
    local draft = call(types[EFFECT], "create_instance", false)
    need(matches(draft, EFFECT), "无法创建餐效副本")
    isolated(original, draft)
    need(call(draft, "add_ref"), "无法保留餐效副本")
    method("copy", draft, original)
    isolated(original, draft)
    if field(draft, stats[#stats]) ~= before[#before] then method("seconds", draft, before[#before]) end
    method("reset", draft)
    skills[2], skills[4] = pair.a, pair.b
    for i = 1, 4 do method("add", draft, skills[i]) end
    return draft, {native=nativeSkills, target=skills, stats=before}
end

-- Other callbacks can update the ingredient table, the original effect or
-- the draft while the game's copy/add routines run. Never reroll on a race.
local function verify_draft(original, draft, snapshot, candidate, current)
    local issue = "准备餐效时技能池已变化"
    compare(current.fixed, candidate.fixed, issue)
    need(#candidate.outcomes == #current.outcomes, issue)
    for i, old in ipairs(candidate.outcomes) do
        local now = current.outcomes[i]
        need(old.a == now.a and old.b == now.b and old.hi == now.hi and old.lo == now.lo, issue)
    end
    isolated(original, draft)
    compare(numbers(field(original, "skillArray"), SKILL, 16), snapshot.native, "原版技能已变化")
    compare(numbers(field(draft, "skillArray"), SKILL, 16), snapshot.target, "技能写入校验失败")
    verify_flags(original, snapshot.native)
    verify_flags(draft, snapshot.target)
    compare(original_data(original), snapshot.stats, "原版餐效数值已变化")
    compare(original_data(draft), snapshot.stats, "附加数值或持续时间不一致")
end

local cfg, dirty, read_only, save_at, name_note, ui_failed
local frame, active, scopes, sequence = 0, false, {}, 0
local view, hint, last_result, problem, config_note
local last_preview, stamp, preview_id = -1000, "", 0
local expected, resultNote, requested, reader, posted
local previews, confirmations, executions, submitted, diningCalls = 0, 0, 0, 0, 0
local code, verification = "waiting", "none"
local function defaults()
    local out = {version = 1, enabled = true, current = 1, presets = {}}
    for i = 1, 5 do out.presets[i] = {name = "预设 " .. i, slot1 = "random", slot2 = "random"} end
    return out
end

local function save()
    if not dirty or read_only then return end
    save_at = nil
    local ok, saved = pcall(json and json.dump_file, FILE, cfg, 2)
    dirty = not (ok and saved == true)
    config_note = dirty and "预设写入失败，当前修改仅在本次运行有效" or nil
end

local function load_config()
    cfg = defaults()
    local raw = api(fs.read, FILE)
    need(type(raw) == "string", "无法读取配置")
    if raw == "" then
        -- REF uses a case-sensitive regex. Windows can open the same file under a different case.
        local pattern = (MOD .. "[.]json"):gsub("%a", function(c) return "[" .. c:lower() .. c:upper() .. "]" end)
        local files = api(fs.glob, pattern)
        need(type(files) == "table" and not next(files), "已有预设文件为空或无法读取")
        dirty = true
        save()
        return
    end
    local value = api(json.load_string, raw)
    need(type(value) == "table" and value.version == 1 and type(value.enabled) == "boolean"
        and type(value.presets) == "table" and #value.presets == #cfg.presets
        and integer(value.current) and value.current >= 1 and value.current <= #cfg.presets, "预设文件格式不符")
    -- JSON nulls disappear when REF translates arrays into Lua tables. Neither the
    -- length operator nor ipairs alone proves all five entries survived decoding.
    for key in pairs(value.presets) do
        need(integer(key) and key >= 1 and key <= #cfg.presets, "预设编号不符")
    end
    for i = 1, #cfg.presets do
        local preset = value.presets[i]
        need(type(preset) == "table" and type(preset.name) == "string", "预设名称不符")
        for _, key in ipairs({"slot1", "slot2"}) do
            need(type(preset[key]) == "string" or integer(preset[key]), "预设技能格式不符")
        end
    end
    cfg = value
end

local function preset()
    return cfg.presets[cfg.current]
end

local function id_of(value)
    if value == "random" or value == 0 then return 0 end
    if type(value) == "string" then return ids[value] end
    if symbols[value] then return value end
    return nil
end

local function selected()
    local p = preset()
    return id_of(p.slot1), id_of(p.slot2)
end

local function title(id)
    return labels[id] or symbols[id] or "未知技能"
end

local function ready_thread()
    local raw = api(sdk.get_thread_context)
    need(raw ~= nil and (integer(api(sdk.to_int64, raw)) or 0) ~= 0, "当前线程暂不可用")
    return need(integer(api(thread.get_id)), "线程标识不可用")
end

-- FacilityDining.execute first queues a meal event. Only an explicit read of the
-- current hunter after that event can show which skills are actually active.
local PM, CONTROL, PLAYER = "app.PlayerManager", "app.cPlayerManageControl", "app.cPlayerManageInfo"
local HUNTER, STATUS, LIVE = "app.HunterCharacter", "app.cHunterStatus", "app.cHunterMealEffect"
local function bind_reader()
    bind_manager("players", PM)
    bind_field("playersList", PM, "_PlayerList", CONTROL .. "[]")
    bind_field("playerInfo", CONTROL, "_PlayerInfo", PLAYER)
    bind_method("master", PM, "getMasterPlayer", PLAYER, {})
    bind_field("destroying", PLAYER, "_IsRequestedDestroy", BOOL)
    bind_method("valid", PLAYER, "get_CharacterValid", BOOL, {})
    bind_field("hunter", PLAYER, "<Character>k__BackingField", HUNTER)
    bind_field("holder", HUNTER, "_ContextHolder", "app.IHunterContextHolder")
    bind_method("context", HUNTER, "get_HunterContext", "app.cHunterContext", {})
    bind_field("user", "app.cHunterContext", "_IsUserControl", BOOL)
    bind_field("status", "app.cHunterContext", "<HunterStatus>k__BackingField", STATUS)
    bind_method("npc", STATUS, "get_IsNpc", BOOL, {})
    bind_field("hunterMeal", STATUS, "_MealEffect", LIVE)
    bind_field("isActive", LIVE, "_IsEffectActive", BOOL)
    bind_field("liveMeal", LIVE, "_MealEffect", EFFECT)
end

local function read_current(target)
    ready_thread()
    local mgr = instance("players", PM)
    local list = field(mgr, "playersList")
    local first = field(element(list, 0, count(list, 256)), "playerInfo")
    local ptr = call(first, "get_address")
    need(matches(first, PLAYER) and integer(ptr) and ptr ~= 0, "本机玩家暂不可用")
    local player = method("master", mgr)
    need(call(player, "get_address") == ptr
        and field(player, "destroying") == false and method("valid", player) == true, "本机玩家暂不可用")
    local hunter = field(player, "hunter")
    field(hunter, "holder")
    local context = method("context", hunter)
    need(field(context, "user") == true, "等待猎人恢复操作")
    local status = field(context, "status")
    need(method("npc", status) == false, "角色尚未就绪")
    local current = field(mgr, "playersList")
    local owner = field(element(current, 0, count(current, 256)), "playerInfo")
    need(call(owner, "get_address") == ptr and field(player, "destroying") == false
        and call(field(player, "hunter"), "get_address") == call(hunter, "get_address")
        and field(context, "user") == true, "猎人已切换")
    local live = field(status, "hunterMeal")
    if field(live, "isActive") ~= true then return "inactive", "当前没有生效中的餐效。" end
    local effect = field(live, "liveMeal")
    local actual = numbers(field(effect, "skillArray"), SKILL, 16)
    for i = 1, 4 do
        if actual[i] ~= target[i] then
            return "different", "当前餐效与上次提交不一致。用餐结束后可重新核对。"
        end
    end
    for i = 5, #actual do
        if actual[i] ~= 0 then return "different", "当前有额外技能，与上次提交不一致。" end
    end
    -- Same two bitsets checked by cHunterMealEffect.isActiveSkill.
    for _, key in ipairs({"flags", "enabledFlags"}) do
        local words = numbers(field(field(effect, key), "words"), "System.UInt32", 32)
        for i = 2, 4, 2 do
            local id = actual[i]
            local word = need(words[(id >> 5) + 1], "技能状态位越界")
            if word & (1 << (id & 31)) == 0 then
                return "inactive_slot", "四项一致，但两个随机技能未全部启用。"
            end
        end
    end
    return "match", "四项一致，两槽均已启用。"
end

local function publish(route, result)
    result.route = route
    view, stamp, last_preview, hint = result, route .. ":" .. table.concat(result.recipe, ","), frame, nil
end

local function preview(args, storage)
    previews = previews + 1
    if code == "waiting" then code = "preview" end
    preview_id = preview_id + 1
    storage[GUARD] = {id=preview_id, receiver=args[2]}
end

local function finish_preview(route, owner, storage)
    local request = storage[GUARD]
    storage[GUARD] = nil
    if not request or request.id ~= preview_id or not cfg.enabled or ui_failed then return end
    ready_thread()
    -- The game may finish filling in the selected indices in the original call.
    local recipe = selection(route, managed(request.receiver, owner))
    local key = route .. ":" .. table.concat(recipe, ",")
    if view and not view.closed and key == stamp and frame - last_preview < 120 then return end
    local result = inspect(recipe)
    if request.id == preview_id and active and cfg.enabled then publish(route, result) end
end

-- Only the three concrete confirmation callbacks can authorize an execute on
-- the same thread. A nested cancel masks the outer scope until the matching post.
local function begin(route, owner, args, storage)
    local tid = ready_thread()
    local token = {parent = scopes[tid], tid = tid, frame = frame, route = route}
    storage[GUARD] = token
    scopes[tid] = token
    if uint_arg(args[3]) ~= 0 then return end
    preview_id = preview_id + 1
    sequence = sequence + 1
    token.sequence = sequence
    confirmations, code = confirmations + 1, "confirm"
    expected, resultNote, requested, last_result, verification = nil, nil, false, nil, "none"
    local receiver = managed(args[2], owner)
    local recipe = selection(route, receiver)
    token.recipe = recipe
end

local function expire(token)
    while token do
        if token.sequence == sequence and frame - token.frame > 2 and code == "confirm" then
            code, last_result = "expired", "确认已超时，未匹配到同次结算，保留原版。"
            return
        end
        token = token.parent
    end
end

local function finish(storage)
    local token = storage[GUARD]
    storage[GUARD] = nil
    if token and scopes[token.tid] == token then
        scopes[token.tid] = token.parent
        if token.parent and frame - token.parent.frame > 2 then
            expire(token.parent)
            scopes[token.tid] = nil
        end
        if token.sequence == sequence and token.recipe and not token.used then
            code, last_result = "no_execute", "已收到确认，未收到结算回调。"
        end
    end
end

local function submit(args, storage)
    local tid = ready_thread()
    local token = scopes[tid]
    if not token or token.sequence ~= sequence or token.used or not token.recipe or frame - token.frame > 2 then return end
    token.used = true
    executions = executions + 1
    local a, b = selected()
    if a == 0 and b == 0 then
        code, last_result = "random", "本餐沿用原版随机"
        return
    end
    need(uint_arg(args[4]) == 2, "实际追加项未满两项")
    local dining = managed(args[2], DINING)
    local recipe = item_pair(field(dining, "info"))
    need(same_recipe(recipe, token.recipe), "确认前食材已变化")
    local ticket = preview_id
    if view then view.closed = true end
    local candidate = inspect(recipe)
    if scopes[tid] ~= token or token.sequence ~= sequence then return end
    if ticket == preview_id then publish(token.route, candidate) end
    local invalid = reason(candidate, a, b, groups)
    if invalid then error(invalid, 0) end
    local pair = choose(candidate, a, b, math.random)
    local original = managed(args[3], EFFECT)
    local draft, snapshot = stage(original, candidate, pair)
    if scopes[tid] ~= token or token.sequence ~= sequence then return end
    local summary = "本餐  " .. title(pair.a) .. "  /  " .. title(pair.b)
    local record = {skills={candidate.fixed[1], pair.a, candidate.fixed[2], pair.b}, summary=summary, sequence=token.sequence}
    if not draft then
        record.native = true
        storage[GUARD .. "_result"] = record
        return
    end
    local ptr = api(sdk.to_ptr, draft)
    need(ptr ~= nil and call(managed(ptr, EFFECT), "get_address") == call(draft, "get_address"),
        "餐效副本指针核验失败")
    if view == candidate then view.closed = true end
    local current = inspect(recipe)
    if scopes[tid] ~= token or token.sequence ~= sequence or not cfg.enabled then return end
    need(same_recipe(recipe, item_pair(field(dining, "info"))), "准备餐效时食材已变化")
    if ticket == preview_id then publish(token.route, current) end
    verify_draft(original, draft, snapshot, candidate, current)
    if scopes[tid] ~= token or token.sequence ~= sequence or not cfg.enabled then return end
    -- The wrapper owns the reference until after execute captures the object.
    -- No game or SDK operation follows the single commit to the argument.
    storage[GUARD] = draft
    storage[GUARD .. "_result"] = record
    code = "pending"
    args[3] = ptr
end

local function submitted_meal(storage)
    local record = storage[GUARD .. "_result"]
    storage[GUARD], storage[GUARD .. "_result"] = nil, nil
    if not record or record.sequence ~= sequence or not cfg.enabled then return end
    expected = record.skills
    code = record.native and "native" or "submitted"
    if not record.native then submitted = submitted + 1 end
    last_result = record.summary .. (record.native and "（原版已匹配）" or "（已提交）")
end

local function failure(kind, err)
    local message = tostring(err)
    if kind == "preview" then
        view, hint = nil, message
    else
        sequence = sequence + 1
        code, expected, resultNote, requested, verification = "fallback", nil, nil, false, "none"
        last_result = "本餐沿用原版 · " .. message
    end
end

local function hook(key, kind, pre, post)
    local method_def = need(methods[key], "缺少挂接点 " .. key)
    local function before(args)
        if not active or ui_failed or not cfg.enabled or not args then return end
        if kind == "commit" then diningCalls = diningCalls + 1 end
        local previous = sequence
        local ok, err = pcall(function()
            local storage = need(api(thread.get_hook_storage), "无法绑定本次调用")
            pre(args, storage)
        end)
        if not ok then
            if not active or not cfg.enabled or (kind == "commit" and sequence ~= previous) then return end
            -- A failed nested confirmation must never borrow an outer authorization.
            if kind == "confirm" or kind == "commit" then scopes = {} end
            failure(kind, err)
        end
    end
    local function after(retval)
        if active and post then
            local ticket = preview_id
            local ok, err = pcall(function()
                local storage = need(api(thread.get_hook_storage), "回调状态已失效")
                post(storage)
            end)
            if not ok and active and cfg.enabled and (kind ~= "preview" or ticket == preview_id) then
                if kind ~= "preview" then scopes = {} end
                failure(kind, err)
            end
        end
        return retval
    end
    need(api(sdk.hook, method_def.method, before, after) ~= false, "回调注册失败 " .. key)
end

local function bind_views()
    for prefix, owner in pairs({main = MAIN, quick = QUICK, content = CONTENT}) do
        bind_field(prefix .. "Base", owner, "<_PortableFoodType>k__BackingField", BASE)
        bind_field(prefix .. "Indices", owner, prefix == "content" and "<_AddFoods>k__BackingField"
            or "<_AddFoodsIndex>k__BackingField", INT .. "[]")
    end
    bind_field("quickUse", QUICK, "<_UseAddFoods>k__BackingField", BOOL)
    bind_field("quickCount", QUICK, "<_AddFoodsNum>k__BackingField", INT)
    bind_field("myset", MYSET, "<_MysetData>k__BackingField", INFO)
    bind_field("confirmedSet", CONFIRM, "mysetData", INFO)
    for route, owner in pairs({main = MAIN, quick = QUICK, myset = MYSET, content = CONTENT}) do
        bind_method("preview:" .. route, owner, "getCurrentMealEffect", EFFECT, {BOOL}, false, true)
    end
    bind_method("confirm:main", MAIN, "<execute>b__85_1", VOID, {INT}, false, true)
    bind_method("confirm:quick", QUICK, "<execute>b__46_1", VOID, {INT}, false, true)
    bind_method("confirm:confirmMyset", CONFIRM, "<executeMyset>b__1", VOID, {INT}, false, true)
    bind_method("close", "app.GUI090200", "onClose", VOID, {}, false, true)
    bind_method("endQuick", QUICK, "end", VOID, {}, false, true)
end

local function install()
    need(call(reframework, "get_game_name") == "mhwilds" and api(sdk.get_tdb_version) == 81,
        "需要 Monster Hunter Wilds · TDB 81")
    need(thread and thread.get_id and thread.get_hook_storage and sdk.get_thread_context
        and sdk.hook and sdk.is_managed_object and sdk.to_managed_object
        and sdk.to_int64 and sdk.to_ptr, "缺少 REFramework 接口")
    bind_core()
    bind_views()
    local bound, issue = pcall(bind_reader)
    reader = bound
    if not reader then emit("核对接口不可用 · " .. tostring(issue)) end
    local ok, lang = pcall(bind_names)
    if ok then language = lang else emit("标签使用内部名称 · " .. tostring(lang)) end
    for route, owner in pairs({main = MAIN, quick = QUICK, myset = MYSET, content = CONTENT}) do
        hook("preview:" .. route, "preview", preview, function(storage)
            finish_preview(route, owner, storage)
        end)
    end
    for route, owner in pairs({main = MAIN, quick = QUICK, confirmMyset = CONFIRM}) do
        hook("confirm:" .. route, "confirm", function(args, storage)
            begin(route, owner, args, storage)
        end, finish)
    end
    local function close()
        preview_id = preview_id + 1
        if view then view.closed = true end
    end
    hook("close", "preview", close)
    hook("endQuick", "preview", close)
    hook("execute", "commit", submit, submitted_meal)
    active = true
    emit(("BOOT v=%s state=%s hooks=10 reader=%s"):format(VERSION,
        cfg.enabled and "queued" or "off", tostring(reader)))
end

local font, nextFontTry = nil, 0
local function load_font()
    if imgui and imgui.load_font and not font and frame >= nextFontTry then
        local ok, id = pcall(imgui.load_font, MOD .. "/NotoSansSC-Regular.otf", 18)
        if ok and integer(id) and id >= 0 then font = id end
        nextFontTry = frame + 300
    end
end
local function changed()
    if code == "confirm" then
        code, last_result = "fallback", "确认后预设已更改，本餐沿用原版。"
    end
    dirty, scopes = true, {}
    save()
end

local function slot_choices(index, p, key)
    local other = id_of(p["slot" .. (3 - index)])
    local cached = view and view.options and view.options[index]
    if cached and cached.other == other and cached.value == p[key] then return cached end
    local id = id_of(p[key])
    local current, labels_for_slot, values = 1, {"保持原版随机"}, {"random"}
    if view then
        local matches = view.seen[3 - index][other]
        for _, skill in ipairs(view.ids[index]) do
            values[#values + 1] = symbols[skill]
            local note = matches and not matches[skill] and "（冲突）" or ""
            labels_for_slot[#labels_for_slot + 1] = title(skill) .. note .. "##" .. symbols[skill]
            if skill == id then current = #values end
        end
    end
    if id ~= 0 and current == 1 then
        current = #values + 1
        values[current] = p[key]
        labels_for_slot[current] = "已保留 · " .. (id and title(id) or "旧版技能") .. "（待复核）"
    end
    local options = {current=current, labels=labels_for_slot, values=values, other=other, value=p[key]}
    if view then
        view.options = view.options or {}
        view.options[index] = options
    end
    return options
end

local function draw_slot(index)
    local p, key = preset(), "slot" .. index
    local options = slot_choices(index, p, key)
    if imgui.set_next_item_width then imgui.set_next_item_width(-145) end
    local edited, slot = imgui.combo("随机技能槽位 " .. index, options.current, options.labels)
    if edited and options.values[slot] ~= nil and options.values[slot] ~= p[key] then
        p[key] = options.values[slot]
        changed()
    end
end

local function summary()
    if problem then return "未兼容" end
    if read_only then return "配置异常" end
    if config_note then return "未保存" end
    if not cfg.enabled then return "已关闭" end
    local a, b = selected()
    local state
    if a == 0 and b == 0 then state = "双随机"
    elseif not view or view.closed then state = "待核对"
    elseif reason(view, a, b, groups) then state = "冲突，沿用原版"
    else state = a == 0 and "锁槽 2" or b == 0 and "锁槽 1" or "双锁" end
    return "预设 " .. cfg.current .. " · " .. state
end

local function diagnostics()
    if imgui.button("写入诊断日志") then
        local blocked = problem and "incompatible" or read_only and "config" or not cfg.enabled and "off"
        local outside = diningCalls > 0 and executions == 0 and (code == "waiting" or code == "preview")
        local state = blocked or ((previews + confirmations + diningCalls > 0 or code ~= "waiting") and "observed" or "queued")
        emit(("CHECK v=%s state=%s code=%s previews=%d confirms=%d executions=%d submitted=%d verify=%s dining=%d"):format(
            VERSION, state, blocked or (outside and "outside" or code), previews, confirmations,
            executions, submitted, verification, diningCalls))
        posted = frame
    end
    if posted and frame - posted < 150 then imgui.text("已请求输出诊断，请在 REF 日志中搜索 CHECK。") end
end

local function panel()
    if not imgui.collapsing_header("自炊 · 随机猫饭技能  [" .. summary() .. "]  " .. VERSION .. "###" .. MOD) then return end
    if problem then imgui.text("已保留原版流程 · " .. problem) diagnostics() return end
    if read_only then
        imgui.text("预设文件无法读取，已保留原文件。")
        imgui.text("修复或移走 " .. FILE .. " 后重载脚本。")
        diagnostics()
        return
    end
    local edited, enabled = imgui.checkbox("启用自选技能", cfg.enabled)
    if edited and type(enabled) == "boolean" and cfg.enabled ~= enabled then
        cfg.enabled = enabled
        preview_id = preview_id + 1
        sequence = sequence + 1
        previews, confirmations, executions, submitted, diningCalls = 0, 0, 0, 0, 0
        code, expected, resultNote, requested, verification = "waiting", nil, nil, false, "none"
        last_result, posted = nil, nil
        if view then view.closed = true end
        changed()
    end
    local names = {}
    for i, entry in ipairs(cfg.presets) do
        local readable = entry.name:gsub("[%c#]", "")
        names[i] = i .. "  " .. (readable:find("%S") and readable or "未命名")
    end
    local switched, current = imgui.combo("当前预设", cfg.current, names)
    if switched and cfg.presets[current] and current ~= cfg.current then
        cfg.current, name_note = current, nil
        changed()
    end
    local p = preset()
    local renamed, name = imgui.input_text("预设名称", p.name, 0)
    if renamed and type(name) == "string" then
        if #name > 96 or not utf8.len(name) then
            name_note = "名称过长或无效，最多可输入 96 字节。"
        else
            local clean = name:gsub("[%c#]", "")
            name_note = clean ~= name and "名称已去掉控制字符和 #。" or nil
            if p.name ~= clean then
                p.name, dirty = clean, true
                if imgui.is_item_active and imgui.is_item_active() then save_at = frame + 20 else save() end
            end
        end
    end
    if name_note then imgui.text(name_note) end
    if config_note then
        imgui.text(config_note)
        if imgui.button("重试保存") then save() end
    end
    imgui.separator()
    if view then
        imgui.text((view.closed and "上次配方" or "食材技能") .. "    " ..
            title(view.fixed[1]) .. "  /  " .. title(view.fixed[2]))
    else
        imgui.text(hint or "请在便携烤肉架或帐篷选齐三种食材。")
        imgui.text("锁定槽位前，请先打开完整配方。")
    end
    draw_slot(1)
    draw_slot(2)
    if (p.slot1 ~= "random" or p.slot2 ~= "random") and imgui.button("两槽恢复原版随机") then
        p.slot1, p.slot2 = "random", "random"
        changed()
    end
    local a, b = selected()
    local why = reason(view, a, b, groups)
    if not cfg.enabled then
        imgui.text("已关闭，使用游戏原始结算。")
    elseif view and view.closed then
        imgui.text("重新进入选材界面后刷新候选。")
    elseif why then
        imgui.text(why)
        imgui.text("无法满足时保留预设，本餐使用原版结果。")
        if view and a and b and a ~= 0 and b ~= 0 and not reason(view, b, a, groups)
            and imgui.button("交换两槽") then
            p.slot1, p.slot2 = p.slot2, p.slot1
            changed()
        elseif view and a ~= 0 and b ~= 0 then
            for i = 1, 2 do
                if imgui.button("仅槽位 " .. i .. " 恢复随机") then
                    p["slot" .. i] = "random"
                    changed()
                    break
                end
            end
        end
    elseif a == 0 and b == 0 then
        imgui.text("两槽均由游戏抽取。")
    elseif a == 0 or b == 0 then
        local slot = a == 0 and 2 or 1
        local count = view.seen[slot][slot == 1 and a or b].count
        imgui.text(("另一槽有 %d 个技能可搭配，按条件概率抽取。"):format(count))
    else
        imgui.text("按指定顺序锁定两槽。")
    end
    if last_result then
        imgui.separator()
        imgui.text((expected and "上次提交" or "上次确认") .. "  ·  " .. last_result)
    end
    if not cfg.enabled then diagnostics() return end
    if expected then
        if reader then
            if imgui.button("核对当前餐效") then requested = true end
            imgui.text(resultNote and ("上次核对  ·  " .. resultNote) or "吃完并恢复操作后，可核对猎人当前的餐效。")
        else
            imgui.text("核对接口不可用，请查看猎人状态页。")
        end
    end
    imgui.text(("选材回调 %d  ·  确认 %d  ·  结算 %d  ·  提交副本 %d"):format(
        previews, confirmations, executions, submitted))
    diagnostics()
end

local function draw()
    if not imgui then return end
    load_font()
    local pushed = font ~= nil and imgui.pop_font and pcall(imgui.push_font, font)
    local scoped = imgui.pop_id and pcall(imgui.push_id, MOD)
    local ok, err = pcall(panel)
    if scoped then pcall(imgui.pop_id) end
    if pushed then pcall(imgui.pop_font) end
    if not ok and not ui_failed then
        emit("菜单暂时不可用 · " .. tostring(err))
        scopes = {}
        if code == "confirm" then failure("confirm", "烹饪菜单已中断") end
    end
    ui_failed = not ok
end

local function startup()
    local ok, err = pcall(load_config)
    if not ok then
        read_only, cfg = true, defaults()
        emit("配置未覆盖 · " .. tostring(err))
    end
    load_font()
    api(re.on_draw_ui, draw)
    api(re.on_frame, function()
        frame = frame + 1
        if requested and active and cfg.enabled and expected then
            requested = false
            local target = expected
            local ok, state, note = pcall(read_current, target)
            if active and cfg.enabled and expected == target then
                verification = ok and state or "unavailable"
                resultNote = ok and note or "当前猎人暂不可用，请在恢复操作后重试。"
            end
        end
        if save_at and frame >= save_at then save() end
        for tid, token in pairs(scopes) do
            if frame - token.frame > 2 then
                scopes[tid] = nil
                expire(token)
            end
        end
    end)
    if re.on_config_save then api(re.on_config_save, save) end
    api(re.on_script_reset, function()
        active, scopes, view, labels = false, {}, nil, {}
        _G[GUARD] = nil
        save()
    end)
    if read_only then emit("BOOT v=" .. VERSION .. " state=config hooks=0") else install() end
end

local ok, err = pcall(startup)
if not ok then
    active, problem = false, tostring(err)
    emit("未启用 · " .. problem)
end
