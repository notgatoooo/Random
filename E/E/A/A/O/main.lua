for level = 1, 40 do
    local ok, source = pcall(debug.info, level, "s")

    if not ok or source == nil then
        break
    end

    print(level, source)
end

print("trace:")
print(debug.traceback())
