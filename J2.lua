local function validstack()
    if type(debug) ~= "table" or type(debug.info) ~= "function" then return false end

    for level = 2, 32 do
        local source = debug.info(level, "s")

        if source == nil then break end

        if type(source) == "string"
            and source:find("fp9F19AN195VAJJK1", 1, true) then
            return true
        end
    end

    return false
end

if not validstack() then
    game:GetService("Players").LocalPlayer:Kick("oi u cannot use this outside the main url.")
    return
end

print("pass.")
