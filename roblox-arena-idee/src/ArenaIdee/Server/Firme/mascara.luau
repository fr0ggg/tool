-- MASCARA (stella S, shoot): gli schizzi neri che fanno buio restano. Al primo colpo e poi ogni quattro accanto
-- al nemico spunta lo SCOVOLINO del mascara gigante, nero e viola: "UN PO' DI VOLUME?". Fa due pennellate dal
-- basso verso l'alto, "SU!" e "SU!" (ogni volta il cerchio avvisa), che lo sollevano un pochino, e a ogni passata
-- attorno a lui spuntano dal pavimento CIGLIONE nere lunghissime e curve. Alla fine le ciglia fanno un bel
-- battito tutte insieme, "VOLUME!": il colpo di vento lo spazza via in alto, e lo scovolino rientra nel tubetto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local INK = Color3.fromRGB(25, 20, 30)
	local VIOLET = Color3.fromRGB(140, 70, 190)
	local SHINE = Color3.fromRGB(220, 190, 255)
	local NL = 6

	local function go(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		w.lashT = G.now() + 3.3
		local k = S.mul(item)
		local bag = { item = item }
		local cI = item.colors[1] or INK
		local cV = item.colors[2] or VIOLET
		local c = G.fxColor(item.fx, cV)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.3
		local handle = S.part({ shape = "Cylinder", size = Vector3.new(4, 0.8, 0.8), color = cV, mat = "Metal", life = L })
		local brush = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 1.1, 1.1), color = cI, mat = "Fabric", life = L })
		local rings = {}
		for i = 1, 3 do
			rings[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.18, 1.7, 1.7), color = cI, mat = "Fabric", life = L })
		end
		local lashes = {}
		for i = 1, NL do
			lashes[i] = S.part({ shape = "Wedge", size = Vector3.new(0.25, 0.1, 0.9), color = cI, life = L })
		end
		-- wy = altezza dello scovolino, wx = distanza di lato, grow[i] = ciglia spuntate, flap = battito
		local st = { wy = 12, wx = 3.2, grow = {}, flap = 0, spin = 0 }
		S.loop(function(dt, t)
			if not handle.Parent then
				return false
			end
			st.spin = st.spin + dt * 12
			local base = CFrame.new(P + side * st.wx + UP * st.wy) * CFrame.Angles(0, 0, math.pi / 2)
			handle.CFrame = base * CFrame.new(-2, 0, 0)
			brush.CFrame = base * CFrame.new(1.4, 0, 0) * CFrame.Angles(st.spin, 0, 0)
			for i = 1, 3 do
				rings[i].CFrame = base * CFrame.new(0.6 + i * 0.6, 0, 0)
			end
			for i = 1, NL do
				local g = st.grow[i] or 0
				local a = (i - (NL + 1) / 2) * 0.5
				local out = (CFrame.lookAt(P, P - d) * CFrame.Angles(0, a, 0)).LookVector
				local root = P + out * 2.6
				local h = math.max(0.1, 4.2 * g)
				local tilt = 0.35 + 0.5 * g + st.flap * math.abs(math.sin(t * 22))
				lashes[i].Size = Vector3.new(0.25, h, 0.9)
				lashes[i].CFrame = CFrame.lookAt(root, root + out) * CFrame.Angles(tilt, 0, 0) * CFrame.new(0, h / 2, 0)
			end
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.wy = 12 - 10 * S.ease.out(a)
		end, function()
			S.say(brush, "UN PO' DI VOLUME?", cV, 0.7)
		end)
		local function stroke(t0, n)
			G.after(t0 - 0.65, function()
				if u.alive then
					S.warn(P, 3, 0.65, c)
					st.wy = 0.3
					st.wx = 3.2
				end
			end, "mascara avviso")
			G.after(t0, function()
				if not (u.alive and w.item == item) then
					return
				end
				S.anim(0.3, function(a)
					st.wy = 0.3 + 7 * a
					st.wx = 3.2 - 1.8 * math.sin(a * math.pi)
				end, function()
					st.wy = 2
				end)
				S.show("label", P + UP * 6, { tx = "SU!", c = cV, size = 0.9 })
				S.hit(u, P, 3, 3 * k, { knock = 3, up = 10, fx = item.fx, bag = bag })
				for i = 1, NL do
					if (n == 1 and i % 2 == 1) or (n == 2 and i % 2 == 0) then
						S.anim(0.35, function(a)
							st.grow[i] = S.ease.back(a)
						end)
					end
				end
			end, "mascara pennellata")
		end
		stroke(1.0, 1)
		stroke(1.75, 2)
		S.seq({
			{ 2.05, function()
				if u.alive then
					S.warn(P, 4.5, 0.75, cV)
					S.say(P + UP * 6, "E ORA... UN BATTITO!", cV, 0.6)
				end
			end },
			{ 2.8, function()
				if not (u.alive and w.item == item) then
					return
				end
				st.flap = 0.9
				S.show("label", P + UP * 7, { tx = "VOLUME!", c = cV, size = 1.3 })
				S.show("glyphs", P + UP * 3, { tx = "~", c = SHINE, n = 10, r = 3, mode = "burst" })
				local list = S.targets(u.team, P, 4.5)
				for i = 1, #list do
					S.hitOne(u, list[i].u, 6 * k, { knock = 26, up = 18, fx = item.fx, bag = bag })
				end
				S.anim(0.3, function(a)
					st.wy = 2 - 8 * a
				end)
			end },
			{ 3.05, function()
				S.fade(handle, 0.2)
				S.fade(brush, 0.2)
				for i = 1, 3 do
					S.fade(rings[i], 0.2)
				end
				for i = 1, NL do
					S.fade(lashes[i], 0.2)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.lashT or 0) then
				return
			end
			go(ps, item, w)
		end,
	}
end
