-- STIVALI MAGNETICI (stella Q, buff): incollato a terra come sempre, non ti sposta niente. Ma gli stivali
-- sono TROPPO magnetici: "ZZZMMM...", e dal fondo dell'arena, dietro al nemico, arrivano volando verso di te
-- tutte le cose di ferro dei dintorni: una padella, una chiave inglese, un ferro di cavallo e per ultima
-- un'ANCORA da nave (la corsia per terra e i cerchi sono l'avviso). Passano dritte attraverso il nemico e
-- "CLANG! CLANG! CLANG!" ti si appiccicano agli stivali. Tu scuoti i piedi: "TROPPO ATTRAENTE!", e via tutto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local IRON = Color3.fromRGB(70, 70, 80)
	local STEEL = Color3.fromRGB(185, 190, 200)
	local RED = Color3.fromRGB(220, 50, 50)

	-- le cose di ferro: { dimensioni, spostamento } per ogni pezzo
	local SHAPES = {
		{ { Vector3.new(0.25, 2, 2), CFrame.new(), "Cylinder" }, { Vector3.new(0.25, 0.25, 1.8), CFrame.new(0, 0, 1.8) } },
		{ { Vector3.new(0.3, 0.3, 2.4), CFrame.new() }, { Vector3.new(1, 0.3, 0.5), CFrame.new(0, 0, -1.3) } },
		{ { Vector3.new(0.35, 0.35, 1.6), CFrame.new(-0.6, 0, 0) }, { Vector3.new(0.35, 0.35, 1.6), CFrame.new(0.6, 0, 0) }, { Vector3.new(1.55, 0.35, 0.35), CFrame.new(0, 0, 0.8) } },
		{ { Vector3.new(0.45, 3.4, 0.45), CFrame.new() }, { Vector3.new(2, 0.4, 0.4), CFrame.new(0, 1.2, 0) }, { Vector3.new(3, 0.45, 0.45), CFrame.new(0, -1.6, 0) }, { Vector3.new(0.45, 0.9, 0.45), CFrame.new(-1.4, -1.2, 0) }, { Vector3.new(0.45, 0.9, 0.45), CFrame.new(1.4, -1.2, 0) } },
	}
	local NAMES = { "PADELLA?", "CHIAVE INGLESE?", "FERRO DI CAVALLO?", "UN'ANCORA?!" }

	local function act(ps, item)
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
		local cR = item.colors[1] or RED
		local c = G.fxColor(item.fx, cR)
		local Q = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(Q, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local O = P + d * 16
		local len = (O - Q).Magnitude
		S.part({ size = Vector3.new(1.2, 0.08, len), cf = CFrame.lookAt((O + Q) / 2 + UP * 0.06, Q + UP * 0.06), color = c, neon = true, transp = 0.55, life = 3.1 })
		S.say(G.pos(u) + UP * 5, "ZZZMMM...", cR, 0.8)
		S.show("glyphs", u, { tx = "~", c = cR, n = 10 })
		S.show("ring", Q + UP, { c = cR, c2 = STEEL, r = 4, n = 3 })
		local objs = {}
		for i = 1, 4 do
			local o = { parts = {}, pos = O + UP * 2.5, spin = 0, stuck = false, foot = side * ((i % 2 == 0) and 0.9 or -0.9) + d * ((i - 2.5) * 0.4) }
			for j, sh in ipairs(SHAPES[i]) do
				o.parts[j] = { S.part({ size = sh[1], shape = sh[3], color = (i == 2) and STEEL or IRON, mat = "Metal", transp = 1, life = 3.9 }), sh[2] }
			end
			objs[i] = o
		end
		S.loop(function(dt, t)
			if not objs[1].parts[1][1].Parent then
				return false
			end
			for i = 1, 4 do
				local o = objs[i]
				if o.stuck and u.alive then
					o.pos = S.ground(G.pos(u)) + UP * 0.6 + o.foot
				end
				local cf = CFrame.new(o.pos) * CFrame.Angles(o.spin, t * 2 + i, math.sin(t * 15 + i) * 0.15)
				for j = 1, #o.parts do
					o.parts[j][1].CFrame = cf * o.parts[j][2]
				end
			end
			return true
		end, 3.9)
		local function pull(i, t0)
			local o = objs[i]
			local start = O + side * ((i - 2.5) * 0.8) + UP * 2.5
			G.after(t0, function()
				if not u.alive then
					return
				end
				o.pos = start
				for j = 1, #o.parts do
					o.parts[j][1].Transparency = 0
				end
				S.say(start + UP * 2, NAMES[i], STEEL, 0.6)
				S.warn(P, (i == 4) and 3.4 or 2.6, 0.7, c)
			end, "stivali cosa")
			G.after(t0 + 0.7, function()
				if not u.alive then
					return
				end
				local seen = {}
				local last = o.pos
				S.anim(0.35, function(a)
					o.pos = start:Lerp(Q + UP * 1.5, a)
					o.spin = a * 8
					S.sweep(u, last, o.pos, (i == 4) and 2.6 or 1.9, ((i == 4) and 8 or 3) * k, { knock = (i == 4) and 16 or 6, stun = (i == 4) and 0.6 or nil, fx = item.fx, bag = bag }, seen)
					last = o.pos
				end, function()
					o.stuck = true
					o.spin = 0
					S.show("label", Q + UP * (5 + i * 0.5), { tx = "CLANG!", c = STEEL, size = 0.8 + i * 0.12 })
					S.fx("pop", { c = STEEL, pos = Q + UP, r = 1.5 })
				end)
			end, "stivali tira")
		end
		pull(1, 0.3)
		pull(2, 0.75)
		pull(3, 1.2)
		pull(4, 1.75)
		G.after(3.1, function()
			if not u.alive then
				return
			end
			S.say(G.pos(u) + UP * 5, "TROPPO ATTRAENTE!", cR, 0.8)
			for i = 1, 4 do
				local o = objs[i]
				o.stuck = false
				local p0 = o.pos
				local out = (side * math.cos(i * 1.6) + d * math.sin(i * 1.6)) * 6
				S.anim(0.5, function(a)
					o.pos = p0 + out * a + UP * (5 * math.sin(a * math.pi))
					o.spin = a * 6
				end, function()
					for j = 1, #o.parts do
						S.fade(o.parts[j][1], 0.25)
					end
				end)
			end
		end, "stivali scuoti")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				act(ps, item)
			end, "stivali_magnetici")
		end,
	}
end
