local depth = 0

for level = 1, 32 do
    local ok, source = pcall(debug.info, level, "s")

    if not ok or source == nil then break end

    depth += 1
end

if depth ~= 4 then
    game:GetService("Players").LocalPlayer:Kick("oi u cannot use this outside the main url.")
    return
end

print("pass.")
