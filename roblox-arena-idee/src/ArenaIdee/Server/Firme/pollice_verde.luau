-- POLLICE VERDE (stella N, buff): tu e gli amici rifiorite come piante curate, come sempre. In piu' sopra
-- il nemico arriva una MANONA VERDE da giardiniere che lo sfida alla GUERRA DEI POLLICI: "UNO, DUE, TRE,
-- QUATTRO... DICHIARO GUERRA!", il pollicione dondola di qua e di la'. Poi la mano si gira e lo schiaccia
-- giu' (il cerchio e' l'avviso): "PRESO!", conta fino a tre e con un colpetto lo manda via: "VINTO!".
-- Dove il pollice ha premuto, nel prato spuntano subito quattro fiorellini.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(70, 175, 70)
	local NAIL = Color3.fromRGB(205, 240, 190)
	local WHITE = Color3.fromRGB(245, 245, 240)

	local function duel(ps, item)
		local u = ps.unit
		if not (u and u.alive) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or GREEN
		local c2 = item.colors[2] or NAIL
		local c = G.fxColor(item.fx, cG)
		local L = 3.4
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local st = { pos = G.pos(u) + UP * 5, flip = 0, wig = 0 }
		local fist = S.part({ size = Vector3.new(4, 3.4, 3.4), color = cG, mat = "Fabric", life = L })
		local cuff = S.part({ shape = "Cylinder", size = Vector3.new(1, 4, 4), color = WHITE, mat = "Fabric", life = L })
		local thumb = S.part({ shape = "Cylinder", size = Vector3.new(3.2, 1.5, 1.5), color = cG, mat = "Fabric", life = L })
		local nail = S.part({ size = Vector3.new(1, 0.9, 0.2), color = c2, life = L })
		local fing = {}
		for i = 1, 4 do
			fing[i] = S.part({ shape = "Cylinder", size = Vector3.new(3.8, 0.95, 0.95), color = cG, mat = "Fabric", life = L })
		end
		S.loop(function()
			if not fist.Parent then
				return false
			end
			local cf = CFrame.lookAt(st.pos, st.pos + d) * CFrame.Angles(0, 0, st.flip)
			fist.CFrame = cf
			cuff.CFrame = cf * CFrame.new(0, -2, 0) * CFrame.Angles(0, 0, math.pi / 2)
			for i = 1, 4 do
				fing[i].CFrame = cf * CFrame.new(0, 1.15 - (i - 1) * 0.8, -1.7)
			end
			local base = cf * CFrame.new(0, 1.7, 0.4) * CFrame.Angles(0, 0, st.wig)
			thumb.CFrame = base * CFrame.new(0, 1.5, 0) * CFrame.Angles(0, 0, math.pi / 2)
			nail.CFrame = base * CFrame.new(0, 2.6, -0.7)
			return true
		end, L)
		local from = st.pos
		S.anim(0.4, function(a)
			st.pos = from:Lerp(P + UP * 8, S.ease.out(a))
		end)
		-- la conta della sfida: il pollice dondola
		local words = { "UNO!", "DUE!", "TRE!", "QUATTRO!" }
		for i = 1, 4 do
			G.after(0.3 + i * 0.18, function()
				st.wig = (i % 2 == 1) and 0.5 or -0.5
				S.show("label", P + UP * 13, { tx = words[i], c = cG, size = 0.7 })
			end, "pollice conta")
		end
		G.after(1.1, function()
			st.wig = 0
			S.say(P + UP * 12, "DICHIARO GUERRA!", cG, 0.7)
			S.warn(P, 4, 0.7, c)
		end, "pollice sfida")
		-- si gira e schiaccia
		G.after(1.3, function()
			S.anim(0.2, function(a)
				st.flip = math.pi * a
			end)
		end, "pollice gira")
		G.after(1.6, function()
			local p0 = st.pos
			S.anim(0.2, function(a)
				st.pos = p0:Lerp(P + UP * 5.2, a * a)
			end, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "PRESO!", c = c, size = 1.2 })
				S.show("count", P + UP * 9, { n = 3, tx = "VINTO!", c = cG, dur = 0.9 })
				S.shake(P, 0.4)
				S.hit(u, P, 4, 9 * k, { knock = 0, stun = 1.1, fx = item.fx, bag = bag })
				S.warn(P, 4.5, 0.9, c)
			end)
		end, "pollice schiaccia")
		-- il colpetto finale e i fiori
		G.after(2.75, function()
			if not u.alive then
				return
			end
			S.anim(0.15, function(a)
				st.wig = -1.3 * a
				st.pos = (P + UP * 5.2):Lerp(P + UP * 6.5, a)
			end)
			S.say(P + UP * 10, "VINTO!", cG, 0.8)
			S.fx("pop", { pos = P + UP * 1.5, r = 4, c = c })
			S.hit(u, P, 4.5, 7 * k, { knock = 40, up = 18, fx = item.fx, bag = bag })
			local side = Vector3.new(-d.Z, 0, d.X)
			for i = 1, 4 do
				local a = i * math.pi / 2
				local q = P + (d * math.cos(a) + side * math.sin(a)) * 1.6
				local stem = S.part({ size = Vector3.new(0.2, 0.1, 0.2), color = Color3.fromRGB(50, 130, 50), life = 2.2 })
				local head = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 0.1, 0.1), color = (i % 2 == 0) and c2 or WHITE, life = 2.2 })
				S.anim(0.4, function(b)
					local h = 1.4 * S.ease.back(b)
					stem.Size = Vector3.new(0.2, math.max(0.1, h), 0.2)
					stem.CFrame = CFrame.new(q + UP * (h / 2))
					head.Size = Vector3.new(0.3, 1.2 * b + 0.1, 1.2 * b + 0.1)
					head.CFrame = CFrame.new(q + UP * (h + 0.1)) * CFrame.Angles(0, 0, math.pi / 2)
				end)
			end
		end, "pollice vinto")
		G.after(3.05, function()
			S.fade(fist, 0.3)
			S.fade(cuff, 0.3)
			S.fade(thumb, 0.3)
			S.fade(nail, 0.3)
			for i = 1, 4 do
				S.fade(fing[i], 0.3)
			end
		end, "pollice via")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				duel(ps, item)
			end, "pollice_verde")
		end,
	}
end
