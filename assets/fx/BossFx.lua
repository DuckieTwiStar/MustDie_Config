--!strict
-- BossFx (Агент V, V-011, 15.12.2026): помітність боса в забігу. Лише клієнт, нічого не міняє на сервері.
--   A. Поява: банер «BOSS · <ім'я>» по центру (2.6 с) + рик (Sounds "demon_roar"); стрілка з черепом на краю екрана,
--      поки боса не видно в кадрі.
--   B. У світі (прапорці WORLD_*, можна вимкнути по одному):
--      табличка над головою (ім'я + HP + щит) замість звичайної смужки HP хітбокса;
--      червоне кільце-аура на землі (пульсує, у фазі люті швидше);
--      очі, що світяться, і золота корона на голові моделі.
--   C. HUD: смужку боса (HudRoomClient.BossBar) прикрашає: череп ліворуч, червона рамка, пульс у фазі люті.
-- Дані: хітбокс у workspace.TD_Enemies з атрибутом Boss; State (BossId, BossHp, BossHpMax, BossShield, BossShieldMax, BossPhase).
-- Місце: TowerDefense.Client.BossFx; старт — TowerDefenseClient (список модулів). Бекап змін: ServerStorage._V_Backup_Boss_20261215.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Loc = require(ReplicatedStorage:WaitForChild("Core"):WaitForChild("Client"):WaitForChild("Loc"))
local Quality = require(script.Parent:WaitForChild("Quality"))

local BossFx = {}

-- B: «сумнівні» зміни вигляду, кожну можна вимкнути
local WORLD_PLATE = true
local WORLD_RING = true
local WORLD_CROWN = true

local RED = Color3.fromRGB(230, 40, 50)
local RED_D = Color3.fromRGB(120, 10, 20)
local GOLD = Color3.fromRGB(255, 200, 70)
local EYE = Color3.fromRGB(255, 70, 40)
local WHITE = Color3.new(1, 1, 1)
local HEAVY = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Heavy)
local SKULL = "☠"

type Boss = {
	hitbox: BasePart,
	plate: BillboardGui?,
	fill: Frame?,
	shield: Frame?,
	ring: Part?,
	deco: { Instance },
	decorated: boolean,
}

local State: Instance
local current: Boss? = nil
local fxFolder: Folder
local screen: ScreenGui
local arrow: Frame
local hudDecorated: Frame? = nil

local function corner(parent: Instance, r: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = parent
end

local function stroke(parent: Instance, color: Color3, t: number): UIStroke
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = t
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
	return s
end

local function text(parent: Instance, t: string, font: Font, color: Color3): TextLabel
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Text = t
	l.FontFace = font
	l.TextColor3 = color
	l.TextScaled = true
	l.Parent = parent
	local s = Instance.new("UIStroke")
	s.Thickness = 2
	s.Color = Color3.fromRGB(15, 10, 15)
	s.Parent = l
	return l
end

local function bossName(): string
	local id = State:GetAttribute("BossId")
	local fallback = State:GetAttribute("BossName")
	return Loc.text(`enemy.{if type(id) == "string" then id else ""}.name`, if type(fallback) == "string" then fallback else "")
end

local function num(attr: string): number
	local v = State:GetAttribute(attr)
	return if type(v) == "number" then v else 0
end

local function fury(): boolean
	return State:GetAttribute("BossPhase") == "fury"
end

-- ===================== A: банер появи =====================
local function banner()
	local frame = Instance.new("Frame")
	frame.Name = "BossBanner"
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromScale(0.5, 0.4)
	frame.Size = UDim2.fromOffset(460, 110)
	frame.BackgroundColor3 = Color3.fromRGB(20, 8, 12)
	frame.BackgroundTransparency = 0.15
	corner(frame, 14)
	local st = stroke(frame, RED, 3)
	local grad = Instance.new("UIGradient")
	grad.Color = ColorSequence.new(Color3.fromRGB(120, 20, 30), Color3.fromRGB(30, 8, 14))
	grad.Rotation = 90
	grad.Parent = frame
	local tag = text(frame, `{SKULL}  {Loc.text("room.boss.title", "BOSS")}  {SKULL}`, HEAVY, RED)
	tag.Position = UDim2.fromScale(0.05, 0.06)
	tag.Size = UDim2.fromScale(0.9, 0.34)
	local name = text(frame, bossName():upper(), HEAVY, WHITE)
	name.Position = UDim2.fromScale(0.05, 0.42)
	name.Size = UDim2.fromScale(0.9, 0.5)
	local scale = Instance.new("UIScale")
	scale.Scale = 0.4
	scale.Parent = frame
	frame.Parent = screen
	-- масштаб під екран телефона
	local vp = (workspace.CurrentCamera :: Camera).ViewportSize
	local fit = math.clamp(vp.X / 1100, 0.55, 1.1)
	TweenService:Create(scale, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = fit }):Play()
	task.delay(2.2, function()
		local ti = TweenInfo.new(0.4)
		TweenService:Create(frame, ti, { BackgroundTransparency = 1 }):Play()
		TweenService:Create(st, ti, { Transparency = 1 }):Play()
		for _, l in { tag, name } do
			TweenService:Create(l, ti, { TextTransparency = 1 }):Play()
			local s = l:FindFirstChildOfClass("UIStroke")
			if s then TweenService:Create(s, ti, { Transparency = 1 }):Play() end
		end
		task.delay(0.45, function() frame:Destroy() end)
	end)
	pcall(function()
		local Sounds = require(ReplicatedStorage.TowerDefense.Shared.Sounds :: ModuleScript) :: any
		Sounds.playLocal("demon_roar")
	end)
end

-- ===================== B: табличка, кільце, корона =====================
local function makePlate(b: Boss)
	local hb = b.hitbox
	local old = hb:FindFirstChildOfClass("BillboardGui")
	if old and old.Name ~= "V_BossPlate" then old.Enabled = false end -- звичайна смужка HP хітбокса
	local g = Instance.new("BillboardGui")
	g.Name = "V_BossPlate"
	g.Size = UDim2.fromOffset(230, 54)
	g.StudsOffset = Vector3.new(0, hb.Size.Y / 2 + 3.5, 0)
	g.MaxDistance = 260
	g.LightInfluence = 0
	g.AlwaysOnTop = false
	local name = text(g, `{SKULL} {bossName()}`, HEAVY, GOLD)
	name.Size = UDim2.new(1, 0, 0, 24)
	local back = Instance.new("Frame")
	back.Position = UDim2.fromOffset(10, 28)
	back.Size = UDim2.new(1, -20, 0, 16)
	back.BackgroundColor3 = Color3.fromRGB(25, 15, 20)
	corner(back, 5)
	stroke(back, Color3.fromRGB(15, 8, 10), 2)
	back.Parent = g
	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(1, 1)
	fill.BackgroundColor3 = RED
	corner(fill, 5)
	fill.Parent = back
	local shield = Instance.new("Frame")
	shield.Size = UDim2.new(0, 0, 0, 5)
	shield.Position = UDim2.new(0, 0, 1, -5)
	shield.BackgroundColor3 = Color3.fromRGB(110, 175, 255)
	shield.BorderSizePixel = 0
	shield.ZIndex = 2
	shield.Parent = back
	g.Parent = hb
	b.plate, b.fill, b.shield = g, fill, shield
end

local function makeRing(b: Boss)
	local r = Instance.new("Part")
	r.Name = "V_BossRing"
	r.Shape = Enum.PartType.Cylinder
	local d = math.max(b.hitbox.Size.X, b.hitbox.Size.Z) * 1.5
	r.Size = Vector3.new(0.15, d, d)
	r.Material = Enum.Material.Neon
	r.Color = RED
	r.Transparency = 0.62
	r.Anchored = true
	r.CanCollide = false
	r.CanQuery = false
	r.CanTouch = false
	r.CastShadow = false
	r.Parent = fxFolder
	b.ring = r
end

-- модель боса (EnemyVisuals) — найближча до хітбокса в TD_EnemyVisuals
local function findModel(hb: BasePart): Model?
	local folder = workspace:FindFirstChild("TD_EnemyVisuals")
	if not folder then return nil end
	local best, bestD = nil, 8
	for _, m in folder:GetChildren() do
		if m:IsA("Model") and m.PrimaryPart then
			local dd = (m.PrimaryPart.Position - hb.Position) * Vector3.new(1, 0, 1)
			if dd.Magnitude < bestD then best, bestD = m, dd.Magnitude end
		end
	end
	return best
end

local function weldTo(head: BasePart, p: BasePart, cf: CFrame)
	p.Anchored = false
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Massless = true
	p.CFrame = head.CFrame * cf
	local w = Instance.new("WeldConstraint")
	w.Part0 = head
	w.Part1 = p
	w.Parent = p
	p.Parent = head.Parent
end

local function makeCrown(b: Boss, model: Model)
	local head = model:FindFirstChild("Head", true)
	if not head or not head:IsA("BasePart") then return end
	local h = head :: BasePart
	local s = h.Size
	-- очі
	for _, side in { -1, 1 } do
		local e = Instance.new("Part")
		e.Name = "V_BossEye"
		e.Shape = Enum.PartType.Ball
		e.Material = Enum.Material.Neon
		e.Color = EYE
		e.Size = Vector3.one * (s.X * 0.17)
		weldTo(h, e, CFrame.new(side * s.X * 0.2, s.Y * 0.08, -s.Z * 0.46))
		table.insert(b.deco, e)
	end
	-- корона: обруч і три зубці
	local band = Instance.new("Part")
	band.Name = "V_BossCrown"
	band.Shape = Enum.PartType.Cylinder
	band.Material = Enum.Material.Metal
	band.Color = GOLD
	band.Size = Vector3.new(s.Y * 0.18, s.X * 0.95, s.X * 0.95)
	weldTo(h, band, CFrame.new(0, s.Y * 0.52, 0) * CFrame.Angles(0, 0, math.rad(90)))
	table.insert(b.deco, band)
	for i = -1, 1 do
		local spike = Instance.new("WedgePart")
		spike.Name = "V_BossCrown"
		spike.Material = Enum.Material.Metal
		spike.Color = GOLD
		spike.Size = Vector3.new(s.X * 0.08, s.Y * 0.38, s.X * 0.22)
		weldTo(h, spike, CFrame.new(i * s.X * 0.3, s.Y * 0.75, -s.Z * 0.36) * CFrame.Angles(0, if i == 0 then 0 else -i * 0.35, 0))
		table.insert(b.deco, spike)
	end
end

local function updatePlate(b: Boss)
	if not b.fill then return end
	local hp, hpMax = num("BossHp"), num("BossHpMax")
	TweenService:Create(b.fill, TweenInfo.new(0.2), { Size = UDim2.fromScale(math.clamp(hp / math.max(hpMax, 1), 0, 1), 1) }):Play()
	local sh, shMax = num("BossShield"), num("BossShieldMax")
	if b.shield then b.shield.Size = UDim2.new(if shMax > 0 then math.clamp(sh / shMax, 0, 1) else 0, 0, 0, 5) end
end

local function clear()
	local b = current
	current = nil
	if not b then return end
	if b.plate then b.plate:Destroy() end
	if b.ring then b.ring:Destroy() end
	for _, d in b.deco do d:Destroy() end
	arrow.Visible = false
end

local function attach(hb: BasePart)
	if current and current.hitbox == hb then return end
	clear()
	local b: Boss = { hitbox = hb, deco = {}, decorated = false }
	current = b
	if WORLD_PLATE then makePlate(b) end
	if WORLD_RING and not Quality.isLow() then makeRing(b) end
	updatePlate(b)
	hb.AncestryChanged:Connect(function()
		if not hb:IsDescendantOf(workspace) and current == b then clear() end
	end)
	hb:GetAttributeChangedSignal("EndReason"):Connect(function()
		if current == b then
			if b.ring then b.ring:Destroy(); b.ring = nil end
			if b.plate then b.plate.Enabled = false end
		end
	end)
end

-- ===================== C: смужка в HUD =====================
local function decorateHud()
	local pg = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if not pg then return end
	local bar = pg:FindFirstChild("BossBar", true)
	if not bar or not bar:IsA("Frame") or bar == hudDecorated then return end
	hudDecorated = bar
	stroke(bar, RED, 2).Name = "V_BossStroke"
	local skull = Instance.new("Frame")
	skull.Name = "V_BossSkull"
	skull.AnchorPoint = Vector2.new(1, 0.5)
	skull.Position = UDim2.new(0, 6, 0.5, 0)
	skull.Size = UDim2.fromOffset(36, 36)
	skull.BackgroundColor3 = RED_D
	skull.ZIndex = 5
	corner(skull, 18)
	stroke(skull, RED, 2)
	local glyph = text(skull, SKULL, HEAVY, WHITE)
	glyph.Size = UDim2.fromScale(0.8, 0.8)
	glyph.Position = UDim2.fromScale(0.1, 0.08)
	glyph.ZIndex = 6
	skull.Parent = bar
end

-- ===================== стрілка до боса за краєм екрана =====================
local function makeArrow()
	arrow = Instance.new("Frame")
	arrow.Name = "BossArrow"
	arrow.AnchorPoint = Vector2.new(0.5, 0.5)
	arrow.Size = UDim2.fromOffset(46, 46)
	arrow.BackgroundColor3 = RED_D
	arrow.Visible = false
	corner(arrow, 23)
	stroke(arrow, RED, 3)
	local g = text(arrow, SKULL, HEAVY, WHITE)
	g.Size = UDim2.fromScale(0.75, 0.75)
	g.Position = UDim2.fromScale(0.125, 0.1)
	local tip = Instance.new("TextLabel")
	tip.Name = "Tip"
	tip.BackgroundTransparency = 1
	tip.AnchorPoint = Vector2.new(0.5, 0.5)
	tip.Size = UDim2.fromOffset(20, 20)
	tip.Text = "▲"
	tip.TextColor3 = RED
	tip.TextScaled = true
	tip.FontFace = HEAVY
	tip.Parent = arrow
	arrow.Parent = screen
end

local function step(_dt: number)
	local b = current
	if not b or not b.hitbox.Parent then return end
	local hb = b.hitbox
	local t = os.clock()
	local f = fury()
	-- корона й очі, коли модель уже є
	if WORLD_CROWN and not b.decorated then
		local m = findModel(hb)
		if m then
			b.decorated = true
			makeCrown(b, m)
		end
	end
	if b.ring then
		local pulse = 1 + 0.08 * math.sin(t * (if f then 9 else 4))
		local d = math.max(hb.Size.X, hb.Size.Z) * 1.5 * pulse
		b.ring.Size = Vector3.new(0.15, d, d)
		b.ring.CFrame = CFrame.new(hb.Position - Vector3.new(0, hb.Size.Y / 2 - 0.12, 0)) * CFrame.Angles(0, 0, math.rad(90))
		b.ring.Transparency = if f then 0.4 + 0.2 * math.sin(t * 9) else 0.62
	end
	-- пульс смужки в HUD у фазі люті
	if hudDecorated then
		local s = hudDecorated:FindFirstChild("V_BossStroke") :: UIStroke?
		if s then s.Thickness = if f then 2 + 1.5 * (0.5 + 0.5 * math.sin(t * 9)) else 2 end
	end
	-- стрілка за краєм екрана
	local cam = workspace.CurrentCamera
	if cam and arrow then
		local vp = cam.ViewportSize
		local p, onScreen = cam:WorldToViewportPoint(hb.Position)
		local inside = onScreen and p.X > 0 and p.X < vp.X and p.Y > 0 and p.Y < vp.Y
		arrow.Visible = not inside and hb:GetAttribute("EndReason") == nil
		if arrow.Visible then
			local c = vp / 2
			local dir = Vector2.new(p.X, p.Y) - c
			if p.Z < 0 then dir = -dir end
			if dir.Magnitude < 1 then dir = Vector2.new(0, -1) end
			local margin = 46
			local k = math.min((c.X - margin) / math.max(math.abs(dir.X), 1e-3), (c.Y - margin) / math.max(math.abs(dir.Y), 1e-3))
			local pos = c + dir * k
			arrow.Position = UDim2.fromOffset(pos.X, pos.Y)
			local tip = arrow:FindFirstChild("Tip") :: TextLabel?
			if tip then
				local u = dir.Unit
				tip.Position = UDim2.new(0.5, u.X * 34, 0.5, u.Y * 34)
				tip.Rotation = math.deg(math.atan2(u.X, -u.Y))
			end
		end
	end
end

function BossFx.start()
	State = ReplicatedStorage:WaitForChild("TowerDefense"):WaitForChild("State")
	fxFolder = Instance.new("Folder")
	fxFolder.Name = "V_BossFx"
	fxFolder.Parent = workspace
	screen = Instance.new("ScreenGui")
	screen.Name = "BossFxGui"
	screen.ResetOnSpawn = false
	screen.IgnoreGuiInset = true
	screen.DisplayOrder = 6
	screen.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	makeArrow()

	local lastId = ""
	local function onBossId()
		local id = State:GetAttribute("BossId")
		local idStr = if type(id) == "string" then id else ""
		if idStr ~= "" and idStr ~= lastId then
			banner()
			decorateHud()
		end
		lastId = idStr
	end
	State:GetAttributeChangedSignal("BossId"):Connect(onBossId)
	for _, a in { "BossHp", "BossHpMax", "BossShield", "BossShieldMax" } do
		State:GetAttributeChangedSignal(a):Connect(function()
			if current then updatePlate(current) end
		end)
	end

	task.spawn(function()
		local enemies = workspace:WaitForChild("TD_Enemies")
		local function check(child: Instance)
			if child:IsA("BasePart") and child:GetAttribute("Boss") == true then attach(child) end
		end
		enemies.ChildAdded:Connect(function(child: Instance)
			check(child)
			if child:GetAttribute("Boss") == nil then
				child:GetAttributeChangedSignal("Boss"):Once(function() check(child) end)
			end
		end)
		for _, c in enemies:GetChildren() do check(c) end
	end)
	RunService.RenderStepped:Connect(step)
end

-- для перевірки в Studio без забігу
;(BossFx :: any)._attach = attach
;(BossFx :: any)._banner = banner
;(BossFx :: any)._decorateHud = decorateHud
;(BossFx :: any)._state = function(s: Instance) State = s end

return BossFx
