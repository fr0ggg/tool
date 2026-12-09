-- PEPE E SAPONE (stella O, aura): l'onda che spinge via i nemici resta. In piu' sotto il nemico si allarga
-- una grande pozza d'acqua piena di granelli di pepe che galleggiano, e sopra arriva un flacone di sapone
-- che fa gonfiare una goccia enorme (il cerchio e' l'avviso). "PLIC!": i granelli scappano ai bordi
-- urlando "SCAPPIAMO!" e il nemico vola via con loro. Poi cade una zolletta: "ZUCCHERO!"... e tutti tornano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(120, 190, 240)
	local PEPPER = Color3.fromRGB(30, 30, 30)
	local SOAP = Color3.fromRGB(255, 150, 210)

	local function experiment(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or WATER
		local cS = G.fxColor(item.fx, SOAP)
		local P = S.ground(G.pos(e))
		local L = 3.4
		local R = 9
		local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1, 1), color = cW, mat = "Glass", transp = 0.35, life = L, cf = CFrame.new(P + UP * 0.15) * CFrame.Angles(0, 0, math.pi / 2) })
		S.anim(0.3, function(a)
			pool.Size = Vector3.new(0.3, R * 2 * S.ease.back(a), R * 2 * S.ease.back(a))
		end)
		local grains = {}
		for i = 1, 10 do
			local ang = i * 2.4
			local r0 = 1.5 + (i % 4) * 1.4
			grains[i] = { p = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = item.colors[2] or PEPPER, life = L }), ang = ang, r = r0, r0 = r0 }
		end
		local bottle = S.part({ shape = "Cylinder", size = Vector3.new(3.6, 2.2, 2.2), color = cS, transp = 0.15, life = L })
		local nozzle = S.part({ shape = "Cylinder", size = Vector3.new(0.9, 0.6, 0.6), color = Color3.new(1, 1, 1), life = L })
		local drop = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = cS, mat = "Glass", transp = 0.2, life = L })
		local st = { tilt = 0, dropY = 10, drop = 0.4, cube = nil }
		local top = P + UP * 13
		S.loop(function(dt, t)
			if not pool.Parent then
				return false
			end
			for i = 1, #grains do
				local g = grains[i]
				g.p.CFrame = CFrame.new(P + Vector3.new(math.cos(g.ang + t * 0.3) * g.r, 0.4 + math.sin(t * 4 + i) * 0.08, math.sin(g.ang + t * 0.3) * g.r))
			end
			local bcf = CFrame.new(top) * CFrame.Angles(st.tilt, 0, 0)
			bottle.CFrame = bcf * CFrame.Angles(0, 0, math.pi / 2)
			nozzle.CFrame = bcf * CFrame.new(0, 2.2, 0) * CFrame.Angles(0, 0, math.pi / 2)
			drop.Size = Vector3.new(st.drop, st.drop * 1.15, st.drop)
			drop.CFrame = CFrame.new(P + UP * st.dropY)
			return true
		end, L)
		S.anim(0.3, function(a)
			st.tilt = math.pi * a
		end)
		S.say(top + UP * 3, "UNA GOCCIA...", cS, 0.8)
		S.warn(P, 7, 0.9, cS)
		S.anim(0.8, function(a)
			st.drop = 0.4 + 2.2 * a
		end)
		G.after(0.85, function()
			S.anim(0.25, function(a)
				st.dropY = 10 - 9.4 * a * a
			end, function()
				if not u.alive then
					return
				end
				drop.Transparency = 1
				S.show("label", P + UP * 5, { tx = "PLIC!", c = cS, size = 1.2 })
				S.show("ring", P + UP * 0.5, { c = cS, r = R })
				S.say(grains[1].p, "SCAPPIAMO!", PEPPER, 0.7)
				for i = 1, #grains do
					local g = grains[i]
					S.anim(0.35, function(a)
						g.r = g.r0 + (R - 0.6 - g.r0) * S.ease.out(a)
					end)
				end
				S.hit(u, P, 7, 8 * k, { knock = 42, up = 10, fx = item.fx, bag = bag })
			end)
		end, "pepe goccia")
		G.after(1.6, function()
			S.say(top, "ZUCCHERO!", Color3.new(1, 1, 1), 0.7)
			S.warn(P, R + 3, 0.7, Color3.new(1, 1, 1))
			local cube = S.part({ size = Vector3.new(1.6, 1.6, 1.6), color = Color3.new(1, 1, 1), mat = "Sand", life = L - 1.6 })
			S.fly(cube, top - UP * 2, P + UP * 0.8, 0.6, 0, nil, 1)
		end, "pepe zucchero")
		G.after(2.3, function()
			if not u.alive then
				return
			end
			S.show("label", P + UP * 6, { tx = "TORNATE QUI!", c = PEPPER, size = 1 })
			for i = 1, #grains do
				local g = grains[i]
				local r1 = g.r
				S.anim(0.4, function(a)
					g.r = r1 + (1.2 - r1) * a
				end)
			end
			local _, list = S.hit(u, P, R + 3, 3 * k, { knock = 0, fx = item.fx, bag = bag })
			for i = 1, #list do
				local t = list[i].u
				local back = G.flatDir(G.pos(t), P)
				G.knock(t, back * 30 + UP * 8)
			end
		end, "pepe ritorno")
		G.after(2.9, function()
			S.fade(pool, 0.4)
			S.fade(bottle, 0.4)
			S.fade(nozzle, 0.4)
			for i = 1, #grains do
				S.fade(grains[i].p, 0.4)
			end
		end, "pepe fine")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				experiment(ps, item)
			end, "pepe e sapone")
		end,
	}
end
