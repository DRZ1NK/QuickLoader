local env = getgenv()
local current = env.__LOADED
if current == true or (current and current.Parent) then
	return warn("QuickLoader already loaded!")
end
env.__LOADED = true -- blocks a second run while this one is still downloading

local TweenService = game:GetService("TweenService")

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

local function notifications()
	local lib = {}
	local MAX = 5
	local COLORS = {
		info = Color3.fromRGB(91, 140, 255),
		success = Color3.fromRGB(61, 214, 140),
		error = Color3.fromRGB(255, 93, 93),
	}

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
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0.1,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = count,
		}, holder)
		new("UICorner", { CornerRadius = UDim.new(0, 10) }, toast)
		new("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(36, 45, 72), Color3.fromRGB(18, 19, 24)) }, toast)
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
end

local lib, gui

local function build()
	lib = notifications()

	local SURFACE = Color3.fromRGB(22, 24, 29)
	local RAISED = Color3.fromRGB(34, 37, 45)
	local HOVER = Color3.fromRGB(46, 51, 64)
	local TEXT = Color3.fromRGB(242, 243, 245)
	local MUTED = Color3.fromRGB(156, 163, 175)

	local function round(inst, r)
		new("UICorner", { CornerRadius = UDim.new(0, r) }, inst)
	end
	local function hover(btn, idle)
		local rest = btn.BackgroundTransparency
		btn.MouseEnter:Connect(function() btn.BackgroundColor3, btn.BackgroundTransparency = HOVER, 0.1 end)
		btn.MouseLeave:Connect(function() btn.BackgroundColor3, btn.BackgroundTransparency = idle, rest end)
	end

	gui = new("ScreenGui", { Name = randomName(), ResetOnSpawn = false }, gethui())

	local OPEN, CLOSED = UDim2.new(0, 240, 0, 300), UDim2.new(0, 240, 0, 40)
	local main = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0.5, -150),
		Size = OPEN,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.1,
		ClipsDescendants = true,
	}, gui)
	round(main, 12)
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(36, 45, 72), Color3.fromRGB(18, 19, 24)) }, main)
	new("UIStroke", { Color = Color3.fromRGB(52, 56, 68) }, main)
	new("UIDragDetector", {}, main)

	new("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 14, 0, 0),
		Size = UDim2.new(1, -90, 0, 40),
		Text = "Quick Loader",
		Font = Enum.Font.GothamBold,
		TextSize = 15,
		TextColor3 = TEXT,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, main)

	local function headerButton(text, offset)
		local b = new("TextButton", {
			Position = UDim2.new(1, offset, 0, 6),
			Size = UDim2.new(0, 28, 0, 28),
			BackgroundColor3 = SURFACE,
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = text,
			Font = Enum.Font.GothamMedium,
			TextSize = 18,
			TextColor3 = MUTED,
		}, main)
		round(b, 8)
		hover(b, SURFACE)
		return b
	end
	local minimize = headerButton("–", -68)
	local close = headerButton("×", -36)

	local list = new("ScrollingFrame", {
		Position = UDim2.new(0, 10, 0, 44),
		Size = UDim2.new(1, -20, 1, -54),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = MUTED,
	}, main)
	new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, list)
	new("UIPadding", {
		PaddingTop = UDim.new(0, 1), PaddingBottom = UDim.new(0, 1),
		PaddingLeft = UDim.new(0, 1), PaddingRight = UDim.new(0, 6),
	}, list)

	local empty = new("TextLabel", {
		BackgroundTransparency = 1,
		Position = list.Position,
		Size = list.Size,
		Text = "No scripts yet.\nAdd one with AddButton(name, text, url).",
		Font = Enum.Font.Gotham,
		TextSize = 13,
		TextColor3 = MUTED,
		TextWrapped = true,
	}, main)

	local open = true
	minimize.MouseButton1Click:Connect(function()
		open = not open
		minimize.Text = open and "–" or "+"
		TweenService:Create(main, TweenInfo.new(0.2, Enum.EasingStyle.Quad), { Size = open and OPEN or CLOSED }):Play()
	end)
	close.MouseButton1Click:Connect(function()
		gui:Destroy()
		lib.destroy()
		env.__LOADED = false
	end)

	local buttons, count = {}, 0

	env.AddButton = function(id, text, url)
		if not gui.Parent then return warn("QuickLoader is closed, run it again first") end
		id = tostring(id or text)
		text = tostring(text or id)

		-- same name again replaces the button instead of adding a duplicate
		local old, order = buttons[id], nil
		if old then
			order = old.LayoutOrder
			old:Destroy()
		else
			count += 1
			order = count
		end
		empty.Visible = false

		local button = new("TextButton", {
			Name = id,
			LayoutOrder = order,
			Size = UDim2.new(1, 0, 0, 36),
			BackgroundColor3 = RAISED,
			BackgroundTransparency = 0.25,
			AutoButtonColor = false,
			Text = text,
			Font = Enum.Font.GothamMedium,
			TextSize = 14,
			TextColor3 = TEXT,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, list)
		round(button, 8)
		hover(button, RAISED)
		buttons[id] = button

		local loading = false
		button.MouseButton1Click:Connect(function()
			if loading then return end
			if type(url) ~= "string" or not url:match("^https?://") then
				return lib.makenotis("Error", text .. " has no valid http(s) URL", 4, "error")
			end
			loading = true
			button.Text = "Loading…"
			local ok, result = pcall(function()
				local fn, compileError = loadstring(game:HttpGet(url))
				return fn or error(compileError, 0)
			end)
			loading = false
			button.Text = text
			local function fail(e)
				lib.makenotis("Error", "Failed to run " .. text .. ": " .. tostring(e), 6, "error")
			end
			if not ok then return fail(result) end
			lib.makenotis("Started", text, 2, "success")
			task.spawn(function()
				local ran, e = pcall(result)
				if not ran then fail(e) end
			end)
		end)
	end

	env.__LOADED = gui
end

local ok, err = pcall(build)
if not ok then
	if gui then gui:Destroy() end
	if lib then lib.destroy() end
	env.__LOADED = false
	warn("QuickLoader failed to load: " .. tostring(err))
end
