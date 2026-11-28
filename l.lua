local Players = game:GetService("Players")

local TARGET_HEIGHT_STUDS = 50 -- на сколько стадов подкинуть вверх

local player = Players.LocalPlayer
while not player do
	Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
	player = Players.LocalPlayer
end

local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:FindFirstChildOfClass("Humanoid") or character:WaitForChild("Humanoid", 5)
local rootPart = character:FindFirstChild("HumanoidRootPart") or character:WaitForChild("HumanoidRootPart", 5)

if not humanoid or not rootPart or humanoid.Health <= 0 then
	return
end

if humanoid.Sit then
	humanoid.Sit = false
end

local gravity = math.max(workspace.Gravity, 1)
local launchSpeed = math.sqrt(2 * gravity * TARGET_HEIGHT_STUDS)

if humanoid:GetStateEnabled(Enum.HumanoidStateType.Jumping) then
	humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
	task.wait(0.04)
else
	humanoid:ChangeState(Enum.HumanoidStateType.Freefall)
	task.wait(0.02)
end

if rootPart.Parent and humanoid.Health > 0 then
	local vel = rootPart.AssemblyLinearVelocity
	rootPart.AssemblyLinearVelocity = Vector3.new(vel.X, launchSpeed, vel.Z)
end

-- Romantic Meme Cinematic V3 (Ultimate Edition)
-- Полностью самодостаточный LocalScript | ПК и телефоны | Один файл

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local StarterGui = game:GetService("StarterGui")
local GuiService = game:GetService("GuiService")

local localPlayer = Players.LocalPlayer
while not localPlayer do
	Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
	localPlayer = Players.LocalPlayer
end

local playerGui = localPlayer:WaitForChild("PlayerGui")

-- ============================================================================
-- CONFIG — Все настраиваемые параметры
-- ============================================================================
local CONFIG = {
	GUI_NAME = "RomanticMemeCinematicV3",
	LOCK_ATTRIBUTE = "__RomanticMemeCinematicRunning",
	HIDE_CORE_GUI = true,
	ENABLE_CAMERA_FOV_EFFECT = true,
	CAMERA_FOV_DELTA = -6,
	UNLOCK_MOUSE = true,

	-- Музыка и UI SFX (официальный Roblox Creator Store)
	AUDIO = {
		TRACKS = {
			{ Id = 1838457617, Credit = "Clair De Lune  ·  Courtesy of APM Music" },
			{ Id = 9045765634, Credit = "Nocturne Op. 9 No. 2  ·  Courtesy of APM Music" },
			{ Id = 9043887091, Credit = "Lo-fi Chill A  ·  Courtesy of APM Music" },
			{ Id = 9046862941, Credit = "Sunset Chill  ·  Courtesy of APM Music" },
			{ Id = 9045766377, Credit = "Gymnopedie No. 1  ·  Courtesy of APM Music" },
			{ Id = 1841716037, Credit = "Nimbus c  ·  Courtesy of APM Music" },
			{ Id = 9047886079, Credit = "Souvenirs Of Love  ·  Courtesy of APM Music" },
		},
		TRACK_START_TIME = 0,
		TRACK_LOAD_TIMEOUT = 4.0,

		SFX_HOVER_ID = 10066931761,
		SFX_TYPE_TICK_ID = 10066931761,
		SFX_POSITIVE_CHIME_ID = 10066947742, -- RBLX UI Purchase (SFX) (@Roblox)
		SFX_SPARKLE_FLASH_ID = 10066921516,  -- RBLX UI Camera (SFX) (@Roblox)

		VOLUME_INTRO = 0.44,
		VOLUME_CONFESSION = 0.62,
		VOLUME_FINALE_YES = 0.80,
		VOLUME_WAIT_MOOD = 0.24,
	},

	-- Палитра (глубокий чёрный + неон-розовый + фиолетовый + режим ожидания)
	COLORS = {
		BG_DEEP = Color3.fromRGB(5, 2, 11),
		BG_MID = Color3.fromRGB(26, 8, 44),
		BG_ACCENT = Color3.fromRGB(54, 11, 62),

		AURORA_A = Color3.fromRGB(92, 24, 132),
		AURORA_B = Color3.fromRGB(145, 20, 82),

		NEBULA_PINK = Color3.fromRGB(255, 52, 146),
		NEBULA_HOT = Color3.fromRGB(255, 28, 112),
		NEBULA_VIOLET = Color3.fromRGB(162, 70, 255),
		NEBULA_ROSE = Color3.fromRGB(255, 165, 218),

		-- Сумеречная палитра для «я подумаю»
		WAIT_BG_DEEP = Color3.fromRGB(5, 7, 18),
		WAIT_BG_MID = Color3.fromRGB(18, 18, 52),
		WAIT_NEBULA_A = Color3.fromRGB(92, 112, 244),
		WAIT_NEBULA_B = Color3.fromRGB(154, 108, 242),

		TEXT_PRIMARY = Color3.fromRGB(255, 246, 252),
		TEXT_GLOW = Color3.fromRGB(255, 102, 188),
		TEXT_SUB = Color3.fromRGB(255, 202, 232),
		TEXT_GOLD = Color3.fromRGB(255, 224, 164),

		GLASS_DARK = Color3.fromRGB(24, 11, 40),
		BTN_YES_A = Color3.fromRGB(255, 42, 134),
		BTN_YES_B = Color3.fromRGB(178, 62, 244),
		BTN_WAIT_BG = Color3.fromRGB(28, 16, 46),
		FLASH_COLOR = Color3.fromRGB(255, 224, 244),
	},

	-- Эффекты и оптимизация (автоматически снижаются на мобильных)
	BLUR_SIZE = 18,
	PARALLAX_FACTOR = 0.032,

	AMBIENT_PARTICLES_PC = 76,
	AMBIENT_PARTICLES_MOBILE = 40,
	HEART_PARTICLES_PC = 220,
	HEART_PARTICLES_MOBILE = 135,
	BURST_GLYPHS_PC = 130,
	BURST_GLYPHS_MOBILE = 75,
	FLOATING_HEARTS_POOL = 22,
	CONFETTI_POOL = 70,
	SHOCKWAVE_POOL = 6,

	HEART_SIZE_NORMAL = 0.195,
	HEART_SIZE_FINALE = 0.228,

	-- Тайминги сценария (секунды)
	TIMELINE = {
		LINE1_AT = 0.48,          -- «короче тут такое дело...»
		LINE1_OUT = 2.92,

		LINE2_AT = 3.20,          -- «я тут подумал немного»
		LINE2_OUT = 4.60,
		LINE3_AT = 4.78,          -- «ну типа реально подумал»
		LINE3_OUT = 5.95,

		HEART_FORM_AT = 6.00,     -- сбор частиц в сердце
		LINE4_AT = 6.40,          -- «и пришёл к очень серьёзному выводу»
		LINE4_OUT = 8.62,

		PAUSE_BUILDUP_AT = 8.68,  -- короткая драматическая пауза
		CONFESSION_AT = 9.32,     -- вспышка + разлёт сердец + «я тя лю»
		PROPOSAL_AT = 10.32,      -- «го встр»
		CHOICE_AT = 11.85,        -- кнопки «го ❤️» и «я подумаю»
	},

	-- Тексты строго по ТЗ
	TEXTS = {
		INTRO = "короче тут такое дело...",
		THINK_1 = "я тут подумал немного",
		THINK_2 = "ну типа реально подумал",
		CONCLUSION = "и пришёл к очень серьёзному выводу",
		CONFESSION_MAIN = "я тя лю",
		CONFESSION_SUB = "го встр",
		BTN_YES = "го ❤️",
		BTN_WAIT = "я подумаю",
		YES_BIG = "УРААААААА",
		YES_SUB = "всё, теперь ты моя любимка",
		WAIT_TEXT = "ладно, жду 🥺",
		WAIT_BACK_BTN = "вернуться к выбору",
		CLOSE_BTN = "закрыть",
	},
}

-- Защита от повторного запуска
if playerGui:FindFirstChild(CONFIG.GUI_NAME) or localPlayer:GetAttribute(CONFIG.LOCK_ATTRIBUTE) then
	warn("[RomanticMemeCinematic] Анимация уже запущена, повторный запуск предотвращён.")
	return
end
localPlayer:SetAttribute(CONFIG.LOCK_ATTRIBUTE, true)

-- ============================================================================
-- Инициализация сервисов, снапшот состояния игры и менеджер очистки
-- ============================================================================
local isMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local ambientCount = isMobile and CONFIG.AMBIENT_PARTICLES_MOBILE or CONFIG.AMBIENT_PARTICLES_PC
local heartCount = isMobile and CONFIG.HEART_PARTICLES_MOBILE or CONFIG.HEART_PARTICLES_PC
local burstGlyphCount = isMobile and CONFIG.BURST_GLYPHS_MOBILE or CONFIG.BURST_GLYPHS_PC

local rng = Random.new()
local TAU = math.pi * 2

local connections = {}
local activeThreads = {}
local activeTweens = {}
local createdInstances = {}

local mouseBindingName = CONFIG.GUI_NAME .. "_MouseUnlock"
local savedMouseBehavior = UserInputService.MouseBehavior
local savedMouseIconEnabled = UserInputService.MouseIconEnabled

local savedCoreGuiStates = {}
local coreGuiTypesToHide = {
	Enum.CoreGuiType.Chat,
	Enum.CoreGuiType.PlayerList,
	Enum.CoreGuiType.Backpack,
	Enum.CoreGuiType.EmotesMenu,
}
if CONFIG.HIDE_CORE_GUI then
	for _, coreType in ipairs(coreGuiTypesToHide) do
		local ok, enabled = pcall(function()
			return StarterGui:GetCoreGuiEnabled(coreType)
		end)
		if ok then
			savedCoreGuiStates[coreType] = enabled
			pcall(function()
				StarterGui:SetCoreGuiEnabled(coreType, false)
			end)
		end
	end
end

local camera = workspace.CurrentCamera
local savedCameraFov = camera and camera.FieldOfView or nil

local function trackConnection(conn)
	table.insert(connections, conn)
	return conn
end

local function trackInstance(inst)
	table.insert(createdInstances, inst)
	return inst
end

local function spawnManaged(fn)
	local co = task.spawn(fn)
	table.insert(activeThreads, co)
	return co
end

local function delayManaged(seconds, fn)
	local co = task.delay(seconds, fn)
	table.insert(activeThreads, co)
	return co
end

local function cancelAllThreads()
	local running = coroutine.running()
	for _, co in ipairs(activeThreads) do
		if co ~= running and coroutine.status(co) ~= "dead" then
			pcall(task.cancel, co)
		end
	end
	table.clear(activeThreads)
end

local function playTween(target, info, props)
	local tw = TweenService:Create(target, info, props)
	table.insert(activeTweens, tw)
	tw.Completed:Connect(function()
		local idx = table.find(activeTweens, tw)
		if idx then
			table.remove(activeTweens, idx)
		end
		tw:Destroy()
	end)
	tw:Play()
	return tw
end

-- ============================================================================
-- Математические функции, пружины (Spring) и шрифты
-- ============================================================================
local function clamp01(x)
	return math.clamp(x, 0, 1)
end

local function lerp(a, b, t)
	return a + (b - a) * t
end

local function smoothDamp(a, b, rate, dt)
	return lerp(a, b, 1 - math.exp(-rate * dt))
end

local function smoothStep(a, b, t)
	local x = clamp01((t - a) / math.max(b - a, 0.001))
	return x * x * (3 - 2 * x)
end

local function easeOutQuart(x)
	return 1 - (1 - clamp01(x)) ^ 4
end

-- Аналитическая затухающая пружина (FPS-независимая)
local function newSpring(initial, frequency, dampingRatio)
	return {
		Position = initial,
		Velocity = 0,
		Target = initial,
		Frequency = frequency,
		DampingRatio = dampingRatio,
	}
end

local function stepSpring(s, dt)
	if dt <= 0 then
		return s.Position
	end
	local omega = s.Frequency * TAU
	local zeta = s.DampingRatio
	local y = s.Position - s.Target
	local v = s.Velocity

	if zeta < 0.999 then
		local omegaD = omega * math.sqrt(1 - zeta * zeta)
		local decay = math.exp(-zeta * omega * dt)
		local cosD = math.cos(omegaD * dt)
		local sinD = math.sin(omegaD * dt)
		local b = (v + zeta * omega * y) / omegaD
		s.Position = s.Target + decay * (y * cosD + b * sinD)
		s.Velocity = decay * ((b * omegaD - zeta * omega * y) * cosD - (y * omegaD + zeta * omega * b) * sinD)
	else
		local decay = math.exp(-omega * dt)
		s.Position = s.Target + (y + (v + omega * y) * dt) * decay
		s.Velocity = (v - (v + omega * y) * omega * dt) * decay
	end
	return s.Position
end

local function getHeartPoint(angle)
	local s = math.sin(angle)
	local x = 16 * s * s * s
	local y = 13 * math.cos(angle) - 5 * math.cos(2 * angle) - 2 * math.cos(3 * angle) - math.cos(4 * angle)
	return x / 17, -(y - 2.0) / 17
end

local function countGraphemes(str)
	local n = 0
	for _ in utf8.graphemes(str) do
		n += 1
	end
	return n
end

local function getModernFont(weight)
	local ok, f = pcall(function()
		return Font.new("rbxasset://fonts/families/Montserrat.json", weight, Enum.FontStyle.Normal)
	end)
	if ok and f then
		return f
	end
	return Font.fromEnum(Enum.Font.GothamBold)
end

local FONT_MEDIUM = getModernFont(Enum.FontWeight.Medium)
local FONT_SEMIBOLD = getModernFont(Enum.FontWeight.SemiBold)
local FONT_BOLD = getModernFont(Enum.FontWeight.Bold)
local FONT_EXTRABOLD = getModernFont(Enum.FontWeight.ExtraBold)

-- ============================================================================
-- Аудиосистема: музыка, фильтры, адаптивный PlaybackLoudness и UI SFX
-- ============================================================================
local musicSound = trackInstance(Instance.new("Sound"))
musicSound.Name = "RomanticCinematicMusic"
musicSound.Looped = true
musicSound.Volume = 0
musicSound.Parent = SoundService

local musicEqualizer = trackInstance(Instance.new("EqualizerSoundEffect"))
musicEqualizer.Name = "MoodFilter"
musicEqualizer.HighGain = 0
musicEqualizer.MidGain = 0
musicEqualizer.LowGain = 0
musicEqualizer.Enabled = true
musicEqualizer.Parent = musicSound

local musicLoaded = false
local musicMuted = false
local targetMusicVolume = CONFIG.AUDIO.VOLUME_INTRO
local currentMusicVolume = 0
local rollingLoudnessPeak = 42
local audioEnergy = 0
local currentTrackCredit = "MADE WITH LOVE"

local function playSafeSfx(assetId, volume, pitch)
	if musicMuted or not assetId or assetId <= 0 then
		return
	end
	spawnManaged(function()
		local ok, sfx = pcall(function()
			local s = Instance.new("Sound")
			s.Name = "CinematicSFX"
			s.SoundId = "rbxassetid://" .. tostring(assetId)
			s.Volume = volume
			s.PlaybackSpeed = pitch or 1
			s.Parent = SoundService
			return s
		end)
		if not ok or not sfx then
			return
		end
		table.insert(createdInstances, sfx)

		local waited = 0
		while not sfx.IsLoaded and waited < 1.5 do
			waited += task.wait(0.05)
		end
		if not sfx.Parent then
			return
		end
		if sfx.IsLoaded then
			pcall(function()
				sfx:Play()
			end)
			sfx.Ended:Once(function()
				if sfx.Parent then
					sfx:Destroy()
				end
			end)
			delayManaged(4, function()
				if sfx.Parent then
					sfx:Destroy()
				end
			end)
		else
			sfx:Destroy()
		end
	end)
end

local creditLabel -- будет создан ниже, обновляется при загрузке трека

local function loadMusicWithFallbacks(resetPos)
	spawnManaged(function()
		for _, trackInfo in ipairs(CONFIG.AUDIO.TRACKS) do
			if not musicSound.Parent then
				return
			end
			musicLoaded = false
			musicSound:Stop()
			musicSound.SoundId = "rbxassetid://" .. tostring(trackInfo.Id)
			musicSound.TimePosition = CONFIG.AUDIO.TRACK_START_TIME

			pcall(function()
				musicSound:Play()
			end)

			local deadline = os.clock() + CONFIG.AUDIO.TRACK_LOAD_TIMEOUT
			while musicSound.Parent and not musicSound.IsLoaded and os.clock() < deadline do
				task.wait(0.08)
			end

			if not musicSound.Parent then
				return
			end

			if musicSound.IsLoaded and musicSound.TimeLength > 0 then
				musicLoaded = true
				if resetPos then
					musicSound.TimePosition = math.min(CONFIG.AUDIO.TRACK_START_TIME, math.max(0, musicSound.TimeLength - 5))
				end
				if not musicSound.IsPlaying then
					pcall(function()
						musicSound:Play()
					end)
				end
				currentTrackCredit = trackInfo.Credit
				if creditLabel then
					creditLabel.Text = currentTrackCredit
				end
				return
			end
		end

		musicSound:Stop()
		musicLoaded = false
		currentTrackCredit = "MADE WITH LOVE"
		if creditLabel then
			creditLabel.Text = currentTrackCredit
		end
		warn("[RomanticMemeCinematic] Аудио не удалось загрузить — работает визуальный ритмический пульс.")
	end)
end

-- ============================================================================
-- BlurEffect (освещение и размытие)
-- ============================================================================
local blurEffect = trackInstance(Instance.new("BlurEffect"))
blurEffect.Name = "RomanticCinematicBlur"
blurEffect.Size = 0
blurEffect.Enabled = true
blurEffect.Parent = Lighting

-- ============================================================================
-- Построение ScreenGui и всех визуальных слоёв
-- ============================================================================
local screenGui = trackInstance(Instance.new("ScreenGui"))
screenGui.Name = CONFIG.GUI_NAME
screenGui.IgnoreGuiInset = true
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.DisplayOrder = 999999
screenGui.Enabled = true
screenGui.Parent = playerGui

local rootFrame = Instance.new("Frame")
rootFrame.Name = "Root"
rootFrame.Size = UDim2.fromScale(1, 1)
rootFrame.BackgroundColor3 = CONFIG.COLORS.BG_DEEP
rootFrame.BackgroundTransparency = 0
rootFrame.BorderSizePixel = 0
rootFrame.ClipsDescendants = true
rootFrame.Active = true
rootFrame.Parent = screenGui

-- Невидимая Modal-поверхность для гарантированной разблокировки мыши
local mouseUnlockSurface = Instance.new("TextButton")
mouseUnlockSurface.Name = "MouseUnlockSurface"
mouseUnlockSurface.Size = UDim2.fromScale(1, 1)
mouseUnlockSurface.BackgroundTransparency = 1
mouseUnlockSurface.Text = ""
mouseUnlockSurface.Modal = true
mouseUnlockSurface.Active = true
mouseUnlockSurface.Selectable = false
mouseUnlockSurface.AutoButtonColor = false
mouseUnlockSurface.Visible = true
mouseUnlockSurface.ZIndex = 1
mouseUnlockSurface.Parent = rootFrame

local function createLayer(name, z)
	local f = Instance.new("Frame")
	f.Name = name
	f.Size = UDim2.fromScale(1, 1)
	f.BackgroundTransparency = 1
	f.BorderSizePixel = 0
	f.ZIndex = z
	f.Parent = rootFrame
	return f
end

local bgLayer = createLayer("BackgroundLayer", 2)
local glowLayer = createLayer("VolumetricGlowLayer", 3)
local ambientLayer = createLayer("AmbientLayer", 4)
local ringLayer = createLayer("LightWavesLayer", 5)
local heartLayer = createLayer("HeartLayer", 6)
local fxLayer = createLayer("EffectsLayer", 7)
local cinemaLayer = createLayer("CinemaFramingLayer", 8)
local stageLayer = createLayer("StageLayer", 9)
local controlsLayer = createLayer("ControlsLayer", 11)
local transitionLayer = createLayer("TransitionLayer", 12)

-- Слой 1: Многослойный анимированный фон + Аврора
local bgFill = Instance.new("Frame")
bgFill.Size = UDim2.fromScale(1, 1)
bgFill.BackgroundColor3 = Color3.new(1, 1, 1)
bgFill.BorderSizePixel = 0
bgFill.Parent = bgLayer

local bgGradient = Instance.new("UIGradient")
bgGradient.Rotation = 35
bgGradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, CONFIG.COLORS.BG_DEEP),
	ColorSequenceKeypoint.new(0.45, CONFIG.COLORS.BG_MID),
	ColorSequenceKeypoint.new(0.8, CONFIG.COLORS.BG_ACCENT),
	ColorSequenceKeypoint.new(1, CONFIG.COLORS.BG_DEEP),
})
bgGradient.Parent = bgFill

local auroraFill = Instance.new("Frame")
auroraFill.Size = UDim2.fromScale(1, 1)
auroraFill.BackgroundColor3 = Color3.new(1, 1, 1)
auroraFill.BackgroundTransparency = 0.65
auroraFill.BorderSizePixel = 0
auroraFill.Parent = bgLayer

local auroraGradient = Instance.new("UIGradient")
auroraGradient.Rotation = 125
auroraGradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, CONFIG.COLORS.BG_DEEP),
	ColorSequenceKeypoint.new(0.45, CONFIG.COLORS.AURORA_A),
	ColorSequenceKeypoint.new(0.75, CONFIG.COLORS.AURORA_B),
	ColorSequenceKeypoint.new(1, CONFIG.COLORS.BG_DEEP),
})
auroraGradient.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 1),
	NumberSequenceKeypoint.new(0.45, 0.35),
	NumberSequenceKeypoint.new(0.75, 0.7),
	NumberSequenceKeypoint.new(1, 1),
})
auroraGradient.Parent = auroraFill

-- Слой 2: 14-кольцевые сверхгладкие объёмные свечения (без единого шва и полосы)
local function createVolumetricGlow(colorWarm, colorWait)
	local holder = Instance.new("Frame")
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.BackgroundTransparency = 1
	holder.Parent = glowLayer

	local circles = {}
	local count = isMobile and 10 or 14
	for i = 1, count do
		local scale = 1 - (i - 1) * (0.78 / count)
		local c = Instance.new("Frame")
		c.AnchorPoint = Vector2.new(0.5, 0.5)
		c.Position = UDim2.fromScale(0.5, 0.5)
		c.Size = UDim2.fromScale(scale, scale)
		c.BackgroundColor3 = colorWarm
		c.BackgroundTransparency = 1
		c.BorderSizePixel = 0
		c.Parent = holder

		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(1, 0)
		corner.Parent = c

		circles[i] = { Frame = c, Ratio = i / count }
	end

	return {
		Holder = holder,
		Circles = circles,
		ColorWarm = colorWarm,
		ColorWait = colorWait,
	}
end

local pinkGlow = createVolumetricGlow(CONFIG.COLORS.NEBULA_HOT, CONFIG.COLORS.WAIT_NEBULA_A)
local purpleGlow = createVolumetricGlow(CONFIG.COLORS.NEBULA_VIOLET, CONFIG.COLORS.WAIT_NEBULA_B)
local heartGlow = createVolumetricGlow(CONFIG.COLORS.NEBULA_PINK, CONFIG.COLORS.WAIT_NEBULA_A)
local bottomGlow = createVolumetricGlow(CONFIG.COLORS.NEBULA_VIOLET, CONFIG.COLORS.WAIT_NEBULA_B)

local function updateVolumetricGlow(g, x, y, sizePx, power, moodWeight)
	g.Holder.Position = UDim2.fromOffset(x, y)
	g.Holder.Size = UDim2.fromOffset(sizePx, sizePx)
	local col = g.ColorWarm:Lerp(g.ColorWait, moodWeight)
	for _, c in ipairs(g.Circles) do
		c.Frame.BackgroundColor3 = col
		local opacity = power * (0.008 + (c.Ratio * c.Ratio) * 0.044)
		c.Frame.BackgroundTransparency = 1 - clamp01(opacity)
	end
end

-- Виньетка по краям экрана
local function addVignette(pos, size, rot)
	local f = Instance.new("Frame")
	f.Position = pos
	f.Size = size
	f.BackgroundColor3 = Color3.new(0, 0, 0)
	f.BorderSizePixel = 0
	f.Parent = glowLayer

	local grad = Instance.new("UIGradient")
	grad.Rotation = rot
	grad.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.16),
		NumberSequenceKeypoint.new(1, 1),
	})
	grad.Parent = f
end

addVignette(UDim2.fromScale(0, 0), UDim2.fromScale(1, 0.22), 90)
addVignette(UDim2.fromScale(0, 0.78), UDim2.fromScale(1, 0.22), -90)
addVignette(UDim2.fromScale(0, 0), UDim2.fromScale(0.18, 1), 0)
addVignette(UDim2.fromScale(0.82, 0), UDim2.fromScale(0.18, 1), 180)

-- Кинематографические полосы (Letterbox)
local letterboxTop = Instance.new("Frame")
letterboxTop.Size = UDim2.new(1, 0, 0, 0)
letterboxTop.BackgroundColor3 = Color3.fromRGB(3, 1, 8)
letterboxTop.BackgroundTransparency = 0.12
letterboxTop.BorderSizePixel = 0
letterboxTop.Parent = cinemaLayer

local letterboxBottom = Instance.new("Frame")
letterboxBottom.AnchorPoint = Vector2.new(0, 1)
letterboxBottom.Position = UDim2.fromScale(0, 1)
letterboxBottom.Size = UDim2.new(1, 0, 0, 0)
letterboxBottom.BackgroundColor3 = Color3.fromRGB(3, 1, 8)
letterboxBottom.BackgroundTransparency = 0.12
letterboxBottom.BorderSizePixel = 0
letterboxBottom.Parent = cinemaLayer

-- ============================================================================
-- Процедурные векторные сердца, фоновые звёзды, 220 частиц сердца и конфетти
-- ============================================================================
local function createVectorHeart(parent, sizePx, color, zIndex)
	local cg = Instance.new("CanvasGroup")
	cg.AnchorPoint = Vector2.new(0.5, 0.5)
	cg.Size = UDim2.fromOffset(sizePx, sizePx)
	cg.BackgroundTransparency = 1
	cg.GroupColor3 = color
	cg.GroupTransparency = 1
	cg.ZIndex = zIndex
	cg.Parent = parent

	local diamond = Instance.new("Frame")
	diamond.AnchorPoint = Vector2.new(0.5, 0.5)
	diamond.Position = UDim2.fromScale(0.5, 0.56)
	diamond.Size = UDim2.fromScale(0.52, 0.52)
	diamond.Rotation = 45
	diamond.BackgroundColor3 = Color3.new(1, 1, 1)
	diamond.BorderSizePixel = 0
	diamond.Parent = cg

	for _, xPos in ipairs({ 0.31615, 0.68385 }) do
		local lobe = Instance.new("Frame")
		lobe.AnchorPoint = Vector2.new(0.5, 0.5)
		lobe.Position = UDim2.fromScale(xPos, 0.37615)
		lobe.Size = UDim2.fromScale(0.52, 0.52)
		lobe.BackgroundColor3 = Color3.new(1, 1, 1)
		lobe.BorderSizePixel = 0
		lobe.Parent = cg

		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(1, 0)
		c.Parent = lobe
	end

	return cg
end

-- Мягкий центральный силуэт сердца внутри роя частиц
local heroHeart = createVectorHeart(heartLayer, 180, CONFIG.COLORS.NEBULA_PINK, 5)
heroHeart.Position = UDim2.fromScale(0.5, 0.34)
local heroHeartScale = Instance.new("UIScale")
heroHeartScale.Scale = 1
heroHeartScale.Parent = heroHeart

local particlePalette = {
	CONFIG.COLORS.NEBULA_PINK,
	CONFIG.COLORS.NEBULA_ROSE,
	CONFIG.COLORS.NEBULA_VIOLET,
	CONFIG.COLORS.TEXT_PRIMARY,
	CONFIG.COLORS.TEXT_GOLD,
}
local waitPalette = {
	CONFIG.COLORS.WAIT_NEBULA_A,
	CONFIG.COLORS.WAIT_NEBULA_B,
	Color3.fromRGB(200, 210, 255),
}

local function randomWarmColor()
	return particlePalette[rng:NextInteger(1, #particlePalette)]
end

local ambientGlyphs = { "♥", "✦", "✧", "•", "·", "♥", "•" }
local ambientParticles = {}
for i = 1, ambientCount do
	local lbl = Instance.new("TextLabel")
	lbl.AnchorPoint = Vector2.new(0.5, 0.5)
	lbl.Size = UDim2.fromOffset(14, 14)
	lbl.BackgroundTransparency = 1
	lbl.Text = ambientGlyphs[rng:NextInteger(1, #ambientGlyphs)]
	lbl.TextScaled = true
	lbl.FontFace = FONT_BOLD
	lbl.TextColor3 = randomWarmColor()
	lbl.TextTransparency = 1
	lbl.AutoLocalize = false
	lbl.Parent = ambientLayer

	ambientParticles[i] = {
		Label = lbl,
		ColorWarm = lbl.TextColor3,
		ColorWait = waitPalette[(i % #waitPalette) + 1],
		X = rng:NextNumber(),
		Y = rng:NextNumber(),
		Speed = rng:NextNumber(0.010, 0.044),
		Drift = rng:NextNumber(0.008, 0.036),
		Phase = rng:NextNumber(0, TAU),
		Size = rng:NextNumber(6, 19),
		Alpha = rng:NextNumber(0.18, 0.72),
		Depth = rng:NextNumber(0.3, 1.35),
	}
end

-- 220 объёмных частиц сердца + 15 мерцающих звёздочек-бликов
local heartParticles = {}
local outlineCount = math.floor(heartCount * 0.70)

local function initHeartParticlePositions()
	for i = 1, heartCount do
		local p = heartParticles[i]
		local origin = rng:NextNumber(0, TAU)
		local dist = rng:NextNumber(0.55, 1.35)
		p.StartX = math.cos(origin) * dist
		p.StartY = math.sin(origin) * dist
	end
end

for i = 1, heartCount do
	local isOutline = i <= outlineCount
	local angle = isOutline and (i / outlineCount) * TAU or rng:NextNumber(0, TAU)
	local hx, hy = getHeartPoint(angle)
	if not isOutline then
		local r = math.sqrt(rng:NextNumber()) * 0.94
		hx *= r
		hy *= r
	end

	local warmColor = CONFIG.COLORS.NEBULA_ROSE:Lerp(
		isOutline and CONFIG.COLORS.NEBULA_HOT or CONFIG.COLORS.NEBULA_VIOLET,
		rng:NextNumber(0, 0.9)
	)
	local waitColor = waitPalette[(i % #waitPalette) + 1]

	local node = Instance.new("Frame")
	node.AnchorPoint = Vector2.new(0.5, 0.5)
	node.BackgroundColor3 = warmColor
	node.BackgroundTransparency = 1
	node.BorderSizePixel = 0
	node.Visible = false
	node.Parent = heartLayer

	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(1, 0)
	c.Parent = node

	local origin = rng:NextNumber(0, TAU)
	local dist = rng:NextNumber(0.55, 1.35)

	heartParticles[i] = {
		Node = node,
		X = hx,
		Y = hy,
		StartX = math.cos(origin) * dist,
		StartY = math.sin(origin) * dist,
		Size = isOutline and rng:NextNumber(3.8, 6.6) or rng:NextNumber(2.2, 4.4),
		Alpha = isOutline and rng:NextNumber(0.76, 1.0) or rng:NextNumber(0.34, 0.78),
		Phase = rng:NextNumber(0, TAU),
		Delay = rng:NextNumber(0, 0.52),
		ColorWarm = warmColor,
		ColorWait = waitColor,
	}
end

local heartHighlights = {}
for i = 1, 15 do
	local hx, hy = getHeartPoint((i / 15) * TAU)
	local lbl = Instance.new("TextLabel")
	lbl.AnchorPoint = Vector2.new(0.5, 0.5)
	lbl.BackgroundTransparency = 1
	lbl.Text = "✦"
	lbl.TextScaled = true
	lbl.TextColor3 = CONFIG.COLORS.TEXT_PRIMARY
	lbl.TextTransparency = 1
	lbl.FontFace = FONT_BOLD
	lbl.AutoLocalize = false
	lbl.ZIndex = 7
	lbl.Parent = heartLayer

	heartHighlights[i] = {
		Label = lbl,
		X = hx,
		Y = hy,
		Phase = rng:NextNumber(0, TAU),
		Size = rng:NextNumber(9, 18),
	}
end

-- Пул плавающих векторных сердец
local floatingHeartPool = {}
local heartColors = {
	CONFIG.COLORS.NEBULA_PINK,
	CONFIG.COLORS.NEBULA_ROSE,
	CONFIG.COLORS.NEBULA_VIOLET,
	CONFIG.COLORS.NEBULA_HOT,
	Color3.fromRGB(255, 180, 224),
}

for i = 1, CONFIG.FLOATING_HEARTS_POOL do
	local sz = rng:NextInteger(22, 36)
	local cg = createVectorHeart(fxLayer, sz, heartColors[(i % #heartColors) + 1], 8)
	cg.Visible = false
	floatingHeartPool[i] = {
		Group = cg,
		Active = false,
		X = 0.5,
		Y = 0.5,
		VX = 0,
		VY = 0,
		Gravity = 0.3,
		Drag = 1.1,
		Rot = 0,
		RotSpeed = 0,
		SwayAmp = 0.02,
		SwayFreq = 2,
		Phase = 0,
		Age = 0,
		Life = 2,
	}
end

local function spawnFloatingHeart(x, y, vx, vy, gravity, drag, life, color)
	local chosen, oldest = nil, nil
	local oldestAge = -1
	for _, h in ipairs(floatingHeartPool) do
		if not h.Active then
			chosen = h
			break
		end
		if h.Age > oldestAge then
			oldestAge = h.Age
			oldest = h
		end
	end
	chosen = chosen or oldest
	if not chosen then
		return
	end

	chosen.Active = true
	chosen.X = x
	chosen.Y = y
	chosen.VX = vx
	chosen.VY = vy
	chosen.Gravity = gravity
	chosen.Drag = drag
	chosen.Rot = rng:NextNumber(-24, 24)
	chosen.RotSpeed = rng:NextNumber(-85, 85)
	chosen.SwayAmp = rng:NextNumber(0.012, 0.03)
	chosen.SwayFreq = rng:NextNumber(1.5, 3.2)
	chosen.Phase = rng:NextNumber(0, TAU)
	chosen.Age = 0
	chosen.Life = life
	chosen.Group.GroupColor3 = color or heartColors[rng:NextInteger(1, #heartColors)]
	chosen.Group.GroupTransparency = 1
	chosen.Group.Position = UDim2.fromScale(x, y)
	chosen.Group.Visible = true
end

-- Пул 3D-переворачивающегося конфетти
local confettiPool = {}
local confettiColors = {
	Color3.fromRGB(255, 62, 152),
	Color3.fromRGB(255, 168, 218),
	Color3.fromRGB(186, 86, 255),
	Color3.fromRGB(255, 222, 134),
	Color3.fromRGB(255, 255, 255),
	Color3.fromRGB(145, 222, 255),
}

for i = 1, CONFIG.CONFETTI_POOL do
	local w = rng:NextInteger(9, 15)
	local h = rng:NextInteger(5, 9)
	local f = Instance.new("Frame")
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Size = UDim2.fromOffset(w, h)
	f.BackgroundColor3 = confettiColors[(i % #confettiColors) + 1]
	f.BorderSizePixel = 0
	f.Visible = false
	f.ZIndex = 9
	f.Parent = fxLayer

	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 3)
	c.Parent = f

	confettiPool[i] = {
		Node = f,
		Active = false,
		X = 0.5,
		Y = 0.5,
		VX = 0,
		VY = 0,
		Gravity = 0.62,
		Drag = 1.65,
		Rot = 0,
		RotSpeed = 0,
		FlipPhase = 0,
		FlipSpeed = 10,
		BaseW = w,
		BaseH = h,
		Age = 0,
		Life = 3,
	}
end

local function spawnConfettiPiece(x, y, vx, vy, life)
	local chosen, oldest = nil, nil
	local oldestAge = -1
	for _, c in ipairs(confettiPool) do
		if not c.Active then
			chosen = c
			break
		end
		if c.Age > oldestAge then
			oldestAge = c.Age
			oldest = c
		end
	end
	chosen = chosen or oldest
	if not chosen then
		return
	end

	chosen.Active = true
	chosen.X = x
	chosen.Y = y
	chosen.VX = vx
	chosen.VY = vy
	chosen.Gravity = rng:NextNumber(0.48, 0.82)
	chosen.Drag = rng:NextNumber(1.3, 2.1)
	chosen.Rot = rng:NextNumber(0, 360)
	chosen.RotSpeed = rng:NextNumber(-360, 360)
	chosen.FlipPhase = rng:NextNumber(0, TAU)
	chosen.FlipSpeed = rng:NextNumber(7, 15)
	chosen.Age = 0
	chosen.Life = life
	chosen.Node.BackgroundColor3 = confettiColors[rng:NextInteger(1, #confettiColors)]
	chosen.Node.BackgroundTransparency = 0
	chosen.Node.Position = UDim2.fromScale(x, y)
	chosen.Node.Visible = true
end

-- Пул разлетающихся глифов (♥, ✦, ✧)
local burstGlyphPool = {}
for i = 1, burstGlyphCount do
	local lbl = Instance.new("TextLabel")
	lbl.AnchorPoint = Vector2.new(0.5, 0.5)
	lbl.Size = UDim2.fromOffset(14, 14)
	lbl.BackgroundTransparency = 1
	lbl.Text = ambientGlyphs[rng:NextInteger(1, #ambientGlyphs)]
	lbl.TextScaled = true
	lbl.FontFace = FONT_BOLD
	lbl.TextColor3 = randomWarmColor()
	lbl.TextTransparency = 1
	lbl.AutoLocalize = false
	lbl.Visible = false
	lbl.Parent = fxLayer

	burstGlyphPool[i] = {
		Label = lbl,
		Active = false,
		X = 0,
		Y = 0,
		VX = 0,
		VY = 0,
		Life = 0,
		MaxLife = 1,
		Size = 12,
		Rot = 0,
		Spin = 0,
	}
end

-- Пул световых колец-волн
local lightRings = {}
for i = 1, CONFIG.SHOCKWAVE_POOL do
	local ring = Instance.new("Frame")
	ring.AnchorPoint = Vector2.new(0.5, 0.5)
	ring.BackgroundTransparency = 1
	ring.Visible = false
	ring.Parent = ringLayer

	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(1, 0)
	c.Parent = ring

	local st = Instance.new("UIStroke")
	st.Color = (i % 2 == 0) and CONFIG.COLORS.NEBULA_VIOLET or CONFIG.COLORS.NEBULA_ROSE
	st.Thickness = 2.4
	st.Transparency = 1
	st.Parent = ring

	lightRings[i] = {
		Frame = ring,
		Stroke = st,
		Delay = (i - 1) * 0.11,
	}
end

local lastBurstTime = -100
local flashPower = 0

local function triggerRadialBurst(power, includeConfetti, originX, originY)
	lastBurstTime = os.clock()
	local ox = originX or 0.5
	local oy = originY or 0.34

	local glyphCount = math.min(burstGlyphCount, math.floor(burstGlyphCount * math.min(power, 1.25)))
	for i = 1, glyphCount do
		local p = burstGlyphPool[i]
		local angle = rng:NextNumber(0, TAU)
		local speed = rng:NextNumber(0.16, 0.86) * power
		p.Active = true
		p.X = 0
		p.Y = 0
		p.VX = math.cos(angle) * speed
		p.VY = math.sin(angle) * speed - 0.14
		p.Life = 0
		p.MaxLife = rng:NextNumber(1.6, 3.8)
		p.Size = rng:NextNumber(8, 28)
		p.Rot = rng:NextNumber(-180, 180)
		p.Spin = rng:NextNumber(-110, 110)
		p.Label.TextColor3 = randomWarmColor()
		p.Label.Visible = true
	end

	local fHeartCount = math.round(12 * math.min(power, 1.4))
	for _ = 1, fHeartCount do
		local angle = rng:NextNumber(0, TAU)
		local speed = rng:NextNumber(0.20, 0.78) * power
		spawnFloatingHeart(
			ox,
			oy,
			math.cos(angle) * speed,
			math.sin(angle) * speed * 0.85 - rng:NextNumber(0.12, 0.30),
			0.36,
			1.35,
			rng:NextNumber(2.2, 3.6),
			nil
		)
	end

	if includeConfetti then
		local confCount = math.round(36 * math.min(power, 1.4))
		for _ = 1, confCount do
			local angle = rng:NextNumber(0, TAU)
			local speed = rng:NextNumber(0.28, 1.12) * power
			spawnConfettiPiece(
				ox,
				oy,
				math.cos(angle) * speed,
				math.sin(angle) * speed * 0.85 - rng:NextNumber(0.18, 0.42),
				rng:NextNumber(2.4, 3.9)
			)
		end
	end

	flashPower = math.min(0.36, power * 0.28)
end

-- ============================================================================
-- Интерфейс сцены: главы, типографика, стеклянные кнопки и элементы управления
-- ============================================================================
-- Верхний подзаголовок-глава
local chapterLabel = Instance.new("TextLabel")
chapterLabel.AnchorPoint = Vector2.new(0.5, 0.5)
chapterLabel.Position = UDim2.fromScale(0.5, 0.075)
chapterLabel.Size = UDim2.fromScale(0.84, 0.032)
chapterLabel.BackgroundTransparency = 1
chapterLabel.FontFace = FONT_MEDIUM
chapterLabel.Text = "A   L I T T L E   C O N F E S S I O N"
chapterLabel.TextColor3 = CONFIG.COLORS.TEXT_SUB
chapterLabel.TextTransparency = 0.42
chapterLabel.TextScaled = true
chapterLabel.AutoLocalize = false
chapterLabel.Parent = stageLayer
local chapterConstraint = Instance.new("UITextSizeConstraint")
chapterConstraint.MinTextSize = 8
chapterConstraint.MaxTextSize = 12
chapterConstraint.Parent = chapterLabel

-- Нижний прогресс-бар и авторство трека
local progressTrack = Instance.new("Frame")
progressTrack.AnchorPoint = Vector2.new(0.5, 0.5)
progressTrack.Position = UDim2.fromScale(0.5, 0.925)
progressTrack.Size = UDim2.new(0.22, 0, 0, 2.5)
progressTrack.BackgroundColor3 = CONFIG.COLORS.TEXT_PRIMARY
progressTrack.BackgroundTransparency = 0.86
progressTrack.BorderSizePixel = 0
progressTrack.Parent = stageLayer
local ptCorner = Instance.new("UICorner")
ptCorner.CornerRadius = UDim.new(1, 0)
ptCorner.Parent = progressTrack

local progressFill = Instance.new("Frame")
progressFill.Size = UDim2.fromScale(0, 1)
progressFill.BackgroundColor3 = Color3.new(1, 1, 1)
progressFill.BorderSizePixel = 0
progressFill.Parent = progressTrack
local pfCorner = Instance.new("UICorner")
pfCorner.CornerRadius = UDim.new(1, 0)
pfCorner.Parent = progressFill
local pfGrad = Instance.new("UIGradient")
pfGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, CONFIG.COLORS.NEBULA_VIOLET),
	ColorSequenceKeypoint.new(0.5, CONFIG.COLORS.NEBULA_PINK),
	ColorSequenceKeypoint.new(1, CONFIG.COLORS.TEXT_PRIMARY),
})
pfGrad.Parent = progressFill

creditLabel = Instance.new("TextLabel")
creditLabel.AnchorPoint = Vector2.new(0.5, 0.5)
creditLabel.Position = UDim2.fromScale(0.5, 0.962)
creditLabel.Size = UDim2.fromScale(0.90, 0.028)
creditLabel.BackgroundTransparency = 1
creditLabel.FontFace = FONT_MEDIUM
creditLabel.Text = currentTrackCredit
creditLabel.TextColor3 = CONFIG.COLORS.TEXT_SUB
creditLabel.TextTransparency = 0.52
creditLabel.TextScaled = true
creditLabel.AutoLocalize = false
creditLabel.Parent = stageLayer
local creditConstraint = Instance.new("UITextSizeConstraint")
creditConstraint.MinTextSize = 8
creditConstraint.MaxTextSize = 11
creditConstraint.Parent = creditLabel

-- 1) Нарративный контейнер с мягким стеклом и прогресс-штрихом печати
local narrativeGroup = Instance.new("CanvasGroup")
narrativeGroup.AnchorPoint = Vector2.new(0.5, 0.5)
narrativeGroup.Position = UDim2.fromScale(0.5, 0.50)
narrativeGroup.Size = UDim2.fromScale(0.90, 0.22)
narrativeGroup.BackgroundTransparency = 1
narrativeGroup.GroupTransparency = 1
narrativeGroup.Parent = stageLayer
local narrativeUISize = Instance.new("UISizeConstraint")
narrativeUISize.MaxSize = Vector2.new(860, 180)
narrativeUISize.Parent = narrativeGroup

local narrativeScale = Instance.new("UIScale")
narrativeScale.Parent = narrativeGroup

local narrativeBackdrop = Instance.new("Frame")
narrativeBackdrop.AnchorPoint = Vector2.new(0.5, 0.5)
narrativeBackdrop.Position = UDim2.fromScale(0.5, 0.5)
narrativeBackdrop.Size = UDim2.fromScale(0.95, 0.86)
narrativeBackdrop.BackgroundColor3 = CONFIG.COLORS.GLASS_DARK
narrativeBackdrop.BackgroundTransparency = 0.68
narrativeBackdrop.BorderSizePixel = 0
narrativeBackdrop.Parent = narrativeGroup
local nbCorner = Instance.new("UICorner")
nbCorner.CornerRadius = UDim.new(0, 26)
nbCorner.Parent = narrativeBackdrop
local nbStroke = Instance.new("UIStroke")
nbStroke.Thickness = 1.2
nbStroke.Transparency = 0.72
nbStroke.Color = CONFIG.COLORS.NEBULA_ROSE
nbStroke.Parent = narrativeBackdrop

local narrativeGlowLabel = Instance.new("TextLabel")
narrativeGlowLabel.AnchorPoint = Vector2.new(0.5, 0.5)
narrativeGlowLabel.Position = UDim2.new(0.5, 0, 0.5, 2)
narrativeGlowLabel.Size = UDim2.fromScale(0.90, 0.72)
narrativeGlowLabel.BackgroundTransparency = 1
narrativeGlowLabel.FontFace = FONT_SEMIBOLD
narrativeGlowLabel.Text = ""
narrativeGlowLabel.TextColor3 = CONFIG.COLORS.TEXT_GLOW
narrativeGlowLabel.TextTransparency = 0.64
narrativeGlowLabel.TextScaled = true
narrativeGlowLabel.TextWrapped = true
narrativeGlowLabel.MaxVisibleGraphemes = 0
narrativeGlowLabel.AutoLocalize = false
narrativeGlowLabel.Parent = narrativeGroup
local nGlowConstraint = Instance.new("UITextSizeConstraint")
nGlowConstraint.MinTextSize = 18
nGlowConstraint.MaxTextSize = 42
nGlowConstraint.Parent = narrativeGlowLabel

local narrativeMainLabel = Instance.new("TextLabel")
narrativeMainLabel.AnchorPoint = Vector2.new(0.5, 0.5)
narrativeMainLabel.Position = UDim2.fromScale(0.5, 0.5)
narrativeMainLabel.Size = UDim2.fromScale(0.90, 0.72)
narrativeMainLabel.BackgroundTransparency = 1
narrativeMainLabel.FontFace = FONT_SEMIBOLD
narrativeMainLabel.Text = ""
narrativeMainLabel.TextColor3 = CONFIG.COLORS.TEXT_PRIMARY
narrativeMainLabel.TextScaled = true
narrativeMainLabel.TextWrapped = true
narrativeMainLabel.MaxVisibleGraphemes = 0
narrativeMainLabel.AutoLocalize = false
narrativeMainLabel.Parent = narrativeGroup
local nMainConstraint = Instance.new("UITextSizeConstraint")
nMainConstraint.MinTextSize = 18
nMainConstraint.MaxTextSize = 42
nMainConstraint.Parent = narrativeMainLabel

local typingBeam = Instance.new("Frame")
typingBeam.AnchorPoint = Vector2.new(0.5, 0.5)
typingBeam.Position = UDim2.fromScale(0.5, 0.89)
typingBeam.Size = UDim2.new(0, 0, 0, 3)
typingBeam.BackgroundColor3 = CONFIG.COLORS.NEBULA_ROSE
typingBeam.BackgroundTransparency = 0.22
typingBeam.BorderSizePixel = 0
typingBeam.Parent = narrativeGroup
local tbCorner = Instance.new("UICorner")
tbCorner.CornerRadius = UDim.new(1, 0)
tbCorner.Parent = typingBeam

-- Конструктор крупной типографики с неоновым свечением и градиентом
local function createHeroText(parent, pos, size, font, maxSize, gradColors)
	local holder = Instance.new("Frame")
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.Position = pos
	holder.Size = size
	holder.BackgroundTransparency = 1
	holder.Visible = false
	holder.Parent = parent

	local scaleObj = Instance.new("UIScale")
	scaleObj.Scale = 1
	scaleObj.Parent = holder

	local glow = Instance.new("TextLabel")
	glow.AnchorPoint = Vector2.new(0.5, 0.5)
	glow.Position = UDim2.new(0.5, 0, 0.5, 4)
	glow.Size = UDim2.fromScale(1, 1)
	glow.BackgroundTransparency = 1
	glow.FontFace = font
	glow.Text = ""
	glow.TextColor3 = gradColors[2] or CONFIG.COLORS.TEXT_GLOW
	glow.TextTransparency = 0.45
	glow.TextScaled = true
	glow.AutoLocalize = false
	glow.Parent = holder
	local gCon = Instance.new("UITextSizeConstraint")
	gCon.MinTextSize = 20
	gCon.MaxTextSize = maxSize
	gCon.Parent = glow

	local main = Instance.new("TextLabel")
	main.AnchorPoint = Vector2.new(0.5, 0.5)
	main.Position = UDim2.fromScale(0.5, 0.5)
	main.Size = UDim2.fromScale(1, 1)
	main.BackgroundTransparency = 1
	main.FontFace = font
	main.Text = ""
	main.TextColor3 = Color3.new(1, 1, 1)
	main.TextScaled = true
	main.AutoLocalize = false
	main.Parent = holder
	local mCon = Instance.new("UITextSizeConstraint")
	mCon.MinTextSize = 20
	mCon.MaxTextSize = maxSize
	mCon.Parent = main

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(46, 8, 52)
	stroke.Thickness = 2.4
	stroke.Transparency = 0.35
	stroke.Parent = main

	local grad = Instance.new("UIGradient")
	grad.Rotation = 18
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, gradColors[1]),
		ColorSequenceKeypoint.new(0.5, gradColors[2]),
		ColorSequenceKeypoint.new(1, gradColors[3]),
	})
	grad.Parent = main

	return {
		Holder = holder,
		Scale = scaleObj,
		Glow = glow,
		Main = main,
		Grad = grad,
		GlowConstraint = gCon,
		MainConstraint = mCon,
	}
end

-- 2) Признание: «я тя лю» и «го встр»
local confessionGroup = Instance.new("CanvasGroup")
confessionGroup.AnchorPoint = Vector2.new(0.5, 0.5)
confessionGroup.Position = UDim2.fromScale(0.5, 0.62)
confessionGroup.Size = UDim2.fromScale(0.94, 0.26)
confessionGroup.BackgroundTransparency = 1
confessionGroup.GroupTransparency = 1
confessionGroup.Visible = false
confessionGroup.Parent = stageLayer
local confessionPosYSpring = newSpring(0.62, 2.2, 0.78)

local confessionMainUI = createHeroText(
	confessionGroup,
	UDim2.fromScale(0.5, 0.32),
	UDim2.fromScale(0.96, 0.54),
	FONT_EXTRABOLD,
	108,
	{ Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 168, 224), Color3.fromRGB(224, 152, 255) }
)
confessionMainUI.Main.Text = CONFIG.TEXTS.CONFESSION_MAIN
confessionMainUI.Glow.Text = CONFIG.TEXTS.CONFESSION_MAIN

local confessionSubUI = createHeroText(
	confessionGroup,
	UDim2.fromScale(0.5, 0.78),
	UDim2.fromScale(0.90, 0.34),
	FONT_BOLD,
	56,
	{ Color3.fromRGB(255, 232, 246), Color3.fromRGB(255, 132, 202), Color3.fromRGB(255, 214, 242) }
)
confessionSubUI.Main.Text = CONFIG.TEXTS.CONFESSION_SUB
confessionSubUI.Glow.Text = CONFIG.TEXTS.CONFESSION_SUB

-- 3) Финальные тексты («УРААААААА» / «всё, теперь ты моя любимка» / «ладно, жду 🥺»)
local finaleGroup = Instance.new("CanvasGroup")
finaleGroup.AnchorPoint = Vector2.new(0.5, 0.5)
finaleGroup.Position = UDim2.fromScale(0.5, 0.63)
finaleGroup.Size = UDim2.fromScale(0.94, 0.30)
finaleGroup.BackgroundTransparency = 1
finaleGroup.GroupTransparency = 1
finaleGroup.Visible = false
finaleGroup.Parent = stageLayer

local finaleBigUI = createHeroText(
	finaleGroup,
	UDim2.fromScale(0.5, 0.34),
	UDim2.fromScale(0.96, 0.48),
	FONT_EXTRABOLD,
	92,
	{ Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 204, 230), Color3.fromRGB(255, 222, 148) }
)

local finaleSubUI = createHeroText(
	finaleGroup,
	UDim2.fromScale(0.5, 0.75),
	UDim2.fromScale(0.92, 0.30),
	FONT_BOLD,
	44,
	{ Color3.fromRGB(255, 240, 250), Color3.fromRGB(255, 146, 210), Color3.fromRGB(218, 162, 255) }
)
finaleSubUI.Main.TextWrapped = true
finaleSubUI.Glow.TextWrapped = true

-- 4) Стеклянные кнопки с пружиной, переливающейся рамкой, бликом и звуками
local choiceGroup = Instance.new("CanvasGroup")
choiceGroup.AnchorPoint = Vector2.new(0.5, 0.5)
choiceGroup.Position = UDim2.fromScale(0.5, 0.82)
choiceGroup.Size = UDim2.fromScale(0.92, 0.18)
choiceGroup.BackgroundTransparency = 1
choiceGroup.GroupTransparency = 1
choiceGroup.Visible = false
choiceGroup.Parent = controlsLayer

local choiceLayout = Instance.new("UIListLayout")
choiceLayout.FillDirection = Enum.FillDirection.Horizontal
choiceLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
choiceLayout.VerticalAlignment = Enum.VerticalAlignment.Center
choiceLayout.Padding = UDim.new(0, 20)
choiceLayout.SortOrder = Enum.SortOrder.LayoutOrder
choiceLayout.Parent = choiceGroup

local waitActionsGroup = Instance.new("CanvasGroup")
waitActionsGroup.AnchorPoint = Vector2.new(0.5, 0.5)
waitActionsGroup.Position = UDim2.fromScale(0.5, 0.81)
waitActionsGroup.Size = UDim2.fromScale(0.92, 0.18)
waitActionsGroup.BackgroundTransparency = 1
waitActionsGroup.GroupTransparency = 1
waitActionsGroup.Visible = false
waitActionsGroup.Parent = controlsLayer

local waitActionsLayout = Instance.new("UIListLayout")
waitActionsLayout.FillDirection = Enum.FillDirection.Horizontal
waitActionsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
waitActionsLayout.VerticalAlignment = Enum.VerticalAlignment.Center
waitActionsLayout.Padding = UDim.new(0, 18)
waitActionsLayout.SortOrder = Enum.SortOrder.LayoutOrder
waitActionsLayout.Parent = waitActionsGroup

local interactiveButtons = {}

local function createGlassButton(parent, labelText, order, isPrimary, onClick)
	local slot = Instance.new("Frame")
	slot.LayoutOrder = order
	slot.Size = UDim2.fromOffset(220, 58)
	slot.BackgroundTransparency = 1
	slot.Parent = parent

	local btn = Instance.new("TextButton")
	btn.AnchorPoint = Vector2.new(0.5, 0.5)
	btn.Position = UDim2.fromScale(0.5, 0.5)
	btn.Size = UDim2.fromScale(1, 1)
	btn.AutoButtonColor = false
	btn.BorderSizePixel = 0
	btn.Text = ""
	btn.Modal = true
	btn.Parent = slot

	local scaleObj = Instance.new("UIScale")
	scaleObj.Parent = btn

	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 20)
	c.Parent = btn

	-- Внешнее мягкое свечение кнопки
	local glow = Instance.new("Frame")
	glow.AnchorPoint = Vector2.new(0.5, 0.5)
	glow.Position = UDim2.fromScale(0.5, 0.56)
	glow.Size = UDim2.fromScale(1.06, 1.16)
	glow.BackgroundColor3 = isPrimary and CONFIG.COLORS.NEBULA_HOT or CONFIG.COLORS.NEBULA_VIOLET
	glow.BackgroundTransparency = isPrimary and 0.84 or 0.91
	glow.BorderSizePixel = 0
	glow.ZIndex = btn.ZIndex - 1
	glow.Parent = slot
	local gc = Instance.new("UICorner")
	gc.CornerRadius = UDim.new(0, 24)
	gc.Parent = glow

	if isPrimary then
		btn.BackgroundColor3 = Color3.new(1, 1, 1)
		btn.BackgroundTransparency = 0.04
		local fg = Instance.new("UIGradient")
		fg.Rotation = 25
		fg.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, CONFIG.COLORS.BTN_YES_A),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(236, 56, 194)),
			ColorSequenceKeypoint.new(1, CONFIG.COLORS.BTN_YES_B),
		})
		fg.Parent = btn
	else
		btn.BackgroundColor3 = CONFIG.COLORS.BTN_WAIT_BG
		btn.BackgroundTransparency = 0.20
	end

	-- Верхний глянцевый блик
	local shine = Instance.new("Frame")
	shine.Position = UDim2.fromScale(0.03, 0.05)
	shine.Size = UDim2.fromScale(0.94, 0.42)
	shine.BackgroundColor3 = CONFIG.COLORS.TEXT_PRIMARY
	shine.BackgroundTransparency = isPrimary and 0.84 or 0.91
	shine.BorderSizePixel = 0
	shine.Parent = btn
	local sc = Instance.new("UICorner")
	sc.CornerRadius = UDim.new(0, 17)
	sc.Parent = shine

	local stroke = Instance.new("UIStroke")
	stroke.Thickness = isPrimary and 2.0 or 1.4
	stroke.Transparency = isPrimary and 0.14 or 0.40
	stroke.Color = Color3.new(1, 1, 1)
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = btn

	local strokeGrad = Instance.new("UIGradient")
	strokeGrad.Color = if isPrimary
		then ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 224, 244)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 118, 200)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 224, 244)),
		})
		else ColorSequence.new({
			ColorSequenceKeypoint.new(0, CONFIG.COLORS.NEBULA_VIOLET),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(235, 198, 255)),
			ColorSequenceKeypoint.new(1, CONFIG.COLORS.NEBULA_PINK),
		})
	strokeGrad.Parent = stroke

	local title = Instance.new("TextLabel")
	title.AnchorPoint = Vector2.new(0.5, 0.5)
	title.Position = UDim2.fromScale(0.5, 0.5)
	title.Size = UDim2.fromScale(0.88, 0.72)
	title.BackgroundTransparency = 1
	title.FontFace = isPrimary and FONT_BOLD or FONT_SEMIBOLD
	title.Text = labelText
	title.TextColor3 = CONFIG.COLORS.TEXT_PRIMARY
	title.TextScaled = true
	title.AutoLocalize = false
	title.Parent = btn
	local tCon = Instance.new("UITextSizeConstraint")
	tCon.MinTextSize = 14
	tCon.MaxTextSize = 25
	tCon.Parent = title

	local item = {
		Slot = slot,
		Button = btn,
		ScaleObj = scaleObj,
		ScaleSpring = newSpring(1, 4.2, 0.62),
		RotSpring = newSpring(0, 4.0, 0.68),
		StrokeGradient = strokeGrad,
		Hovered = false,
		IsPrimary = isPrimary,
	}
	table.insert(interactiveButtons, item)

	trackConnection(btn.MouseEnter:Connect(function()
		item.Hovered = true
		item.ScaleSpring.Target = 1.07
		item.RotSpring.Target = isPrimary and 1.2 or -1.4
		playSafeSfx(CONFIG.AUDIO.SFX_HOVER_ID, 0.16, isPrimary and 1.08 or 0.96)
	end))
	trackConnection(btn.MouseLeave:Connect(function()
		item.Hovered = false
		item.ScaleSpring.Target = 1.0
		item.RotSpring.Target = 0
	end))
	trackConnection(btn.MouseButton1Down:Connect(function()
		item.ScaleSpring.Target = 0.93
	end))
	trackConnection(btn.MouseButton1Up:Connect(function()
		item.ScaleSpring.Target = item.Hovered and 1.07 or 1.0
	end))
	trackConnection(btn.Activated:Connect(function()
		item.Hovered = false
		item.ScaleSpring.Target = 1.0
		item.RotSpring.Target = 0
		onClick()
	end))

	return item
end

-- Верхние правые иконки (Повтор, Звук, Закрыть)
local function createCornerIconButton(symbol, offsetX, onClick)
	local btn = Instance.new("TextButton")
	btn.AnchorPoint = Vector2.new(1, 0)
	btn.Position = UDim2.new(1, offsetX, 0, 20)
	btn.Size = UDim2.fromOffset(42, 42)
	btn.BackgroundColor3 = Color3.fromRGB(34, 18, 52)
	btn.BackgroundTransparency = 0.35
	btn.BorderSizePixel = 0
	btn.AutoButtonColor = false
	btn.Text = symbol
	btn.TextColor3 = CONFIG.COLORS.TEXT_PRIMARY
	btn.TextSize = 21
	btn.FontFace = FONT_BOLD
	btn.Modal = true
	btn.Parent = controlsLayer

	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 14)
	c.Parent = btn

	local st = Instance.new("UIStroke")
	st.Color = CONFIG.COLORS.NEBULA_ROSE
	st.Thickness = 1.1
	st.Transparency = 0.62
	st.Parent = btn

	local sc = Instance.new("UIScale")
	sc.Parent = btn

	trackConnection(btn.MouseEnter:Connect(function()
		playTween(sc, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.08 })
		playTween(btn, TweenInfo.new(0.16), { BackgroundTransparency = 0.14 })
		playSafeSfx(CONFIG.AUDIO.SFX_HOVER_ID, 0.12, 1.12)
	end))
	trackConnection(btn.MouseLeave:Connect(function()
		playTween(sc, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1.0 })
		playTween(btn, TweenInfo.new(0.16), { BackgroundTransparency = 0.35 })
	end))
	trackConnection(btn.Activated:Connect(onClick))

	return btn
end

-- Перекрытия переходов (вход, вспышка, плавный выход)
local openingCurtain = Instance.new("Frame")
openingCurtain.Size = UDim2.fromScale(1, 1)
openingCurtain.BackgroundColor3 = Color3.new(0, 0, 0)
openingCurtain.BackgroundTransparency = 0
openingCurtain.BorderSizePixel = 0
openingCurtain.Parent = transitionLayer

local flashOverlay = Instance.new("Frame")
flashOverlay.Size = UDim2.fromScale(1, 1)
flashOverlay.BackgroundColor3 = CONFIG.COLORS.FLASH_COLOR
flashOverlay.BackgroundTransparency = 1
flashOverlay.BorderSizePixel = 0
flashOverlay.Parent = transitionLayer

local closingCurtain = Instance.new("Frame")
closingCurtain.Size = UDim2.fromScale(1, 1)
closingCurtain.BackgroundColor3 = Color3.new(0, 0, 0)
closingCurtain.BackgroundTransparency = 1
closingCurtain.BorderSizePixel = 0
closingCurtain.Visible = false
closingCurtain.ZIndex = 5
closingCurtain.Parent = transitionLayer

-- ============================================================================
-- Логика состояний, адаптация под экран, очистка и сценарий
-- ============================================================================
local currentPhase = "INTRO"
local transitionLock = false
local isCleanedUp = false
local timelineThread = nil
local runStartTime = os.clock()
local timelineElapsed = 0

local themeMoodWeight = 0
local themeMoodTarget = 0
local brightness = 0.18
local heartAlpha = 0
local heartScale = CONFIG.HEART_SIZE_NORMAL
local heroHeartAlpha = 0
local activeConfettiLoop = false
local activeHeartStreamLoop = false

local viewportSize = Vector2.new(1280, 720)
local yesBtnObj, waitBtnObj, backBtnObj, closeWaitBtnObj
local closeIconBtn, muteIconBtn, replayIconBtn

local function updateResponsiveLayout()
	local cam = workspace.CurrentCamera
	if not cam then
		return
	end
	viewportSize = cam.ViewportSize
	local w = math.max(viewportSize.X, 320)
	local h = math.max(viewportSize.Y, 320)
	local isPortrait = h > w
	local compactWidth = w < 540

	local barH = math.clamp(math.round(h * (isPortrait and 0.042 or 0.058)), 20, 56)
	if letterboxTop.Size.Y.Offset > 0 then
		letterboxTop.Size = UDim2.new(1, 0, 0, barH)
		letterboxBottom.Size = UDim2.new(1, 0, 0, barH)
	end

	-- Раскладка кнопок: в ряд на широком экране, столбиком на узком телефоне
	choiceLayout.FillDirection = compactWidth and Enum.FillDirection.Vertical or Enum.FillDirection.Horizontal
	choiceLayout.Padding = UDim.new(0, compactWidth and 11 or 22)
	waitActionsLayout.FillDirection = compactWidth and Enum.FillDirection.Vertical or Enum.FillDirection.Horizontal
	waitActionsLayout.Padding = UDim.new(0, compactWidth and 11 or 18)

	local btnW = compactWidth and math.clamp(math.round(w * 0.72), 210, 285) or math.clamp(math.round(w * 0.21), 200, 255)
	local btnH = compactWidth and 48 or 58
	if yesBtnObj and waitBtnObj then
		yesBtnObj.Slot.Size = UDim2.fromOffset(btnW, btnH)
		waitBtnObj.Slot.Size = UDim2.fromOffset(btnW, btnH)
	end
	if backBtnObj and closeWaitBtnObj then
		local wbW = compactWidth and math.clamp(math.round(w * 0.74), 220, 295) or 235
		backBtnObj.Slot.Size = UDim2.fromOffset(wbW, btnH)
		closeWaitBtnObj.Slot.Size = UDim2.fromOffset(compactWidth and wbW or 175, btnH)
	end

	-- Позиция confession и кнопок на портретном экране, чтобы ничего не наезжало друг на друга
	choiceGroup.Position = UDim2.fromScale(0.5, compactWidth and 0.81 or 0.82)
	choiceGroup.Size = UDim2.fromScale(0.92, compactWidth and 0.20 or 0.14)
	waitActionsGroup.Position = UDim2.fromScale(0.5, compactWidth and 0.81 or 0.81)
	waitActionsGroup.Size = UDim2.fromScale(0.92, compactWidth and 0.20 or 0.14)

	local inset = GuiService:GetGuiInset()
	local topY = math.max(18, inset.Y + 8)
	if closeIconBtn and muteIconBtn and replayIconBtn then
		closeIconBtn.Position = UDim2.new(1, -16, 0, topY)
		muteIconBtn.Position = UDim2.new(1, -66, 0, topY)
		replayIconBtn.Position = UDim2.new(1, -116, 0, topY)
	end

	local tScale = isPortrait and math.clamp(w / 430, 0.76, 1.15) or math.clamp(math.min(w / 1280, h / 720), 0.76, 1.32)
	nMainConstraint.MaxTextSize = math.round(40 * tScale)
	nGlowConstraint.MaxTextSize = math.round(40 * tScale)
	confessionMainUI.MainConstraint.MaxTextSize = math.round(104 * tScale)
	confessionMainUI.GlowConstraint.MaxTextSize = math.round(104 * tScale)
	confessionSubUI.MainConstraint.MaxTextSize = math.round(56 * tScale)
	confessionSubUI.GlowConstraint.MaxTextSize = math.round(56 * tScale)
	finaleBigUI.MainConstraint.MaxTextSize = math.round(88 * tScale)
	finaleBigUI.GlowConstraint.MaxTextSize = math.round(88 * tScale)
	finaleSubUI.MainConstraint.MaxTextSize = math.round(42 * tScale)
	finaleSubUI.GlowConstraint.MaxTextSize = math.round(42 * tScale)
end

-- Машинопись текста с мягкими звуками клавиш
local currentTypeToken = 0
local function showNarrativeLine(text, posY, charDelay)
	currentTypeToken += 1
	local myToken = currentTypeToken
	local total = countGraphemes(text)

	narrativeMainLabel.MaxVisibleGraphemes = 0
	narrativeGlowLabel.MaxVisibleGraphemes = 0
	narrativeMainLabel.Text = text
	narrativeGlowLabel.Text = text

	narrativeGroup.Position = UDim2.fromScale(0.5, posY + 0.024)
	narrativeGroup.GroupTransparency = 1
	narrativeScale.Scale = 0.94
	typingBeam.Size = UDim2.new(0, 0, 0, 3)
	typingBeam.BackgroundTransparency = 0.25

	playTween(narrativeGroup, TweenInfo.new(0.40, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
		GroupTransparency = 0,
		Position = UDim2.fromScale(0.5, posY),
	})
	playTween(narrativeScale, TweenInfo.new(0.46, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Scale = 1,
	})

	spawnManaged(function()
		for i = 1, total do
			if myToken ~= currentTypeToken or isCleanedUp then
				return
			end
			narrativeMainLabel.MaxVisibleGraphemes = i
			narrativeGlowLabel.MaxVisibleGraphemes = i
			local maxBeamW = math.clamp(narrativeGroup.AbsoluteSize.X * 0.36, 90, 260)
			typingBeam.Size = UDim2.new(0, maxBeamW * (i / math.max(total, 1)), 0, 3)

			if i % 2 == 1 then
				playSafeSfx(CONFIG.AUDIO.SFX_TYPE_TICK_ID, 0.055, rng:NextNumber(0.96, 1.14))
			end
			task.wait(charDelay)
		end

		if myToken == currentTypeToken and not isCleanedUp then
			playTween(typingBeam, TweenInfo.new(0.42, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				BackgroundTransparency = 1,
				Size = UDim2.new(0, 0, 0, 3),
			})
		end
	end)
end

local function dissolveNarrativeLine(duration)
	currentTypeToken += 1
	local d = duration or 0.36
	local curY = narrativeGroup.Position.Y.Scale
	playTween(narrativeGroup, TweenInfo.new(d, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
		GroupTransparency = 1,
		Position = UDim2.fromScale(0.5, curY - 0.028),
	})
	playTween(narrativeScale, TweenInfo.new(d, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		Scale = 1.05,
	})
end

-- Очистка и полное восстановление игры (мышь, CoreGui, FOV, звук, GUI)
local function cleanupAndRestore()
	if isCleanedUp then
		return
	end
	isCleanedUp = true
	currentPhase = "CLOSING"
	activeConfettiLoop = false
	activeHeartStreamLoop = false

	pcall(function()
		RunService:UnbindFromRenderStep(mouseBindingName)
	end)

	cancelAllThreads()

	for _, conn in ipairs(connections) do
		if conn.Connected then
			conn:Disconnect()
		end
	end
	table.clear(connections)

	for _, tw in ipairs(activeTweens) do
		pcall(function()
			tw:Cancel()
			tw:Destroy()
		end)
	end
	table.clear(activeTweens)

	if GuiService.SelectedObject and screenGui and GuiService.SelectedObject:IsDescendantOf(screenGui) then
		GuiService.SelectedObject = nil
	end

	for _, inst in ipairs(createdInstances) do
		if inst and inst.Parent then
			pcall(function()
				inst:Destroy()
			end)
		end
	end
	table.clear(createdInstances)

	for coreType, prevEnabled in pairs(savedCoreGuiStates) do
		pcall(function()
			StarterGui:SetCoreGuiEnabled(coreType, prevEnabled)
		end)
	end

	local cam = workspace.CurrentCamera
	if cam and savedCameraFov then
		cam.FieldOfView = savedCameraFov
	end

	UserInputService.MouseBehavior = savedMouseBehavior
	UserInputService.MouseIconEnabled = savedMouseIconEnabled

	if localPlayer then
		localPlayer:SetAttribute(CONFIG.LOCK_ATTRIBUTE, nil)
	end
end

local function closeCinematicGracefully()
	if currentPhase == "CLOSING" or isCleanedUp then
		return
	end
	currentPhase = "CLOSING"
	transitionLock = true
	activeConfettiLoop = false
	activeHeartStreamLoop = false

	mouseUnlockSurface.Modal = false
	mouseUnlockSurface.Visible = false
	targetMusicVolume = 0

	closingCurtain.Visible = true
	closingCurtain.BackgroundTransparency = 1
	playTween(closingCurtain, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
		BackgroundTransparency = 0,
	})
	playTween(blurEffect, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = 0,
	})

	local cam = workspace.CurrentCamera
	if cam and savedCameraFov and CONFIG.ENABLE_CAMERA_FOV_EFFECT then
		playTween(cam, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			FieldOfView = savedCameraFov,
		})
	end

	task.delay(0.58, cleanupAndRestore)
end

trackConnection(screenGui.Destroying:Connect(cleanupAndRestore))
if typeof(script) == "Instance" then
	trackConnection(script.Destroying:Connect(cleanupAndRestore))
end

-- ============================================================================
-- Обработчики интерактивного финала («го ❤️» и «я подумаю»)
-- ============================================================================
local function onChooseYes()
	if transitionLock or currentPhase ~= "CHOICE_READY" then
		return
	end
	transitionLock = true
	currentPhase = "FINALE_YES"

	playSafeSfx(CONFIG.AUDIO.SFX_POSITIVE_CHIME_ID, 0.44, 1.0)
	playSafeSfx(CONFIG.AUDIO.SFX_SPARKLE_FLASH_ID, 0.30, 1.12)

	playTween(musicEqualizer, TweenInfo.new(0.8), { HighGain = 0, MidGain = 0, LowGain = 0 })
	targetMusicVolume = CONFIG.AUDIO.VOLUME_FINALE_YES
	themeMoodTarget = 0
	chapterLabel.Text = "M Y   F A V O U R I T E   P E R S O N"

	playTween(choiceGroup, TweenInfo.new(0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		GroupTransparency = 1,
	})
	playTween(confessionGroup, TweenInfo.new(0.36, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		GroupTransparency = 1,
	})
	delayManaged(0.35, function()
		choiceGroup.Visible = false
		confessionGroup.Visible = false
	end)

	-- Взрыв конфетти, сердец и световых волн
	triggerRadialBurst(1.45, true, 0.5, 0.36)
	delayManaged(0.35, function()
		triggerRadialBurst(1.05, true, 0.20, 0.72)
		triggerRadialBurst(1.05, true, 0.80, 0.72)
	end)

	-- «УРААААААА»
	finaleGroup.Visible = true
	finaleGroup.Position = UDim2.fromScale(0.5, 0.65)
	finaleGroup.GroupTransparency = 0

	finaleBigUI.Main.Text = CONFIG.TEXTS.YES_BIG
	finaleBigUI.Glow.Text = CONFIG.TEXTS.YES_BIG
	finaleBigUI.Holder.Visible = true
	finaleBigUI.Holder.Position = UDim2.fromScale(0.5, 0.46)
	finaleBigUI.Scale.Scale = 0.25
	finaleSubUI.Holder.Visible = false

	playTween(finaleBigUI.Scale, TweenInfo.new(0.66, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Scale = 1.04,
	})

	-- «всё, теперь ты моя любимка»
	delayManaged(1.45, function()
		if currentPhase ~= "FINALE_YES" or isCleanedUp then
			return
		end
		playTween(finaleBigUI.Holder, TweenInfo.new(0.65, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
			Position = UDim2.fromScale(0.5, 0.30),
		})
		playTween(finaleBigUI.Scale, TweenInfo.new(0.65, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
			Scale = 0.86,
		})

		finaleSubUI.Main.Text = CONFIG.TEXTS.YES_SUB
		finaleSubUI.Glow.Text = CONFIG.TEXTS.YES_SUB
		finaleSubUI.Holder.Visible = true
		finaleSubUI.Holder.Position = UDim2.fromScale(0.5, 0.72)
		finaleSubUI.Scale.Scale = 0.68
		finaleSubUI.Main.TextTransparency = 1
		finaleSubUI.Glow.TextTransparency = 1

		playTween(finaleSubUI.Main, TweenInfo.new(0.65, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
			TextTransparency = 0,
		})
		playTween(finaleSubUI.Glow, TweenInfo.new(0.65, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
			TextTransparency = 0.45,
		})
		playTween(finaleSubUI.Scale, TweenInfo.new(0.68, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Scale = 1.0,
		})

		playSafeSfx(CONFIG.AUDIO.SFX_SPARKLE_FLASH_ID, 0.24, 1.2)
		triggerRadialBurst(0.85, true, 0.5, 0.34)
	end)

	-- Непрерывная романтическая фоновая анимация
	activeConfettiLoop = true
	activeHeartStreamLoop = true
	spawnManaged(function()
		local elapsed = 0
		while activeHeartStreamLoop and not isCleanedUp do
			if (elapsed < 4.5 and activeConfettiLoop) or rng:NextNumber() < 0.35 then
				spawnConfettiPiece(
					rng:NextNumber(0.08, 0.92),
					-0.05,
					rng:NextNumber(-0.07, 0.07),
					rng:NextNumber(0.16, 0.30),
					rng:NextNumber(3.5, 5.0)
				)
			end
			if rng:NextNumber() < 0.58 then
				spawnFloatingHeart(
					rng:NextNumber(0.08, 0.92),
					1.06,
					rng:NextNumber(-0.04, 0.04),
					rng:NextNumber(-0.27, -0.15),
					-0.02,
					0.3,
					rng:NextNumber(3.4, 5.2),
					nil
				)
			end
			elapsed += task.wait(0.22)
		end
	end)

	delayManaged(1.8, function()
		if currentPhase == "FINALE_YES" and not isCleanedUp then
			replayIconBtn.Visible = true
			transitionLock = false
		end
	end)
end

local function onChooseWait()
	if transitionLock or currentPhase ~= "CHOICE_READY" then
		return
	end
	transitionLock = true
	currentPhase = "FINALE_WAIT"

	playSafeSfx(CONFIG.AUDIO.SFX_HOVER_ID, 0.26, 0.78)
	playTween(musicEqualizer, TweenInfo.new(1.2), { HighGain = -11, MidGain = -2.5, LowGain = 1.5 })
	targetMusicVolume = CONFIG.AUDIO.VOLUME_WAIT_MOOD
	themeMoodTarget = 1
	chapterLabel.Text = "T A K E   Y O U R   T I M E"

	playTween(choiceGroup, TweenInfo.new(0.36, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		GroupTransparency = 1,
	})
	playTween(confessionGroup, TweenInfo.new(0.40, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		GroupTransparency = 1,
	})
	delayManaged(0.38, function()
		choiceGroup.Visible = false
		confessionGroup.Visible = false
	end)

	finaleGroup.Visible = true
	finaleGroup.Position = UDim2.fromScale(0.5, 0.60)
	finaleGroup.GroupTransparency = 1

	finaleBigUI.Holder.Visible = true
	finaleBigUI.Holder.Position = UDim2.fromScale(0.5, 0.45)
	finaleBigUI.Main.Text = CONFIG.TEXTS.WAIT_TEXT
	finaleBigUI.Glow.Text = CONFIG.TEXTS.WAIT_TEXT
	finaleBigUI.Scale.Scale = 0.88
	finaleSubUI.Holder.Visible = false

	delayManaged(0.30, function()
		if currentPhase ~= "FINALE_WAIT" or isCleanedUp then
			return
		end
		playTween(finaleGroup, TweenInfo.new(0.75, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
			GroupTransparency = 0,
		})
		playTween(finaleBigUI.Scale, TweenInfo.new(0.78, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Scale = 1.0,
		})

		waitActionsGroup.Visible = true
		waitActionsGroup.GroupTransparency = 1
		playTween(waitActionsGroup, TweenInfo.new(0.7, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
			GroupTransparency = 0,
		})
		replayIconBtn.Visible = true
		transitionLock = false
	end)
end

local function onReturnToChoice()
	if transitionLock or currentPhase ~= "FINALE_WAIT" then
		return
	end
	transitionLock = true
	currentPhase = "CHOICE_READY"

	playSafeSfx(CONFIG.AUDIO.SFX_POSITIVE_CHIME_ID, 0.26, 1.06)
	playTween(musicEqualizer, TweenInfo.new(0.9), { HighGain = 0, MidGain = 0, LowGain = 0 })
	targetMusicVolume = CONFIG.AUDIO.VOLUME_CONFESSION
	themeMoodTarget = 0
	chapterLabel.Text = "J U S T   Y O U   &   M E"

	playTween(finaleGroup, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		GroupTransparency = 1,
	})
	playTween(waitActionsGroup, TweenInfo.new(0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		GroupTransparency = 1,
	})

	delayManaged(0.36, function()
		if isCleanedUp then
			return
		end
		finaleGroup.Visible = false
		waitActionsGroup.Visible = false

		confessionGroup.Visible = true
		confessionGroup.GroupTransparency = 1
		local compact = viewportSize.X < 540
		local targetConfY = compact and 0.56 or 0.59
		confessionPosYSpring.Position = targetConfY
		confessionPosYSpring.Target = targetConfY
		confessionGroup.Position = UDim2.fromScale(0.5, targetConfY)
		confessionMainUI.Holder.Visible = true
		confessionMainUI.Scale.Scale = 0.92
		confessionSubUI.Holder.Visible = true
		confessionSubUI.Scale.Scale = 0.92

		playTween(confessionGroup, TweenInfo.new(0.55, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
			GroupTransparency = 0,
		})
		playTween(confessionMainUI.Scale, TweenInfo.new(0.55, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Scale = 1,
		})
		playTween(confessionSubUI.Scale, TweenInfo.new(0.55, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Scale = 1,
		})

		choiceGroup.Visible = true
		choiceGroup.GroupTransparency = 1
		playTween(choiceGroup, TweenInfo.new(0.55, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
			GroupTransparency = 0,
		})
		transitionLock = false
	end)
end

-- Создаём кнопки выбора и иконки управления
yesBtnObj = createGlassButton(choiceGroup, CONFIG.TEXTS.BTN_YES, 1, true, onChooseYes)
waitBtnObj = createGlassButton(choiceGroup, CONFIG.TEXTS.BTN_WAIT, 2, false, onChooseWait)
backBtnObj = createGlassButton(waitActionsGroup, CONFIG.TEXTS.WAIT_BACK_BTN, 1, true, onReturnToChoice)
closeWaitBtnObj = createGlassButton(waitActionsGroup, CONFIG.TEXTS.CLOSE_BTN, 2, false, closeCinematicGracefully)

closeIconBtn = createCornerIconButton("×", -16, closeCinematicGracefully)
muteIconBtn = createCornerIconButton("♪", -66, function()
	musicMuted = not musicMuted
	muteIconBtn.Text = musicMuted and "×♪" or "♪"
	if musicMuted then
		currentMusicVolume = 0
		musicSound.Volume = 0
	end
end)

local startTimeline
replayIconBtn = createCornerIconButton("↻", -116, function()
	if transitionLock or currentPhase == "CLOSING" then
		return
	end
	playSafeSfx(CONFIG.AUDIO.SFX_HOVER_ID, 0.2, 1.1)
	startTimeline(true)
end)
replayIconBtn.Visible = false

-- ============================================================================
-- Режиссёр сценария (0–13+ секунд)
-- ============================================================================
startTimeline = function(isReplay)
	if timelineThread and coroutine.status(timelineThread) ~= "dead" then
		pcall(task.cancel, timelineThread)
	end

	currentPhase = "INTRO"
	transitionLock = false
	activeConfettiLoop = false
	activeHeartStreamLoop = false
	themeMoodTarget = 0
	heartAlpha = 0
	heroHeartAlpha = 0
	heartScale = CONFIG.HEART_SIZE_NORMAL
	runStartTime = os.clock()
	timelineElapsed = 0

	initHeartParticlePositions()
	for _, p in ipairs(heartParticles) do
		p.Node.Visible = false
	end

	chapterLabel.Text = "A   L I T T L E   C O N F E S S I O N"
	progressTrack.Visible = true
	progressFill.Size = UDim2.fromScale(0, 1)
	replayIconBtn.Visible = false

	narrativeGroup.GroupTransparency = 1
	narrativeMainLabel.Text = ""
	narrativeGlowLabel.Text = ""
	narrativeMainLabel.MaxVisibleGraphemes = 0
	narrativeGlowLabel.MaxVisibleGraphemes = 0

	confessionGroup.Visible = false
	confessionGroup.GroupTransparency = 1
	confessionMainUI.Holder.Visible = false
	confessionSubUI.Holder.Visible = false
	confessionPosYSpring.Position = 0.62
	confessionPosYSpring.Target = 0.62
	confessionGroup.Position = UDim2.fromScale(0.5, 0.62)

	choiceGroup.Visible = false
	choiceGroup.GroupTransparency = 1
	finaleGroup.Visible = false
	finaleGroup.GroupTransparency = 1
	waitActionsGroup.Visible = false
	waitActionsGroup.GroupTransparency = 1

	playTween(musicEqualizer, TweenInfo.new(0.5), { HighGain = 0, MidGain = 0, LowGain = 0 })
	if isReplay and musicLoaded then
		musicSound.TimePosition = CONFIG.AUDIO.TRACK_START_TIME
	end
	targetMusicVolume = CONFIG.AUDIO.VOLUME_INTRO

	local vpH = math.max(viewportSize.Y, 320)
	local barH = math.clamp(math.round(vpH * (vpH > viewportSize.X and 0.042 or 0.058)), 20, 56)

	timelineThread = spawnManaged(function()
		local T = CONFIG.TIMELINE
		local function waitUntil(sec)
			local left = (runStartTime + sec) - os.clock()
			if left > 0 then
				task.wait(left)
			end
		end

		-- [0–3 сек — Вступление]
		openingCurtain.BackgroundTransparency = 0
		playTween(openingCurtain, TweenInfo.new(1.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
			BackgroundTransparency = 1,
		})
		playTween(blurEffect, TweenInfo.new(1.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = CONFIG.BLUR_SIZE,
		})
		playTween(letterboxTop, TweenInfo.new(1.4, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
			Size = UDim2.new(1, 0, 0, barH),
		})
		playTween(letterboxBottom, TweenInfo.new(1.4, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
			Size = UDim2.new(1, 0, 0, barH),
		})

		local cam = workspace.CurrentCamera
		if cam and savedCameraFov and CONFIG.ENABLE_CAMERA_FOV_EFFECT then
			playTween(cam, TweenInfo.new(2.0, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
				FieldOfView = math.clamp(savedCameraFov + CONFIG.CAMERA_FOV_DELTA, 40, 110),
			})
		end

		waitUntil(T.LINE1_AT)
		showNarrativeLine(CONFIG.TEXTS.INTRO, 0.50, 0.050)

		waitUntil(T.LINE1_OUT)
		dissolveNarrativeLine(0.32)

		-- [3–6 сек — Интрига]
		waitUntil(T.LINE2_AT)
		chapterLabel.Text = "S O M E T H I N G   I   W A N T E D   T O   S A Y"
		showNarrativeLine(CONFIG.TEXTS.THINK_1, 0.49, 0.042)

		waitUntil(T.LINE2_OUT)
		dissolveNarrativeLine(0.24)

		waitUntil(T.LINE3_AT)
		showNarrativeLine(CONFIG.TEXTS.THINK_2, 0.50, 0.036)

		waitUntil(T.LINE3_OUT)
		dissolveNarrativeLine(0.26)

		-- [6–9 сек — Кульминация: сбор объёмного сердца из 220 частиц]
		waitUntil(T.HEART_FORM_AT)
		chapterLabel.Text = "F R O M   T H E   H E A R T"
		playSafeSfx(CONFIG.AUDIO.SFX_SPARKLE_FLASH_ID, 0.18, 0.85)

		waitUntil(T.LINE4_AT)
		showNarrativeLine(CONFIG.TEXTS.CONCLUSION, 0.72, 0.038)

		waitUntil(T.LINE4_OUT)
		dissolveNarrativeLine(0.28)

		-- Драматическая пауза: сердце слегка сжимается перед вспышкой
		waitUntil(T.PAUSE_BUILDUP_AT)
		heartScale = CONFIG.HEART_SIZE_NORMAL * 0.88

		-- [9–13 сек — Признание: вспышка + разлёт + «я тя лю» + «го встр»]
		waitUntil(T.CONFESSION_AT)
		chapterLabel.Text = "J U S T   Y O U   &   M E"
		targetMusicVolume = CONFIG.AUDIO.VOLUME_CONFESSION
		heartScale = CONFIG.HEART_SIZE_NORMAL * 1.08
		playSafeSfx(CONFIG.AUDIO.SFX_SPARKLE_FLASH_ID, 0.32, 0.94)
		playSafeSfx(CONFIG.AUDIO.SFX_POSITIVE_CHIME_ID, 0.25, 1.02)

		triggerRadialBurst(1.15, false, 0.5, 0.34)

		local openBarH = math.round(barH * 0.65)
		playTween(letterboxTop, TweenInfo.new(0.8, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
			Size = UDim2.new(1, 0, 0, openBarH),
		})
		playTween(letterboxBottom, TweenInfo.new(0.8, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
			Size = UDim2.new(1, 0, 0, openBarH),
		})

		confessionGroup.Visible = true
		confessionGroup.GroupTransparency = 0
		confessionMainUI.Holder.Visible = true
		confessionSubUI.Holder.Visible = false
		confessionMainUI.Scale.Scale = 0.45
		playTween(confessionMainUI.Scale, TweenInfo.new(0.65, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Scale = 1.0,
		})

		-- Через 1 секунду появляется «го встр»
		waitUntil(T.PROPOSAL_AT)
		playSafeSfx(CONFIG.AUDIO.SFX_HOVER_ID, 0.24, 1.15)
		confessionSubUI.Holder.Visible = true
		confessionSubUI.Scale.Scale = 0.50
		confessionSubUI.Holder.Rotation = -4
		playTween(confessionSubUI.Scale, TweenInfo.new(0.58, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Scale = 1.0,
		})
		playTween(confessionSubUI.Holder, TweenInfo.new(0.62, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Rotation = 0,
		})

		-- Появление интерактивных кнопок выбора
		waitUntil(T.CHOICE_AT)
		local compact = viewportSize.X < 540
		confessionPosYSpring.Target = compact and 0.56 or 0.59
		progressTrack.Visible = false
		choiceGroup.Visible = true
		choiceGroup.GroupTransparency = 1
		yesBtnObj.ScaleSpring.Position = 0.72
		yesBtnObj.ScaleSpring.Target = 1.0
		waitBtnObj.ScaleSpring.Position = 0.72
		waitBtnObj.ScaleSpring.Target = 1.0

		playTween(choiceGroup, TweenInfo.new(0.60, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
			GroupTransparency = 0,
		})
		currentPhase = "CHOICE_READY"
	end)
end

-- ============================================================================
-- Анлок мыши с приоритетом ПОСЛЕ камеры + главный цикл RenderStepped
-- ============================================================================
if CONFIG.UNLOCK_MOUSE then
	UserInputService.MouseBehavior = Enum.MouseBehavior.Default
	UserInputService.MouseIconEnabled = true
	RunService:BindToRenderStep(mouseBindingName, Enum.RenderPriority.Last.Value + 10, function()
		if not isCleanedUp and currentPhase ~= "CLOSING" then
			UserInputService.MouseBehavior = Enum.MouseBehavior.Default
			UserInputService.MouseIconEnabled = true
		end
	end)
end

trackConnection(UserInputService.InputBegan:Connect(function(input, processed)
	if processed then
		return
	end
	if input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.ButtonB then
		closeCinematicGracefully()
	end
end))

local mouseX, mouseY = 0, 0
local pointerNormX, pointerNormY = 0, 0

trackConnection(UserInputService.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		if viewportSize.X > 0 and viewportSize.Y > 0 then
			pointerNormX = math.clamp(input.Position.X / viewportSize.X - 0.5, -0.5, 0.5)
			pointerNormY = math.clamp(input.Position.Y / viewportSize.Y - 0.5, -0.5, 0.5)
		end
	end
end))

local function renderFrame(rawDt)
	if isCleanedUp then
		return
	end
	local dt = math.min(rawDt, 0.05)
	local now = os.clock()
	timelineElapsed = now - runStartTime
	local t = timelineElapsed

	local w = math.max(rootFrame.AbsoluteSize.X, 1)
	local h = math.max(rootFrame.AbsoluteSize.Y, 1)
	local unit = math.min(w, h)

	-- 1. Аудио: плавная громкость + адаптивный PlaybackLoudness + двойной ритм сердца
	local desiredVol = (musicMuted or not musicLoaded) and 0 or targetMusicVolume
	currentMusicVolume = smoothDamp(currentMusicVolume, desiredVol, currentPhase == "CLOSING" and 8 or 2.8, dt)
	musicSound.Volume = math.clamp(currentMusicVolume, 0, 2)

	local beatPhase = (now * 1.12) % 1
	local lub = math.exp(-((beatPhase - 0.12) / 0.065) ^ 2)
	local dub = 0.65 * math.exp(-((beatPhase - 0.28) / 0.075) ^ 2)
	local syntheticPulse = math.clamp(lub + dub, 0, 1)

	local loudness = syntheticPulse * 0.45
	if musicLoaded and musicSound.IsPlaying and not musicMuted then
		local rawLoud = musicSound.PlaybackLoudness
		rollingLoudnessPeak = math.max(rollingLoudnessPeak * math.exp(-0.45 * dt), rawLoud, 40)
		local norm = clamp01(rawLoud / rollingLoudnessPeak)
		if rawLoud > 1 then
			loudness = math.clamp(norm * 0.72 + syntheticPulse * 0.28, 0, 1)
		end
	end
	audioEnergy = smoothDamp(audioEnergy, loudness, 9, dt)

	-- 2. Плавный параллакс от курсора / лёгкого дрейфа
	local autoX = math.sin(now * 0.34) * 0.06
	local autoY = math.cos(now * 0.28) * 0.05
	local targetPX = isMobile and autoX or (pointerNormX + autoX)
	local targetPY = isMobile and autoY or (pointerNormY + autoY)
	mouseX = smoothDamp(mouseX, math.clamp(targetPX, -0.5, 0.5), 4.5, dt)
	mouseY = smoothDamp(mouseY, math.clamp(targetPY, -0.5, 0.5), 4.5, dt)

	local px = mouseX * w * CONFIG.PARALLAX_FACTOR
	local py = mouseY * h * CONFIG.PARALLAX_FACTOR

	-- 3. Динамический фон, цветовая температура и объёмные свечения
	themeMoodWeight = smoothDamp(themeMoodWeight, themeMoodTarget, 2.3, dt)

	local targetBright = 0.18
	if t >= CONFIG.TIMELINE.HEART_FORM_AT then
		targetBright = 0.50
	end
	if t >= CONFIG.TIMELINE.CONFESSION_AT then
		targetBright = 0.80
	end
	if currentPhase == "FINALE_YES" then
		targetBright = 1.0
	elseif currentPhase == "FINALE_WAIT" then
		targetBright = 0.22
	end
	brightness = smoothDamp(brightness, targetBright, 2.6, dt)

	bgGradient.Rotation = 35 + math.sin(now * 0.17) * 40
	auroraGradient.Rotation = (125 + now * 7) % 360
	auroraGradient.Offset = Vector2.new(math.sin(now * 0.15) * 0.2, math.cos(now * 0.12) * 0.15)
	auroraFill.BackgroundTransparency = 0.84 - brightness * 0.52

	local bgDeep = CONFIG.COLORS.BG_DEEP:Lerp(CONFIG.COLORS.WAIT_BG_DEEP, themeMoodWeight)
	local bgMid = CONFIG.COLORS.BG_MID:Lerp(CONFIG.COLORS.WAIT_BG_MID, themeMoodWeight)
	local bgAcc = CONFIG.COLORS.BG_ACCENT:Lerp(CONFIG.COLORS.WAIT_BG_MID, themeMoodWeight)
	bgGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, bgDeep),
		ColorSequenceKeypoint.new(0.45, bgMid),
		ColorSequenceKeypoint.new(0.8, bgAcc),
		ColorSequenceKeypoint.new(1, bgDeep),
	})

	local heartCenterX = w * 0.5 + px * 0.25
	local heartCenterY = h * (w < 540 and 0.30 or 0.335) + py * 0.25

	updateVolumetricGlow(pinkGlow, w * (0.14 + math.sin(now * 0.14) * 0.09) + px, h * 0.32 + py, unit * 1.65, 0.38 + brightness + audioEnergy * 0.18, themeMoodWeight)
	updateVolumetricGlow(purpleGlow, w * (0.86 + math.cos(now * 0.12) * 0.09) - px, h * 0.52 - py, unit * 1.70, 0.38 + brightness * 0.9, themeMoodWeight)
	updateVolumetricGlow(heartGlow, heartCenterX, heartCenterY, unit * (0.78 + audioEnergy * 0.12), brightness * 1.55, themeMoodWeight)
	updateVolumetricGlow(bottomGlow, w * 0.5, h * 1.04, unit * 1.50, 0.35 + brightness * 0.5, themeMoodWeight)

	-- 4. Фоновые плавающие звёзды и сердечки (параллакс глубины)
	local ambientFade = smoothStep(0, 1.6, t)
	local ambientSpeedScale = lerp(1, 0.42, themeMoodWeight)
	for _, p in ipairs(ambientParticles) do
		local x = p.X + math.sin(now * 0.5 + p.Phase) * p.Drift
		local y = (p.Y - now * p.Speed * ambientSpeedScale) % 1.2 - 0.1
		local pulse = 0.65 + math.sin(now * 1.6 + p.Phase) * 0.35
		local sz = p.Size * math.clamp(unit / 650, 0.62, 1.5)

		p.Label.Position = UDim2.fromOffset(x * w + px * p.Depth, y * h + py * p.Depth)
		p.Label.Size = UDim2.fromOffset(sz, sz)
		p.Label.Rotation = math.sin(now * 0.5 + p.Phase) * 35
		p.Label.TextColor3 = p.ColorWarm:Lerp(p.ColorWait, themeMoodWeight)
		p.Label.TextTransparency = 1 - clamp01(p.Alpha * pulse * ambientFade * (0.68 + brightness * 0.4))
	end

	-- 5. Объёмное сердце из 220 частиц + векторный силуэт + 15 звёздочек-бликов
	local targetHeartAlpha = smoothStep(CONFIG.TIMELINE.HEART_FORM_AT - 0.2, CONFIG.TIMELINE.HEART_FORM_AT + 0.85, t)
	if currentPhase == "FINALE_WAIT" then
		targetHeartAlpha *= 0.40
	end
	heartAlpha = smoothDamp(heartAlpha, targetHeartAlpha, 5, dt)

	local targetHeartSz = (currentPhase == "FINALE_YES") and CONFIG.HEART_SIZE_FINALE or CONFIG.HEART_SIZE_NORMAL
	if t >= CONFIG.TIMELINE.PAUSE_BUILDUP_AT and t < CONFIG.TIMELINE.CONFESSION_AT then
		targetHeartSz = CONFIG.HEART_SIZE_NORMAL * 0.88
	end
	heartScale = smoothDamp(heartScale, targetHeartSz, 3.8, dt)

	local heartbeat = 1 + math.max(0, math.sin(now * TAU * 0.95)) ^ 4 * 0.06 + audioEnergy * 0.08
	local radius = unit * heartScale * heartbeat

	-- Мягкий внутренний силуэт сердца внутри частиц
	heroHeartAlpha = smoothDamp(heroHeartAlpha, targetHeartAlpha * 0.34, 4.2, dt)
	heroHeart.Position = UDim2.fromOffset(heartCenterX, heartCenterY)
	local heroPx = math.round(radius * 1.38)
	heroHeart.Size = UDim2.fromOffset(heroPx, heroPx)
	heroHeart.GroupColor3 = CONFIG.COLORS.NEBULA_PINK:Lerp(CONFIG.COLORS.WAIT_NEBULA_A, themeMoodWeight)
	heroHeart.GroupTransparency = 1 - clamp01(heroHeartAlpha)

	for _, p in ipairs(heartParticles) do
		local form = easeOutQuart((t - CONFIG.TIMELINE.HEART_FORM_AT - p.Delay) / 1.95)
		local orbit = math.sin(now * 2.2 + p.Phase) * unit * 0.0032
		local x = lerp(p.StartX * unit, p.X * radius, form) + orbit
		local y = lerp(p.StartY * unit, p.Y * radius, form) + orbit * 0.6
		local twinkle = 0.8 + math.sin(now * 3.0 + p.Phase) * 0.2
		local a = p.Alpha * heartAlpha * twinkle
		local sz = p.Size * math.clamp(unit / 620, 0.65, 1.65) * (1 + audioEnergy * 0.32)

		p.Node.Visible = a > 0.006
		p.Node.Position = UDim2.fromOffset(heartCenterX + x, heartCenterY + y)
		p.Node.Size = UDim2.fromOffset(sz, sz)
		p.Node.BackgroundColor3 = p.ColorWarm:Lerp(p.ColorWait, themeMoodWeight)
		p.Node.BackgroundTransparency = 1 - clamp01(a)
	end

	for _, hl in ipairs(heartHighlights) do
		local a = heartAlpha * smoothStep(CONFIG.TIMELINE.HEART_FORM_AT + 1.0, CONFIG.TIMELINE.HEART_FORM_AT + 2.4, t)
			* (0.2 + 0.8 * math.max(0, math.sin(now * 2.1 + hl.Phase)))
		hl.Label.Position = UDim2.fromOffset(heartCenterX + hl.X * radius, heartCenterY + hl.Y * radius)
		hl.Label.Size = UDim2.fromOffset(hl.Size, hl.Size)
		hl.Label.Rotation = now * 28
		hl.Label.TextTransparency = 1 - clamp01(a)
	end

	-- 6. Разлетающиеся глифы (♥, ✦, ✧)
	for _, p in ipairs(burstGlyphPool) do
		if p.Active then
			p.Life += dt
			if p.Life >= p.MaxLife then
				p.Active = false
				p.Label.Visible = false
			else
				local prog = p.Life / p.MaxLife
				local drag = math.exp(-0.7 * dt)
				p.VX *= drag
				p.VY = p.VY * drag + 0.22 * dt
				p.X += p.VX * dt
				p.Y += p.VY * dt
				p.Rot += p.Spin * dt
				local sz = p.Size * math.clamp(unit / 650, 0.65, 1.55) * (1 - prog * 0.35)
				p.Label.Position = UDim2.fromOffset(heartCenterX + p.X * unit, heartCenterY + p.Y * unit)
				p.Label.Size = UDim2.fromOffset(sz, sz)
				p.Label.Rotation = p.Rot
				p.Label.TextTransparency = smoothStep(0.38, 1, prog)
			end
		end
	end

	-- 7. Плавающие векторные сердца
	for _, fh in ipairs(floatingHeartPool) do
		if fh.Active then
			fh.Age += dt
			if fh.Age >= fh.Life then
				fh.Active = false
				fh.Group.Visible = false
			else
				local drag = math.exp(-fh.Drag * dt)
				fh.VX *= drag
				fh.VY = fh.VY * drag + fh.Gravity * dt
				fh.X += fh.VX * dt + math.sin(fh.Age * fh.SwayFreq + fh.Phase) * fh.SwayAmp * dt
				fh.Y += fh.VY * dt
				fh.Rot += fh.RotSpeed * dt

				local lifeNorm = fh.Age / fh.Life
				local fadeIn = clamp01(lifeNorm / 0.14)
				local fadeOut = clamp01((1 - lifeNorm) / 0.30)
				fh.Group.GroupTransparency = 1 - (fadeIn * fadeOut * 0.88)
				fh.Group.Position = UDim2.fromScale(fh.X, fh.Y)
				fh.Group.Rotation = fh.Rot
			end
		end
	end

	-- 8. 3D-переворачивающееся конфетти
	for _, c in ipairs(confettiPool) do
		if c.Active then
			c.Age += dt
			if c.Age >= c.Life or c.Y > 1.12 then
				c.Active = false
				c.Node.Visible = false
			else
				local drag = math.exp(-c.Drag * dt)
				c.VX *= drag
				c.VY = c.VY * drag + c.Gravity * dt
				c.X += c.VX * dt + math.sin(c.Age * 5.5 + c.FlipPhase) * 0.08 * dt
				c.Y += c.VY * dt
				c.Rot += c.RotSpeed * dt
				c.FlipPhase += c.FlipSpeed * dt

				local fadeOut = clamp01((1 - c.Age / c.Life) / 0.25)
				local flipScale = 0.22 + 0.78 * math.abs(math.cos(c.FlipPhase))
				c.Node.Position = UDim2.fromScale(c.X, c.Y)
				c.Node.Rotation = c.Rot
				c.Node.Size = UDim2.fromOffset(c.BaseW, math.max(2, math.round(c.BaseH * flipScale)))
				c.Node.BackgroundTransparency = 1 - fadeOut
			end
		end
	end

	-- 9. Световые волны-кольца
	for _, ring in ipairs(lightRings) do
		local ringAge = now - lastBurstTime - ring.Delay
		if ringAge >= 0 and ringAge < 1.45 then
			local prog = ringAge / 1.45
			local sz = unit * (0.1 + easeOutQuart(prog) * 1.65)
			ring.Frame.Visible = true
			ring.Frame.Position = UDim2.fromOffset(heartCenterX, heartCenterY)
			ring.Frame.Size = UDim2.fromOffset(sz, sz)
			ring.Stroke.Transparency = 0.20 + prog * 0.80
			ring.Stroke.Thickness = 2.6 - prog * 1.9
		else
			ring.Frame.Visible = false
		end
	end

	-- 10. Пружины текста, кнопок и прогресс-бар
	if progressTrack.Visible then
		progressFill.Size = UDim2.fromScale(clamp01(t / CONFIG.TIMELINE.CHOICE_AT), 1)
	end
	chapterLabel.TextTransparency = 0.40 + math.sin(now * 0.65) * 0.08

	if confessionGroup.Visible then
		local posY = stepSpring(confessionPosYSpring, dt)
		confessionGroup.Position = UDim2.fromScale(0.5, posY)
		confessionMainUI.Grad.Rotation = 18 + math.sin(now * 0.85) * 22
		confessionSubUI.Grad.Offset = Vector2.new(math.cos(now * 1.3) * 0.35, 0)
	end

	if finaleGroup.Visible then
		finaleBigUI.Grad.Rotation = 15 + math.sin(now * 0.75) * 32
		finaleSubUI.Grad.Offset = Vector2.new(math.cos(now * 1.5) * 0.35, 0)
		if currentPhase == "FINALE_WAIT" then
			finaleBigUI.Holder.Position = UDim2.fromScale(0.5, 0.45 + math.sin(now * 1.8) * 0.025)
		elseif currentPhase == "FINALE_YES" then
			finaleBigUI.Scale.Scale = smoothDamp(finaleBigUI.Scale.Scale, 0.86 + audioEnergy * 0.065, 10, dt)
		end
	end

	for _, b in ipairs(interactiveButtons) do
		local s = stepSpring(b.ScaleSpring, dt)
		local r = stepSpring(b.RotSpring, dt)
		local idlePulse = (b == yesBtnObj and not b.Hovered and currentPhase == "CHOICE_READY") and (audioEnergy * 0.032) or 0
		b.ScaleObj.Scale = s + idlePulse
		b.Button.Rotation = r
		b.StrokeGradient.Rotation = (now * 58) % 360
	end

	-- Затухание вспышки
	flashPower *= math.exp(-6.2 * dt)
	flashOverlay.BackgroundTransparency = 1 - clamp01(flashPower)
end

trackConnection(RunService.RenderStepped:Connect(function(dt)
	local ok, err = xpcall(function()
		renderFrame(dt)
	end, debug.traceback)
	if not ok then
		warn("[RomanticMemeCinematic] Ошибка рендера:\n" .. tostring(err))
		cleanupAndRestore()
	end
end))

-- ============================================================================
-- Запуск
-- ============================================================================
updateResponsiveLayout()
if workspace.CurrentCamera then
	trackConnection(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateResponsiveLayout))
end
trackConnection(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
	if workspace.CurrentCamera then
		updateResponsiveLayout()
	end
end))

loadMusicWithFallbacks(true)
startTimeline(false)
