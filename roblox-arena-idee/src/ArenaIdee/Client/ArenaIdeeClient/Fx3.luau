--[[
	FX3 (client): effetti dei comportamenti unici e delle combinazioni.
	  sfx    un suono di Shared/Suoni nel punto (d.key, d.pos, d.p = intonazione)
	  combo  popup grande "COMBO!" con il nome dello scenario, anelli, scintille, impact frame
	         per chi e' vicino, colonna di luce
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

H.sfx = function(d)
	if not Juice or type(d.key) ~= "string" then
		return
	end
	local pos = typeof(d.pos) == "Vector3" and d.pos or nil
	local me = myPos()
	if pos and me and (pos - me).Magnitude > 260 then
		return
	end
	Juice.sound(d.key, pos, tonumber(d.v) or 1, tonumber(d.p) or 1)
end

function Fx3.init(opts)
	Juice = opts.juice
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
	pcall(h, data)
	return true
end

return Fx3
