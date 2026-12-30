local env = getgenv()
local current = env.__LOADED
if current == true or (current and current.Parent) then
	return warn("QuickLoader already loaded!")
end
env.__LOADED = true -- blocks a second run while this one is still downloading

local lib, gui

local function build()
	lib = loadstring(game:HttpGet("https://raw.githubusercontent.com/DRZ1NK/QuickLoader/refs/heads/main/Lib.lua"))()
	local TweenService = game:GetService("TweenService")

	local SURFACE = Color3.fromRGB(22, 24, 29)
	local RAISED = Color3.fromRGB(34, 37, 45)
	local HOVER = Color3.fromRGB(46, 51, 64)
	local TEXT = Color3.fromRGB(242, 243, 245)
	local MUTED = Color3.fromRGB(156, 163, 175)

	local function new(class, props, parent)
		local inst = Instance.new(class)
		for k, v in pairs(props) do inst[k] = v end
		inst.Parent = parent
		return inst
	end
	local function round(inst, r)
		new("UICorner", { CornerRadius = UDim.new(0, r) }, inst)
	end
	local function hover(btn, idle)
		btn.MouseEnter:Connect(function() btn.BackgroundColor3 = HOVER end)
		btn.MouseLeave:Connect(function() btn.BackgroundColor3 = idle end)
	end

	local name = ""
	for _ = 1, 15 do name = name .. string.char(math.random(97, 122)) end
	gui = new("ScreenGui", { Name = name, ResetOnSpawn = false }, gethui())

	local OPEN, CLOSED = UDim2.new(0, 240, 0, 300), UDim2.new(0, 240, 0, 40)
	local main = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0.5, -150),
		Size = OPEN,
		BackgroundColor3 = SURFACE,
		ClipsDescendants = true,
	}, gui)
	round(main, 12)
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
		if lib.destroy then lib.destroy() end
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
	if lib and lib.destroy then lib.destroy() end
	env.__LOADED = false
	warn("QuickLoader failed to load: " .. tostring(err))
end
