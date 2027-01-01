-- One Lua VM per journey. Reproduce a failing prefix by keeping the seed and step count.
-- Use a separate deterministic stream for player actions. Mods can consume math.random.
return function(name, action)
    local function option(key, default)
        local raw=os.getenv(key)
        if not raw then return default end
        local n=math.tointeger(raw)
        assert(n and n>0 and n<2147483647, "invalid "..key)
        return n
    end
    local seed=option("MHW_SIM_SEED", 8023)
    local steps=option("MHW_SIM_STEPS", 360)
    local mayReload=os.getenv("MHW_SIM_RELOADS")~="0"
    math.randomseed(seed, 417)
    local state, totals=seed, {}
    local function pick(n)
        state=(state*48271)%2147483647
        return 1+(state%n)
    end
    local function count(label, extra)
        totals[label]=(totals[label] or 0)+(extra or 1)
    end
    for step=1,steps do
        local ok, why=pcall(action,step,pick,count,mayReload)
        assert(ok, ("%s seed=%d step=%d %s"):format(name,seed,step,tostring(why)))
    end
    local parts={}
    for label,n in pairs(totals) do
        parts[#parts+1]=label.."="..n
    end
    table.sort(parts)
    print(("SESSION %s seed=%d steps=%d %s"):format(name,seed,steps,table.concat(parts," ")))
end
