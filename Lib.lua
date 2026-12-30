local TweenService = game:GetService("TweenService")
local lib = {}
local MAX = 5
local COLORS = {
	info = Color3.fromRGB(91, 140, 255),
	success = Color3.fromRGB(61, 214, 140),
	error = Color3.fromRGB(255, 93, 93),
}

local function new(class, props, parent)
	local inst = Instance.new(class)
	for k, v in pairs(props) do inst[k] = v end
	inst.Parent = parent
	return inst
end

local function randomName()
	local s = ""
	for _ = 1, 15 do s = s .. string.char(math.random(97, 122)) end
	return s
end

local gui = new("ScreenGui", { Name = randomName(), ResetOnSpawn = false, DisplayOrder = 10 }, gethui())
local holder = new("Frame", {
	BackgroundTransparency = 1,
	AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.new(1, -12, 1, -12),
	Size = UDim2.new(0, 270, 1, -24),
}, gui)
new("UIListLayout", {
	Padding = UDim.new(0, 8),
	SortOrder = Enum.SortOrder.LayoutOrder,
	VerticalAlignment = Enum.VerticalAlignment.Bottom,
}, holder)

local active, count = {}, 0

local function label(parent, order, text, font, color)
	return new("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = order,
		Text = text,
		Font = font,
		TextSize = 14,
		TextColor3 = color,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, parent)
end

function lib.makenotis(title, text, duration, kind)
	duration = tonumber(duration) or 3
	title = tostring(title)
	kind = kind or (title == "Error" and "error") or "info"
	if #active >= MAX then table.remove(active, 1):Destroy() end

	count += 1
	local toast = new("Frame", {
		BackgroundColor3 = Color3.fromRGB(22, 24, 29),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = count,
	}, holder)
	new("UICorner", { CornerRadius = UDim.new(0, 10) }, toast)
	new("UIStroke", { Color = Color3.fromRGB(52, 56, 68) }, toast)
	new("UIPadding", {
		PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10),
		PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12),
	}, toast)
	new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, toast)

	local color = COLORS[kind] or COLORS.info
	label(toast, 1, title, Enum.Font.GothamBold, color)
	label(toast, 2, tostring(text):sub(1, 300), Enum.Font.Gotham, Color3.fromRGB(242, 243, 245))
	local bar = new("Frame", {
		BackgroundColor3 = color, BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 2), LayoutOrder = 3,
	}, toast)

	local scale = new("UIScale", { Scale = 0.85 }, toast)
	TweenService:Create(scale, TweenInfo.new(0.2, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	TweenService:Create(bar, TweenInfo.new(duration, Enum.EasingStyle.Linear), { Size = UDim2.new(0, 0, 0, 2) }):Play()
	table.insert(active, toast)

	task.delay(duration, function()
		local i = table.find(active, toast)
		if not i then return end
		table.remove(active, i)
		TweenService:Create(scale, TweenInfo.new(0.15), { Scale = 0 }):Play()
		task.delay(0.15, function() toast:Destroy() end)
	end)
end

function lib.destroy()
	table.clear(active)
	gui:Destroy()
end

return lib
