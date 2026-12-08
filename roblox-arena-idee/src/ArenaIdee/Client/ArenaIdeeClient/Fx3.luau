--[[
	FX3 (client): effetti dei comportamenti unici.
	  sfx    un suono di Shared/Suoni nel punto (d.key a strati "laser@1.3+zap", d.pos, d.p = intonazione)
	  bhfx   evento di scena (simboli, schermo, scritte, glitch...): vedi Scena.luau
	(il popup "COMBO!" e' in Fx2)
]]

local Players = game:GetService("Players")

local Fx3 = {}
local Juice
local player = Players.LocalPlayer

local function myPos()
	local c = player.Character
	local h = c and c:FindFirstChild("HumanoidRootPart")
	return h and h.Position
end

local H = {}
local Scena

H.bhfx = function(d)
	if Scena then
		Scena.play(d)
	end
end

-- d.key: un suono ("laser") o piu' strati ("laser@1.3+zap@0.8+bass"): ognuno con la sua intonazione,
-- uno dopo l'altro a 40 ms (colpo + coda + basso = un suono "pieno")
H.sfx = function(d)
	if not Juice or type(d.key) ~= "string" then
		return
	end
	local pos = typeof(d.pos) == "Vector3" and d.pos or nil
	local me = myPos()
	if pos and me and (pos - me).Magnitude > 260 then
		return
	end
	local base = tonumber(d.p) or 1
	local v = tonumber(d.v) or 1
	local i = 0
	for layer in string.gmatch(d.key, "[^+]+") do
		local key, pitch = string.match(layer, "^%s*([%w_]+)@?([%d%.]*)%s*$")
		if key then
			local p = (tonumber(pitch) or 1) * base
			if i == 0 then
				Juice.sound(key, pos, v, p)
			else
				task.delay(i * 0.04, function()
					Juice.sound(key, pos, v * 0.8, p)
				end)
			end
			i = i + 1
			if i >= 4 then
				break
			end
		end
	end
end

function Fx3.init(opts)
	Juice = opts.juice
	local sm = script.Parent and script.Parent:FindFirstChild("Scena")
	if sm then
		local ok, m = pcall(require, sm)
		if ok and type(m) == "table" then
			Scena = m
			Scena.init(opts.folder)
		end
	end
	-- suoni in piu' (dalla stessa lista di ricerche web, models/suoni-trovati.tsv): si aggiungono
	-- alla tabella dei suoni senza cambiare quelli che ci sono
	local S = opts.suoni
	if type(S) == "table" then
		local extra = {
			fire2 = { 9114444328, 0.6, 1, 0.1 },
			scifi = { 9118787127, 0.5, 1, 0.1 },
			thud = { 9113476681, 0.7, 1, 0.1 },
			ding = { 9126073011, 0.5, 1, 0.05 },
			ding2 = { 9126072433, 0.5, 1, 0.05 },
			pop = { 9113263649, 0.5, 1.1, 0.15 },
			bass = { 12221944, 0.6, 1, 0.05 },
			whoosh = { 9116410978, 0.5, 1, 0.1 },
			shimmer = { 9116420445, 0.5, 1, 0.1 },
			lunge = { 12222208, 0.5, 1, 0.1 },
			swish = { 9119749822, 0.5, 1, 0.1 },
			body = { 9113511616, 0.6, 1, 0.1 },
			boom = { 9120705982, 0.8, 1, 0.1 },
			casings = { 9113630798, 0.5, 1, 0.1 },
			slap = { 9113511616, 0.6, 1.2, 0.1 },
			ting = { 9125594507, 0.5, 1, 0.08 },
			sonic = { 9120769331, 0.7, 1, 0.05 },
			shatter = { 9119049084, 0.6, 1, 0.1 },
			zap2 = { 9116273112, 0.5, 1, 0.1 },
			airgun = { 9113052249, 0.5, 1, 0.1 },
			swoosh = { 12222200, 0.5, 1, 0.1 },
			metalhit = { 9116669896, 0.6, 1, 0.1 },
			blade = { 9119752920, 0.6, 1, 0.1 },
			crack = { 9113964719, 0.6, 1, 0.1 },
			pow = { 9114363548, 0.6, 1, 0.1 },
			blip = { 9126109935, 0.4, 1, 0.1 },
		}
		for k, v in pairs(extra) do
			if S[k] == nil then
				S[k] = v
			end
		end
	end
end

function Fx3.play(name, data)
	local h = H[name]
	if not h or type(data) ~= "table" then
		return false
	end
	local ok, err = pcall(h, data)
	if not ok and Fx3.debug then
		warn("[ArenaIdee] Fx3 " .. tostring(name) .. ": " .. tostring(err))
	end
	return true
end

return Fx3
