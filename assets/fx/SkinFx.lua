--!strict
-- SkinFx (Агент V, V-004, 10.12.2026): клієнтські ефекти косметики поверх ефектів зброї в PlayerController.
--   fx_trail_gold      «Золотий слід» (VIP): трасери, дробини й сліди снарядів золоті + рідкі райдужні іскри вздовж пострілу.
--   fx_hit_first_blood «Райдужне влучання» (стартовий набір): короткий (≤0.25 с) спалах і кільце райдужних іскор у точці влучання.
-- Усе на FxPool (без Instance.new на постріл), без світла й частинок; на слабких пристроях (Quality.isLow) спрощено.
-- Хто має скін: атрибут гравця Skin_<id> = true (MonetizationService); золотий слід також у будь-кого з атрибутом VIP.
-- Чужі постріли теж малюються, але дешевше й з обмеженням частоти.
-- Місце в пакеті (J): TowerDefense.Client.SkinFx, поруч FxPool і Quality.
local Players = game:GetService("Players")

local FxPool = require(script.Parent:WaitForChild("FxPool"))
local Quality = require(script.Parent:WaitForChild("Quality"))

local SkinFx = {}

SkinFx.TRAIL = "fx_trail_gold"
SkinFx.HIT = "fx_hit_first_blood"

local GOLD = Color3.fromRGB(255, 170, 30)
local GOLD_HOT = Color3.fromRGB(255, 236, 150)
local WHITE = Color3.fromRGB(255, 255, 255)
local RAINBOW: { Color3 } = table.freeze({
	Color3.fromRGB(255, 90, 90), Color3.fromRGB(255, 166, 58), Color3.fromRGB(255, 210, 63),
	Color3.fromRGB(94, 211, 106), Color3.fromRGB(74, 163, 255), Color3.fromRGB(163, 91, 255),
})

-- Ліміти частоти на стрільця (за секунду): свої / чужі
local HIT_RATE_OWN, HIT_RATE_OTHER = 14, 5
local SPARK_RATE_OWN, SPARK_RATE_OTHER = 12, 4

type Bucket = { t: number, n: number }
local buckets: { [string]: Bucket } = {}

local function allow(key: string, perSecond: number): boolean
	local now = os.clock()
	local b = buckets[key]
	if not b or now - b.t >= 1 then
		buckets[key] = { t = now, n = 1 }
		return true
	end
	if b.n >= perSecond then return false end
	b.n += 1
	return true
end

local function dotPart(): Part
	local p = Instance.new("Part")
	p.Name = "SkinDot"
	p.Shape = Enum.PartType.Ball
	p.Size = Vector3.new(1, 1, 1)
	p.Material = Enum.Material.Neon
	p.Color = WHITE
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	return p
end
FxPool.register("skinDot", dotPart)

local function isLocal(shooterId: number): boolean
	local lp = Players.LocalPlayer
	return lp ~= nil and lp.UserId == shooterId
end

-- Чи має стрілець скін (атрибути на гравці; боти й невідомі — ні).
function SkinFx.has(shooterId: number?, skinId: string): boolean
	if not shooterId then return false end
	local player = Players:GetPlayerByUserId(shooterId)
	if not player then return false end
	if player:GetAttribute(`Skin_{skinId}`) == true then return true end
	return skinId == SkinFx.TRAIL and player:GetAttribute("VIP") == true
end

-- Колір трасера / дробини: золото для власника сліду, інакше default.
function SkinFx.tracerColor(shooterId: number?, default: Color3): Color3
	return if SkinFx.has(shooterId, SkinFx.TRAIL) then GOLD else default
end

-- Колір сліду (Trail) снаряда: золото → світле золото.
function SkinFx.trailColor(shooterId: number?, default: ColorSequence): ColorSequence
	if SkinFx.has(shooterId, SkinFx.TRAIL) then
		return ColorSequence.new(GOLD_HOT, GOLD)
	end
	return default
end

-- Райдужні іскри вздовж пострілу (1–2 точки, 0.3 с, повільно вгору). Викликати після малювання трасера/снаряда.
function SkinFx.sparkle(from: Vector3, to: Vector3, shooterId: number?)
	if not shooterId or not SkinFx.has(shooterId, SkinFx.TRAIL) then return end
	if Quality.isLow() then return end
	local own = isLocal(shooterId)
	if not allow(`s{shooterId}`, if own then SPARK_RATE_OWN else SPARK_RATE_OTHER) then return end
	local count = if own then 2 else 1
	for i = 1, count do
		local at = from:Lerp(to, 0.25 + 0.5 * math.random())
		local p = FxPool.acquire("skinDot", CFrame.new(at))
		p.Size = Vector3.new(0.22, 0.22, 0.22)
		p.Color = RAINBOW[math.random(1, #RAINBOW)]
		FxPool.animate(p, 0.3, { to = at + Vector3.new(0, 0.6, 0), size1 = Vector3.new(0.04, 0.04, 0.04), tr1 = 1 })
	end
end

-- «Райдужне влучання». Повертає true, якщо намалювало (тоді звичайний спалах у точці влучання можна не малювати).
function SkinFx.hit(pos: Vector3, shooterId: number?): boolean
	if not shooterId or not SkinFx.has(shooterId, SkinFx.HIT) then return false end
	local own = isLocal(shooterId)
	if not allow(`h{shooterId}`, if own then HIT_RATE_OWN else HIT_RATE_OTHER) then return false end
	local low = Quality.isLow()

	-- біле ядро
	local core = FxPool.acquire("skinDot", CFrame.new(pos))
	core.Size = Vector3.new(0.9, 0.9, 0.9)
	core.Color = WHITE
	FxPool.animate(core, 0.12, { size1 = Vector3.new(0.15, 0.15, 0.15), tr1 = 1 })

	-- кільце райдужних іскор у площині, поверненій до камери
	local cam = workspace.CurrentCamera
	local face = if cam then CFrame.lookAt(pos, cam.CFrame.Position) else CFrame.new(pos)
	local n = if low or not own then 3 else 6
	local spin = math.random() * math.pi * 2
	for i = 1, n do
		local a = spin + (i - 1) * (math.pi * 2 / n)
		local dir = face.RightVector * math.cos(a) + face.UpVector * math.sin(a)
		local p = FxPool.acquire("skinDot", CFrame.new(pos + dir * 0.2))
		p.Size = Vector3.new(0.34, 0.34, 0.34)
		p.Color = RAINBOW[((i - 1) % #RAINBOW) + 1]
		FxPool.animate(p, 0.25, { to = pos + dir * 1.5, size1 = Vector3.new(0.05, 0.05, 0.05), tr1 = 0.6 })
	end
	return true
end

return SkinFx
