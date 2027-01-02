--[[
	EVENTI (testi in inglese)
	  GOD HOUR: ogni sabato 18:00-19:00 UTC (Config.GodHour). Punti x2 nei turni e suggerimenti Mythic nel client.
	    Attributi su ReplicatedStorage.ArenaIdee: GodHour (bool), GodHourAt (unix: prossimo inizio o fine attuale)
	    -> conto alla rovescia vero (nessun timer finto).
	  CODICI: Config.Codes, con scadenza (AAAAMMGG UTC). Una volta per profilo (data.codes).
]]

local Events = {}
local G

local function ostime()
	local ok, t = pcall(os.time)
	return ok and t or 0
end

-- giorno della settimana UTC dal numero di giorni (1970-01-01 era giovedi' = 5)
local function wdayOf(t)
	return (math.floor(t / 86400) + 4) % 7 + 1 -- 1 = domenica
end

-- se e' l'ora: true, fine; altrimenti false, prossimo inizio
function Events.godHourAt(t)
	local cfg = G.Config.GodHour or {}
	local wday, hour, mins = cfg.wday or 7, cfg.hour or 18, cfg.minutes or 60
	t = t or ostime()
	local dayStart = math.floor(t / 86400) * 86400
	local delta = (wday - wdayOf(t)) % 7
	local start = dayStart + delta * 86400 + hour * 3600
	if delta == 0 and t >= start + mins * 60 then
		start = start + 7 * 86400
	end
	-- ancora dentro l'ora (iniziata oggi)
	local todayStart = dayStart + hour * 3600
	if wdayOf(t) == wday and t >= todayStart and t < todayStart + mins * 60 then
		return true, todayStart + mins * 60
	end
	return false, start
end

function Events.godHour()
	if Events.forced ~= nil then
		return Events.forced
	end
	local on = Events.godHourAt()
	return on
end

function Events.pointsMul()
	if Events.godHour() then
		return (G.Config.GodHour and G.Config.GodHour.pointsMul) or 2
	end
	return 1
end

local function today()
	local ok, s = pcall(os.date, "!%Y%m%d", ostime())
	return (ok and tonumber(s)) or 0
end

local function notify(ps, text, kind)
	if G.isRealPlayer(ps.player) and G.Remotes.Notify then
		G.Remotes.Notify:FireClient(ps.player, text, kind)
	end
end

-- riscatta un codice: true se valido
function Events.redeem(ps, code)
	local d = ps and ps.data
	if not d or type(code) ~= "string" then
		return false, "bad"
	end
	code = string.upper(string.gsub(string.sub(code, 1, 24), "%s", ""))
	local c = (G.Config.Codes or {})[code]
	if not c then
		notify(ps, "Unknown code", "bad")
		return false, "unknown"
	end
	if c.expires and today() > c.expires then
		notify(ps, "This code has expired", "bad")
		return false, "expired"
	end
	if type(d.codes) ~= "table" then
		d.codes = {}
	end
	if d.codes[code] then
		notify(ps, "Code already used", "bad")
		return false, "used"
	end
	d.codes[code] = true
	local got = {}
	if c.coins and G.Progress then
		G.Progress.addCoins(ps, c.coins)
		got[#got + 1] = "+" .. c.coins .. " coins"
	end
	if c.aura then
		d.cosmetics.owned[c.aura] = true
		got[#got + 1] = "aura " .. c.aura
	end
	if c.title then
		d.titles[c.title] = true
		got[#got + 1] = "title " .. c.title
	end
	notify(ps, "CODE REDEEMED: " .. table.concat(got, ", "), "good")
	if G.Progress then
		G.Progress.sendState(ps)
		G.Progress.save(ps)
	end
	return true, "ok"
end

function Events.request(ps, action, id)
	if action == "code" then
		Events.redeem(ps, id)
		return true
	end
	return false
end

local lastOn = nil
local function step()
	local on, at = Events.godHourAt()
	if Events.forced ~= nil then
		on = Events.forced
	end
	local root = game:GetService("ReplicatedStorage"):FindFirstChild("ArenaIdee")
	if root then
		root:SetAttribute("GodHour", on)
		root:SetAttribute("GodHourAt", at)
	end
	if lastOn ~= nil and on ~= lastOn then
		for _, ps in pairs(G.players) do
			if G.isRealPlayer(ps.player) then
				G.Remotes.Event:FireClient(ps.player, "announce", on and { text = "GOD HOUR!", sub = "Double points - Mythic ideas everywhere", style = "legend" } or { text = "GOD HOUR OVER", sub = "See you next Saturday", style = "ready" })
			end
		end
	end
	lastOn = on
end

function Events.init(g)
	G = g
	G.Events = Events
	local function loop()
		pcall(step)
		G.after(5, loop, "eventi")
	end
	G.after(0.2, loop, "eventi")
end

return Events
