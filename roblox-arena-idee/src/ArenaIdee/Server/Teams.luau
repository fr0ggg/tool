--[[
	TEAM ARENA (testi in inglese)
	  Ogni Config.TeamEvery turni (con almeno 4 combattenti) il turno e' a squadre: RED contro BLUE,
	  2v2 o 3v3 (con piu' giocatori le squadre crescono, sempre bilanciate). Gli amici finiscono nella stessa squadra.
	  Niente fuoco amico (stessa "team" sulle unita' = non nemici, G.isEnemy).
	  TEAM COMBO: idee di due compagni vicine (12 studs) -> esplosione insieme (ogni coppia ogni 10 s).
	  Bonus amici: +10% monete a fine turno per ogni amico nel server (massimo +30%), anche fuori dalle squadre.
	Round chiama Teams.assign (al via), Teams.clear (lobby), Teams.resultText e Teams.friendMul (risultati).
]]

local Teams = {}
local G

local NAMES = { "red", "blue" }
local LABEL = { red = "RED", blue = "BLUE" }
local COLOR = { red = Color3.fromRGB(255, 80, 80), blue = Color3.fromRGB(80, 150, 255) }
local COMBO_RADIUS = 12
local COMBO_CD = 10

Teams.active = false
Teams.of = {} -- ps -> "red"/"blue"

local friendCache = {}

local function uid(p)
	local ok, id = pcall(function()
		return p.UserId
	end)
	return ok and tonumber(id) or 0
end

local function areFriends(a, b)
	if not G.isRealPlayer(a) or not G.isRealPlayer(b) then
		return false
	end
	local ka, kb = uid(a), uid(b)
	if ka > kb then
		ka, kb = kb, ka
	end
	local key = ka .. ":" .. kb
	if friendCache[key] == nil then
		local ok, f = pcall(function()
			return a:IsFriendsWith(uid(b))
		end)
		friendCache[key] = (ok and f) and true or false
	end
	return friendCache[key]
end
Teams.areFriends = areFriends

function Teams.friendMul(ps)
	if not G.isRealPlayer(ps.player) then
		return 1
	end
	local n = 0
	for _, other in pairs(G.players) do
		if other ~= ps and areFriends(ps.player, other.player) then
			n = n + 1
		end
	end
	return 1 + math.min(3, n) * 0.1
end

-- override di G.teamOf: in squadra la "team" delle unita' e' quella della squadra
local baseTeamOf
local function teamOf(player)
	local ps = G.players[player]
	if Teams.active and ps and Teams.of[ps] then
		return "t_" .. Teams.of[ps]
	end
	return baseTeamOf(player)
end

local function setUnitTeam(ps)
	if ps.unit then
		ps.unit.team = G.teamOf(ps.player)
		if ps.unit.model then
			ps.unit.model:SetAttribute("Team", ps.unit.team)
		end
	end
	if G.isRealPlayer(ps.player) then
		pcall(function()
			ps.player:SetAttribute("ArenaTeam", Teams.of[ps] or "")
		end)
	end
end

function Teams.shouldRun(fighters)
	local every = G.Config.TeamEvery or 3
	if every <= 0 or #fighters < 4 then
		return false
	end
	if Teams.force ~= nil then
		return Teams.force
	end
	return (G.Round.number or 0) % every == 0
end

-- divide in due squadre: prima i gruppi di amici, poi gli altri, sempre bilanciato
function Teams.assign()
	Teams.of = {}
	local fighters = {}
	for _, ps in pairs(G.players) do
		if ps.inRound then
			fighters[#fighters + 1] = ps
		end
	end
	Teams.active = Teams.shouldRun(fighters)
	if not Teams.active then
		for _, ps in ipairs(fighters) do
			setUnitTeam(ps)
		end
		return false
	end
	table.sort(fighters, function(a, b)
		return (a.joinOrder or 0) < (b.joinOrder or 0)
	end)
	-- gruppi di amici
	local groups, seen = {}, {}
	for _, ps in ipairs(fighters) do
		if not seen[ps] then
			local g = { ps }
			seen[ps] = true
			for _, o in ipairs(fighters) do
				if not seen[o] and areFriends(ps.player, o.player) then
					g[#g + 1] = o
					seen[o] = true
				end
			end
			groups[#groups + 1] = g
		end
	end
	table.sort(groups, function(a, b)
		return #a > #b
	end)
	local half = math.ceil(#fighters / 2)
	local count = { red = 0, blue = 0 }
	for _, g in ipairs(groups) do
		for _, ps in ipairs(g) do
			-- il gruppo va nella squadra piu' piccola; se e' piena, chi avanza va nell'altra
			local t = count.red <= count.blue and "red" or "blue"
			if g[1] ~= ps and Teams.of[g[1]] and count[Teams.of[g[1]]] < half then
				t = Teams.of[g[1]]
			end
			if count[t] >= half then
				t = t == "red" and "blue" or "red"
			end
			Teams.of[ps] = t
			count[t] = count[t] + 1
		end
	end
	for _, ps in ipairs(fighters) do
		setUnitTeam(ps)
		if G.isRealPlayer(ps.player) then
			local t = Teams.of[ps]
			G.Remotes.Event:FireClient(ps.player, "announce", { text = "TEAM ARENA", sub = "You are " .. LABEL[t] .. "  (" .. count.red .. "v" .. count.blue .. ")", style = "ready" })
		end
	end
	Teams.size = math.max(count.red, count.blue)
	return true
end

function Teams.clear()
	local was = Teams.active
	Teams.active = false
	local old = Teams.of
	Teams.of = {}
	if was then
		for ps in pairs(old) do
			setUnitTeam(ps)
		end
	end
end

function Teams.scores()
	local s = { red = 0, blue = 0 }
	for ps, t in pairs(Teams.of) do
		s[t] = s[t] + (ps.points or 0)
	end
	return s
end

-- testo del vincitore (nil = turno normale)
function Teams.resultText()
	if not Teams.active then
		return nil
	end
	local s = Teams.scores()
	if s.red == s.blue then
		return "DRAW!", s.red .. " - " .. s.blue
	end
	local w = s.red > s.blue and "red" or "blue"
	return LABEL[w] .. " TEAM WINS!", s.red .. " - " .. s.blue
end

function Teams.colorOf(ps)
	local t = Teams.of[ps]
	return t and COLOR[t] or nil
end

-- TEAM COMBO: idee di due compagni vicine
local pairCd = {}
local function recPos(rec)
	for _, u in ipairs(rec.units or {}) do
		if u.alive then
			return G.pos(u)
		end
	end
	return nil
end

local function step()
	if not Teams.active or not G.Round or G.Round.phase ~= "round" then
		return
	end
	local list = {}
	for ps, t in pairs(Teams.of) do
		for _, rec in ipairs(ps.active or {}) do
			if rec.alive then
				local p = recPos(rec)
				if p then
					list[#list + 1] = { ps = ps, t = t, rec = rec, pos = p }
				end
			end
		end
	end
	local now = G.now()
	for i = 1, #list do
		for j = i + 1, #list do
			local a, b = list[i], list[j]
			if a.t == b.t and a.ps ~= b.ps and (a.pos - b.pos).Magnitude <= COMBO_RADIUS then
				local k1, k2 = tostring(a.ps.name), tostring(b.ps.name)
				if k1 > k2 then
					k1, k2 = k2, k1
				end
				local key = k1 .. "|" .. k2
				if now - (pairCd[key] or -99) >= COMBO_CD then
					pairCd[key] = now
					if G.Combos and G.Combos.run then
						pcall(G.Combos.run, { id = "team_combo", name = "TEAM COMBO!", s = "burst", p = { r = 12, dmg = 22, knock = 45 }, c = a.t == "red" and "rosso" or "blu" }, a.rec, b.rec, false)
					end
					b.ps.comboAt = now -- conta anche per il compagno (missioni)
					if G.Round.award then
						G.Round.award(a.ps, 25, "TEAM COMBO")
						G.Round.award(b.ps, 25, "TEAM COMBO")
					end
				end
			end
		end
	end
end

function Teams.init(g)
	G = g
	G.Teams = Teams
	baseTeamOf = G.teamOf
	G.teamOf = teamOf
	local function loop()
		pcall(step)
		G.after(1, loop, "squadre")
	end
	G.after(1, loop, "squadre")
end

return Teams
