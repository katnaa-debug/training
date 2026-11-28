-- LocalScript: Aim Trainer (поместить в StarterPlayer -> StarterPlayerScripts)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")
local camera = Workspace.CurrentCamera

-- ============================================================================
-- КОНФИГУРАЦИЯ ПО УМОЛЧАНИЮ
-- ============================================================================
local Config = {
	-- Спавн и круг
	distance = 60,            -- 30 .. 150
	circleRadius = 30,        -- 10 .. 30
	cloneSpeed = 45,          -- studs/s (10 .. 200)
	cloneScale = 1.00,        -- 0.50 .. 1.50
	spawnInterval = 1.0,      -- 0.2 .. 3.0 сек
	maxClones = 6,            -- 1 .. 20

	-- Движение
	movementType = "Linear",  -- "Linear" | "Curved"
	curveStrength = 18,       -- 2 .. 60
	curveDirection = "Random",-- "Random" | "Left" | "Right" | "Up"

	-- Привязка и дальность пропажи
	targetMode = "LinkedPlayer", -- "LinkedPlayer" | "LinkedParallel" | "CustomBackPoint"
	despawnDistance = 15,        -- 0 .. 80 студов пролёта после цели
	backPointOffset = Vector3.new(0, 0, 15), -- X, Y, Z

	-- Геймплей и кастомизация
	targetStyle = "PlayerClone", -- "PlayerClone" | "Dummy"
	autoFire = false,            -- зажим ЛКМ для трекинга
	facePlayer = true,           -- клон всегда смотрит на игрока
	followLook = false,          -- крутить зону спавна за камерой
	showVisualizers = true,      -- показывать кольцо и маркер точки
	showCrosshair = true,        -- прицел по центру
	hitSound = true,             -- звук попадания

	-- Цвета
	accentColor = Color3.fromRGB(110, 168, 255),
	cloneColor = Color3.fromRGB(255, 85, 95),
	platformColor = Color3.fromRGB(24, 26, 34),
}

-- ============================================================================
-- СОСТОЯНИЕ СИСТЕМЫ
-- ============================================================================
local State = {
	active = false,
	paused = false,
	closed = false,
	savedCFrame = nil,
	basisCFrame = nil,
	platform = nil,
	clonesFolder = nil,
	visualsFolder = nil,
	ringSegments = {},
	backMarker = nil,
	cloneTemplate = nil,
	activeClones = {},
	connections = {},
	lastSpawn = 0,
	holdingMouse = false,
	lastAutoShot = 0,
	stats = {
		hits = 0,
		headshots = 0,
		shots = 0,
		streak = 0,
	},
}

-- ============================================================================
-- ВСПОМОГАТЕЛЬНЫЕ ФУНКЦИИ
-- ============================================================================
local function addConn(conn)
	table.insert(State.connections, conn)
	return conn
end

local function tween(obj, info, props)
	local tw = TweenService:Create(obj, info, props)
	tw:Play()
	return tw
end

local function makeDraggable(handle, target)
	local dragging = false
	local dragStart, startPos

	addConn(handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = target.Position

			local endConn
			endConn = input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
					if endConn then
						endConn:Disconnect()
					end
				end
			end)
		end
	end))

	addConn(UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStart
			target.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end))
end

local function computeBasisCFrame(originPos, lookVec)
	local flat = Vector3.new(lookVec.X, 0, lookVec.Z)
	if flat.Magnitude < 0.001 then
		flat = Vector3.new(0, 0, -1)
	else
		flat = flat.Unit
	end
	return CFrame.lookAt(originPos, originPos + flat)
end

local function getHeadCenter()
	local char = localPlayer.Character
	local head = char and char:FindFirstChild("Head")
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if head then
		return head.Position
	elseif hrp then
		return hrp.Position + Vector3.new(0, 1.5, 0)
	end
	return Vector3.new(0, 1005.5, 0)
end

local function getCurrentBasis()
	local center = getHeadCenter()
	if Config.followLook and camera then
		return computeBasisCFrame(center, camera.CFrame.LookVector)
	end
	if State.basisCFrame then
		local rot = State.basisCFrame - State.basisCFrame.Position
		return CFrame.new(center) * rot
	end
	return computeBasisCFrame(center, Vector3.new(0, 0, -1))
end

-- ============================================================================
-- ПОСТРОЕНИЕ GUI
-- ============================================================================
if playerGui:FindFirstChild("AimTrainerUI") then
	playerGui.AimTrainerUI:Destroy()
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "AimTrainerUI"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.DisplayOrder = 2147483647 -- Поверх всех остальных ScreenGui
screenGui.Parent = playerGui

local Theme = {
	Bg = Color3.fromRGB(16, 17, 22),
	Card = Color3.fromRGB(23, 25, 32),
	Element = Color3.fromRGB(32, 35, 45),
	Stroke = Color3.fromRGB(52, 56, 70),
	Text = Color3.fromRGB(240, 242, 248),
	SubText = Color3.fromRGB(155, 162, 180),
	Danger = Color3.fromRGB(235, 85, 95),
	Success = Color3.fromRGB(85, 220, 135),
}

-- Безопасная система обновления акцентного цвета через колбэки
local accentListeners = {}
local function onAccentUpdate(fn)
	table.insert(accentListeners, fn)
	fn(Config.accentColor)
end

local function applyAccentColor(newColor)
	Config.accentColor = newColor
	for _, fn in ipairs(accentListeners) do
		pcall(fn, newColor)
	end
end

-- Звуки попадания
local hitSoundObj = Instance.new("Sound")
hitSoundObj.SoundId = "rbxassetid://4817809188"
hitSoundObj.Volume = 0.55
hitSoundObj.Parent = screenGui

local headshotSoundObj = Instance.new("Sound")
headshotSoundObj.SoundId = "rbxassetid://9119713951"
headshotSoundObj.Volume = 0.65
headshotSoundObj.Parent = screenGui

-- Прицел и хитмаркер
local crosshairContainer = Instance.new("Frame")
crosshairContainer.Name = "Crosshair"
crosshairContainer.AnchorPoint = Vector2.new(0.5, 0.5)
crosshairContainer.Position = UDim2.new(0.5, 0, 0.5, 0)
crosshairContainer.Size = UDim2.new(0, 24, 0, 24)
crosshairContainer.BackgroundTransparency = 1
crosshairContainer.Visible = false
crosshairContainer.ZIndex = 50
crosshairContainer.Parent = screenGui

local crosshairDot = Instance.new("Frame")
crosshairDot.AnchorPoint = Vector2.new(0.5, 0.5)
crosshairDot.Position = UDim2.new(0.5, 0, 0.5, 0)
crosshairDot.Size = UDim2.new(0, 5, 0, 5)
crosshairDot.BorderSizePixel = 0
crosshairDot.BackgroundColor3 = Color3.new(1, 1, 1)
crosshairDot.Parent = crosshairContainer
Instance.new("UICorner", crosshairDot).CornerRadius = UDim.new(1, 0)
local dotStroke = Instance.new("UIStroke", crosshairDot)
dotStroke.Thickness = 1
dotStroke.Color = Color3.new(0, 0, 0)
dotStroke.Transparency = 0.35

local hitFeedbackLabel = Instance.new("TextLabel")
hitFeedbackLabel.AnchorPoint = Vector2.new(0.5, 0.5)
hitFeedbackLabel.Position = UDim2.new(0.5, 0, 0.5, -24)
hitFeedbackLabel.Size = UDim2.new(0, 140, 0, 20)
hitFeedbackLabel.BackgroundTransparency = 1
hitFeedbackLabel.Font = Enum.Font.GothamBold
hitFeedbackLabel.TextSize = 13
hitFeedbackLabel.Text = ""
hitFeedbackLabel.TextTransparency = 1
hitFeedbackLabel.TextStrokeTransparency = 0.4
hitFeedbackLabel.ZIndex = 51
hitFeedbackLabel.Parent = screenGui

local function showHitFeedback(isHeadshot)
	hitFeedbackLabel.Text = isHeadshot and "HEADSHOT" or "HIT"
	hitFeedbackLabel.TextColor3 = isHeadshot and Color3.fromRGB(255, 210, 80) or Theme.Success
	hitFeedbackLabel.Position = UDim2.new(0.5, 0, 0.5, -20)
	hitFeedbackLabel.TextTransparency = 0
	tween(hitFeedbackLabel, TweenInfo.new(0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Position = UDim2.new(0.5, 0, 0.5, -36),
		TextTransparency = 1,
	})

	crosshairDot.Size = UDim2.new(0, 10, 0, 10)
	crosshairDot.BackgroundColor3 = isHeadshot and Color3.fromRGB(255, 210, 80) or Theme.Success
	tween(crosshairDot, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = UDim2.new(0, 5, 0, 5),
		BackgroundColor3 = Color3.new(1, 1, 1),
	})
end

-- ============================================================================
-- 1. СТАРТОВОЕ ОКНО (ПЕРЕТАСКИВАЕМОЕ)
-- ============================================================================
local startCard = Instance.new("Frame")
startCard.Name = "StartCard"
startCard.AnchorPoint = Vector2.new(0.5, 0.5)
startCard.Position = UDim2.new(0.5, 0, 0.5, 0)
startCard.Size = UDim2.new(0, 270, 0, 155)
startCard.BackgroundColor3 = Theme.Bg
startCard.BackgroundTransparency = 0.08
startCard.BorderSizePixel = 0
startCard.ZIndex = 100
startCard.Parent = screenGui
Instance.new("UICorner", startCard).CornerRadius = UDim.new(0, 14)

local startStroke = Instance.new("UIStroke", startCard)
startStroke.Color = Theme.Stroke
startStroke.Thickness = 1.2

local startScale = Instance.new("UIScale", startCard)
startScale.Scale = 0.88
tween(startScale, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })

local startTopLine = Instance.new("Frame")
startTopLine.Size = UDim2.new(1, -24, 0, 2)
startTopLine.Position = UDim2.new(0, 12, 0, 0)
startTopLine.BorderSizePixel = 0
startTopLine.Parent = startCard
Instance.new("UICorner", startTopLine).CornerRadius = UDim.new(1, 0)
onAccentUpdate(function(c)
	startTopLine.BackgroundColor3 = c
end)

local startHeader = Instance.new("Frame")
startHeader.Size = UDim2.new(1, 0, 0, 38)
startHeader.BackgroundTransparency = 1
startHeader.Parent = startCard
makeDraggable(startHeader, startCard)

local startTitle = Instance.new("TextLabel")
startTitle.Size = UDim2.new(1, -50, 1, 0)
startTitle.Position = UDim2.new(0, 16, 0, 2)
startTitle.BackgroundTransparency = 1
startTitle.Font = Enum.Font.GothamBold
startTitle.TextSize = 14
startTitle.TextXAlignment = Enum.TextXAlignment.Left
startTitle.TextColor3 = Theme.Text
startTitle.Text = "AIM TRAINER"
startTitle.Parent = startHeader

local startCloseBtn = Instance.new("TextButton")
startCloseBtn.AnchorPoint = Vector2.new(1, 0.5)
startCloseBtn.Position = UDim2.new(1, -10, 0.5, 2)
startCloseBtn.Size = UDim2.new(0, 24, 0, 24)
startCloseBtn.BackgroundColor3 = Theme.Element
startCloseBtn.Font = Enum.Font.GothamBold
startCloseBtn.TextSize = 12
startCloseBtn.TextColor3 = Theme.SubText
startCloseBtn.Text = "✕"
startCloseBtn.AutoButtonColor = false
startCloseBtn.Parent = startHeader
Instance.new("UICorner", startCloseBtn).CornerRadius = UDim.new(0, 7)

local startDesc = Instance.new("TextLabel")
startDesc.Position = UDim2.new(0, 16, 0, 40)
startDesc.Size = UDim2.new(1, -32, 0, 34)
startDesc.BackgroundTransparency = 1
startDesc.Font = Enum.Font.Gotham
startDesc.TextSize = 12
startDesc.TextWrapped = true
startDesc.TextXAlignment = Enum.TextXAlignment.Left
startDesc.TextYAlignment = Enum.TextYAlignment.Top
startDesc.TextColor3 = Theme.SubText
startDesc.Text = "Телепорт на платформу 15×15 (Y: 1000)\nи запуск настройки траекторий."
startDesc.Parent = startCard

local startBtn = Instance.new("TextButton")
startBtn.Position = UDim2.new(0, 16, 1, -54)
startBtn.Size = UDim2.new(1, -32, 0, 38)
startBtn.Font = Enum.Font.GothamBold
startBtn.TextSize = 14
startBtn.TextColor3 = Color3.fromRGB(14, 16, 22)
startBtn.Text = "START"
startBtn.AutoButtonColor = false
startBtn.Parent = startCard
Instance.new("UICorner", startBtn).CornerRadius = UDim.new(0, 10)
onAccentUpdate(function(c)
	startBtn.BackgroundColor3 = c
end)

startBtn.MouseEnter:Connect(function()
	tween(startBtn, TweenInfo.new(0.15), { BackgroundTransparency = 0.15 })
end)
startBtn.MouseLeave:Connect(function()
	tween(startBtn, TweenInfo.new(0.15), { BackgroundTransparency = 0 })
end)

-- ============================================================================
-- 2. МИНИ-HUD СТАТИСТИКИ (ПЕРЕТАСКИВАЕМЫЙ)
-- ============================================================================
local statsHud = Instance.new("Frame")
statsHud.Name = "StatsHUD"
statsHud.AnchorPoint = Vector2.new(0.5, 0)
statsHud.Position = UDim2.new(0.5, 0, 0, 18)
statsHud.Size = UDim2.new(0, 370, 0, 40)
statsHud.BackgroundColor3 = Theme.Bg
statsHud.BackgroundTransparency = 0.12
statsHud.Visible = false
statsHud.ZIndex = 100
statsHud.Parent = screenGui
Instance.new("UICorner", statsHud).CornerRadius = UDim.new(0, 12)
local statsStroke = Instance.new("UIStroke", statsHud)
statsStroke.Color = Theme.Stroke
statsStroke.Thickness = 1
makeDraggable(statsHud, statsHud)

local statsLabel = Instance.new("TextLabel")
statsLabel.Size = UDim2.new(1, -20, 1, 0)
statsLabel.Position = UDim2.new(0, 10, 0, 0)
statsLabel.BackgroundTransparency = 1
statsLabel.Font = Enum.Font.GothamMedium
statsLabel.TextSize = 12
statsLabel.TextColor3 = Theme.Text
statsLabel.Text = "Попаданий: 0  |  Хедшоты: 0  |  Точность: 0%  |  Серия: 0"
statsLabel.Parent = statsHud

local function updateStatsHUD()
	local acc = State.stats.shots > 0 and math.floor((State.stats.hits / State.stats.shots) * 100) or 0
	statsLabel.Text = string.format(
		"Попаданий: %d  |  Хедшоты: %d  |  Точность: %d%%  |  Серия: %d",
		State.stats.hits,
		State.stats.headshots,
		acc,
		State.stats.streak
	)
end

-- ============================================================================
-- 3. ГЛАВНОЕ МЕНЮ НАСТРОЕК (ПЕРЕТАСКИВАЕМОЕ)
-- ============================================================================
local mainMenu = Instance.new("Frame")
mainMenu.Name = "SettingsMenu"
mainMenu.Position = UDim2.new(0, 26, 0.5, -230)
mainMenu.Size = UDim2.new(0, 330, 0, 460)
mainMenu.BackgroundColor3 = Theme.Bg
mainMenu.BackgroundTransparency = 0.06
mainMenu.Visible = false
mainMenu.ClipsDescendants = true
mainMenu.ZIndex = 100
mainMenu.Parent = screenGui
Instance.new("UICorner", mainMenu).CornerRadius = UDim.new(0, 14)

local mainStroke = Instance.new("UIStroke", mainMenu)
mainStroke.Color = Theme.Stroke
mainStroke.Thickness = 1.2

local mainScale = Instance.new("UIScale", mainMenu)
mainScale.Scale = 0.9

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 44)
header.BackgroundColor3 = Theme.Card
header.BorderSizePixel = 0
header.Parent = mainMenu
makeDraggable(header, mainMenu)

local headerLine = Instance.new("Frame")
headerLine.Size = UDim2.new(1, 0, 0, 2)
headerLine.Position = UDim2.new(0, 0, 1, -2)
headerLine.BorderSizePixel = 0
headerLine.Parent = header
onAccentUpdate(function(c)
	headerLine.BackgroundColor3 = c
end)

local headerTitle = Instance.new("TextLabel")
headerTitle.Position = UDim2.new(0, 14, 0, 0)
headerTitle.Size = UDim2.new(1, -135, 1, 0)
headerTitle.BackgroundTransparency = 1
headerTitle.Font = Enum.Font.GothamBold
headerTitle.TextSize = 14
headerTitle.TextXAlignment = Enum.TextXAlignment.Left
headerTitle.TextColor3 = Theme.Text
headerTitle.Text = "AIM SETTINGS"
headerTitle.Parent = header

local pauseBtn = Instance.new("TextButton")
pauseBtn.AnchorPoint = Vector2.new(1, 0.5)
pauseBtn.Position = UDim2.new(1, -72, 0.5, 0)
pauseBtn.Size = UDim2.new(0, 56, 0, 26)
pauseBtn.BackgroundColor3 = Theme.Element
pauseBtn.Font = Enum.Font.GothamBold
pauseBtn.TextSize = 11
pauseBtn.TextColor3 = Theme.Text
pauseBtn.Text = "PAUSE"
pauseBtn.AutoButtonColor = false
pauseBtn.Parent = header
Instance.new("UICorner", pauseBtn).CornerRadius = UDim.new(0, 7)

local minBtn = Instance.new("TextButton")
minBtn.AnchorPoint = Vector2.new(1, 0.5)
minBtn.Position = UDim2.new(1, -40, 0.5, 0)
minBtn.Size = UDim2.new(0, 26, 0, 26)
minBtn.BackgroundColor3 = Theme.Element
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 13
minBtn.TextColor3 = Theme.SubText
minBtn.Text = "–"
minBtn.AutoButtonColor = false
minBtn.Parent = header
Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 7)

local closeAllBtn = Instance.new("TextButton")
closeAllBtn.AnchorPoint = Vector2.new(1, 0.5)
closeAllBtn.Position = UDim2.new(1, -10, 0.5, 0)
closeAllBtn.Size = UDim2.new(0, 26, 0, 26)
closeAllBtn.BackgroundColor3 = Color3.fromRGB(65, 30, 35)
closeAllBtn.Font = Enum.Font.GothamBold
closeAllBtn.TextSize = 12
closeAllBtn.TextColor3 = Theme.Danger
closeAllBtn.Text = "✕"
closeAllBtn.AutoButtonColor = false
closeAllBtn.Parent = header
Instance.new("UICorner", closeAllBtn).CornerRadius = UDim.new(0, 7)

local isMinimized = false
minBtn.MouseButton1Click:Connect(function()
	isMinimized = not isMinimized
	minBtn.Text = isMinimized and "+" or "–"
	tween(mainMenu, TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
		Size = isMinimized and UDim2.new(0, 330, 0, 44) or UDim2.new(0, 330, 0, 460),
	})
end)

local scroll = Instance.new("ScrollingFrame")
scroll.Position = UDim2.new(0, 0, 0, 46)
scroll.Size = UDim2.new(1, 0, 1, -48)
scroll.BackgroundTransparency = 1
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 3
scroll.ScrollBarImageColor3 = Theme.Stroke
scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.Parent = mainMenu

local scrollPad = Instance.new("UIPadding", scroll)
scrollPad.PaddingTop = UDim.new(0, 10)
scrollPad.PaddingBottom = UDim.new(0, 14)
scrollPad.PaddingLeft = UDim.new(0, 12)
scrollPad.PaddingRight = UDim.new(0, 12)

local scrollLayout = Instance.new("UIListLayout", scroll)
scrollLayout.SortOrder = Enum.SortOrder.LayoutOrder
scrollLayout.Padding = UDim.new(0, 8)

-- ============================================================================
-- БИЛДЕР ЭЛЕМЕНТОВ ИНТЕРФЕЙСА
-- ============================================================================
local uiOrder = 0
local function nextOrder()
	uiOrder += 1
	return uiOrder
end

local function createSection(parent, title)
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, 0, 0, 20)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 11
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextColor3 = Theme.SubText
	lbl.Text = string.upper(title)
	lbl.LayoutOrder = nextOrder()
	lbl.Parent = parent
	return lbl
end

local function createSubContainer(parent)
	local box = Instance.new("Frame")
	box.Size = UDim2.new(1, 0, 0, 0)
	box.AutomaticSize = Enum.AutomaticSize.Y
	box.BackgroundTransparency = 1
	box.LayoutOrder = nextOrder()
	box.Parent = parent

	local lay = Instance.new("UIListLayout", box)
	lay.SortOrder = Enum.SortOrder.LayoutOrder
	lay.Padding = UDim.new(0, 8)
	return box
end

local function createSlider(parent, opts)
	local min, max = opts.Min, opts.Max
	local step = opts.Step or 1
	local decimals = opts.Decimals or 0
	local value = math.clamp(opts.Default, min, max)

	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, 0, 0, 52)
	card.BackgroundColor3 = Theme.Card
	card.BorderSizePixel = 0
	card.LayoutOrder = nextOrder()
	card.Parent = parent
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 10)

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Position = UDim2.new(0, 12, 0, 7)
	titleLbl.Size = UDim2.new(1, -80, 0, 16)
	titleLbl.BackgroundTransparency = 1
	titleLbl.Font = Enum.Font.GothamMedium
	titleLbl.TextSize = 12
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	titleLbl.TextColor3 = Theme.Text
	titleLbl.Text = opts.Name
	titleLbl.Parent = card

	local valLbl = Instance.new("TextLabel")
	valLbl.Position = UDim2.new(1, -74, 0, 7)
	valLbl.Size = UDim2.new(0, 62, 0, 16)
	valLbl.BackgroundTransparency = 1
	valLbl.Font = Enum.Font.GothamBold
	valLbl.TextSize = 12
	valLbl.TextXAlignment = Enum.TextXAlignment.Right
	valLbl.Parent = card
	onAccentUpdate(function(c)
		valLbl.TextColor3 = c
	end)

	local barBg = Instance.new("Frame")
	barBg.Position = UDim2.new(0, 12, 0, 32)
	barBg.Size = UDim2.new(1, -24, 0, 7)
	barBg.BackgroundColor3 = Theme.Element
	barBg.BorderSizePixel = 0
	barBg.Parent = card
	Instance.new("UICorner", barBg).CornerRadius = UDim.new(1, 0)

	local barFill = Instance.new("Frame")
	barFill.Size = UDim2.new(0, 0, 1, 0)
	barFill.BorderSizePixel = 0
	barFill.Parent = barBg
	Instance.new("UICorner", barFill).CornerRadius = UDim.new(1, 0)
	onAccentUpdate(function(c)
		barFill.BackgroundColor3 = c
	end)

	local knob = Instance.new("Frame")
	knob.AnchorPoint = Vector2.new(0.5, 0.5)
	knob.Position = UDim2.new(1, 0, 0.5, 0)
	knob.Size = UDim2.new(0, 13, 0, 13)
	knob.BackgroundColor3 = Theme.Text
	knob.BorderSizePixel = 0
	knob.Parent = barFill
	Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

	local fmt = "%." .. tostring(decimals) .. "f" .. (opts.Suffix or "")
	local function setVal(v, silent)
		local snapped = math.floor((v - min) / step + 0.5) * step + min
		snapped = math.clamp(snapped, min, max)
		value = tonumber(string.format("%." .. tostring(decimals) .. "f", snapped))
		local ratio = (max > min) and ((value - min) / (max - min)) or 0
		barFill.Size = UDim2.new(ratio, 0, 1, 0)
		valLbl.Text = string.format(fmt, value)
		if not silent and opts.Callback then
			opts.Callback(value)
		end
	end

	setVal(value, true)

	local dragging = false
	local function updateFromInput(input)
		local width = barBg.AbsoluteSize.X
		if width <= 0 then
			return
		end
		local ratio = math.clamp((input.Position.X - barBg.AbsolutePosition.X) / width, 0, 1)
		setVal(min + (max - min) * ratio, false)
	end

	local hitZone = Instance.new("TextButton")
	hitZone.Size = UDim2.new(1, 0, 0, 24)
	hitZone.Position = UDim2.new(0, 0, 0, 24)
	hitZone.BackgroundTransparency = 1
	hitZone.Text = ""
	hitZone.Parent = card

	addConn(hitZone.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			updateFromInput(input)
		end
	end))

	addConn(UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end))

	addConn(UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			updateFromInput(input)
		end
	end))

	return card
end

local function createToggle(parent, opts)
	local state = opts.Default == true

	local card = Instance.new("TextButton")
	card.Size = UDim2.new(1, 0, 0, 38)
	card.BackgroundColor3 = Theme.Card
	card.BorderSizePixel = 0
	card.Text = ""
	card.AutoButtonColor = false
	card.LayoutOrder = nextOrder()
	card.Parent = parent
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 10)

	local lbl = Instance.new("TextLabel")
	lbl.Position = UDim2.new(0, 12, 0, 0)
	lbl.Size = UDim2.new(1, -66, 1, 0)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamMedium
	lbl.TextSize = 12
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextColor3 = Theme.Text
	lbl.Text = opts.Name
	lbl.Parent = card

	local switch = Instance.new("Frame")
	switch.AnchorPoint = Vector2.new(1, 0.5)
	switch.Position = UDim2.new(1, -12, 0.5, 0)
	switch.Size = UDim2.new(0, 38, 0, 20)
	switch.BackgroundColor3 = state and Config.accentColor or Theme.Element
	switch.BorderSizePixel = 0
	switch.Parent = card
	Instance.new("UICorner", switch).CornerRadius = UDim.new(1, 0)

	local dot = Instance.new("Frame")
	dot.AnchorPoint = Vector2.new(0, 0.5)
	dot.Position = state and UDim2.new(1, -17, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
	dot.Size = UDim2.new(0, 14, 0, 14)
	dot.BackgroundColor3 = Theme.Text
	dot.BorderSizePixel = 0
	dot.Parent = switch
	Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

	local function refreshVisual()
		tween(switch, TweenInfo.new(0.18), {
			BackgroundColor3 = state and Config.accentColor or Theme.Element,
		})
		tween(dot, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Position = state and UDim2.new(1, -17, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
		})
	end

	onAccentUpdate(function(c)
		if state then
			switch.BackgroundColor3 = c
		end
	end)

	card.MouseButton1Click:Connect(function()
		state = not state
		refreshVisual()
		if opts.Callback then
			opts.Callback(state)
		end
	end)

	return card
end

local function createSegmentedSelector(parent, opts)
	local items = opts.Items
	local selected = opts.Default

	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, 0, 0, 58)
	card.BackgroundColor3 = Theme.Card
	card.BorderSizePixel = 0
	card.LayoutOrder = nextOrder()
	card.Parent = parent
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 10)

	local lbl = Instance.new("TextLabel")
	lbl.Position = UDim2.new(0, 12, 0, 6)
	lbl.Size = UDim2.new(1, -24, 0, 16)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamMedium
	lbl.TextSize = 12
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextColor3 = Theme.Text
	lbl.Text = opts.Name
	lbl.Parent = card

	local row = Instance.new("Frame")
	row.Position = UDim2.new(0, 10, 0, 26)
	row.Size = UDim2.new(1, -20, 0, 24)
	row.BackgroundColor3 = Theme.Element
	row.BorderSizePixel = 0
	row.Parent = card
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7)

	local rowLay = Instance.new("UIListLayout", row)
	rowLay.FillDirection = Enum.FillDirection.Horizontal
	rowLay.SortOrder = Enum.SortOrder.LayoutOrder
	rowLay.Padding = UDim.new(0, 2)

	local buttons = {}
	local function updateVisuals()
		for val, btn in pairs(buttons) do
			local active = (val == selected)
			tween(btn, TweenInfo.new(0.16), {
				BackgroundColor3 = active and Config.accentColor or Theme.Element,
				TextColor3 = active and Color3.fromRGB(14, 16, 22) or Theme.SubText,
			})
		end
	end

	local count = #items
	for idx, item in ipairs(items) do
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(1 / count, -2, 1, 0)
		btn.BackgroundColor3 = Theme.Element
		btn.BorderSizePixel = 0
		btn.Font = Enum.Font.GothamBold
		btn.TextSize = 11
		btn.Text = item.Label
		btn.AutoButtonColor = false
		btn.LayoutOrder = idx
		btn.Parent = row
		Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

		buttons[item.Value] = btn
		btn.MouseButton1Click:Connect(function()
			if selected ~= item.Value then
				selected = item.Value
				updateVisuals()
				if opts.Callback then
					opts.Callback(selected)
				end
			end
		end)
	end

	onAccentUpdate(function()
		updateVisuals()
	end)

	return card
end

local function createButton(parent, name, callback)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 34)
	btn.BackgroundColor3 = Theme.Element
	btn.BorderSizePixel = 0
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 12
	btn.TextColor3 = Theme.Text
	btn.Text = name
	btn.AutoButtonColor = false
	btn.LayoutOrder = nextOrder()
	btn.Parent = parent
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 9)

	btn.MouseEnter:Connect(function()
		tween(btn, TweenInfo.new(0.12), { BackgroundColor3 = Color3.fromRGB(44, 48, 62) })
	end)
	btn.MouseLeave:Connect(function()
		tween(btn, TweenInfo.new(0.12), { BackgroundColor3 = Theme.Element })
	end)
	btn.MouseButton1Click:Connect(function()
		if callback then
			callback()
		end
	end)
	return btn
end

-- ============================================================================
-- НАПОЛНЕНИЕ НАСТРОЕК
-- ============================================================================
createSection(scroll, "Зона спавна (Круг)")

createSlider(scroll, {
	Name = "Дистанция от головы",
	Min = 30,
	Max = 150,
	Default = Config.distance,
	Step = 1,
	Suffix = " st",
	Callback = function(v)
		Config.distance = v
	end,
})

createSlider(scroll, {
	Name = "Радиус круга спавна",
	Min = 10,
	Max = 30,
	Default = Config.circleRadius,
	Step = 1,
	Suffix = " st",
	Callback = function(v)
		Config.circleRadius = v
	end,
})

createSlider(scroll, {
	Name = "Скорость клона",
	Min = 10,
	Max = 200,
	Default = Config.cloneSpeed,
	Step = 1,
	Suffix = " st/s",
	Callback = function(v)
		Config.cloneSpeed = v
	end,
})

createSlider(scroll, {
	Name = "Размер клона",
	Min = 0.50,
	Max = 1.50,
	Default = Config.cloneScale,
	Step = 0.05,
	Decimals = 2,
	Suffix = "x",
	Callback = function(v)
		Config.cloneScale = v
	end,
})

createSlider(scroll, {
	Name = "Интервал спавна",
	Min = 0.2,
	Max = 3.0,
	Default = Config.spawnInterval,
	Step = 0.1,
	Decimals = 1,
	Suffix = "s",
	Callback = function(v)
		Config.spawnInterval = v
	end,
})

createSlider(scroll, {
	Name = "Макс. клонов сразу",
	Min = 1,
	Max = 20,
	Default = Config.maxClones,
	Step = 1,
	Callback = function(v)
		Config.maxClones = v
	end,
})

createSection(scroll, "Траектория движения")

local curveContainer
createSegmentedSelector(scroll, {
	Name = "Форма движения",
	Items = {
		{ Label = "Линейная", Value = "Linear" },
		{ Label = "Кривая", Value = "Curved" },
	},
	Default = Config.movementType,
	Callback = function(val)
		Config.movementType = val
		if curveContainer then
			curveContainer.Visible = (val == "Curved")
		end
	end,
})

curveContainer = createSubContainer(scroll)
curveContainer.Visible = (Config.movementType == "Curved")

createSlider(curveContainer, {
	Name = "Сила закругления кривой",
	Min = 2,
	Max = 60,
	Default = Config.curveStrength,
	Step = 1,
	Suffix = " st",
	Callback = function(v)
		Config.curveStrength = v
	end,
})

createSegmentedSelector(curveContainer, {
	Name = "Направление изгиба",
	Items = {
		{ Label = "Рандом", Value = "Random" },
		{ Label = "Лево", Value = "Left" },
		{ Label = "Право", Value = "Right" },
		{ Label = "Вверх", Value = "Up" },
	},
	Default = Config.curveDirection,
	Callback = function(val)
		Config.curveDirection = val
	end,
})

createSection(scroll, "Точка сзади и пропажа")

local backPointContainer
createSegmentedSelector(scroll, {
	Name = "Привязка траектории",
	Items = {
		{ Label = "В игрока", Value = "LinkedPlayer" },
		{ Label = "От спавна", Value = "LinkedParallel" },
		{ Label = "Своя точка", Value = "CustomBackPoint" },
	},
	Default = Config.targetMode,
	Callback = function(val)
		Config.targetMode = val
		if backPointContainer then
			backPointContainer.Visible = (val == "CustomBackPoint")
		end
	end,
})

backPointContainer = createSubContainer(scroll)
backPointContainer.Visible = (Config.targetMode == "CustomBackPoint")

createSlider(backPointContainer, {
	Name = "Точка сзади: Лево / Право (X)",
	Min = -40,
	Max = 40,
	Default = Config.backPointOffset.X,
	Step = 1,
	Suffix = " st",
	Callback = function(v)
		Config.backPointOffset = Vector3.new(v, Config.backPointOffset.Y, Config.backPointOffset.Z)
	end,
})

createSlider(backPointContainer, {
	Name = "Точка сзади: Вверх / Вниз (Y)",
	Min = -25,
	Max = 25,
	Default = Config.backPointOffset.Y,
	Step = 1,
	Suffix = " st",
	Callback = function(v)
		Config.backPointOffset = Vector3.new(Config.backPointOffset.X, v, Config.backPointOffset.Z)
	end,
})

createSlider(backPointContainer, {
	Name = "Точка сзади: Глубина сзади (Z)",
	Min = 0,
	Max = 60,
	Default = Config.backPointOffset.Z,
	Step = 1,
	Suffix = " st",
	Callback = function(v)
		Config.backPointOffset = Vector3.new(Config.backPointOffset.X, Config.backPointOffset.Y, v)
	end,
})

createSlider(scroll, {
	Name = "Дальность пропажи (после точки)",
	Min = 0,
	Max = 80,
	Default = Config.despawnDistance,
	Step = 1,
	Suffix = " st",
	Callback = function(v)
		Config.despawnDistance = v
	end,
})

createSection(scroll, "Доп. настройки и кастомизация")

createSegmentedSelector(scroll, {
	Name = "Модель цели",
	Items = {
		{ Label = "Мой скин", Value = "PlayerClone" },
		{ Label = "Манекен", Value = "Dummy" },
	},
	Default = Config.targetStyle,
	Callback = function(val)
		Config.targetStyle = val
	end,
})

createToggle(scroll, {
	Name = "Зажим ЛКМ (Трекинг режим)",
	Default = Config.autoFire,
	Callback = function(v)
		Config.autoFire = v
	end,
})

createToggle(scroll, {
	Name = "Клоны смотрят на меня",
	Default = Config.facePlayer,
	Callback = function(v)
		Config.facePlayer = v
	end,
})

createToggle(scroll, {
	Name = "Крутить полигон за камерой",
	Default = Config.followLook,
	Callback = function(v)
		Config.followLook = v
	end,
})

createToggle(scroll, {
	Name = "Показывать круг и точку",
	Default = Config.showVisualizers,
	Callback = function(v)
		Config.showVisualizers = v
	end,
})

createToggle(scroll, {
	Name = "Прицел по центру",
	Default = Config.showCrosshair,
	Callback = function(v)
		Config.showCrosshair = v
		if State.active then
			crosshairContainer.Visible = v
		end
	end,
})

createToggle(scroll, {
	Name = "Звук попадания",
	Default = Config.hitSound,
	Callback = function(v)
		Config.hitSound = v
	end,
})

createSegmentedSelector(scroll, {
	Name = "Цвет акцента интерфейса",
	Items = {
		{ Label = "Неон", Value = "Blue" },
		{ Label = "Фиол", Value = "Purple" },
		{ Label = "Мята", Value = "Mint" },
		{ Label = "Розовый", Value = "Pink" },
	},
	Default = "Blue",
	Callback = function(val)
		local palette = {
			Blue = Color3.fromRGB(110, 168, 255),
			Purple = Color3.fromRGB(185, 130, 255),
			Mint = Color3.fromRGB(95, 235, 175),
			Pink = Color3.fromRGB(255, 120, 175),
		}
		applyAccentColor(palette[val] or palette.Blue)
	end,
})

createSegmentedSelector(scroll, {
	Name = "Цвет обводки клонов",
	Items = {
		{ Label = "Красный", Value = "Red" },
		{ Label = "Белый", Value = "White" },
		{ Label = "Золотой", Value = "Gold" },
		{ Label = "Выкл", Value = "None" },
	},
	Default = "Red",
	Callback = function(val)
		local palette = {
			Red = Color3.fromRGB(255, 85, 95),
			White = Color3.fromRGB(255, 255, 255),
			Gold = Color3.fromRGB(255, 200, 75),
		}
		Config.cloneColor = palette[val]
	end,
})

createButton(scroll, "Повернуть зону спавна по взгляду", function()
	if camera then
		State.basisCFrame = computeBasisCFrame(getHeadCenter(), camera.CFrame.LookVector)
	end
end)

createButton(scroll, "Сбросить статистику", function()
	State.stats.hits = 0
	State.stats.headshots = 0
	State.stats.shots = 0
	State.stats.streak = 0
	updateStatsHUD()
end)

-- ============================================================================
-- ПЛАТФОРМА И ВИЗУАЛИЗАТОРЫ
-- ============================================================================
local function createArena()
	local platform = Instance.new("Part")
	platform.Name = "AimTrainerPlatform"
	platform.Size = Vector3.new(15, 2, 15)
	platform.Position = Vector3.new(0, 1000, 0)
	platform.Anchored = true
	platform.CanCollide = true
	platform.Material = Enum.Material.SmoothPlastic
	platform.Color = Config.platformColor
	platform.TopSurface = Enum.SurfaceType.Smooth
	platform.BottomSurface = Enum.SurfaceType.Smooth
	platform.Parent = Workspace

	local outline = Instance.new("SelectionBox")
	outline.Adornee = platform
	outline.LineThickness = 0.04
	outline.SurfaceTransparency = 1
	outline.Parent = platform
	onAccentUpdate(function(c)
		outline.Color3 = c
	end)

	State.platform = platform

	local clonesFolder = Instance.new("Folder")
	clonesFolder.Name = "AimTrainer_Clones"
	clonesFolder.Parent = Workspace
	State.clonesFolder = clonesFolder

	local visualsFolder = Instance.new("Folder")
	visualsFolder.Name = "AimTrainer_Visuals"
	visualsFolder.Parent = Workspace
	State.visualsFolder = visualsFolder

	local segments = 32
	for i = 1, segments do
		local seg = Instance.new("Part")
		seg.Name = "RingSeg_" .. i
		seg.Anchored = true
		seg.CanCollide = false
		seg.CanQuery = false
		seg.CanTouch = false
		seg.CastShadow = false
		seg.Material = Enum.Material.Neon
		seg.Transparency = 0.35
		seg.Parent = visualsFolder
		onAccentUpdate(function(c)
			seg.Color = c -- ✅ Part использует свойство Color
		end)
		table.insert(State.ringSegments, seg)
	end

	local backMarker = Instance.new("Part")
	backMarker.Name = "BackPointMarker"
	backMarker.Shape = Enum.PartType.Ball
	backMarker.Size = Vector3.new(1.4, 1.4, 1.4)
	backMarker.Anchored = true
	backMarker.CanCollide = false
	backMarker.CanQuery = false
	backMarker.CanTouch = false
	backMarker.CastShadow = false
	backMarker.Material = Enum.Material.Neon
	backMarker.Color = Color3.fromRGB(255, 200, 75)
	backMarker.Transparency = 0.25
	backMarker.Parent = visualsFolder
	State.backMarker = backMarker
end

local function updateVisualizers()
	if not State.visualsFolder then
		return
	end

	local basis = getCurrentBasis()
	local visible = Config.showVisualizers and State.active

	local circleCenterCF = basis * CFrame.new(0, 0, -Config.distance)
	local count = #State.ringSegments
	local r = Config.circleRadius
	local segLen = (2 * math.pi * r) / count + 0.08

	for i, seg in ipairs(State.ringSegments) do
		if not visible then
			seg.Transparency = 1
		else
			seg.Transparency = 0.45
			local a1 = ((i - 1) / count) * math.pi * 2
			local pLocal = Vector3.new(math.cos(a1) * r, math.sin(a1) * r, 0)
			local segCF = circleCenterCF * CFrame.new(pLocal) * CFrame.Angles(0, 0, a1)
			seg.Size = Vector3.new(0.18, segLen, 0.18)
			seg.CFrame = segCF
		end
	end

	if State.backMarker then
		if visible and Config.targetMode == "CustomBackPoint" then
			State.backMarker.Transparency = 0.2
			State.backMarker.Position = (basis * CFrame.new(Config.backPointOffset)).Position
		else
			State.backMarker.Transparency = 1
		end
	end
end

-- ============================================================================
-- ШАБЛОН, СОЗДАНИЕ И ДВИЖЕНИЕ КЛОНОВ (С ПОЛНОЙ ВИДИМОСТЬЮ)
-- ============================================================================
local UTILITY_PART_NAMES = {
	CamPart = true,
	FirePlayerPart = true,
	RagdollLimbPart = true,
	GrabPart = true,
	DragPart = true,
}

local function sanitizeModel(model)
	for _, desc in ipairs(model:GetDescendants()) do
		if desc:IsA("Script")
			or desc:IsA("LocalScript")
			or desc:IsA("ModuleScript")
			or desc:IsA("ForceField")
			or desc:IsA("Sound")
			or desc:IsA("Animator")
			or desc:IsA("BillboardGui")
			or desc:IsA("SelectionBox")
			or desc:IsA("Highlight")
			or desc:IsA("TouchTransmitter")
			or UTILITY_PART_NAMES[desc.Name]
		then
			desc:Destroy()
		end
	end

	for _, desc in ipairs(model:GetDescendants()) do
		if desc:IsA("BasePart") then
			desc.Anchored = true
			desc.CanCollide = false
			desc.CanTouch = false
			desc.CastShadow = false
			desc.LocalTransparencyModifier = 0

			if desc.Name == "HumanoidRootPart" then
				desc.Transparency = 1
				desc.CanQuery = false
			else
				desc.Transparency = 0 -- ✅ Убираем невидимость от первого лица
				desc.CanQuery = true
			end
		elseif desc:IsA("Decal") or desc:IsA("Texture") then
			desc.Transparency = 0
		end
	end

	local hum = model:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		hum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
		hum.PlatformStand = true
		hum.AutoRotate = false
	end

	local hrp = model:FindFirstChild("HumanoidRootPart")
	if hrp then
		model.PrimaryPart = hrp
	end
end

local function prepareCloneTemplate()
	if State.cloneTemplate then
		return
	end
	if localPlayer.UserId > 0 then
		task.spawn(function()
			local ok, model = pcall(function()
				return Players:CreateHumanoidModelFromUserId(localPlayer.UserId)
			end)
			if ok and model and not State.closed then
				sanitizeModel(model)
				State.cloneTemplate = model
			end
		end)
	end
end

local function buildCleanDummy()
	local model = Instance.new("Model")
	model.Name = "AimDummy"

	local function makePart(name, size, offset, color, shape)
		local p = Instance.new("Part")
		p.Name = name
		p.Size = size
		p.Position = offset
		p.Color = color
		p.Material = Enum.Material.SmoothPlastic
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Anchored = true
		p.CanCollide = false
		p.CanTouch = false
		p.CanQuery = true
		p.CastShadow = false
		if shape then
			p.Shape = shape
		end
		p.Parent = model
		return p
	end

	local hrp = makePart("HumanoidRootPart", Vector3.new(2, 2, 1), Vector3.new(0, 0, 0), Color3.new(1, 1, 1))
	hrp.Transparency = 1
	hrp.CanQuery = false

	makePart("Torso", Vector3.new(2, 2, 1), Vector3.new(0, 0, 0), Color3.fromRGB(58, 65, 86))
	makePart("Head", Vector3.new(1.35, 1.35, 1.35), Vector3.new(0, 1.65, 0), Color3.fromRGB(245, 200, 95), Enum.PartType.Ball)
	makePart("Left Arm", Vector3.new(1, 2, 1), Vector3.new(-1.5, 0, 0), Color3.fromRGB(78, 86, 112))
	makePart("Right Arm", Vector3.new(1, 2, 1), Vector3.new(1.5, 0, 0), Color3.fromRGB(78, 86, 112))
	makePart("Left Leg", Vector3.new(1, 2, 1), Vector3.new(-0.5, -2, 0), Color3.fromRGB(42, 46, 62))
	makePart("Right Leg", Vector3.new(1, 2, 1), Vector3.new(0.5, -2, 0), Color3.fromRGB(42, 46, 62))

	local hum = Instance.new("Humanoid")
	hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	hum.PlatformStand = true
	hum.Parent = model

	model.PrimaryPart = hrp
	return model
end

local function createTargetClone()
	local clone = nil

	if Config.targetStyle == "PlayerClone" then
		if State.cloneTemplate then
			clone = State.cloneTemplate:Clone()
		else
			local char = localPlayer.Character
			if char then
				local prevArchivable = char.Archivable
				char.Archivable = true
				local ok, res = pcall(function()
					return char:Clone()
				end)
				char.Archivable = prevArchivable
				if ok and res then
					clone = res
				end
			end
		end
	end

	if not clone then
		clone = buildCleanDummy()
	else
		sanitizeModel(clone)
	end

	clone.Name = "AimClone"

	if Config.cloneColor then
		local hl = Instance.new("Highlight")
		hl.Name = "TargetHighlight"
		hl.Adornee = clone
		hl.FillColor = Config.cloneColor
		hl.OutlineColor = Color3.new(1, 1, 1)
		hl.FillTransparency = 0.65
		hl.OutlineTransparency = 0.1
		hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		hl.Parent = clone
	end

	clone.Parent = State.clonesFolder

	pcall(function()
		clone:ScaleTo(Config.cloneScale)
	end)

	return clone
end

local function evalBezier(p0, p1, p2, t)
	local u = 1 - t
	return (u * u) * p0 + (2 * u * t) * p1 + (t * t) * p2
end

local function buildBezierLUT(p0, p1, p2, samples)
	local lut = { { t = 0, dist = 0 } }
	local prev = p0
	local total = 0
	for i = 1, samples do
		local t = i / samples
		local pt = evalBezier(p0, p1, p2, t)
		total += (pt - prev).Magnitude
		table.insert(lut, { t = t, dist = total })
		prev = pt
	end
	return lut, total
end

local function sampleBezierByDistance(lut, p0, p1, p2, dist)
	local total = lut[#lut].dist
	if total <= 0 then
		return p2
	end
	if dist <= 0 then
		return p0
	elseif dist >= total then
		return p2
	end

	for i = 2, #lut do
		local b = lut[i]
		if dist <= b.dist then
			local a = lut[i - 1]
			local alpha = (dist - a.dist) / math.max(b.dist - a.dist, 1e-5)
			local t = a.t + (b.t - a.t) * alpha
			return evalBezier(p0, p1, p2, t)
		end
	end
	return p2
end

local function spawnClone()
	if not State.active or State.paused then
		return
	end
	if #State.activeClones >= Config.maxClones then
		return
	end

	local basis = getCurrentBasis()

	local angle = math.random() * math.pi * 2
	local radius = math.sqrt(math.random()) * Config.circleRadius
	local localCircleOffset = Vector3.new(math.cos(angle) * radius, math.sin(angle) * radius, 0)
	local startPos = (basis * CFrame.new(0, 0, -Config.distance) * CFrame.new(localCircleOffset)).Position

	local baseTargetPos
	if Config.targetMode == "LinkedPlayer" then
		baseTargetPos = getHeadCenter()
	elseif Config.targetMode == "LinkedParallel" then
		baseTargetPos = (basis * CFrame.new(localCircleOffset.X, localCircleOffset.Y, Config.backPointOffset.Z)).Position
	else
		baseTargetPos = (basis * CFrame.new(Config.backPointOffset)).Position
	end

	local dir = baseTargetPos - startPos
	if dir.Magnitude < 0.01 then
		dir = basis.LookVector
	else
		dir = dir.Unit
	end

	local endPos = baseTargetPos + dir * Config.despawnDistance

	local isCurved = (Config.movementType == "Curved")
	local controlPos
	local lut, totalDist

	if isCurved then
		local right = basis.RightVector
		local up = basis.UpVector
		local curveVec

		if Config.curveDirection == "Left" then
			curveVec = -right
		elseif Config.curveDirection == "Right" then
			curveVec = right
		elseif Config.curveDirection == "Up" then
			curveVec = up
		else
			local randomAngle = math.random() * math.pi * 2
			curveVec = right * math.cos(randomAngle) + up * math.sin(randomAngle)
		end

		local mid = (startPos + endPos) * 0.5
		controlPos = mid + curveVec * Config.curveStrength
		lut, totalDist = buildBezierLUT(startPos, controlPos, endPos, 24)
	else
		totalDist = (endPos - startPos).Magnitude
	end

	local model = createTargetClone()
	local lookAtPos = getHeadCenter()
	local initCF = Config.facePlayer
		and CFrame.lookAt(startPos, Vector3.new(lookAtPos.X, startPos.Y, lookAtPos.Z))
		or CFrame.lookAt(startPos, startPos + dir)

	model:PivotTo(initCF)

	table.insert(State.activeClones, {
		model = model,
		startPos = startPos,
		controlPos = controlPos,
		endPos = endPos,
		dir = dir,
		isCurved = isCurved,
		lut = lut,
		totalDist = math.max(totalDist, 0.1),
		traveled = 0,
		dead = false,
	})
end

local function destroyCloneEntry(idx, instant)
	local entry = State.activeClones[idx]
	if not entry then
		return
	end
	table.remove(State.activeClones, idx)

	local model = entry.model
	if not model or not model.Parent then
		return
	end

	if instant then
		model:Destroy()
		return
	end

	local hl = model:FindFirstChild("TargetHighlight")
	if hl then
		hl.FillColor = Theme.Success
		hl.FillTransparency = 0.25
		tween(hl, TweenInfo.new(0.18), { FillTransparency = 1, OutlineTransparency = 1 })
	end

	for _, part in ipairs(model:GetDescendants()) do
		if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
			part.CanQuery = false
			tween(part, TweenInfo.new(0.18), { Transparency = 1 })
		end
	end

	task.delay(0.2, function()
		if model and model.Parent then
			model:Destroy()
		end
	end)
end

-- ============================================================================
-- СТРЕЛЬБА / РЕГИСТРАЦИЯ ПОПАДАНИЙ
-- ============================================================================
local function findCloneIndexByModel(model)
	for i, entry in ipairs(State.activeClones) do
		if entry.model == model then
			return i
		end
	end
	return nil
end

local function fireShot()
	if not State.active or State.paused or not State.clonesFolder then
		return
	end

	local mousePos = UserInputService:GetMouseLocation()
	local unitRay = camera:ViewportPointToRay(mousePos.X, mousePos.Y)

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { State.clonesFolder }

	State.stats.shots += 1
	local result = Workspace:Raycast(unitRay.Origin, unitRay.Direction * 1000, params)

	if result and result.Instance then
		local hitPart = result.Instance
		local model = hitPart:FindFirstAncestorOfClass("Model")
		local idx = model and findCloneIndexByModel(model)

		if idx and not State.activeClones[idx].dead then
			State.activeClones[idx].dead = true
			local isHead = (hitPart.Name == "Head")

			State.stats.hits += 1
			State.stats.streak += 1
			if isHead then
				State.stats.headshots += 1
			end

			if Config.hitSound then
				if isHead then
					headshotSoundObj:Stop()
					headshotSoundObj:Play()
				else
					hitSoundObj:Stop()
					hitSoundObj:Play()
				end
			end

			showHitFeedback(isHead)
			destroyCloneEntry(idx, false)
		else
			State.stats.streak = 0
		end
	else
		State.stats.streak = 0
	end

	updateStatsHUD()
end

-- ============================================================================
-- ЗАПУСК, ТЕЛЕПОРТ И ПОЛНОЕ ВЫКЛЮЧЕНИЕ
-- ============================================================================
local function stopAndCleanupAll()
	if State.closed then
		return
	end
	State.closed = true
	State.active = false
	State.paused = false

	for _, conn in ipairs(State.connections) do
		pcall(function()
			conn:Disconnect()
		end)
	end
	table.clear(State.connections)

	for i = #State.activeClones, 1, -1 do
		destroyCloneEntry(i, true)
	end

	if State.cloneTemplate then
		State.cloneTemplate:Destroy()
		State.cloneTemplate = nil
	end
	if State.clonesFolder then
		State.clonesFolder:Destroy()
		State.clonesFolder = nil
	end
	if State.visualsFolder then
		State.visualsFolder:Destroy()
		State.visualsFolder = nil
	end
	if State.platform then
		State.platform:Destroy()
		State.platform = nil
	end

	if State.savedCFrame then
		local char = localPlayer.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if hrp then
			hrp.AssemblyLinearVelocity = Vector3.zero
			hrp.AssemblyAngularVelocity = Vector3.zero
			hrp.CFrame = State.savedCFrame
		end
		State.savedCFrame = nil
	end

	tween(mainScale, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0.85 })
	tween(startScale, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0.85 })
	task.delay(0.22, function()
		if screenGui and screenGui.Parent then
			screenGui:Destroy()
		end
	end)
end

local function startTrainer()
	if State.active or State.closed then
		return
	end

	local char = localPlayer.Character or localPlayer.CharacterAdded:Wait()
	local hrp = char:WaitForChild("HumanoidRootPart", 5)
	if not hrp then
		return
	end

	State.savedCFrame = hrp.CFrame
	prepareCloneTemplate()
	createArena()

	local lookDir = camera and camera.CFrame.LookVector or hrp.CFrame.LookVector
	local flatLook = Vector3.new(lookDir.X, 0, lookDir.Z)
	if flatLook.Magnitude < 0.001 then
		flatLook = Vector3.new(0, 0, -1)
	else
		flatLook = flatLook.Unit
	end

	local spawnCenter = Vector3.new(0, 1004, 0)
	hrp.AssemblyLinearVelocity = Vector3.zero
	hrp.AssemblyAngularVelocity = Vector3.zero
	hrp.CFrame = CFrame.lookAt(spawnCenter, spawnCenter + flatLook)

	State.basisCFrame = computeBasisCFrame(Vector3.new(0, 1005.5, 0), flatLook)
	State.active = true
	State.lastSpawn = tick() - Config.spawnInterval -- Сразу спавнит первого клона

	tween(startScale, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0.85 })
	task.delay(0.18, function()
		if startCard and startCard.Parent then
			startCard.Visible = false
		end
	end)

	mainMenu.Visible = true
	statsHud.Visible = true
	crosshairContainer.Visible = Config.showCrosshair
	tween(mainScale, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })

	addConn(UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			State.holdingMouse = true
			fireShot()
		end
	end))

	addConn(UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			State.holdingMouse = false
		end
	end))

	addConn(RunService.RenderStepped:Connect(function(dt)
		if not State.active then
			return
		end

		updateVisualizers()

		if State.paused then
			return
		end

		local now = tick()
		if now - State.lastSpawn >= Config.spawnInterval then
			State.lastSpawn = now
			spawnClone()
		end

		if Config.autoFire and State.holdingMouse and (now - State.lastAutoShot >= 0.08) then
			State.lastAutoShot = now
			fireShot()
		end

		local headCenter = getHeadCenter()

		for i = #State.activeClones, 1, -1 do
			local entry = State.activeClones[i]
			if not entry.model or not entry.model.Parent then
				table.remove(State.activeClones, i)
			elseif not entry.dead then
				entry.traveled += Config.cloneSpeed * dt

				if entry.traveled >= entry.totalDist then
					destroyCloneEntry(i, true)
				else
					local pos
					if entry.isCurved then
						pos = sampleBezierByDistance(entry.lut, entry.startPos, entry.controlPos, entry.endPos, entry.traveled)
					else
						local alpha = entry.traveled / entry.totalDist
						pos = entry.startPos:Lerp(entry.endPos, alpha)
					end

					local targetCF
					if Config.facePlayer then
						local flatHead = Vector3.new(headCenter.X, pos.Y, headCenter.Z)
						if (flatHead - pos).Magnitude > 0.05 then
							targetCF = CFrame.lookAt(pos, flatHead)
						else
							targetCF = CFrame.new(pos)
						end
					else
						targetCF = CFrame.lookAt(pos, pos + entry.dir)
					end

					entry.model:PivotTo(targetCF)
				end
			end
		end
	end))
end

pauseBtn.MouseButton1Click:Connect(function()
	State.paused = not State.paused
	pauseBtn.Text = State.paused and "PLAY" or "PAUSE"
	pauseBtn.TextColor3 = State.paused and Theme.Success or Theme.Text
end)

startBtn.MouseButton1Click:Connect(startTrainer)
startCloseBtn.MouseButton1Click:Connect(stopAndCleanupAll)
closeAllBtn.MouseButton1Click:Connect(stopAndCleanupAll)
