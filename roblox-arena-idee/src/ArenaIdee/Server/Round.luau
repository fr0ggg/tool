--[[
	ROUND: la macchina dei turni del PvP (tutti contro tutti a tempo).

	  lobby (intervallo) -> countdown (3-2-1) -> round (partita) -> results (podio) -> lobby ...

	Per i client (attributi di ReplicatedStorage.ArenaIdee):
	  Phase     "lobby" / "countdown" / "round" / "results"
	  PhaseEnd  tempo del server (workspace:GetServerTimeNow()) in cui finisce la fase
	  Finale    true negli ultimi Config.FinaleTime secondi (punti doppi)
	Remote "Event" (server -> client):
	  ("announce", { text, sub, style })     scritta grande al centro
	  ("kill", { killer, kc, victim, vc, what, assist })   riga del kill feed
	  ("scores", { { name, points, kos, color, bot, me } ... })   classifica (ogni secondo)
	  ("results", { ranking = {...}, coins = n, best = etichetta })

	Un combattente (ps) e' un giocatore vero o un bot (Server/Bots): G.players[chiave] = ps.
	Il testo scritto dai giocatori non passa mai di qui: solo nomi visualizzati ed etichette.
]]

local Players = game:GetService("Players")

local Round = {}
local G
local Arena

Round.phase = "lobby"
Round.phaseEnd = 0
Round.finale = false
Round.number = 0

local root -- ReplicatedStorage.ArenaIdee

local function serverNow()
	return workspace:GetServerTimeNow()
end

local function event(name, data)
	G.Remotes.Event:FireAllClients(name, data)
end
Round.event = event

local function eventTo(ps, name, data)
	if G.isRealPlayer(ps.player) then
		G.Remotes.Event:FireClient(ps.player, name, data)
	end
end
Round.eventTo = eventTo

function Round.nameOf(ps)
	return ps and ps.name or "?"
end

function Round.fighters()
	local out = {}
	for _, ps in pairs(G.players) do
		out[#out + 1] = ps
	end
	table.sort(out, function(a, b)
		return (a.joinOrder or 0) < (b.joinOrder or 0)
	end)
	return out
end

local function setPhase(name, duration)
	Round.phase = name
	Round.phaseStart = G.now()
	Round.phaseEnd = G.now() + duration
	root:SetAttribute("Phase", name)
	root:SetAttribute("PhaseEnd", serverNow() + duration)
	root:SetAttribute("Finale", false)
	Round.finale = false
end

function Round.timeLeft()
	return math.max(0, Round.phaseEnd - G.now())
end

---------------------------------------------------------------------
-- posizionare i combattenti
---------------------------------------------------------------------
local function enemyPositions(except)
	local list = {}
	for _, ps in pairs(G.players) do
		if ps ~= except and ps.unit and ps.unit.alive and ps.unit.root then
			list[#list + 1] = ps.unit.root.Position
		end
	end
	return list
end

local function teleport(ps, cf)
	local u = ps.unit
	if not u or not u.root or not u.root.Parent then
		return
	end
	local m = u.model
	pcall(function()
		m:PivotTo(cf)
	end)
	u.root.AssemblyLinearVelocity = Vector3.new()
end

function Round.protect(ps, seconds)
	local u = ps.unit
	if not u then
		return
	end
	u.invulnerable = true
	ps.protectedUntil = G.now() + seconds
	if u.model then
		u.model:SetAttribute("Protected", true)
	end
end

function Round.unprotect(ps)
	local u = ps.unit
	ps.protectedUntil = nil
	if u then
		u.invulnerable = false
		if u.model then
			u.model:SetAttribute("Protected", false)
		end
	end
end

-- chi attacca perde subito la protezione
function Round.attacked(ps)
	if ps and ps.protectedUntil and Round.phase == "round" then
		Round.unprotect(ps)
	end
end

-- chiamata quando un combattente ha un personaggio nuovo (anche i bot)
function Round.placeFighter(ps)
	if not ps.unit then
		return
	end
	if Round.phase == "round" or Round.phase == "countdown" then
		ps.inRound = true
		teleport(ps, Arena.farthestSpawn(enemyPositions(ps)))
		Round.protect(ps, G.Config.SpawnProtection)
		if Round.phase == "countdown" then
			ps.unit.root.Anchored = true
		end
	else
		if not G.isRealPlayer(ps.player) then
			local off = Vector3.new(math.random(-10, 10), 0, math.random(-6, 6))
			teleport(ps, G.Map.lobbySpawn + off)
		end
		ps.unit.invulnerable = true
	end
end

---------------------------------------------------------------------
-- KO e punti
---------------------------------------------------------------------
local function award(ps, points, why)
	if not ps then
		return
	end
	if Round.finale then
		points = points * 2
	end
	if G.Events and Round.phase == "round" then
		points = points * G.Events.pointsMul()
	end
	ps.points = (ps.points or 0) + points
	if G.isRealPlayer(ps.player) then
		ps.player:SetAttribute("Points", ps.points)
		G.stat(ps.player, "Points", points)
	end
	eventTo(ps, "points", { amt = points, why = why })
end

Round.award = function(ps, points, why)
	award(ps, points, why)
end

function Round.onKill(u, killer)
	if not u.isFighter then
		-- idea di un nemico distrutta: punti a chi l'ha distrutta
		local owner = G.ownerOf(killer)
		local kps = owner and G.players[owner]
		if kps and Round.phase == "round" and u.owner and u.owner ~= owner and (u.maxHp or 0) >= 20 and not u.isBones then
			award(kps, G.Config.PointsObject or 25, "IDEA")
			if G.Missions then
				pcall(G.Missions.progress, kps, "object", 1)
			end
		end
		return
	end
	local victim = G.players[u.player]
	if not victim then
		return
	end
	victim.deaths = (victim.deaths or 0) + 1
	local now = G.now()
	-- chi prende il KO: l'ultimo che l'ha colpito (anche per cadute e bruciature)
	local owner = G.ownerOf(killer)
	if owner == u.player then
		owner = nil
	end
	if not owner and u.damagers then
		local best = -1
		for p, t in pairs(u.damagers) do
			if p ~= u.player and now - t <= G.Config.FallCreditWindow and t > best then
				owner, best = p, t
			end
		end
	end
	local kps = owner and G.players[owner]
	local what = u.lastIdeaLabel or ""
	if kps and Round.phase == "round" then
		kps.kos = (kps.kos or 0) + 1
		if G.Missions then
			pcall(G.Missions.progress, kps, "ko", 1)
		end
		-- chi elimina un Rookie (primi turni) prende meta' punti
		award(kps, victim.rookie and math.floor(G.Config.PointsKO / 2) or G.Config.PointsKO, "KO")
		G.charge(owner, G.Config.FinisherChargePerKO)
		if G.isRealPlayer(owner) then
			owner:SetAttribute("KOs", kps.kos)
			G.stat(owner, "KOs", 1)
		end
		kps.koStreak = (kps.koStreak or 0) + 1
		kps.lastKO = now
		if G.KillCam then
			pcall(G.KillCam.onKO, kps, victim, u.killedBy or what)
		end
	end
	-- assist
	local assistNames = {}
	if u.damagers and Round.phase == "round" then
		for p, t in pairs(u.damagers) do
			if p ~= owner and p ~= u.player and now - t <= G.Config.AssistWindow and G.players[p] then
				award(G.players[p], G.Config.PointsAssist, "ASSIST")
				assistNames[#assistNames + 1] = G.players[p].name
			end
		end
	end
	u.damagers = {}
	victim.koStreak = 0
	if Round.phase == "round" then
		event("kill", {
			killer = kps and kps.name or "",
			kc = kps and kps.color or nil,
			victim = victim.name,
			vc = victim.color,
			what = (u.killedBy and u.killedBy) or "",
			assist = assistNames[1],
			void = (u.root and u.root.Position.Y < G.Config.VoidY) or false,
		})
		if kps then
			eventTo(kps, "ko", { victim = victim.name })
		end
		eventTo(victim, "died", { by = kps and kps.name or "" })
	end
end

function Round.ranking()
	local list = Round.fighters()
	table.sort(list, function(a, b)
		if (a.points or 0) ~= (b.points or 0) then
			return (a.points or 0) > (b.points or 0)
		end
		if (a.kos or 0) ~= (b.kos or 0) then
			return (a.kos or 0) > (b.kos or 0)
		end
		return (a.deaths or 0) < (b.deaths or 0)
	end)
	return list
end

local function scoresFor(viewer)
	local list = Round.ranking()
	local out = {}
	for i = 1, #list do
		local ps = list[i]
		out[i] = {
			name = ps.name,
			points = ps.points or 0,
			kos = ps.kos or 0,
			color = ps.color,
			bot = not G.isRealPlayer(ps.player),
			me = ps.player == viewer,
		}
	end
	return out
end

local function sendScores()
	for _, p in ipairs(Players:GetPlayers()) do
		G.Remotes.Event:FireClient(p, "scores", scoresFor(p))
	end
end
Round.sendScores = sendScores

---------------------------------------------------------------------
-- fasi
---------------------------------------------------------------------
function Round.startLobby(duration)
	setPhase("lobby", duration or G.Config.LobbyTime)
	if G.Teams then
		pcall(G.Teams.clear)
	end
	for _, ps in pairs(G.players) do
		ps.inRound = false
		if ps.unit and ps.unit.alive then
			ps.unit.invulnerable = true
			if ps.unit.root then
				ps.unit.root.Anchored = false
			end
		end
	end
end

function Round.startCountdown()
	setPhase("countdown", G.Config.CountdownTime)
	Round.number = Round.number + 1
	if G.clearAllIdeas then
		G.clearAllIdeas()
	end
	for _, ps in pairs(G.players) do
		ps.points, ps.kos, ps.deaths = 0, 0, 0
		ps.damageDone = 0
		ps.charge = 0
		ps.finisherUsed = false
		ps.repeats = {}
		ps.legendsUsed = {}
		ps.inspiration = G.Config.InspirationMax
		ps.goldenPen = false
		ps.bestIdea = nil
		-- chi sta facendo il tutorial resta in lobby: entra dal portale JOIN ARENA
		ps.inRound = not (G.Tutorial and G.Tutorial.active(ps))
		if G.isRealPlayer(ps.player) then
			ps.player:SetAttribute("Points", 0)
			ps.player:SetAttribute("KOs", 0)
			local ls = ps.player:FindFirstChild("leaderstats")
			if ls then
				for _, v in ipairs(ls:GetChildren()) do
					if v:IsA("IntValue") then
						v.Value = 0
					end
				end
			end
		end
	end
	if G.KillCam then
		G.KillCam.reset()
	end
	-- turno a squadre? (Teams decide e cambia la "team" delle unita')
	if G.Teams then
		pcall(G.Teams.assign)
	end
	-- tutti sulle piattaforme, fermi fino al VIA
	local used = {}
	local spawns = G.Map.spawns
	local i = 0
	for _, ps in ipairs(Round.fighters()) do
		i = i + 1
		if ps.unit and ps.unit.alive and ps.inRound then
			local cf = spawns[((i - 1) % math.max(1, #spawns)) + 1]
			if cf then
				used[#used + 1] = cf
				teleport(ps, cf)
				Round.protect(ps, G.Config.CountdownTime + G.Config.SpawnProtection)
				ps.unit.root.Anchored = true
			end
		end
	end
	event("announce", { text = "GET READY", sub = "Round " .. Round.number, style = "ready" })
	for k = 1, G.Config.CountdownTime do
		local n = G.Config.CountdownTime - k + 1
		G.after(k - 1, function()
			if Round.phase == "countdown" then
				event("announce", { text = tostring(n), style = "count" })
			end
		end)
	end
	sendScores()
end

function Round.startRound()
	setPhase("round", G.Config.RoundTime)
	Round.lastPen = G.now()
	for _, ps in pairs(G.players) do
		if ps.unit and ps.unit.root then
			ps.unit.root.Anchored = false
		end
	end
	event("announce", { text = "FIGHT!", sub = "Type anything. It appears.", style = "go" })
end

function Round.startResults()
	setPhase("results", G.Config.ResultsTime)
	if G.clearAllIdeas then
		G.clearAllIdeas()
	end
	local ranking = Round.ranking()
	local out = {}
	for i = 1, #ranking do
		local ps = ranking[i]
		local coins = 0
		if ps.inRound then
			coins = G.Config.CoinsPerRound + (ps.kos or 0) * G.Config.CoinsPerKO + (G.Config.CoinsPerPlace[i] or 0)
		end
		if coins > 0 and G.Teams then
			coins = math.floor(coins * G.Teams.friendMul(ps)) -- bonus amici
		end
		ps.lastCoins = coins
		if G.Progress and coins > 0 then
			G.Progress.addCoins(ps, coins)
		end
		if G.Progress and ps.inRound and G.Progress.roundEnd then
			pcall(G.Progress.roundEnd, ps, ps.points or 0, i)
		end
		out[i] = { name = ps.name, points = ps.points or 0, kos = ps.kos or 0, color = ps.color, bot = not G.isRealPlayer(ps.player), best = ps.bestIdea }
	end
	-- tutti in lobby, i primi tre sul podio
	for i = 1, #ranking do
		local ps = ranking[i]
		ps.inRound = false
		if ps.unit and ps.unit.alive then
			ps.unit.invulnerable = true
			ps.unit.root.Anchored = false
			local cf = G.Map.podium[i]
			if not cf then
				cf = G.Map.lobbySpawn + Vector3.new(math.random(-8, 8), 0, math.random(-2, 6))
			end
			teleport(ps, cf)
		end
	end
	local winner = ranking[1]
	local teamText, teamSub = nil, nil
	if G.Teams then
		teamText, teamSub = G.Teams.resultText()
	end
	if G.KillCam then
		if winner and not teamText and (winner.points or 0) > 0 then
			pcall(G.KillCam.addWin, winner)
		end
		pcall(G.KillCam.play)
	end
	if teamText then
		event("announce", { text = teamText, sub = teamSub, style = "win" })
	elseif winner then
		event("announce", { text = "WINNER: " .. winner.name, sub = (winner.points or 0) .. " points", style = "win" })
	end
	for i = 1, #ranking do
		local ps = ranking[i]
		eventTo(ps, "results", { ranking = out, place = i, coins = ps.lastCoins or 0 })
	end
	if G.onResults then
		pcall(G.onResults, ranking)
	end
end

---------------------------------------------------------------------
-- ciclo
---------------------------------------------------------------------
local scoreAcc = 0
local function step(dt)
	local now = G.now()
	local cfg = G.Config
	-- protezione che scade
	for _, ps in pairs(G.players) do
		if ps.protectedUntil and now >= ps.protectedUntil and Round.phase == "round" then
			Round.unprotect(ps)
		end
	end
	-- caduta nel vuoto
	for _, ps in pairs(G.players) do
		local u = ps.unit
		if u and u.alive and u.root and u.root.Position.Y < cfg.VoidY then
			if Round.phase == "round" then
				u.invulnerable = false
				if u.hum then
					u.hum.Health = 0
				end
			else
				teleport(ps, G.Map.lobbySpawn)
			end
		end
	end
	-- fasi
	if Round.phase == "lobby" then
		if now >= Round.phaseEnd then
			Round.startCountdown()
		end
	elseif Round.phase == "countdown" then
		if now >= Round.phaseEnd then
			Round.startRound()
		end
	elseif Round.phase == "round" then
		local left = Round.phaseEnd - now
		if not Round.finale and left <= cfg.FinaleTime then
			Round.finale = true
			root:SetAttribute("Finale", true)
			event("announce", { text = "FINAL RUSH!", sub = "Double points  -  cooldowns halved", style = "finale" })
		end
		-- Penna d'oro all'ultimo in classifica
		if cfg.GoldenPenEvery > 0 and now - (Round.lastPen or now) >= cfg.GoldenPenEvery then
			Round.lastPen = now
			local r = Round.ranking()
			local last = r[#r]
			if #r >= 2 and last and not last.goldenPen and (last.points or 0) < (r[1].points or 0) then
				last.goldenPen = true
				eventTo(last, "announce", { text = "GOLDEN PEN!", sub = "Your next idea rains on everyone", style = "pen" })
				if G.sendState then
					G.sendState(last.player)
				end
			end
		end
		if left <= 0 then
			Round.startResults()
		end
	elseif Round.phase == "results" then
		if now >= Round.phaseEnd then
			Round.startLobby()
		end
	end
	scoreAcc = scoreAcc + dt
	if scoreAcc >= 1 then
		scoreAcc = 0
		sendScores()
	end
end

function Round.init(g, arena)
	G = g
	Arena = arena
	G.Round = Round
	G.onKill = Round.onKill
	root = G.Shared.Parent
	Round.startLobby(G.Config.FirstLobbyTime)
	G.step(step, "turni")
end

return Round
