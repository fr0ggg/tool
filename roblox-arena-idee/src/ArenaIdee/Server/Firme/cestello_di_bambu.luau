-- CESTELLO DI BAMBU (stella T, shield): ti chiudi nel cestello e fuori resta solo il vapore, come sempre.
-- In piu' un secondo cestello corre saltellando sotto i piedi del nemico, "SALI A BORDO!" (il cerchio e'
-- l'avviso), e lo imbarca. Il coperchio si alza, il vapore tiepido sale e si gonfia in una nuvola tonda
-- legata con quattro cordini: il cestello diventa la cesta di una MONGOLFIERA A VAPORE e si stacca da terra,
-- "SI VOLA!". Poi la nuvola fa "PUFF!", il nemico schizza in alto e il cestello ricade a terra: "TOC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BAMBOO = Color3.fromRGB(215, 180, 110)
	local BAND = Color3.fromRGB(160, 120, 65)
	local STEAM = Color3.fromRGB(250, 250, 250)

	local function go(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or BAMBOO
		local cN = item.colors[2] or BAND
		local c = G.fxColor(item.fx, STEAM)
		local U = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(U, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.1
		local flat = CFrame.Angles(0, 0, math.pi / 2)
		local body = S.part({ shape = "Cylinder", size = Vector3.new(2.2, 5, 5), color = cB, mat = "Wood", life = L })
		local bands = {}
		for i = 1, 2 do
			bands[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 5.2, 5.2), color = cN, mat = "Wood", life = L })
		end
		local lid = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 5.2, 5.2), color = cN, mat = "Wood", life = L })
		local cloud, ropes = {}, {}
		for i = 1, 3 do
			cloud[i] = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = STEAM, transp = 0.2, life = L })
		end
		local DIRS = { d, side, -d, -side }
		for i = 1, 4 do
			ropes[i] = S.part({ size = Vector3.new(0.12, 0.12, 1), color = cN, mat = "Fabric", transp = 1, life = L })
		end
		-- pos = dove sta il cestello, h = quanto e' sollevato, lid = coperchio (0..1), cl = nuvola (0..1)
		local st = { pos = U + d * 3, h = 0, lid = 0, cl = 0 }
		S.loop(function(dt, tt)
			if not body.Parent then
				return false
			end
			local base = st.pos + UP * (1.1 + st.h)
			body.CFrame = CFrame.new(base) * flat
			bands[1].CFrame = CFrame.new(base + UP * 0.65) * flat
			bands[2].CFrame = CFrame.new(base - UP * 0.65) * flat
			local hinge = base + UP * 1.2 + d * 2.5
			lid.CFrame = CFrame.fromMatrix(hinge, side, UP) * CFrame.Angles(-math.rad(115) * st.lid, 0, 0) * CFrame.new(0, 0, 2.5) * flat
			local top = base + UP * (3 + 5 * st.cl) + side * math.sin(tt * 2) * 0.3
			local sz = 0.6 + 4.2 * st.cl
			cloud[1].Size = Vector3.new(sz * 1.3, sz, sz * 1.3)
			cloud[1].CFrame = CFrame.new(top)
			for j = 2, 3 do
				local sgn = (j == 2) and 1 or -1
				cloud[j].Size = Vector3.new(sz * 0.8, sz * 0.8, sz * 0.8)
				cloud[j].CFrame = CFrame.new(top + side * sgn * sz * 0.55 - UP * sz * 0.1)
			end
			for i = 1, 4 do
				local a = base + UP * 1.1 + DIRS[i] * 2.4
				local b = top - UP * sz * 0.4 + DIRS[i] * sz * 0.35
				local v = b - a
				ropes[i].Transparency = (st.cl > 0.15 and not st.pop) and 0 or 1
				ropes[i].Size = Vector3.new(0.12, 0.12, math.max(0.2, v.Magnitude))
				if v.Magnitude > 0.05 then
					ropes[i].CFrame = CFrame.lookAt((a + b) / 2, b)
				end
			end
			return u.alive
		end, L)
		S.say(u.model, "SALI A BORDO!", cB, 0.9)
		S.warn(P, 3.5, 0.95, c)
		local from = st.pos
		S.anim(0.6, function(a)
			st.pos = from:Lerp(P, a)
			st.h = math.abs(math.sin(a * math.pi * 3)) * 1.2
		end)
		S.seq({
			{ 0.95, function()
				if not u.alive then
					return
				end
				st.h = 0
				S.show("label", P + UP * 6, { tx = "IMBARCATO!", c = cN, size = 1 })
				S.hit(u, P, 3.5, 5 * k, { knock = 0, stun = 1.3, fx = item.fx, bag = bag })
				S.anim(0.25, function(a)
					st.lid = a
				end)
				S.show("smoke", P + UP * 3, { c = STEAM, n = 6 })
				S.anim(1, function(a)
					st.cl = S.ease.out(a)
				end)
				S.warn(P, 4, 1.05, c)
			end },
			{ 1.2, function()
				S.say(cloud[1], "SI VOLA!", cB, 0.8)
				S.anim(0.8, function(a)
					st.h = 4 * S.ease.inOut(a)
				end)
			end },
			{ 1.25, function()
				S.hit(u, P, 3.5, 0, { knock = 0, up = 9, bag = bag })
			end },
			{ 1.55, function()
				S.hit(u, P, 3.5, 0, { knock = 0, up = 9, bag = bag })
			end },
			{ 2.0, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 11, { tx = "PUFF!", c = STEAM, size = 1.4 })
				S.fx("poof", { c = STEAM, pos = P + UP * 10, r = 5 })
				S.hit(u, P, 4, 8 * k, { knock = 14, up = 24, fx = item.fx, bag = bag })
				for i = 1, 3 do
					S.fade(cloud[i], 0.2)
				end
				st.pop = true
				S.anim(0.3, function(a)
					st.h = 4 * (1 - a * a)
					st.lid = 1 - a
				end, function()
					S.show("label", P + UP * 4, { tx = "TOC!", c = cN, size = 0.8 })
					S.shake(P, 0.6)
				end)
			end },
			{ 2.65, function()
				S.fade(body, 0.3)
				S.fade(lid, 0.3)
				for i = 1, 2 do
					S.fade(bands[i], 0.3)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				go(ps, item)
			end, "cestello_di_bambu")
		end,
	}
end
