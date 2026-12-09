-- MARTELLO DA GUERRA (stella H, melee): i colpi che fanno tremare il terreno restano. Al primo colpo e poi
-- ogni terzo accanto al nemico spunta da terra il MISURAFORZA delle fiere: una torre con la scala dei
-- punti, il campanello in cima e una pedana rossa proprio sotto i suoi piedi ("FORZA..."). Picchi per
-- terra: una crepa corre fino alla pedana, il dischetto schizza su per la torre e la pedana catapulta il
-- nemico in cielo. "DLIN DLON! FORZUTO!" e quando ricade fa "TUMP!" e resta stordito.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(230, 50, 40)
	local GOLD = Color3.fromRGB(255, 205, 60)
	local WOOD = Color3.fromRGB(150, 100, 60)

	local function striker(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		local P = e and S.ground(G.pos(e)) or S.aim(u, ps.aim, 18)
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or RED)
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.5 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local T = P + side * 4.5 + d * 1.5
		local H = 11
		-- la torre esce da terra
		local tower = S.part({ size = Vector3.new(1, H, 1), cf = CFrame.new(T + UP * (H / 2 - H)), color = WOOD, mat = "Wood", life = 2.9 })
		local marks = {}
		for i = 1, 3 do
			marks[i] = S.part({ size = Vector3.new(1.3, 0.3, 1.3), color = (i == 3) and RED or GOLD, neon = true, life = 2.9 })
		end
		local bell = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), color = GOLD, mat = "Metal", life = 2.9 })
		local puck = S.part({ size = Vector3.new(1.5, 0.6, 1.5), color = c, neon = true, life = 2.9 })
		local pad = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 7, 7), cf = CFrame.new(P + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2), color = RED, neon = true, transp = 0.4, life = 2.1 })
		local function place(rise)
			local base = T + UP * (rise - H)
			tower.CFrame = CFrame.new(base + UP * (H / 2))
			for i = 1, 3 do
				marks[i].CFrame = CFrame.new(base + UP * (H * i / 4))
			end
			bell.CFrame = CFrame.new(base + UP * (H + 0.6))
		end
		place(0)
		S.anim(0.35, function(a)
			if tower.Parent then
				place(H * S.ease.back(a))
			end
		end)
		puck.CFrame = CFrame.new(T + UP * 0.4)
		S.fx("uproot", { pos = T, r = 3 })
		S.warn(P, 3.5, 0.85, RED)
		S.show("meter", u, { tx = "FORZA", c = GOLD, dur = 0.8 })
		S.say(u.model, "FORZA...", GOLD, 0.7)
		S.seq({ { 0.85, function()
			if not u.alive then
				return
			end
			-- la botta: crepa fino alla pedana, il dischetto vola su, la pedana catapulta
			S.shake(G.pos(u), 1.5)
			S.fx("line", { c = c, from = S.ground(G.pos(u)) + UP * 0.2, to = P + UP * 0.2, w = 0.6 })
			S.fx("quake", { pos = P, r = 6 })
			S.hit(u, P, 3.8, 12 * k, { knock = 6, up = 50, fx = item.fx, bag = w })
			S.anim(0.35, function(a)
				if puck.Parent then
					puck.CFrame = CFrame.new(T + UP * (0.4 + (H - 0.8) * S.ease.out(a)))
				end
			end, function()
				S.show("label", T + UP * (H + 3), { tx = "DLIN DLON!", c = GOLD, size = 1 })
				S.show("sparkle", T + UP * H, { c = GOLD, n = 12 })
				S.show("label", P + UP * 9, { tx = "FORZUTO!", c = RED, size = 1.2 })
			end)
			S.warn(P, 5.5, 0.9, c)
		end }, { 1.85, function()
			if not u.alive then
				return
			end
			-- ricade: onda d'urto all'atterraggio
			S.show("label", P + UP * 4, { tx = "TUMP!", c = c, size = 1 })
			S.fx("thud", { pos = P, r = 5.5 })
			S.hit(u, P, 5.5, 6 * k, { knock = 18, stun = 0.9, fx = item.fx, bag = w })
		end }, { 2.3, function()
			-- la torre torna sotto terra
			S.anim(0.5, function(a)
				if tower.Parent then
					place(H * (1 - a))
					puck.CFrame = CFrame.new(T + UP * (H - 0.4 - H * a))
				end
			end)
		end } })
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			striker(ps, item, w)
		end,
	}
end
