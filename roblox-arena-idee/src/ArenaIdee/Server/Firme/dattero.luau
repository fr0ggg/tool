-- DATTERO (stella S, buff): un morso dolcissimo ti cura e ti fa correre, come sempre. In piu' accanto al
-- nemico spunta di colpo una PALMA da datteri, con il grappolo che pende lassu' in cima: "TUTTI LASSU'!".
-- Poi la palma fa un bell'INCHINO verso di lui e il grappolo pesante comincia a dondolare come un pendolo
-- (il cerchio e' l'avviso): "DONDOLO!", avanti e indietro, passandogli addosso. Al terzo giro il grappolo
-- si stacca, "STACCATO!", piove sul nemico in un mucchio di datteri e la palma si raddrizza di scatto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BARK = Color3.fromRGB(140, 100, 60)
	local RING = Color3.fromRGB(95, 65, 40)
	local LEAF = Color3.fromRGB(70, 150, 60)
	local DATE = Color3.fromRGB(120, 60, 30)
	local LEN = 14
	local ROPE = 8.5
	local ND = 6
	local NF = 6
	local vert = CFrame.Angles(0, 0, math.pi / 2)

	local function go(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cD = item.colors[1] or DATE
		local cB = item.colors[2] or BARK
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 200, 90))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local B = S.ground(P + Vector3.new(-d.Z, 0, d.X) * 7)
		local F = CFrame.lookAt(B, P)
		local R0 = CFrame.lookAt(Vector3.new(), G.flatDir(B, P))
		local tilt = math.asin(math.min(0.95, (P - B).Magnitude / LEN))
		local L = 3.4
		local trunk = S.part({ shape = "Cylinder", size = Vector3.new(LEN, 1.3, 1.3), color = cB, mat = "Wood", life = L })
		local rings, fronds, dates = {}, {}, {}
		for i = 1, 3 do
			rings[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 1.45, 1.45), color = RING, mat = "Wood", life = L })
		end
		for i = 1, NF do
			fronds[i] = S.part({ size = Vector3.new(0.8, 0.15, 5), color = LEAF, mat = "Grass", life = L })
		end
		local stem = S.part({ size = Vector3.new(0.25, ROPE, 0.25), color = RING, life = L })
		for i = 1, ND do
			dates[i] = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.7, 1.3), color = cD, life = L })
		end
		-- y = quanto e' spuntata, bow = inchino (0..1), phi = angolo del pendolo, drop = grappolo staccato
		local st = { y = 0, bow = 0, phi = 0, drop = nil, last = nil, seen = {} }
		local bottom = P
		S.loop(function(dt, t)
			if not trunk.Parent then
				return false
			end
			local T = F * CFrame.new(0, -LEN * (1 - st.y), 0) * CFrame.Angles(-tilt * st.bow, 0, 0)
			trunk.CFrame = T * CFrame.new(0, LEN / 2, 0) * vert
			for i = 1, 3 do
				rings[i].CFrame = T * CFrame.new(0, i * 3.4, 0) * vert
			end
			local C = (T * CFrame.new(0, LEN, 0)).Position
			for i = 1, NF do
				local a = i * math.pi * 2 / NF
				fronds[i].CFrame = CFrame.new(C) * CFrame.Angles(0, a, 0) * CFrame.Angles(0.35 + math.sin(t * 3 + i) * 0.08, 0, 0) * CFrame.new(0, 0, -2.4)
			end
			local sf = CFrame.new(C) * R0 * CFrame.Angles(st.phi, 0, 0)
			stem.CFrame = sf * CFrame.new(0, -ROPE / 2, 0)
			bottom = st.drop or (sf * CFrame.new(0, -ROPE, 0)).Position
			for i = 1, ND do
				local a = i * math.pi * 2 / ND
				dates[i].CFrame = CFrame.new(bottom + Vector3.new(math.cos(a) * 0.8, (i % 2) * 0.9, math.sin(a) * 0.8))
			end
			stem.Transparency = st.drop and 1 or 0
			if st.last and st.swing and u.alive then
				S.sweep(u, st.last, bottom, 2.4, 4 * k, { knock = 14, fx = item.fx, bag = bag }, st.seen)
			end
			st.last = bottom
			return u.alive
		end, L)
		S.anim(0.4, function(a)
			st.y = S.ease.back(a)
		end, function()
			S.say(fronds[1], "TUTTI LASSU'!", cD, 0.8)
		end)
		S.warn(P, 3.5, 1.35, c)
		S.seq({
			{ 0.45, function()
				S.say(trunk, "INCHINO!", cB, 0.6)
				S.anim(0.45, function(a)
					st.bow = S.ease.out(a)
					st.phi = -0.9 * a
				end)
			end },
			{ 1.0, function()
				S.say(P + UP * 7, "DONDOLO!", cD, 0.8)
				st.swing = true
				S.anim(1.25, function(a)
					local w = a * 1.25
					local ph = -0.9 * math.cos(w * math.pi * 2 / 1.0)
					if (ph > 0) ~= (st.phi > 0) then
						st.seen = {}
					end
					st.phi = ph
				end)
			end },
			{ 1.6, function()
				S.warn(P, 4, 0.65, c)
			end },
			{ 2.25, function()
				st.swing = false
				st.drop = bottom
				S.anim(0.25, function(a)
					st.drop = bottom:Lerp(P + UP * 0.8, a)
					st.bow = 1 - S.ease.back(a)
				end)
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "STACCATO!", c = cD, size = 1.1 })
				S.show("props", P + UP * 2, { mode = "ball", c = cD, n = 8, size = 0.6 })
				S.hit(u, P, 4, 6 * k, { knock = 10, up = 14, fx = item.fx, bag = bag })
			end },
			{ 3.0, function()
				S.fade(trunk, 0.3)
				S.fade(stem, 0.3)
				for i = 1, 3 do
					S.fade(rings[i], 0.3)
				end
				for i = 1, NF do
					S.fade(fronds[i], 0.3)
				end
				for i = 1, ND do
					S.fade(dates[i], 0.3)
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
			end, "dattero")
		end,
	}
end
