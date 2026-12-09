-- VASO DI FIORI (stella L, strike): accanto al nemico compare un BALCONE con il vaso sul bordo. Il fiore si
-- sporge a guardare giu': "CHI C'E' LAGGIU'?". Il vaso traballa ("OPS...", il cerchio e' l'avviso) e cade
-- di fianco a lui: "TONK!", la botta fa tremare tutto. Il vaso e' intero e il fiore cresce di colpo,
-- enorme... ma ha sete: "SETE...", si affloscia e piega la testa fin sopra il nemico. Arriva un
-- annaffiatoio volante e gli da' da bere: "AAAH!", il fiore si raddrizza di scatto e lo sbalza in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BRICK = Color3.fromRGB(190, 90, 55)
	local LEAF = Color3.fromRGB(70, 170, 70)
	local STONE = Color3.fromRGB(215, 210, 195)
	local POLLEN = Color3.fromRGB(255, 220, 60)
	local PETAL = Color3.fromRGB(255, 120, 170)
	local WATER = Color3.fromRGB(90, 180, 250)
	local VERT = CFrame.Angles(0, 0, math.pi / 2)
	local H = 15

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local cB = item.colors[1] or BRICK
			local cL = item.colors[2] or LEAF
			local c = G.fxColor(item.fx, POLLEN)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local V = P + side * 3.6
				local L = 3.6
				local F = CFrame.lookAt(V, V - side)
				local wall = S.part({ size = Vector3.new(7, 6, 0.5), cf = F * CFrame.new(0, H + 2.6, 4.7), color = STONE, mat = "Concrete", life = L, transp = 0.2 })
				local slab = S.part({ size = Vector3.new(7, 0.6, 3.6), cf = F * CFrame.new(0, H - 0.3, 2.7), color = STONE, mat = "Concrete", life = L })
				local rail = S.part({ size = Vector3.new(7, 0.3, 0.3), cf = F * CFrame.new(0, H + 2.2, 1), color = Color3.fromRGB(40, 40, 45), mat = "Metal", life = L })
				local shelf = S.part({ size = Vector3.new(2.8, 0.2, 2.8), cf = F * CFrame.new(0, H + 0.9, 0), color = Color3.fromRGB(40, 40, 45), mat = "Metal", life = L })
				local pot = S.part({ shape = "Cylinder", size = Vector3.new(2, 2.6, 2.6), color = cB, mat = "Slate", life = L })
				local soil = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 2.3, 2.3), color = Color3.fromRGB(80, 50, 30), life = L })
				local stem = S.part({ size = Vector3.new(0.3, 2, 0.3), color = cL, life = L })
				local neck = S.part({ size = Vector3.new(0.3, 1, 0.3), color = cL, life = L })
				local head = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = POLLEN, life = L })
				local petals = {}
				for i = 1, 5 do
					petals[i] = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = PETAL, life = L })
				end
				-- low = stelo dritto, high = collo che si piega verso il nemico (th), big = fiore gigante
				local st = { pot = V + UP * (H + 1), wob = 0, th = 0.6, low = 1, high = 1, big = 1 }
				S.loop(function(dt, t)
					if not pot.Parent then
						return false
					end
					local w = math.sin(t * 30) * 0.18 * st.wob
					local base = CFrame.new(st.pot) * CFrame.fromAxisAngle(d, w)
					pot.CFrame = base * CFrame.new(0, 1, 0) * VERT
					soil.CFrame = base * CFrame.new(0, 1.95, 0) * VERT
					local s0 = st.pot + UP * 2
					local s1 = s0 + UP * st.low
					local ax = UP * math.cos(st.th) - side * math.sin(st.th)
					local top = s1 + ax * st.high
					stem.Size = Vector3.new(0.3 * st.big, st.low, 0.3 * st.big)
					stem.CFrame = CFrame.new((s0 + s1) / 2)
					neck.Size = Vector3.new(0.3 * st.big, st.high, 0.3 * st.big)
					neck.CFrame = CFrame.lookAt((s1 + top) / 2, top, d) * CFrame.Angles(math.pi / 2, 0, 0)
					local hb = 1.3 * st.big
					head.Size = Vector3.new(hb, hb, hb)
					head.CFrame = CFrame.new(top)
					for i = 1, 5 do
						local a = i * math.pi * 2 / 5 + t
						local off = d * math.cos(a) + UP * math.sin(a)
						petals[i].Size = Vector3.new(1.1, 1.1, 1.1) * st.big
						petals[i].CFrame = CFrame.new(top + off * hb * 0.75)
					end
					return true
				end, L)
				S.say(head, "CHI C'E' LAGGIU'?", PETAL, 0.9)
				S.seq({
					{ 0.35, function()
						st.wob = 1
						S.warn(V, 4.6, 0.95, c)
						S.say(pot, "OPS...", cB, 0.6)
					end },
					{ 0.85, function()
						st.wob = 0
						local from = st.pot
						S.anim(0.45, function(a)
							st.pot = from:Lerp(V, a * a)
						end)
					end },
					{ 1.3, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", V + UP * 6, { tx = "TONK!", c = cB, size = 1.2 })
						S.fx("thud", { pos = V, r = 4 })
						S.shake(V, 0.4)
						S.hit(u, V, 4.6, 6 * k, { knock = 6, stun = 0.6, fx = item.fx, bag = rec })
						S.fade(wall, 0.5)
						S.fade(slab, 0.5)
						S.fade(rail, 0.5)
						S.fade(shelf, 0.5)
					end },
					{ 1.4, function()
						S.say(head, "CRESCI!", cL, 0.5)
						S.fx("uproot", { pos = V, r = 3 })
						S.anim(0.25, function(a)
							st.low = 1 + 5 * S.ease.out(a)
							st.high = 1 + 4.2 * S.ease.out(a)
							st.big = 1 + 1.3 * a
							st.th = 0.6 * (1 - a)
						end)
					end },
					{ 1.7, function()
						if not S.alive(rec) then
							return
						end
						-- ha sete: il collo si affloscia fin sopra il nemico
						S.say(head, "SETE...", POLLEN, 0.7)
						S.warn(P, 3.6, 0.85, c)
						S.anim(0.4, function(a)
							st.th = 2.35 * S.ease.out(a)
						end)
					end },
					{ 1.85, function()
						if not S.alive(rec) then
							return
						end
						-- l'annaffiatoio volante: secchiello + beccuccio, e le gocce
						local can = S.part({ size = Vector3.new(1.8, 1.8, 1.4), color = Color3.fromRGB(80, 160, 120), mat = "Metal", life = 1.2 })
						local spout = S.part({ size = Vector3.new(0.35, 0.35, 2.2), color = Color3.fromRGB(80, 160, 120), mat = "Metal", life = 1.2 })
						local at = V + UP * 9 + d * 2.5
						S.anim(0.6, function(a)
							local cf = CFrame.lookAt(at, at - d) * CFrame.Angles(-0.7 * math.min(1, a * 3), 0, 0)
							can.CFrame = cf
							spout.CFrame = cf * CFrame.new(0, 0.3, -1.6) * CFrame.Angles(0.5, 0, 0)
						end, function()
							S.fade(can, 0.2)
							S.fade(spout, 0.2)
						end)
						for i = 1, 4 do
							local drop = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = WATER, transp = 0.2, life = 0.6 })
							G.after(0.08 * i, function()
								if drop.Parent then
									S.fly(drop, at - d * 2.2, V + UP * 2.5, 0.3, 0)
								end
							end, "vaso gocce")
						end
					end },
					{ 2.55, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(head, "AAAH!", PETAL, 0.6)
						S.anim(0.18, function(a)
							st.th = 2.35 - 2.65 * a
						end, function()
							S.anim(0.3, function(a)
								st.th = -0.3 * (1 - a)
							end)
						end)
						S.show("props", P + UP * 3, { mode = "wedge", c = cL, c2 = PETAL, n = 8, size = 0.5 })
						S.hit(u, P, 3.6, 9 * k, { knock = 10, up = 32, fx = item.fx, bag = rec })
					end },
					{ 3.1, function()
						for _, p in ipairs({ pot, soil, stem, neck, head }) do
							S.fade(p, 0.4)
						end
						for i = 1, 5 do
							S.fade(petals[i], 0.4)
						end
					end },
				})
			end, "vaso_di_fiori")
		end,
	}
end
