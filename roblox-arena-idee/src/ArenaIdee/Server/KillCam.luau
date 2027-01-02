--[[
	KILLCAM + CLASSIFICHE (testi in inglese)
	  PLAY OF THE ROUND: durante il turno si registrano le posizioni dei combattenti (ogni 0.2 s, ultimi 4 s).
	  A ogni KO si calcola un punteggio (KO di fila entro 4 s, bonus FINAL RUSH): la giocata migliore del turno
	  viene rimandata a tutti 8 s (dopo il podio) dopo l'inizio dei risultati, per 5 s, come "fantasmi" che rifanno i movimenti
	  ("PLAY OF THE ROUND: %s"). Si mostra solo l'etichetta dell'idea, mai il testo scritto.
	  CLASSIFICHE (OrderedDataStore): Discoveries (voci dell'indice), First Discoveries, Weekly Wins
	  (una tabella per settimana UTC). Tre cartelloni in lobby, aggiornati ogni 120 s.
]]

local KillCam = {}
local G

local SNAP = 0.2
local KEEP = 4
local STREAK = 4
local DELAY = 8
local SHOW = 5
local BOARD_EVERY = 120
local TOP = 10

local frames = {} -- { t, pos = { [name] = Vector3 } }
local best = nil
local streaks = {} -- ps -> { n, t }

local boards = {} -- id -> OrderedDataStore
local boardGuis = {}
local nameCache = {}
local lastSent = {} -- ps -> { disc, first }

local function now()
	return G.now()
end

local function snapshot()
	if not G.Round or G.Round.phase ~= "round" then
		return
	end
	local f = { t = now(), pos = {} }
	for _, ps in pairs(G.players) do
		local u = ps.unit
		if ps.inRound and u and u.alive and u.root then
			f.pos[ps.name] = u.root.Position
		end
	end
	frames[#frames + 1] = f
	while #frames > 0 and now() - frames[1].t > KEEP do
		table.remove(frames, 1)
	end
end

function KillCam.reset()
	frames = {}
	best = nil
	streaks = {}
end

-- da Round, a ogni KO di un combattente
function KillCam.onKO(kps, victim, label)
	if not kps or not victim then
		return
	end
	local t = now()
	local s = streaks[kps]
	if s and t - s.t <= STREAK then
		s.n = s.n + 1
		s.t = t
		s.victims[#s.victims + 1] = victim.name
	else
		s = { n = 1, t = t, start = t, victims = { victim.name } }
		streaks[kps] = s
	end
	local score = s.n * 100 + ((G.Round and G.Round.finale) and 50 or 0)
	if best and score <= best.score then
		return
	end
	-- copia degli ultimi secondi, solo per chi c'entra
	local who = { [kps.name] = true }
	for _, v in ipairs(s.victims) do
		who[v] = true
	end
	local path = {}
	local t0 = frames[1] and frames[1].t or t
	for _, f in ipairs(frames) do
		local p = {}
		for name in pairs(who) do
			p[name] = f.pos[name]
		end
		path[#path + 1] = { dt = f.t - t0, pos = p }
	end
	local names = { "KO", "DOUBLE KO", "TRIPLE KO", "QUAD KO", "RAMPAGE" }
	best = {
		score = score,
		killer = kps.name,
		color = kps.color,
		victims = s.victims,
		label = label,
		what = names[math.min(#names, s.n)],
		path = path,
		koAt = t - t0,
	}
end

function KillCam.best()
	return best
end

function KillCam.play()
	local b = best
	if not b or #b.path < 2 then
		if KillCam.debug then
			warn("[KillCam] niente da mostrare")
		end
		return false
	end
	G.after(DELAY, function()
		if G.Round and G.Round.phase ~= "results" then
			return
		end
		local sub = b.what .. (b.label and b.label ~= "" and (" with " .. b.label) or "")
		for _, p in ipairs(game:GetService("Players"):GetPlayers()) do
			G.Remotes.Event:FireClient(p, "killcam", {
				text = "PLAY OF THE ROUND: " .. b.killer,
				sub = sub,
				killer = b.killer,
				color = b.color,
				victims = b.victims,
				path = b.path,
				koAt = b.koAt,
				dur = SHOW,
			})
		end
	end, "killcam")
	return true
end

---------------------------------------------------------------------
-- classifiche
---------------------------------------------------------------------
local function weekKey()
	if G.Missions then
		return G.Missions.weekKey()
	end
	local ok, t = pcall(os.time)
	return math.floor((math.floor((ok and t or 0) / 86400) + 3) / 7)
end

local function store(id)
	if id == "wins" then
		local k = "ArenaIdee_Wins_" .. tostring(weekKey())
		if not boards[k] then
			pcall(function()
				boards[k] = game:GetService("DataStoreService"):GetOrderedDataStore(k)
			end)
		end
		return boards[k]
	end
	return boards[id]
end

local function uid(ps)
	local ok, id = pcall(function()
		return ps.player.UserId
	end)
	return ok and tonumber(id) or 0
end

-- vittoria (solo giocatori veri)
function KillCam.addWin(ps)
	if not ps or not G.isRealPlayer(ps.player) then
		return
	end
	local ds = store("wins")
	if ds then
		task.spawn(function()
			pcall(function()
				ds:IncrementAsync(tostring(uid(ps)), 1)
			end)
		end)
	end
end

-- indice e prime scoperte: si scrive solo se cambiati
function KillCam.push(ps)
	if not ps or not ps.data or not G.isRealPlayer(ps.player) or not ps.loaded then
		return
	end
	local d = ps.data
	local last = lastSent[ps] or {}
	local key = tostring(uid(ps))
	if boards.disc and last.disc ~= d.count then
		last.disc = d.count
		pcall(function()
			boards.disc:SetAsync(key, d.count or 0)
		end)
	end
	if boards.first and last.first ~= (d.firsts or 0) then
		last.first = d.firsts or 0
		pcall(function()
			boards.first:SetAsync(key, d.firsts or 0)
		end)
	end
	lastSent[ps] = last
	nameCache[key] = ps.name
end

local function nameOf(key)
	if nameCache[key] then
		return nameCache[key]
	end
	local n = nil
	pcall(function()
		n = game:GetService("Players"):GetNameFromUserIdAsync(tonumber(key))
	end)
	nameCache[key] = n or ("Player " .. key)
	return nameCache[key]
end

function KillCam.top(id)
	local ds = store(id)
	if not ds then
		return {}
	end
	local out = {}
	local okTop, errTop = pcall(function()
		local pages = ds:GetSortedAsync(false, TOP)
		local page = pages:GetCurrentPage()
		for i, row in ipairs(page) do
			out[i] = { name = nameOf(row.key), value = row.value }
		end
	end)
	if not okTop and KillCam.debug then
		warn("[KillCam] top: " .. tostring(errTop))
	end
	return out
end

local BOARDS = {
	{ id = "disc", title = "DISCOVERIES" },
	{ id = "first", title = "FIRST DISCOVERIES" },
	{ id = "wins", title = "WEEKLY WINS" },
}

local function buildBoards()
	if not G.Map or not G.Map.lobbySpawn then
		return
	end
	local base = G.Map.lobbySpawn.Position
	for i, b in ipairs(BOARDS) do
		local part = Instance.new("Part")
		part.Name = "Board_" .. b.id
		part.Anchored = true
		part.CanCollide = false
		part.Size = Vector3.new(10, 12, 0.6)
		part.Color = Color3.fromRGB(30, 28, 50)
		part.Material = Enum.Material.SmoothPlastic
		local pos = base + Vector3.new((i - 2) * 13, 6, -22)
		part.CFrame = CFrame.lookAt(pos, Vector3.new(base.X, pos.Y, base.Z))
		local sg = Instance.new("SurfaceGui")
		sg.Face = Enum.NormalId.Front
		sg.CanvasSize = Vector2.new(400, 480)
		sg.LightInfluence = 0
		local title = Instance.new("TextLabel")
		title.Size = UDim2.new(1, 0, 0.14, 0)
		title.BackgroundTransparency = 1
		title.Font = Enum.Font.FredokaOne
		title.TextScaled = true
		title.TextColor3 = Color3.fromRGB(255, 215, 90)
		title.Text = b.title
		title.Parent = sg
		local rows = {}
		for r = 1, TOP do
			local l = Instance.new("TextLabel")
			l.Size = UDim2.new(0.92, 0, 0.082, 0)
			l.Position = UDim2.new(0.04, 0, 0.15 + (r - 1) * 0.084, 0)
			l.BackgroundTransparency = 1
			l.Font = Enum.Font.GothamBold
			l.TextScaled = true
			l.TextXAlignment = Enum.TextXAlignment.Left
			l.TextColor3 = Color3.new(1, 1, 1)
			l.Text = ""
			l.Parent = sg
			rows[r] = l
		end
		sg.Parent = part
		part.Parent = G.World or workspace
		boardGuis[b.id] = rows
	end
end

function KillCam.refreshBoards()
	for _, ps in pairs(G.players) do
		pcall(KillCam.push, ps)
	end
	for _, b in ipairs(BOARDS) do
		local rows = boardGuis[b.id]
		if rows then
			local top = KillCam.top(b.id)
			for r = 1, TOP do
				local e = top[r]
				rows[r].Text = e and (r .. ". " .. e.name .. "  " .. tostring(e.value)) or ""
			end
		end
	end
end

function KillCam.init(g)
	G = g
	G.KillCam = KillCam
	pcall(function()
		local dss = game:GetService("DataStoreService")
		boards.disc = dss:GetOrderedDataStore("ArenaIdee_Discoveries")
		boards.first = dss:GetOrderedDataStore("ArenaIdee_FirstDiscoveries")
	end)
	local function snapLoop()
		pcall(snapshot)
		G.after(SNAP, snapLoop, "killcam")
	end
	G.after(SNAP, snapLoop, "killcam")
	G.after(0.6, function()
		pcall(buildBoards)
	end, "classifiche")
	local function boardLoop()
		task.spawn(function()
			pcall(KillCam.refreshBoards)
		end)
		G.after(BOARD_EVERY, boardLoop, "classifiche")
	end
	G.after(5, boardLoop, "classifiche")
end

return KillCam
