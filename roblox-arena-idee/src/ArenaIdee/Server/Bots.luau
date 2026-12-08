--[[
	BOTS: avversari finti per giocare da soli o in pochi (Config.Bots, Config.BotsFillTo).

	Un bot e' una tabella che fa le veci di un Player (Name, DisplayName, UserId negativo, isBot)
	con un vero personaggio Roblox (Humanoid). Usa ESATTAMENTE le stesse strade dei giocatori:
	Ideas.submit (scrive una parola), Ideas.use (arma o pugno), Finisher.try (mossa finale).
	Quando entrano giocatori veri i bot escono, fino a Config.BotsFillTo combattenti in tutto.
]]

local Players = game:GetService("Players")

local Bots = {}
local G
local bots = {} -- lista di { key, ps, nextIdea, nextThink, strafe }
local folder
local counter = 0
local syncing = false

-- parole che i bot scrivono (in inglese, come i giocatori): cose che si vedono bene
local WORDS = {
	"dragon", "fire frog", "vending machine", "shark", "house", "tank", "bomb", "giant sword", "cannon",
	"robot", "dinosaur", "ice dragon", "volcano", "meteor", "lightning", "tornado", "ghost", "wolf",
	"golden sword", "laser gun", "bow", "hammer", "knight", "car", "rocket", "pirate ship", "bear",
	"bees", "three frogs", "fire sword", "electric eel", "snowman", "cactus", "piano", "giant chicken",
	"magnet", "black hole", "ice wall", "trampoline", "spikes", "boxing glove", "flamethrower",
	"angry cat", "evil clown", "mummy", "zombie", "witch", "wizard", "ninja", "samurai", "gorilla",
}

local function pick(list)
	return list[math.random(1, #list)]
end

local function botWord()
	if math.random() < 0.25 then
		local items = G.Archivio.Items
		local e = items[math.random(1, #items)]
		return string.lower(e.name)
	end
	return pick(WORDS)
end

---------------------------------------------------------------------
-- personaggio
---------------------------------------------------------------------
local function simpleRig(name, color)
	local m = Instance.new("Model")
	m.Name = name
	local function p(n, size, off)
		local x = Instance.new("Part")
		x.Name = n
		x.Size = size
		x.Color = color
		x.TopSurface = Enum.SurfaceType.Smooth
		x.BottomSurface = Enum.SurfaceType.Smooth
		x.CFrame = CFrame.new(off)
		x.Parent = m
		return x
	end
	local root = p("HumanoidRootPart", Vector3.new(2, 2, 1), Vector3.new(0, 3, 0))
	root.Transparency = 1
	local torso = p("UpperTorso", Vector3.new(2, 2, 1), Vector3.new(0, 3, 0))
	local head = p("Head", Vector3.new(1.2, 1.2, 1.2), Vector3.new(0, 4.6, 0))
	head.Color = Color3.fromRGB(255, 220, 180)
	local hand = p("RightHand", Vector3.new(0.6, 0.6, 0.6), Vector3.new(1.4, 2.2, 0))
	for _, part in ipairs({ torso, head, hand }) do
		local w = Instance.new("WeldConstraint")
		w.Part0 = root
		w.Part1 = part
		w.Parent = part
	end
	local hum = Instance.new("Humanoid")
	hum.RigType = Enum.HumanoidRigType.R15
	hum.HipHeight = 2
	hum.Parent = m
	m.PrimaryPart = root
	return m
end

local function makeCharacter(b)
	local ps = b.ps
	local char
	local ok = pcall(function()
		local desc = Instance.new("HumanoidDescription")
		local c = ps.color
		desc.HeadColor = Color3.fromRGB(255, 214, 170)
		desc.LeftArmColor = desc.HeadColor
		desc.RightArmColor = desc.HeadColor
		desc.TorsoColor = c
		desc.LeftLegColor = c:Lerp(Color3.new(0, 0, 0), 0.35)
		desc.RightLegColor = desc.LeftLegColor
		local okA, res = pcall(function()
			return Players:CreateHumanoidModelFromDescriptionAsync(desc, Enum.HumanoidRigType.R15)
		end)
		if okA and res then
			char = res
		else
			char = Players:CreateHumanoidModelFromDescription(desc, Enum.HumanoidRigType.R15)
		end
	end)
	if not ok or not char then
		char = simpleRig(ps.name, ps.color)
	end
	char.Name = ps.name
	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.DisplayName = ps.name
		hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.Viewer
		hum.NameDisplayDistance = 120
		hum.HealthDisplayDistance = 120
	end
	local spawnAt = G.Map.lobbySpawn + Vector3.new(math.random(-8, 8), 0, math.random(-4, 4))
	char:PivotTo(spawnAt)
	char.Parent = folder
	b.char = char
	G.Ideas.attachCharacter(ps, char)
	if hum then
		hum.Died:Connect(function()
			G.after(G.Config.RespawnTime, function()
				if b.removed then
					return
				end
				if b.char == char then
					char:Destroy()
					makeCharacter(b)
				end
			end, "rinascita bot")
		end)
	end
end

---------------------------------------------------------------------
-- entrare / uscire
---------------------------------------------------------------------
function Bots.add()
	counter = counter + 1
	local used = {}
	for i = 1, #bots do
		used[bots[i].ps.name] = true
	end
	local name = nil
	for _, n in ipairs(G.Config.BotNames) do
		if not used[n] then
			name = n
			break
		end
	end
	name = name or ("Bot" .. counter)
	local key = { Name = name, DisplayName = name, UserId = -counter, isBot = true }
	local ps = G.Ideas.addFighter(key, name, true)
	local b = { key = key, ps = ps, nextIdea = G.now() + math.random(2, 5), nextThink = 0, strafe = 1, nextJump = 0 }
	bots[#bots + 1] = b
	makeCharacter(b)
	return b
end

function Bots.remove(b)
	b.removed = true
	G.Ideas.removeFighter(b.key)
	if b.char then
		b.char:Destroy()
	end
	for i = #bots, 1, -1 do
		if bots[i] == b then
			table.remove(bots, i)
		end
	end
end

function Bots.sync()
	if syncing then
		return
	end
	syncing = true
	local real = #Players:GetPlayers()
	local want = 0
	if G.Config.Bots then
		want = math.max(0, G.Config.BotsFillTo - real)
	end
	while #bots < want do
		Bots.add()
	end
	while #bots > want do
		Bots.remove(bots[#bots])
	end
	syncing = false
end

---------------------------------------------------------------------
-- cervello
---------------------------------------------------------------------
local function nearestEnemy(u)
	local best, bestScore = nil, math.huge
	local my = u.root.Position
	for i = 1, #G.units do
		local o = G.units[i]
		if o.alive and o.isFighter and o.team ~= u.team and not o.invisible and not o.invulnerable then
			local d = (G.pos(o) - my).Magnitude
			local hp, max = G.getHp(o)
			local score = d * (0.6 + 0.4 * hp / math.max(1, max))
			if score < bestScore then
				best, bestScore = o, score
			end
		end
	end
	return best
end

local function think(b)
	local ps = b.ps
	local u = ps.unit
	if not u or not u.alive or not u.hum then
		return
	end
	local hum = u.hum
	local root = u.root
	local t = G.now()
	local phase = G.Round and G.Round.phase or "round"
	if phase ~= "round" then
		-- in lobby gironzola
		if phase == "lobby" and math.random() < 0.1 then
			hum:MoveTo(G.Map.lobbySpawn.Position + Vector3.new(math.random(-14, 14), 0, math.random(-10, 10)))
		end
		return
	end
	local map = G.Map
	local my = root.Position
	local flatC = Vector3.new(my.X - map.center.X, 0, my.Z - map.center.Z)
	local target = nearestEnemy(u)
	local goal
	if target then
		local tp = G.pos(target)
		ps.aim = { pos = tp + Vector3.new(0, 1, 0) }
		local d = (tp - my).Magnitude
		local w = ps.weapon
		local ranged = w and (w.item.kind == "shoot" or w.item.kind == "beam")
		local want = ranged and 24 or 3.5
		local away = Vector3.new(my.X - tp.X, 0, my.Z - tp.Z)
		if away.Magnitude < 0.1 then
			away = Vector3.new(1, 0, 0)
		end
		local side = Vector3.new(-away.Z, 0, away.X).Unit * b.strafe
		if d > want + 4 then
			goal = tp + away.Unit * want + side * 4
		elseif d < want - 4 then
			goal = my + away.Unit * 8 + side * 4
		else
			goal = my + side * 6
		end
		if math.random() < 0.08 then
			b.strafe = -b.strafe
		end
		-- attacco
		if w then
			local reach = ranged and 55 or (5 + (ps.heldHeight or 2))
			if d < reach then
				G.Ideas.use(b.key, ps.aim.pos)
			end
		elseif d < G.Config.PunchReach + 1.5 then
			G.Ideas.use(b.key, ps.aim.pos)
		end
		-- mossa finale
		if G.Finisher and (ps.charge or 0) >= 100 and not ps.finisherUsed then
			G.Finisher.try(ps)
		end
		-- girato verso il bersaglio quando e' vicino
		if d < 14 then
			local look = Vector3.new(tp.X, my.Y, tp.Z)
			if (look - my).Magnitude > 0.5 then
				root.CFrame = CFrame.lookAt(my, look)
			end
		end
	else
		goal = map.center + Vector3.new(math.random(-30, 30), 0, math.random(-30, 30))
	end
	-- mai verso il bordo
	if goal then
		local gflat = Vector3.new(goal.X - map.center.X, 0, goal.Z - map.center.Z)
		if gflat.Magnitude > map.radius - 10 then
			goal = map.center + gflat.Unit * (map.radius - 14)
		end
		if flatC.Magnitude > map.radius - 8 then
			goal = map.center
		end
		hum:MoveTo(goal)
	end
	if t >= b.nextJump then
		b.nextJump = t + math.random(3, 8)
		hum.Jump = true
	end
	-- un'idea ogni tanto (quando ha abbastanza Ispirazione)
	if t >= b.nextIdea and (ps.inspiration or 0) >= 45 then
		local r = G.Config.BotIdeaEvery
		b.nextIdea = t + r[1] + math.random() * (r[2] - r[1])
		if target then
			local tp = G.pos(target)
			local look = Vector3.new(tp.X, my.Y, tp.Z)
			if (look - my).Magnitude > 0.5 then
				root.CFrame = CFrame.lookAt(my, look)
			end
		end
		G.Ideas.submit(b.key, botWord())
	end
end

local function step(dt)
	local t = G.now()
	for i = 1, #bots do
		local b = bots[i]
		if b and t >= b.nextThink then
			b.nextThink = t + 0.2 + math.random() * 0.1
			local ok, err = pcall(think, b)
			if not ok then
				G.report("bot " .. b.ps.name, err)
			end
		end
	end
end

function Bots.list()
	return bots
end

function Bots.init(g)
	G = g
	G.Bots = Bots
	folder = Instance.new("Folder")
	folder.Name = "Bots"
	folder.Parent = G.World
	G.onFightersChanged = function()
		G.after(0.1, Bots.sync, "bot sync")
	end
	Bots.sync()
	G.step(step, "bot")
end

return Bots
