-- Use the same prepared state for each trial. Target the first and last
-- occurrence of each distinct bound call (not just the first read in a hook).
return function(label, prepare)
    assert(wire and not wire.fault, "fault trials require the native fixture adapter")
    local seen, order = {}, {}
    local function operation(object, key)
        if key:match("^sdk%.") then return key end
        if key == "get_data" or key == "call" then
            return key .. "/" .. object:get_declaring_type():get_full_name() .. "/" .. object:get_name()
        end
        if key == "get_size" or key == "get_element" or key == "create_instance"
            or key == "get_address" or key == "get_type_definition"
            or key == "add_ref" or key == "set_field" or key == "get_reference_count" then
            local kind = object.kind or object.t
            return key .. "/" .. tostring(kind and kind.name or "object")
        end
    end
    local function trial(target, occurrence, throws)
        local act, check = prepare()
        local count = 0
        wire.fault = function(object, key)
            local id = operation(object, key)
            if id and not target then
                if not seen[id] then order[#order+1]=id end
                seen[id] = (seen[id] or 0)+1
            elseif id and id == target then
                count = count+1
                if count == occurrence then
                    if throws then error("injected " .. id) end
                    return true
                end
            end
        end
        local ok, result = pcall(act)
        wire.fault = nil
        assert(ok, result)
        if target then assert(count >= occurrence, "injection was not reached") end
        check(result, target == nil)
    end
    trial()
    local total = 0
    for _, target in ipairs(order) do
        local n = seen[target]
        for _, at in ipairs(n == 1 and {1} or {1,n}) do
            for _, throws in ipairs({false,true}) do
                local ok, err = pcall(trial, target, at, throws)
                assert(ok, ("%s %s occurrence=%s %s %s"):format(label,target,at,throws and "throw" or "nil",tostring(err)))
                total = total+1
            end
        end
    end
    assert(total > 0)
    print(("FAULT %s operations=%d trials=%d"):format(label,#order,total))
end
