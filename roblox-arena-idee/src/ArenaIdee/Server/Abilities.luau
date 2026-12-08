--[[
	Abilita' sbloccate col livello (Server/Progress UNLOCKS):
	  Lv 10 Double Jump   -> solo client (secondo salto in aria)
	  Lv 20 Shield Burst  -> tasto R: scudo 2 s (assorbe 60) + onda che spinge via (ogni 20 s)
	  Lv 30 Ground Slam   -> tasto G: colpo a terra, 15 danni e spinta in alto nel raggio 10 (ogni 12 s)
	  (Lo scatto, Lv 5 nel piano, resta per tutti.)
	Remote "Ability" (client -> server): ("shieldburst") | ("groundslam")
]]

local Abilities = {}
local G

local CD = { shieldburst = 20, groundslam = 12 }

local function now()
	return G.now()
end

local RUN = {}

RUN.shieldburst = function(ps, u)
	u.shield = { t = now() + 2, hp = 60 }
	G.fx("status", { model = u.model, name = "shield", time = 2 })
	G.fx("impact", { pos = u.root.Position, r = 10, c = Color3.fromRGB(120, 200, 255) })
	for _, e in ipairs(G.targets(u.team, u.root.Position, 10)) do
		G.knock(e.u, G.flatDir(u.root.Position, G.pos(e.u)) * 60 + Vector3.new(0, 20, 0))
	end
end

RUN.groundslam = function(ps, u)
	local at = u.root.Position
	G.motion(u, "knock", Vector3.new(0, -90, 0))
	G.fx("warn", { pos = G.ground(at), r = 10, time = 0.3, c = Color3.fromRGB(255, 170, 60) })
	G.after(0.3, function()
		if not u.alive then
			return
		end
		local p = u.root.Position
		G.fx("quake", { pos = p, r = 10 })
		G.fx("impact", { pos = p, r = 10, c = Color3.fromRGB(255, 170, 60) })
		for _, e in ipairs(G.targets(u.team, p, 10)) do
			G.damage(u, e.u, 15, { knock = 30, dir = G.flatDir(p, G.pos(e.u)), pos = G.pos(e.u) })
			G.knock(e.u, Vector3.new(0, 45, 0))
		end
	end, "ground slam")
end

function Abilities.use(player, id)
	local ps = G.players[player]
	local f = RUN[id]
	if not ps or not f or not G.Progress or not G.Progress.unlocked(ps, id) then
		return false
	end
	local u = ps.unit
	if not u or not u.alive or G.disabled(u) or u.inScene then
		return false
	end
	ps.abilityReady = ps.abilityReady or {}
	if now() < (ps.abilityReady[id] or 0) then
		return false
	end
	ps.abilityReady[id] = now() + CD[id]
	if G.Round and G.Round.attacked then
		G.Round.attacked(ps)
	end
	local ok, err = pcall(f, ps, u)
	if not ok then
		G.report("abilita " .. id, err)
	end
	return true
end

function Abilities.init(g)
	G = g
	if G.Remotes and G.Remotes.Ability then
		G.Remotes.Ability.OnServerEvent:Connect(function(player, id)
			if type(id) == "string" then
				Abilities.use(player, id)
			end
		end)
	end
end

return Abilities
