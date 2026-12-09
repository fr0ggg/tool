-- CIGLIA (stella O, aura): sbatti le ciglia con aria innocente e chi ti sta vicino si incanta, come sempre.
-- In piu' una ciglia lunghissima ti si stacca, "OPS! UNA CIGLIA!", e ti scende sul dito. "ESPRIMI UN
-- DESIDERIO!": ci soffi sopra, "FFFU!", e lei vola come una piuma fino al nemico, a zig zag tra le
-- scintille. Sopra di lui (il cerchio e' l'avviso) diventa una STELLA CADENTE che gli piomba addosso:
-- "DESIDERIO ESAUDITO!", e il nemico resta incantato a guardare le stelline.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(30, 25, 35)
	local PINK = Color3.fromRGB(255, 140, 200)
	local STAR = Color3.fromRGB(255, 230, 100)

	local function wish(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cL = item.colors[1] or BLACK
		local cP = item.colors[2] or PINK
		local c = G.fxColor(item.fx, cP)
		local L = 3.4
		-- la ciglia: tre pezzetti che fanno una curva
		local segs = {}
		for i = 1, 3 do
			segs[i] = S.part({ size = Vector3.new(0.16, 0.16, 1.1), color = cL, life = L })
		end
		local star = S.part({ shape = "Ball", size = Vector3.new(0.2, 0.2, 0.2), color = STAR, neon = true, transp = 1, life = L })
		local st = { pos = (u.root.CFrame * CFrame.new(0.3, 1.6, -0.6)).Position, roll = 0, spin = 0, scale = 1 }
		S.loop(function(dt, t)
			if not segs[1].Parent then
				return false
			end
			local cf = CFrame.new(st.pos) * CFrame.Angles(0, st.spin, st.roll + math.sin(t * 5) * 0.3)
			local s = st.scale
			local p = cf
			for i = 1, 3 do
				segs[i].Size = Vector3.new(0.16, 0.16, 1.1) * s
				p = p * CFrame.Angles(0.45, 0, 0)
				segs[i].CFrame = p * CFrame.new(0, 0, -0.5 * s)
				p = p * CFrame.new(0, 0, -1 * s)
			end
			star.CFrame = CFrame.new(st.pos)
			return true
		end, L)
		S.say(u.model, "OPS! UNA CIGLIA!", cP, 0.7)
		-- scende piano sul dito
		local p0 = st.pos
		S.anim(0.4, function(a)
			if u.alive and u.root then
				local hand = (u.root.CFrame * CFrame.new(1.2, 0.6, -1.6)).Position
				st.pos = p0:Lerp(hand, S.ease.inOut(a)) + Vector3.new(math.sin(a * 9) * 0.3, 0, 0)
				st.spin = a * 2
			end
		end)
		local e, P
		S.seq({
			{ 0.45, function()
				if not u.alive then
					return
				end
				S.say(u.model, "ESPRIMI UN DESIDERIO!", cP, 0.8)
				S.show("sparkle", st.pos, { c = STAR, n = 6 })
			end },
			{ 0.65, function()
				if not u.alive then
					return
				end
				e = S.enemy(u, 50)
				S.show("label", G.pos(u) + UP * 5, { tx = "FFFU!", c = cP, size = 0.9 })
				-- vola come una piuma, a zig zag, dietro al nemico
				local from = st.pos
				S.anim(0.6, function(a)
					local goal = ((e and e.alive) and G.pos(e) or S.front(u, 14)) + UP * 9
					local fd = G.flatDir(from, goal)
					local side = Vector3.new(-fd.Z, 0, fd.X)
					st.pos = from:Lerp(goal, S.ease.inOut(a)) + side * math.sin(a * 14) * 1.2 * (1 - a) + UP * math.sin(a * math.pi) * 2
					st.roll = math.sin(a * 14) * 0.8
					st.spin = 2 + a * 6
					st.scale = 1 + a * 1.2
				end)
			end },
			{ 0.95, function()
				S.show("sparkle", st.pos, { c = cP, n = 8 })
			end },
			{ 1.25, function()
				if not u.alive then
					return
				end
				-- sopra il nemico: diventa una stella cadente (il cerchio resta fermo)
				P = S.ground((e and e.alive) and G.pos(e) or (st.pos - UP * 9))
				S.warn(P, 4.5, 0.7, c)
				star.Transparency = 0
				S.anim(0.25, function(a)
					star.Size = Vector3.new(1, 1, 1) * (0.2 + 2.6 * a)
					st.scale = 2.2 * (1 - a)
				end, function()
					for i = 1, 3 do
						segs[i].Transparency = 1
					end
				end)
				S.say(P + UP * 11, "DESIDERIO!", STAR, 0.5)
			end },
			{ 1.5, function()
				if not P then
					return
				end
				local from = st.pos
				S.anim(0.45, function(a)
					st.pos = from:Lerp(P + UP * 1, a * a)
				end)
			end },
			{ 1.95, function()
				if not (u.alive and P) then
					return
				end
				S.show("label", P + UP * 7, { tx = "DESIDERIO ESAUDITO!", c = STAR, size = 1.2 })
				S.show("firework", P + UP * 2, { c = STAR, c2 = cP, n = 3 })
				S.flash(P + UP * 2, STAR, 6)
				S.shake(P, 0.4)
				local n, list = S.hit(u, P, 4.5, 12 * k, { knock = 12, up = 8, fx = item.fx, bag = bag })
				for i = 1, n do
					S.status(list[i].u, "charm", 1.4)
				end
				S.show("glyphs", P + UP * 4, { tx = "★", c = STAR, n = 6 })
				S.fade(star, 0.3)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.05, function()
				wish(ps, item)
			end, "ciglia")
		end,
	}
end
