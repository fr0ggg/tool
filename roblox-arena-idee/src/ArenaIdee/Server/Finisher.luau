--[[
	FINISHER: la mossa finale (design: DESIGN_PVP.md, punto 3).
	  - si carica con i KO e i danni (ps.charge fino a 100)
	  - bersaglio: il nemico piu' vicino entro Config.FinisherRange con meno del 35% di vita
	  - uccide sempre; tutti e due protetti durante la scena; una volta per turno
	  - la scena e' una delle 11 mosse di Eclipse Blade (ServerStorage.EclipseBladeApi), quella
	    scelta dal giocatore (ps.move, default "Eclipse"); senza Eclipse Blade c'e' una versione
	    semplice (lampo, impact frame, colpo)
	  - a fine turno il vincitore la esegue sul secondo, senza danno, durante i risultati
	Finisher.try(ps) -> true se e' partita
]]

local ServerStorage = game:GetService("ServerStorage")

local Finisher = {}
local G

local DEFAULT_MOVE = "Eclipse"

local function api()
	local a = ServerStorage:FindFirstChild("EclipseBladeApi")
	if a and a:IsA("BindableFunction") then
		return a
	end
	return nil
end

function Finisher.moves()
	local a = api()
	if a then
		local ok, list = pcall(function()
			return a:Invoke("moves")
		end)
		if ok and type(list) == "table" then
			return list
		end
	end
	return { DEFAULT_MOVE }
end

local function pickTarget(ps)
	local u = ps.unit
	local cfg = G.Config
	local best, bestD = nil, math.huge
	local list = G.targets(u.team, u.root.Position, cfg.FinisherRange or 40)
	for i = 1, #list do
		local o = list[i].u
		if o.isFighter and o.alive and not o.invulnerable and not o.inScene and o.hum then
			local f = o.hum.Health / math.max(1, o.hum.MaxHealth)
			if f <= (cfg.FinisherHpThreshold or 0.35) and list[i].d < bestD then
				best, bestD = o, list[i].d
			end
		end
	end
	return best
end

local function psOf(u)
	return u and u.player and G.players[u.player]
end

-- scena: con Eclipse Blade se c'e', se no la versione semplice. Ritorna la durata.
local function playScene(attacker, target, moveId, opts)
	local a = api()
	if a then
		local ok, dur = pcall(function()
			return a:Invoke("start", attacker.model, target.model, moveId, opts)
		end)
		if ok and type(dur) == "number" then
			return dur
		end
		if not ok then
			G.report("finisher (Eclipse Blade)", dur)
		end
	end
	-- versione semplice: avviso, scatto addosso, impact frame
	local tp = G.pos(target)
	G.fx("warn", { pos = G.ground(tp), r = 6, time = 0.8, c = Color3.fromRGB(200, 120, 255) })
	G.after(0.8, function()
		if attacker.alive and attacker.root and target.root then
			local back = (attacker.root.Position - tp)
			local dir = back.Magnitude > 0.1 and back.Unit or Vector3.new(0, 0, 1)
			attacker.root.CFrame = CFrame.lookAt(tp + dir * 3, tp)
		end
		G.fx("impact", { pos = tp, r = 14, c = Color3.fromRGB(200, 120, 255), big = true })
		G.fx("punch", { model = attacker.model, target = target.model, hit = true, pos = tp, final = true, c = Color3.fromRGB(200, 120, 255) })
	end, "finisher semplice")
	return 1.4
end

function Finisher.try(ps)
	local cfg = G.Config
	local u = ps.unit
	if not u or not u.alive or u.inScene then
		return false
	end
	if G.Round and G.Round.phase ~= "round" then
		return false
	end
	if (ps.charge or 0) < 100 then
		return false
	end
	if cfg.FinisherOncePerRound and ps.finisherUsed then
		G.notify(ps.player, "Finisher already used this round", "warn")
		return false
	end
	local t = pickTarget(ps)
	if not t then
		G.notify(ps.player, "No enemy below 35% health nearby", "warn")
		return false
	end
	ps.charge = 0
	ps.finisherUsed = true
	local moveId = ps.move or DEFAULT_MOVE
	if G.Round then
		G.Round.attacked(ps) -- prima: toglie la protezione di respawn, poi la scena mette la sua
	end
	-- tutti e due protetti e fermi; la vittima e' "presa" (niente punti ad altri)
	u.inScene, t.inScene = true, true
	u.invulnerable, t.invulnerable = true, true
	t.lastAttacker = u
	t.damagers = t.damagers or {}
	if G.Round then
		G.Round.event("announce", { text = "FINISHER!", sub = ps.name .. " finishes " .. (psOf(t) and psOf(t).name or "?"), style = "finisher", c = ps.color })
	end
	local dur = playScene(u, t, moveId, { damage = 0, ignoreRange = true })
	G.after(dur, function()
		u.inScene, t.inScene = nil, nil
		u.invulnerable = nil
		t.invulnerable = nil
		if t.alive and t.hum and t.hum.Parent then
			t.lastAttacker = u
			t.killedBy = "Finisher"
			t.hum.Health = 0
		end
	end, "fine finisher")
	if G.Ideas then
		G.Ideas.sendState(ps.player)
	end
	return true
end

-- risultati: il primo la esegue sul secondo (senza danno)
function Finisher.showcase(ranking)
	local a, b = ranking[1], ranking[2]
	if not a or not b or not a.unit or not b.unit or not a.unit.alive or not b.unit.alive then
		return
	end
	if not api() then
		return
	end
	G.after(1.5, function()
		if a.unit and b.unit and a.unit.alive and b.unit.alive and G.Round and G.Round.phase == "results" then
			playScene(a.unit, b.unit, a.move or DEFAULT_MOVE, { damage = 0, noKill = true, ignoreRange = true })
		end
	end, "finisher del vincitore")
end

function Finisher.init(g)
	G = g
	local a = api()
	if a then
		pcall(function()
			a:Invoke("embed")
		end)
	end
	-- Eclipse Blade puo' partire dopo: lo si "incorpora" appena compare
	ServerStorage.ChildAdded:Connect(function(c)
		if c.Name == "EclipseBladeApi" and c:IsA("BindableFunction") then
			pcall(function()
				c:Invoke("embed")
			end)
		end
	end)
	local prev = G.onResults
	G.onResults = function(ranking)
		if prev then
			pcall(prev, ranking)
		end
		Finisher.showcase(ranking)
	end
end

return Finisher
