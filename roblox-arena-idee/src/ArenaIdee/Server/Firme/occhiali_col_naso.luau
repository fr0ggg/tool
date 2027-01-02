-- OCCHIALI COL NASO (stella O, buff): il travestimento perfetto ti rende invisibile, come sempre. In piu'
-- dalla tua faccia vola via un paio di OCCHIALONI COL NASO E I BAFFI giganti, che si piazza davanti al
-- nemico e muove le sopracciglia: "CHI? IO?". Il nasone si ritira sulla sua molla (il cerchio e' l'avviso)
-- e "BOING!" gli scatta in faccia. Poi gli occhiali gli saltano addosso: ora il travestito e' LUI, e confuso
-- com'e' non sa piu' chi e': "CHI SONO IO?!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(30, 28, 30)
	local SKIN = Color3.fromRGB(240, 175, 150)
	local GLASS = Color3.fromRGB(200, 230, 255)

	local function disguise(ps, item)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or BLACK
		local cN = item.colors[2] or SKIN
		local c = G.fxColor(item.fx, cN)
		local L = 3.6
		local function mk(shape, sz, col, extra)
			return S.part({ shape = shape, size = sz, color = col, mat = "SmoothPlastic", transp = extra, life = L })
		end
		local rims = { mk("Cylinder", Vector3.new(0.3, 1.8, 1.8), cB), mk("Cylinder", Vector3.new(0.3, 1.8, 1.8), cB) }
		local lens = { mk("Cylinder", Vector3.new(0.32, 1.4, 1.4), GLASS, 0.4), mk("Cylinder", Vector3.new(0.32, 1.4, 1.4), GLASS, 0.4) }
		local bridge = mk(nil, Vector3.new(0.6, 0.22, 0.22), cB)
		local brows = { mk(nil, Vector3.new(1.7, 0.45, 0.35), cB), mk(nil, Vector3.new(1.7, 0.45, 0.35), cB) }
		local nose = mk("Ball", Vector3.new(1.3, 1.5, 1.6), cN)
		local tash = { mk(nil, Vector3.new(1.4, 0.4, 0.35), cB), mk(nil, Vector3.new(1.4, 0.4, 0.35), cB) }
		local coils = {}
		for i = 1, 4 do
			coils[i] = mk("Cylinder", Vector3.new(0.12, 0.7, 0.7), Color3.fromRGB(190, 190, 200))
		end
		-- st.ext = quanto e' fuori il naso, st.brow = sopracciglia, st.on = sulla faccia del nemico
		local P = G.pos(e)
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local st = { pos = G.pos(u) + UP * 2, ext = 0, brow = 0, tw = 0, sc = 1, on = false }
		S.loop(function(dt, t)
			if not nose.Parent then
				return false
			end
			local look = d
			if st.on and e.alive then
				st.pos = G.pos(e) + UP * 1.6 - d * 0.9
				look = -d
			end
			local s = st.sc
			local cf = CFrame.lookAt(st.pos, st.pos + look)
			local side = CFrame.Angles(0, math.pi / 2, 0)
			for i = 1, 2 do
				local x = (i == 1) and -1.1 or 1.1
				rims[i].Size = Vector3.new(0.3, 1.8, 1.8) * s
				rims[i].CFrame = cf * CFrame.new(x * s, 0.4 * s, 0) * side
				lens[i].Size = Vector3.new(0.32, 1.4, 1.4) * s
				lens[i].CFrame = rims[i].CFrame
				brows[i].Size = Vector3.new(1.7, 0.45, 0.35) * s
				brows[i].CFrame = cf * CFrame.new(x * s, (1.55 + st.brow) * s, -0.1 * s) * CFrame.Angles(0, 0, -x * 0.15)
				tash[i].Size = Vector3.new(1.4, 0.4, 0.35) * s
				tash[i].CFrame = cf * CFrame.new(x * 0.6 * s, -1.25 * s, -0.7 * s) * CFrame.Angles(0, 0, x * (0.25 + st.tw * math.sin(t * 20)))
			end
			bridge.Size = Vector3.new(0.6, 0.22, 0.22) * s
			bridge.CFrame = cf * CFrame.new(0, 0.4 * s, 0)
			local z = -(0.8 + st.ext)
			nose.Size = Vector3.new(1.3, 1.5, 1.6) * s
			nose.CFrame = cf * CFrame.new(0, -0.4 * s, z * s)
			for i = 1, 4 do
				coils[i].Size = Vector3.new(0.12, 0.7, 0.7) * s
				coils[i].Transparency = (st.ext > 0.3) and 0 or 1
				coils[i].CFrame = cf * CFrame.new(0, -0.4 * s, (z + 0.7) * s * i / 5) * side
			end
			return true
		end, L)
		S.say(st.pos + UP * 2, "TRAVESTIMENTO!", cN, 0.6)
		local from = st.pos
		S.anim(0.45, function(a)
			if e.alive then
				P = G.pos(e)
			end
			st.pos = from:Lerp(P - d * 4.5 + UP * 1.2, S.ease.out(a)) + UP * (3 * 4 * a * (1 - a))
		end)
		S.seq({
			{ 0.5, function()
				S.say(nose, "CHI? IO?", cN, 0.6)
				S.anim(0.5, function(a)
					st.brow = 0.35 * math.abs(math.sin(a * math.pi * 3))
					st.ext = -0.4 * a
				end)
				P = S.ground(P)
				S.warn(P, 3, 0.75, c)
			end },
			{ 1.25, function()
				if not u.alive then
					return
				end
				S.anim(0.12, function(a)
					st.ext = -0.4 + 4.4 * a
				end)
				S.show("label", P + UP * 6, { tx = "BOING!", c = c, size = 1.2 })
				S.hit(u, P, 3, 7 * k, { knock = 26, fx = item.fx, bag = bag })
				st.tw = 0.3
			end },
			{ 1.55, function()
				S.anim(0.4, function(a)
					st.ext = 4 * (1 - S.ease.elastic(a))
				end)
			end },
			{ 1.75, function()
				if not (u.alive and e.alive) then
					return
				end
				P = S.ground(G.pos(e))
				S.warn(P, 3.2, 0.6, cB)
				S.say(nose, "ORA TOCCA A TE!", cN, 0.5)
			end },
			{ 2.35, function()
				if not u.alive then
					return
				end
				st.on = true
				st.sc = 0.55
				st.tw = 0
				S.fx("poof", { c = cN, pos = P + UP * 2, r = 2.5 })
				S.show("label", P + UP * 6, { tx = "CHI SONO IO?!", c = cN, size = 1 })
				S.show("glyphs", P + UP * 4, { tx = "?", c = c, n = 5, mode = "spin" })
				local _, got = S.hit(u, P, 3.2, 5 * k, { knock = 0, fx = item.fx, bag = bag })
				for i = 1, #got do
					S.status(got[i].u, "confuse", 1.6, 1, u)
				end
			end },
			{ 3.3, function()
				for _, p in ipairs({ rims[1], rims[2], lens[1], lens[2], bridge, brows[1], brows[2], nose, tash[1], tash[2], coils[1], coils[2], coils[3], coils[4] }) do
					S.fade(p, 0.25)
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
			G.after(0.15, function()
				disguise(ps, item)
			end, "occhiali_col_naso")
		end,
	}
end
