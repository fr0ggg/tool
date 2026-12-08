--[[
	ONBOARDING (prima volta: profilo seenTutorial = false). Tutto in inglese.
	  1. la casella e' gia' attiva, testo d'esempio che cambia ("type anything... try: fire frog")
	  2. la prima parola funziona SEMPRE (gratis, anche in lobby): "NEW IDEA! +50"
	  3. un Training Dummy a 15 studs, una linea guida: "Your idea fights for you!"
	  4. "Now try TWO words!": la seconda idea fa sempre una combo ("First Combo!")
	  5. l'Index si apre 3 s con 3/10 voci Starter gia' trovate; poi "JOIN ARENA" (portale in lobby)
	Rookie (primi 3 turni: +30% vita, chi ti elimina prende meta' punti) e' in Progress/Round.
]]

local Tutorial = {}
local G

local STARTER_PREFILL = { "cane", "spada", "mela" }
local DUMMY_ENTRY = "spaventapasseri"

local function now()
	return G.now()
end

local function eventTo(ps, name, data)
	if G.isRealPlayer(ps.player) and G.Remotes.Event then
		G.Remotes.Event:FireClient(ps.player, name, data)
	end
end

function Tutorial.active(ps)
	return ps and ps.tutorial ~= nil and not ps.tutorial.done
end

local function spawnDummy(ps)
	local u = ps.unit
	if not u or not u.alive then
		return nil
	end
	local entry = G.Archivio.ById[DUMMY_ENTRY]
	if not entry then
		return nil
	end
	local item = G.Stats.make(entry, {}, 0, "Training Dummy")
	local pos = G.ground(u.root.Position + u.root.CFrame.LookVector * 15)
	local d = G.spawnNpc({ item = item, pos = pos, team = "dummy", hp = 400, speed = 0, dmg = 0, atk = "decoy", still = true, life = 600, quiet = true })
	if d then
		d.isDummy = true
		d.respawnDummy = true
		G.fx("entrance", { style = "sky", pos = pos, c = Color3.fromRGB(255, 220, 120), model = d.model, h = 6, label = "Training Dummy" })
	end
	return d
end

function Tutorial.start(ps)
	if not G.isRealPlayer(ps.player) or not ps.data or ps.data.seenTutorial or ps.tutorial then
		return
	end
	ps.tutorial = { step = 1, at = now() }
	ps.tutorial.dummy = spawnDummy(ps)
	eventTo(ps, "tutorial", { step = 1, text = "Type anything!", sub = "Your words come to life" })
end

local function guide(ps)
	local t = ps.tutorial
	local d = t and t.dummy
	local u = ps.unit
	if d and d.alive and u and u.alive then
		G.fx("line", { from = u.root.Position, to = G.pos(d), c = Color3.fromRGB(255, 230, 120), w = 2 })
	end
end

-- da Ideas.submit, dopo che l'idea e' partita
function Tutorial.onIdea(ps, r)
	local t = ps.tutorial
	if not t or t.done then
		return
	end
	if t.step == 1 then
		t.step = 2
		guide(ps)
		eventTo(ps, "tutorial", { step = 2, text = "Your idea fights for you!", sub = "Now try TWO words!  (fire frog, giant sword...)" })
	elseif t.step == 2 then
		t.step = 3
		local at = now()
		G.after((G.Config.ManifestTime or 1) + 1.4, function()
			Tutorial.forceCombo(ps, at)
		end, "combo tutorial")
	end
end

-- da Ideas.spawn: ricorda le idee del tutorial
function Tutorial.onSpawn(ps, rec)
	local t = ps.tutorial
	if not t or t.done or not rec then
		return
	end
	if not t.firstRec then
		t.firstRec = rec
	else
		t.lastRec = rec
	end
end

-- la seconda idea fa SEMPRE una combo (anche se e' un'arma o un potere)
local function pseudo(ps, pos)
	return { ps = ps, alive = true, pos = pos, units = {} }
end

function Tutorial.forceCombo(ps, at)
	local t = ps.tutorial
	local u = ps.unit
	if not t or t.done or not u or not u.alive then
		return
	end
	local base = u.root.Position + u.root.CFrame.LookVector * 6
	local a = t.lastRec
	if not a or not a.alive then
		a = pseudo(ps, base)
	end
	local b = t.firstRec
	if not b or not b.alive or b == a then
		b = pseudo(ps, (t.dummy and t.dummy.alive) and G.pos(t.dummy) or (base + u.root.CFrame.LookVector * 6))
	end
	if G.Combos and G.Combos.run then
		local ok, err = pcall(G.Combos.run, { id = "first_combo", name = "First Combo!", s = "burst", p = { r = 12, dmg = 25, knock = 40 }, c = "oro" }, a, b, false)
		if not ok then
			G.report("tutorial", tostring(err))
		end
	end
	G.after(2, function()
		Tutorial.finish(ps)
	end, "fine tutorial")
end

function Tutorial.finish(ps)
	local t = ps.tutorial
	if not t or t.done then
		return
	end
	t.done = true
	if ps.data then
		ps.data.seenTutorial = true
		for _, id in ipairs(STARTER_PREFILL) do
			if not ps.data.index[id] then
				local e = G.Archivio.ById[id]
				ps.data.index[id] = e and e.name or id
				ps.data.count = ps.data.count + 1
			end
		end
	end
	if t.dummy and t.dummy.alive then
		G.dismissNpc(t.dummy)
	end
	eventTo(ps, "tutorial", { step = 4, text = "You're ready!", sub = "Jump into the JOIN ARENA portal", openIndex = 3 })
	if G.Progress then
		G.Progress.request(ps.player, "index")
		G.Progress.save(ps)
	end
end

-- il manichino rinasce se lo distruggi durante il tutorial
local function step()
	for _, ps in pairs(G.players) do
		local t = ps.tutorial
		if not t and G.Config.Tutorial ~= false and ps.data and ps.data.seenTutorial == false and not ps.inRound and ps.unit and ps.unit.alive and G.isRealPlayer(ps.player) then
			if (ps.data.count or 0) > 5 or (ps.data.rounds or 0) > 0 then
				ps.data.seenTutorial = true -- giocatore gia' esperto (profilo vecchio)
			else
				Tutorial.start(ps)
				t = ps.tutorial
			end
		end
		if t and not t.done then
			if (not t.dummy or not t.dummy.alive) and now() - (t.dummyAt or 0) > 2 then
				t.dummyAt = now()
				t.dummy = spawnDummy(ps)
			end
			if t.step == 2 and now() - (t.guideAt or 0) > 1.5 then
				t.guideAt = now()
				guide(ps)
			end
			-- chi non fa niente per un po' passa avanti comunque
			if now() - t.at > 120 then
				Tutorial.finish(ps)
			end
		end
	end
end

-- portale JOIN ARENA in lobby: entri subito nel turno in corso
function Tutorial.join(ps)
	if not ps or ps.inRound or not ps.unit or not ps.unit.alive then
		return false
	end
	if Tutorial.active(ps) then
		Tutorial.finish(ps)
	end
	local phase = G.Round and G.Round.phase
	if phase == "round" or phase == "countdown" then
		G.Round.placeFighter(ps)
		ps.unit.invulnerable = false
		eventTo(ps, "announce", { text = "FIGHT!", sub = "You joined the round", style = "ready" })
		return true
	end
	if G.isRealPlayer(ps.player) then
		G.Remotes.Notify:FireClient(ps.player, "The next round starts soon!")
	end
	return false
end

local function buildPortal()
	if not G.Map or not G.Map.lobbySpawn then
		return
	end
	local pos = G.Map.lobbySpawn.Position + Vector3.new(14, 2, 0)
	local p = Instance.new("Part")
	p.Name = "JoinArenaPortal"
	p.Anchored = true
	p.CanCollide = false
	p.Size = Vector3.new(1, 9, 7)
	p.Shape = Enum.PartType.Block
	p.Material = Enum.Material.Neon
	p.Color = Color3.fromRGB(120, 200, 255)
	p.Transparency = 0.35
	p.CFrame = CFrame.new(pos + Vector3.new(0, 2.5, 0))
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.new(8, 0, 1.6, 0)
	bb.StudsOffset = Vector3.new(0, 6, 0)
	bb.AlwaysOnTop = true
	bb.LightInfluence = 0
	local tl = Instance.new("TextLabel")
	tl.Size = UDim2.new(1, 0, 1, 0)
	tl.BackgroundTransparency = 1
	tl.Text = "JOIN ARENA"
	tl.Font = Enum.Font.FredokaOne
	tl.TextScaled = true
	tl.TextColor3 = Color3.new(1, 1, 1)
	tl.TextStrokeTransparency = 0.2
	tl.Parent = bb
	bb.Parent = p
	p.Parent = G.World or workspace
	Tutorial.portal = p
	local Players = game:GetService("Players")
	local busy = {}
	p.Touched:Connect(function(hit)
		local char = hit and hit.Parent
		local player = char and Players:GetPlayerFromCharacter(char)
		local ps = player and G.players[player]
		if not ps or busy[ps] then
			return
		end
		busy[ps] = true
		G.after(1, function()
			busy[ps] = nil
		end)
		Tutorial.join(ps)
	end)
end

function Tutorial.init(g)
	G = g
	G.Tutorial = Tutorial
	G.after(0.5, function()
		pcall(buildPortal)
	end, "portale")
	local function loop()
		pcall(step)
		G.after(0.5, loop, "tutorial")
	end
	G.after(1, loop, "tutorial")
end

return Tutorial
