local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

local PANEL_TITLE = "Violet"
local PANEL_WIDTH = 440
local PANEL_HEIGHT = 280
local HEADER_HEIGHT = 64
local EDGE_PADDING = 12
local LAUNCHER_SIZE = 48
local LAUNCHER_GAP = 10

local function create(className, parent, properties)
	local object = Instance.new(className)
	for property, value in pairs(properties) do
		object[property] = value
	end
	object.Parent = parent
	return object
end

local function round(parent, radius)
	create("UICorner", parent, { CornerRadius = UDim.new(0, radius) })
end

local function outline(parent, color, transparency)
	return create("UIStroke", parent, {
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Color = color,
		Thickness = 1,
		Transparency = transparency,
	})
end

local function gradient(parent, rotation, startColor, endColor)
	create("UIGradient", parent, {
		Rotation = rotation,
		Color = ColorSequence.new(startColor, endColor),
	})
end

local white = Color3.fromRGB(255, 255, 255)
local lilac = Color3.fromRGB(236, 223, 255)

local function lineIcon(parent, width, verticalOffset, rotation, color)
	local line = create("Frame", parent, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, verticalOffset),
		Size = UDim2.fromOffset(width, 2),
		BackgroundColor3 = color,
		BorderSizePixel = 0,
		Rotation = rotation,
		ZIndex = parent.ZIndex + 1,
	})
	round(line, 1)
	return line
end

local function diamondIcon(parent)
	local outer = create("Frame", parent, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(16, 16),
		BackgroundTransparency = 1,
		Rotation = 45,
		ZIndex = parent.ZIndex + 1,
	})
	round(outer, 4)
	outline(outer, lilac, 0.12).Thickness = 1.5

	local center = create("Frame", outer, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(5, 5),
		BackgroundColor3 = lilac,
		BorderSizePixel = 0,
		ZIndex = outer.ZIndex + 1,
	})
	round(center, 2)
	return outer
end

local screenGui = create("ScreenGui", nil, {
	Name = "VioletPanelGui",
	ResetOnSpawn = false,
	ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})

local root = create("Frame", screenGui, {
	Name = "SafeArea",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
})

local panel = create("Frame", root, {
	Name = "Panel",
	BackgroundColor3 = white,
	BorderSizePixel = 0,
	Active = true,
	Visible = false,
})
round(panel, 22)
gradient(panel, 38, Color3.fromRGB(45, 25, 71), Color3.fromRGB(13, 11, 19))
local panelBorder = outline(panel, white, 0.2)
gradient(panelBorder, 38, Color3.fromRGB(168, 103, 243), Color3.fromRGB(59, 40, 83))

local header = create("Frame", panel, {
	Name = "Header",
	Size = UDim2.new(1, 0, 0, HEADER_HEIGHT),
	BackgroundTransparency = 1,
})

local dragArea = create("Frame", header, {
	Name = "DragArea",
	Size = UDim2.new(1, -108, 1, 0),
	BackgroundTransparency = 1,
	Active = true,
})

local emblem = create("Frame", dragArea, {
	Name = "Emblem",
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.new(0, 14, 0.5, 0),
	Size = UDim2.fromOffset(34, 34),
	BackgroundColor3 = white,
	BorderSizePixel = 0,
})
round(emblem, 11)
gradient(emblem, 50, Color3.fromRGB(126, 68, 199), Color3.fromRGB(65, 32, 111))
diamondIcon(emblem)

local title = create("TextLabel", dragArea, {
	Name = "Title",
	Position = UDim2.fromOffset(57, 0),
	Size = UDim2.new(1, -61, 1, 0),
	BackgroundTransparency = 1,
	Font = Enum.Font.GothamBold,
	Text = PANEL_TITLE,
	TextColor3 = lilac,
	TextSize = 17,
	TextTruncate = Enum.TextTruncate.AtEnd,
	TextXAlignment = Enum.TextXAlignment.Left,
})

local function makeButton(name, parent, size, position, anchorPoint, baseColor, hoverColor)
	local button = create("TextButton", parent, {
		Name = name,
		AnchorPoint = anchorPoint,
		Position = position,
		Size = UDim2.fromOffset(size, size),
		AutoButtonColor = false,
		BackgroundColor3 = baseColor,
		BorderSizePixel = 0,
		Text = "",
	})
	round(button, 12)
	outline(button, Color3.fromRGB(177, 123, 242), 0.56)
	local hoverTweenInfo = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local hoverTween = TweenService:Create(button, hoverTweenInfo, { BackgroundColor3 = hoverColor })
	local leaveTween = TweenService:Create(button, hoverTweenInfo, { BackgroundColor3 = baseColor })
	button.MouseEnter:Connect(function()
		leaveTween:Cancel()
		hoverTween:Play()
	end)
	button.MouseLeave:Connect(function()
		hoverTween:Cancel()
		leaveTween:Play()
	end)
	return button
end

local collapseButton = makeButton(
	"Collapse", header, 38, UDim2.new(1, -56, 0.5, 0), Vector2.new(1, 0.5),
	Color3.fromRGB(55, 33, 82), Color3.fromRGB(86, 49, 132)
)
local collapseBar = lineIcon(collapseButton, 14, 0, 0, lilac)
local expandBar = lineIcon(collapseButton, 14, 0, 90, lilac)

local closeButton = makeButton(
	"Close", header, 38, UDim2.new(1, -12, 0.5, 0), Vector2.new(1, 0.5),
	Color3.fromRGB(45, 28, 68), Color3.fromRGB(102, 46, 119)
)
lineIcon(closeButton, 15, 0, 45, lilac)
lineIcon(closeButton, 15, 0, -45, lilac)

local body = create("Frame", panel, {
	Name = "Content",
	Position = UDim2.fromOffset(12, HEADER_HEIGHT),
	Size = UDim2.new(1, -24, 1, -HEADER_HEIGHT - 12),
	BackgroundColor3 = white,
	BorderSizePixel = 0,
	ClipsDescendants = true,
})
round(body, 14)
gradient(body, 28, Color3.fromRGB(27, 18, 40), Color3.fromRGB(15, 13, 23))
outline(body, Color3.fromRGB(143, 91, 204), 0.68)

local function renderPlaceMenu(menu)
	title.Text = menu.Title

	local list = create("ScrollingFrame", body, {
		Name = "Menu",
		Position = UDim2.fromOffset(9, 9),
		Size = UDim2.new(1, -18, 1, -18),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.fromOffset(0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 4,
		ScrollBarImageColor3 = Color3.fromRGB(166, 107, 235),
	})
	create("UIListLayout", list, {
		Padding = UDim.new(0, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
	})

	for index, entry in ipairs(menu.Entries) do
		local card = create("Frame", list, {
			Name = "Entry" .. index,
			Size = UDim2.new(1, -8, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = Color3.fromRGB(34, 23, 52),
			BorderSizePixel = 0,
			LayoutOrder = index,
		})
		round(card, 10)
		outline(card, Color3.fromRGB(127, 77, 192), 0.65)
		create("UIPadding", card, {
			PaddingTop = UDim.new(0, 8),
			PaddingBottom = UDim.new(0, 8),
			PaddingLeft = UDim.new(0, 10),
			PaddingRight = UDim.new(0, 10),
		})
		create("UIListLayout", card, {
			Padding = UDim.new(0, 3),
			SortOrder = Enum.SortOrder.LayoutOrder,
		})
		create("TextLabel", card, {
			Name = "EntryTitle",
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamBold,
			Text = entry.Title,
			TextColor3 = lilac,
			TextSize = 14,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			LayoutOrder = 1,
		})
		create("TextLabel", card, {
			Name = "Description",
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			Font = Enum.Font.Gotham,
			Text = entry.Description,
			TextColor3 = Color3.fromRGB(184, 168, 205),
			TextSize = 12,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			LayoutOrder = 2,
		})
	end
end

local placeMenus = script:FindFirstChild("PlaceMenus")
local hasPlaceMenus = placeMenus and placeMenus:IsA("ModuleScript")
local menu
if hasPlaceMenus then
	local getMenu = require(placeMenus)
	menu = getMenu(game.PlaceId)
elseif RunService:IsStudio() then
	menu = {
		Title = "Travel",
		Entries = {
			{ Title = "Lobby", Description = "Meet up before heading out." },
			{ Title = "Main World", Description = "Explore the world and visit the quest board." },
		},
	}
end

if not menu then
	local setupMessage = if hasPlaceMenus
		then "Set this Place ID in the PlaceMenus ModuleScript."
		else "Add the PlaceMenus ModuleScript under VioletPanel to enable Place-specific menus."
	menu = {
		Title = PANEL_TITLE,
		Entries = {
			{ Title = "Menu setup", Description = setupMessage },
		},
	}
end
renderPlaceMenu(menu)

local launcher = makeButton(
	"TogglePanel", root, LAUNCHER_SIZE, UDim2.new(1, -EDGE_PADDING, 0.5, 0), Vector2.new(1, 0.5),
	Color3.fromRGB(126, 65, 209), Color3.fromRGB(161, 94, 244)
)
gradient(launcher, 48, white, Color3.fromRGB(180, 153, 223))
local openIcon = diamondIcon(launcher)
local launcherCloseLeft = lineIcon(launcher, 18, 0, 45, white)
local launcherCloseRight = lineIcon(launcher, 18, 0, -45, white)

local isOpen = true
local isCollapsed = false
local panelPosition
local dragInput
local dragStart
local dragOrigin

local function workArea()
	return root.AbsoluteSize - Vector2.new(EDGE_PADDING + LAUNCHER_SIZE + LAUNCHER_GAP, 0)
end

local function movePanel(position)
	local bounds = workArea()
	local maxX = math.max(EDGE_PADDING, bounds.X - panel.Size.X.Offset - EDGE_PADDING)
	local maxY = math.max(EDGE_PADDING, bounds.Y - panel.Size.Y.Offset - EDGE_PADDING)
	panelPosition = Vector2.new(
		math.clamp(position.X, EDGE_PADDING, maxX),
		math.clamp(position.Y, EDGE_PADDING, maxY)
	)
	panel.Position = UDim2.fromOffset(panelPosition.X, panelPosition.Y)
end

local function updateLayout()
	local bounds = workArea()
	local width = math.min(PANEL_WIDTH, bounds.X - EDGE_PADDING * 2)
	local desiredHeight = isCollapsed and HEADER_HEIGHT or PANEL_HEIGHT
	local height = math.min(desiredHeight, bounds.Y - EDGE_PADDING * 2)
	if width < 180 or height < HEADER_HEIGHT then
		panel.Visible = false
		return
	end

	panel.Size = UDim2.fromOffset(width, height)
	movePanel(panelPosition or Vector2.new((bounds.X - width) * 0.5, (bounds.Y - height) * 0.5))
	body.Visible = not isCollapsed and height > HEADER_HEIGHT + 12
	panel.Visible = isOpen
end

local function updateControls()
	collapseBar.Position = UDim2.new(0.5, 0, 0.5, isCollapsed and 0 or 4)
	expandBar.Visible = isCollapsed
	openIcon.Visible = not isOpen
	launcherCloseLeft.Visible = isOpen
	launcherCloseRight.Visible = isOpen
	updateLayout()
end

local function setOpen(open)
	isOpen = open
	dragInput = nil
	updateControls()
end

launcher.Activated:Connect(function()
	setOpen(not isOpen)
end)

closeButton.Activated:Connect(function()
	setOpen(false)
end)

collapseButton.Activated:Connect(function()
	isCollapsed = not isCollapsed
	dragInput = nil
	updateControls()
end)

dragArea.InputBegan:Connect(function(input)
	local inputType = input.UserInputType
	if dragInput or not panelPosition then
		return
	end
	if inputType ~= Enum.UserInputType.MouseButton1 and inputType ~= Enum.UserInputType.Touch then
		return
	end

	dragInput = input
	dragStart = Vector2.new(input.Position.X, input.Position.Y)
	dragOrigin = panelPosition
end)

local movedConnection = UserInputService.InputChanged:Connect(function(input)
	if not dragInput then
		return
	end

	local mouseDrag = dragInput.UserInputType == Enum.UserInputType.MouseButton1
		and input.UserInputType == Enum.UserInputType.MouseMovement
	if mouseDrag or input == dragInput then
		local pointer = Vector2.new(input.Position.X, input.Position.Y)
		movePanel(dragOrigin + (pointer - dragStart))
	end
end)

local endedConnection = UserInputService.InputEnded:Connect(function(input)
	if not dragInput then
		return
	end

	local mouseReleased = dragInput.UserInputType == Enum.UserInputType.MouseButton1
		and input.UserInputType == Enum.UserInputType.MouseButton1
	if mouseReleased or input == dragInput then
		dragInput = nil
	end
end)

local focusConnection = UserInputService.WindowFocusReleased:Connect(function()
	dragInput = nil
end)

root:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
	dragInput = nil
	updateLayout()
end)

screenGui.Destroying:Connect(function()
	movedConnection:Disconnect()
	endedConnection:Disconnect()
	focusConnection:Disconnect()
end)

screenGui.Parent = playerGui
updateControls()
