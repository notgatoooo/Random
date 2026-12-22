--i skidded ts from myself
local CoreGui = game:GetService("CoreGui")
local TextService = game:GetService("TextService")

local uPrint = {}
local Log = {}
Log.__index = Log

local entries = {}
local watched = {}
local bound = {}
local started = false

local function toPlain(msg)
	local plain = msg:gsub("<[^>]+>", "")
	plain = plain:gsub("&lt;", "<"):gsub("&gt;", ">"):gsub("&quot;", '"'):gsub("&apos;", "'")
	return (plain:gsub("&amp;", "&"))
end

local function findImage(row)
	return row:FindFirstChildWhichIsA("ImageLabel", true) or row:FindFirstChildWhichIsA("ImageButton", true)
end

local function resize(label, state)
	local width = label.AbsoluteSize.X
	if width < 1 then width = label.Size.X.Offset end
	if width < 1 then width = 500 end

	local text = toPlain(state.log.msg)
	local key = text .. "\0" .. width .. "\0" .. label.TextSize
	if state.key == key then return end
	state.key = key

	local params = Instance.new("GetTextBoundsParams")
	params.Text = text
	params.Font = label.FontFace
	params.Size = label.TextSize
	params.Width = width

	local ok, bounds = pcall(TextService.GetTextBoundsAsync, TextService, params)

	if bound[label] ~= state or state.key ~= key then return end

	local height
	if ok then
		height = bounds.Y + 6
	else
		local _, breaks = text:gsub("\n", "")
		height = (breaks + 1) * (label.TextSize + 2) + 6
	end

	local size, row = label.Size, state.row
	label.Size = UDim2.new(size.X.Scale, size.X.Offset, 0, height)
	row.Size = UDim2.new(row.Size.X.Scale, row.Size.X.Offset, 0, height)
end

local function applyIcon(state)
	local image, log = state.image, state.log
	if not (image and log.icon) then return end

	local position = image.Position
	image.Image = log.icon
	image.AnchorPoint = Vector2.new(image.AnchorPoint.X, log.iconY)
	image.Position = UDim2.new(position.X.Scale, position.X.Offset, log.iconY, 0)
end

local function unbind(label)
	local state = bound[label]
	if not state then return end
	bound[label] = nil

	for property, value in pairs(state.labelProps) do
		label[property] = value
	end
	state.row.Size = state.rowSize

	if state.image then
		for property, value in pairs(state.imageProps) do
			state.image[property] = value
		end
	end
end

local function bind(label, log)
	local row = label.Parent
	if not row or not row:IsA("GuiObject") then return end

	local image = log.hasIcon and findImage(row) or nil
	local state = {
		log = log,
		row = row,
		rowSize = row.Size,
		image = image,
		imageProps = image and { Image = image.Image, AnchorPoint = image.AnchorPoint, Position = image.Position },
		labelProps = {
			RichText = label.RichText,
			TextColor3 = label.TextColor3,
			TextXAlignment = label.TextXAlignment,
			TextYAlignment = label.TextYAlignment,
			TextWrapped = label.TextWrapped,
			Size = label.Size,
		},
	}
	bound[label] = state

	label.RichText = true
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextYAlignment = Enum.TextYAlignment.Top
	label.TextWrapped = true
	label.Text = log.msg

	local ancestor = row
	for _ = 1, 3 do
		ancestor = ancestor.Parent
		if not ancestor or not ancestor:IsA("GuiObject") then break end
		ancestor.ClipsDescendants = false
	end

	applyIcon(state)
	task.spawn(resize, label, state)
end

local function refresh(label)
	local text = label.Text
	local state = bound[label]
	if state and state.log.msg == text then return end

	unbind(label)

	local id = text:match("%d%d%d%d%d%d%d")
	local log = id and entries[id]
	if log then bind(label, log) end
end

local function watch(label)
	if watched[label] or not label:FindFirstAncestor("DevConsoleMaster") then return end
	watched[label] = true

	label:GetPropertyChangedSignal("Text"):Connect(function() refresh(label) end)
	label.Destroying:Connect(function() watched[label], bound[label] = nil, nil end)

	refresh(label)
end

local function start()
	if started then return end
	started = true

	CoreGui.DescendantAdded:Connect(function(object)
		if object:IsA("TextLabel") then task.defer(watch, object) end
	end)

	local console = CoreGui:FindFirstChild("DevConsoleMaster")
	if console then
		for _, object in ipairs(console:GetDescendants()) do
			if object:IsA("TextLabel") then watch(object) end
		end
	end
end

function Log:Set(msg)
	local old = self.msg
	if msg == old then return end
	self.msg = msg

	for label, state in pairs(bound) do
		if state.log == self and label.Text == old then
			label.Text = msg
			task.spawn(resize, label, state)
		end
	end
end

function Log:SetIcon(icon)
	self.icon = icon
	for _, state in pairs(bound) do
		if state.log == self then applyIcon(state) end
	end
end

function uPrint.log(msg, icon, hasIcon, iconY)
	local id
	repeat id = tostring(math.random(1e6, 9e6)) until not entries[id]

	local log = setmetatable({ msg = msg, icon = icon, hasIcon = hasIcon, iconY = iconY or 0.5 }, Log)
	entries[id] = log

	start()
	if hasIcon then warn(id) else print(id) end

	return log
end

return uPrint
