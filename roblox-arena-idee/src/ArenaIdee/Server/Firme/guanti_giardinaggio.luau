-- GUANTI DA GIARDINAGGIO (stella Q, buff): con i guanti spessi i colpi quasi non ti fanno niente, come
-- sempre. In piu' i due GUANTONI volano dietro al nemico ad afferrare un'erbaccia testarda: "E' ATTACCATA
-- BENE...". Tirano, tirano (la striscia sotto il nemico e' l'avviso)... e "SRRRAAAP!": la radice lunghissima
-- si strappa da terra come una cerniera, proprio sotto i suoi piedi, e lo fa volare. I guanti cadono
-- all'indietro con l'erbaccia in mano: "PRESA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLOVE = Color3.fromRGB(110, 180, 70)
	local CUFF = Color3.fromRGB(245, 205, 60)
	local WEED = Color3.fromRGB(90, 140, 50)
	local ROOT = Color3.fromRGB(170, 130, 85)
	local SOIL = Color3.fromRGB(85, 60, 40)

	local function bar(p, a, b, w)
		local len = (b - a).Magnitude
		if len < 0.05 then
			return
		end
		p.Size = Vector3.new(w, w, len)
		p.CFrame = CFrame.lookAt((a + b) / 2, b)
	end

	local function weed(ps, item)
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
		local cG = item.colors[1] or GLOVE
		local cY = item.colors[2] or CUFF
		local c = G.fxColor(item.fx, ROOT)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local W = P + d * 6
		local R = P - d * 6
		local L = 3.2
		local gloves = {}
		for j = 1, 2 do
			gloves[j] = {
				palm = S.part({ size = Vector3.new(1.6, 1.8, 0.8), color = cG, mat = "Fabric", life = L }),
				cuff = S.part({ shape = "Cylinder", size = Vector3.new(1, 1.6, 1.6), color = cY, mat = "Fabric", life = L }),
			}
		end
		local leaves = S.part({ shape = "Ball", size = Vector3.new(2.4, 1.6, 2.4), color = WEED, mat = "Grass", life = L })
		local stalk = S.part({ size = Vector3.new(0.4, 0.4, 1), color = WEED, life = L })
		local root = S.part({ size = Vector3.new(0.6, 0.6, 0.6), color = ROOT, mat = "Wood", transp = 1, life = L })
		-- st.g = dove sono i guanti; st.tug = quanto tirano; st.rip = quanta radice e' gia' fuori (0..1)
		local st = { g = G.pos(u) + UP * 3, tug = 0, rip = 0, back = 0 }
		S.loop(function(dt, t)
			if not leaves.Parent then
				return false
			end
			local top = W + UP * (1.2 + st.tug * 1.5 + st.back * 2) + d * (st.tug * 0.8 + st.back * 3)
			leaves.CFrame = CFrame.new(top + UP * 0.6) * CFrame.Angles(0, t * 2, math.sin(t * 9) * 0.2 * st.tug)
			bar(stalk, W, top, 0.4)
			local gp = st.g
			if st.tug > 0 or st.back > 0 then
				gp = top + d * 0.6
			end
			for j = 1, 2 do
				local s = (j == 1) and 0.9 or -0.9
				local q = gp + side * s
				local cf = CFrame.lookAt(q, q - d) * CFrame.Angles(st.back * 0.8, 0, s * 0.4)
				gloves[j].palm.CFrame = cf
				gloves[j].cuff.CFrame = cf * CFrame.new(0, 0, 1) * CFrame.Angles(0, math.pi / 2, 0)
			end
			if st.rip > 0 then
				root.Transparency = 0
				local a = W:Lerp(R, st.rip) + UP * 0.4
				bar(root, W + UP * 0.4, a, 0.6)
			end
			return u.alive
		end, L)
		S.fly(gloves[1].palm, G.pos(u) + UP * 3, W + UP * 2, 0.5, 4)
		S.anim(0.5, function(a)
			st.g = (G.pos(u) + UP * 3):Lerp(W + UP * 2, a) + UP * (16 * a * (1 - a))
		end)
		S.seq({
			{ 0.55, function()
				if not u.alive then
					return
				end
				S.say(W + UP * 5, "E' ATTACCATA BENE...", cY, 0.8)
				local lane = S.part({ size = Vector3.new(4, 0.1, 12), color = c, neon = true, transp = 0.55, life = 1.3 })
				lane.CFrame = CFrame.lookAt(P + UP * 0.08, R + UP * 0.08)
				S.warn(P, 3, 1.3, c)
				S.anim(1, function(a)
					st.tug = 0.5 + 0.5 * math.sin(a * math.pi * 5)
				end)
			end },
			{ 1.6, function()
				st.tug = 1
				S.say(W + UP * 5, "TIRA!", cY, 0.4)
			end },
			{ 1.85, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "SRRRAAAP!", c = c, size = 1.3 })
				local seen = {}
				local last = W
				S.anim(0.4, function(a)
					st.rip = a
					local q = W:Lerp(R, a)
					if a > 0.1 then
						S.show("props", q + UP * 0.5, { mode = "cube", c = SOIL, n = 1, size = 0.4 })
					end
					S.sweep(u, last + UP, q + UP, 2.6, 9 * k, { up = 18, knock = 6, fx = item.fx, bag = bag }, seen)
					last = q
				end)
			end },
			{ 2.3, function()
				S.anim(0.4, function(a)
					st.back = a
				end)
				S.say(W + UP * 6, "PRESA!", cG, 0.7)
				S.show("smoke", W + UP, { c = SOIL, n = 3, r = 1.5 })
			end },
			{ 2.85, function()
				for j = 1, 2 do
					S.fade(gloves[j].palm, 0.3)
					S.fade(gloves[j].cuff, 0.3)
				end
				for _, p in ipairs({ leaves, stalk, root }) do
					S.fade(p, 0.3)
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
			G.after(0.1, function()
				weed(ps, item)
			end, "guanti_giardinaggio")
		end,
	}
end
