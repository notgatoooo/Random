--this code is a mess
if mspaint then
    mspaint.AddonInfo = {
        Name = "Minecraftizer",
        Title = "Minecraftizer",
        Description = "Minecraft textures :)",
        Game = "*",
    }
elseif not odh_shared_plugins then return end

local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local materialTextures = {
    [Enum.Material.Asphalt] = "rbxassetid://10777285622",
    [Enum.Material.Basalt] = "rbxassetid://10777285622",
    [Enum.Material.Brick] = "rbxassetid://10777285622",
    [Enum.Material.Carpet] = "rbxassetid://18699165714",
    [Enum.Material.Fabric] = "rbxassetid://18699165714",
    [Enum.Material.CeramicTiles] = "rbxassetid://82688463827095",
    [Enum.Material.Cobblestone] = "rbxassetid://112006332656762",
    [Enum.Material.Concrete] = "rbxassetid://76434845888896",
    [Enum.Material.CrackedLava] = "rbxassetid://6072514670",
    [Enum.Material.DiamondPlate] = "rbxassetid://121527765592383",
    [Enum.Material.Glacier] = "rbxassetid://138703197443219",
    [Enum.Material.Glass] = "rbxassetid://11384458772",
    [Enum.Material.Granite] = "rbxassetid://84691298982406",
    [Enum.Material.Grass] = "rbxassetid://129412557796389",
    [Enum.Material.LeafyGrass] = "rbxassetid://129412557796389",
    [Enum.Material.Ground] = "rbxassetid://114241584338245",
    [Enum.Material.Ice] = "rbxassetid://11413423466",
    [Enum.Material.Marble] = "rbxassetid://71371694781487",
    [Enum.Material.Metal] = "rbxassetid://8677286748",
    [Enum.Material.Mud] = "rbxassetid://5104022863",
    [Enum.Material.Pavement] = "rbxassetid://76838016906118",
    [Enum.Material.Rock] = "rbxassetid://92531008905854",
    [Enum.Material.Salt] = "rbxassetid://112438351210604",
    [Enum.Material.Sand] = "rbxassetid://9277770677",
    [Enum.Material.Sandstone] = "rbxassetid://120884186339230",
    [Enum.Material.Slate] = "rbxassetid://92531008905854",
    [Enum.Material.Snow] = "rbxassetid://11108881974",
    [Enum.Material.Wood] = "rbxassetid://8676581022",
    [Enum.Material.WoodPlanks] = "rbxassetid://8676581022",
    [Enum.Material.ClayRoofTiles] = "rbxassetid://10777285622",
    [Enum.Material.CorrodedMetal] = "rbxassetid://138437553292288",
    [Enum.Material.Limestone] = "rbxassetid://13500833560",
    [Enum.Material.Pebble] = "rbxassetid://18401162490",
    [Enum.Material.Plaster] = "rbxassetid://98662295922306",
    [Enum.Material.RoofShingles] = "rbxassetid://10777285622",
}

local TAG = "__MCFT-thing"
--local DEBUG = true
local FRAME_BUDGET = 0.002
local FACES = Enum.NormalId:GetEnumItems()

local enabled = false
local queue, head, tail = {}, 1, 0
local worker, listener

local report = function() end

if DEBUG and mspaint then
    local ok, uPrint = pcall(function()
        return loadstring(game:HttpGet("https://raw.githubusercontent.com/notgatoooo/Random/refs/heads/main/M/C/ColoredP.lua"))()
    end)

    if ok then
        local template = '<font color="#A0522D">Minecraftizer</font> <font color="#55FF55">Debug Statistics</font>\n    Parts Applied: %s\n    Currently Applying Part: %s'
        local log = uPrint.log(template:format(0, "None"))
        local lastReport = 0

        report = function(part, force)
            local now = os.clock()
            if not force and now - lastReport < 0.25 then return end
            lastReport = now

            local name = part and part:GetFullName():gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;") or "None"
            log:Set(template:format(#CollectionService:GetTagged(TAG), name))
        end
    else
        warn("Minecraftizer debug failed to load:", uPrint)
    end
end

local function applyTexture(part)
    if part.Transparency >= 0.99 or not part:IsDescendantOf(workspace) then return end

    local id = materialTextures[part.Material]
    if not id or part:FindFirstChild(TAG) then return end

    local color = part.Color
    for _, face in ipairs(FACES) do
        local texture = Instance.new("Texture")
        texture.Name = TAG
        texture.Texture = id
        texture.Face = face
        texture.StudsPerTileU = 4
        texture.StudsPerTileV = 4
        texture.Color3 = color
        texture.Parent = part
    end
    CollectionService:AddTag(part, TAG)
end

local function removeTexture(part)
    for _, child in ipairs(part:GetChildren()) do
        if child.Name == TAG and child:IsA("Texture") then
            child:Destroy()
        end
    end
    CollectionService:RemoveTag(part, TAG)
end

local function clearQueue()
    table.clear(queue)
    head, tail = 1, 0
    if worker then
        worker:Disconnect()
        worker = nil
    end
end

local function processQueue()
    local handler = enabled and applyTexture or removeTexture
    local deadline = os.clock() + FRAME_BUDGET

    while head <= tail do
        local part = queue[head]
        queue[head] = nil
        head += 1
        handler(part)
        report(enabled and part or nil)

        if os.clock() >= deadline then return end
    end

    clearQueue()
    report(nil, true)
end

local function enqueue(object)
    if not object:IsA("BasePart") then return end

    tail += 1
    queue[tail] = object
    worker = worker or RunService.Heartbeat:Connect(processQueue)
end

local function start()
    if enabled then return end
    enabled = true
    clearQueue()

    listener = workspace.DescendantAdded:Connect(enqueue)
    for _, object in ipairs(workspace:GetDescendants()) do
        enqueue(object)
    end
end

local function stop()
    if not enabled then return end
    enabled = false
    clearQueue()

    listener:Disconnect()
    listener = nil
    for _, part in ipairs(CollectionService:GetTagged(TAG)) do
        enqueue(part)
    end
end

if mspaint then
    local toggle = mspaint.Groupbox:AddToggle("MinecraftizerEnabled", {
        Text = "Auto Apply",
        Default = false,
        Callback = function(state)
            if state then
                start()
            else
                stop()
            end
        end,
    })

    toggle:AddKeyPicker("MinecraftizerKeybind", {
        Text = "Minecraftizer",
        Default = "O",
        Mode = "Toggle",
        SyncToggleState = true,
    })

    local library = mspaint.Library or Library
    if library and library.OnUnload then
        library:OnUnload(stop)
    end

    toggle:SetValue(true)
else
    local _shared = odh_shared_plugins
    _shared.load_from_github_url("/notgatoooo/Random/refs/heads/main/atjzazaGKax.lua")

    local shared = odh_shared_plugins

    local tab = shared.CreateTab("Minecraftizer", "/notgatoooo/Random/refs/heads/main/Assets/mc")
    local Minecraftizer = tab:AddSection("Minecraftizer", "MADE BY GATO 😎")

    local toggle = Minecraftizer:AddToggle("Auto Apply", function(state)
        if state then
            start()
        else
            stop()
        end
    end)

    Minecraftizer:AddKeybind("Toggle Keybind", "O", function()
        toggle()
    end)

    toggle()
end
