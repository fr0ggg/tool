-- VASO DI FIORI (stella L, strike): sopra il nemico compare un BALCONE con il vaso sul bordo. Il fiore si
-- sporge a guardare giu': "CHI C'E' LAGGIU'?". Il vaso traballa ("OPS...", il cerchio e' l'avviso) e cade:
-- "TONK!". Il vaso e' intero e il fiore, offeso, cresce di colpo come una pianta di fagioli: "CRESCI!",
-- e lo solleva in alto sul suo stelo. Lassu' gli fa il solletico col polline... "ETCIU!", e lo spara via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BRICK = Color3.fromRGB(190, 90, 55)
	local LEAF = Color3.fromRGB(70, 170, 70)
	local STONE = Color3.fromRGB(215, 210, 195)
	local POLLEN = Color3.fromRGB(255, 220, 60)
	local PETAL = Color3.fromRGB(255, 120, 170)
	local VERT = CFrame.Angles(0, 0, math.pi / 2)
	local H = 15

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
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
				local L = 3.8
				local F = CFrame.lookAt(P, P - d)
				local wall = S.part({ size = Vector3.new(7, 6, 0.5), cf = F * CFrame.new(0, H + 2.6, 4.7), color = STONE, mat = "Concrete", life = L, transp = 0.2 })
				local slab = S.part({ size = Vector3.new(7, 0.6, 3.6), cf = F * CFrame.new(0, H - 0.3, 2.7), color = STONE, mat = "Concrete", life = L })
				local rail = S.part({ size = Vector3.new(7, 0.3, 0.3), cf = F * CFrame.new(0, H + 2.2, 1), color = Color3.fromRGB(40, 40, 45), mat = "Metal", life = L })
				local posts = {}
				for i = 1, 2 do
					posts[i] = S.part({ size = Vector3.new(0.25, 2.2, 0.25), cf = F * CFrame.new((i == 1) and -3.3 or 3.3, H + 1.1, 1), color = Color3.fromRGB(40, 40, 45), mat = "Metal", life = L })
				end
				-- la mensolina appesa fuori dalla ringhiera, col vaso sopra (proprio sopra il nemico)
				local shelf = S.part({ size = Vector3.new(2.8, 0.2, 2.8), cf = F * CFrame.new(0, H + 0.9, 0), color = Color3.fromRGB(40, 40, 45), mat = "Metal", life = L })
				local pot = S.part({ shape = "Cylinder", size = Vector3.new(2, 2.6, 2.6), color = cB, mat = "Slate", life = L })
				local soil = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 2.3, 2.3), color = Color3.fromRGB(80, 50, 30), life = L })
				local stem = S.part({ size = Vector3.new(0.3, 2, 0.3), color = cL, life = L })
				local head = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = POLLEN, life = L })
				local petals = {}
				for i = 1, 5 do
					petals[i] = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = PETAL, life = L })
				end
				-- pot = base del vaso; lean = il fiore si sporge; tall = altezza dello stelo; big = fiore gigante
				local st = { pot = P + UP * (H + 1), wob = 0, lean = 0, tall = 2, big = 1, sway = 0 }
				S.loop(function(dt, t)
					if not pot.Parent then
						return false
					end
					local w = math.sin(t * 30) * 0.18 * st.wob
					local base = CFrame.new(st.pot) * CFrame.fromAxisAngle(Vector3.new(-d.Z, 0, d.X), w)
					pot.CFrame = base * CFrame.new(0, 1, 0) * VERT
					soil.CFrame = base * CFrame.new(0, 1.95, 0) * VERT
					local tilt = st.lean + math.sin(t * 6) * 0.15 * st.sway
					local s0 = st.pot + UP * 2
					local sf = CFrame.lookAt(s0, s0 + d) * CFrame.Angles(tilt, 0, 0)
					local top = s0 + sf.UpVector * st.tall
					stem.Size = Vector3.new(0.3 * st.big, st.tall, 0.3 * st.big)
					stem.CFrame = sf * CFrame.new(0, st.tall / 2, 0)
					local hb = 1.3 * st.big
					head.Size = Vector3.new(hb, hb, hb)
					head.CFrame = CFrame.new(top)
					for i = 1, 5 do
						local a = i * math.pi * 2 / 5 + t
						local off = Vector3.new(-d.Z, 0, d.X) * math.cos(a) + UP * math.sin(a)
						petals[i].Size = Vector3.new(1.1, 1.1, 1.1) * st.big
						petals[i].CFrame = CFrame.new(top + off * hb * 0.75 - d * 0.1)
					end
					return true
				end, L)
				S.say(head, "CHI C'E' LAGGIU'?", PETAL, 0.9)
				S.anim(0.3, function(a)
					st.lean = 0.7 * a
				end)
				S.seq({
					{ 0.35, function()
						st.wob = 1
						S.warn(P, 4, 0.95, c)
						S.say(pot, "OPS...", cB, 0.6)
					end },
					{ 0.85, function()
						st.wob = 0
						local from = st.pot
						S.anim(0.45, function(a)
							st.pot = from:Lerp(P, a * a)
							st.lean = 0.7 * (1 - a)
						end)
					end },
					{ 1.3, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "TONK!", c = cB, size = 1.2 })
						S.fx("thud", { pos = P, r = 4 })
						S.hit(u, P, 4, 5 * k, { knock = 6, stun = 0.8, fx = item.fx, bag = rec })
					end },
					{ 1.45, function()
						S.say(head, "CRESCI!", cL, 0.6)
						S.warn(P, 3.5, 0.6, cL)
						S.fx("uproot", { pos = P, r = 3 })
					end },
					{ 1.8, function()
						S.anim(0.25, function(a)
							st.tall = 2 + 8 * S.ease.out(a)
							st.big = 1 + 1.2 * a
						end)
					end },
					{ 2.05, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("props", P + UP * 2, { mode = "wedge", c = cL, c2 = PETAL, n = 8, size = 0.5 })
						S.hit(u, P, 3.5, 3 * k, { knock = 2, up = 34, fx = item.fx, bag = rec })
						st.sway = 1
						S.warn(P, 5, 0.65, c)
						S.say(head, "...ah... AH...", POLLEN, 0.6)
					end },
					{ 2.7, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 13, { tx = "ETCIU!", c = c, size = 1.4 })
						S.show("smoke", P + UP * 10, { c = c, n = 8 })
						local _, list = S.hit(u, P + UP * 6, 5, 4 * k, { knock = 18, fx = item.fx, bag = rec })
						for i = 1, #(list or {}) do
							S.status(list[i].u, "confuse", 1.2, 1, u)
						end
					end },
					{ 3.2, function()
						S.fade(wall, 0.4)
						S.fade(slab, 0.4)
						S.fade(rail, 0.4)
						S.fade(posts[1], 0.4)
						S.fade(posts[2], 0.4)
						S.fade(shelf, 0.4)
						S.fade(pot, 0.4)
						S.fade(soil, 0.4)
						S.fade(stem, 0.4)
						S.fade(head, 0.4)
						for i = 1, 5 do
							S.fade(petals[i], 0.4)
						end
					end },
				})
			end, "vaso_di_fiori")
		end,
	}
end
