-- SAGUARO (stella N, strike): il cactus altissimo che spunta e crolla in avanti resta. In piu' alle spalle
-- del nemico spunta un secondo saguaro, piu' piccolo e con gli occhioni dolci, che spalanca le braccia:
-- "ABBRACCIO GRATIS!" (il cerchio e' l'avviso). Lo stringe forte forte... "AHIA! AHIA!". Il cactus
-- arrossisce, gli sboccia in testa un fiore rosa, "OPS... SCUSA!", e per l'imbarazzo si scrolla tutto:
-- le spine lasche schizzano intorno e spingono via chi gli sta vicino.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(70, 140, 70)
	local PINK = Color3.fromRGB(255, 120, 170)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cG = item.colors[1] or GREEN
			local cD = item.colors[2] or Color3.fromRGB(40, 100, 50)
			local c = G.fxColor(item.fx, cG)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local fwd = -d
				local side = Vector3.new(-d.Z, 0, d.X)
				local Q = P + d * 2.8
				local L = 3.4
				local H = 8
				local st = { y = -H - 2, hug = 0, flower = 0, shake = 0 }
				local trunk = S.part({ shape = "Cylinder", size = Vector3.new(H, 2.6, 2.6), color = cG, mat = "Grass", life = L })
				local dome = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.6, 2.6), color = cG, mat = "Grass", life = L })
				local flower = S.part({ shape = "Ball", size = Vector3.new(0.2, 0.2, 0.2), color = PINK, life = L })
				local arm, fore, eye = {}, {}, {}
				for i = 1, 2 do
					arm[i] = S.part({ shape = "Cylinder", size = Vector3.new(3, 1.4, 1.4), color = cD, mat = "Grass", life = L })
					fore[i] = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 1.3, 1.3), color = cD, mat = "Grass", life = L })
					eye[i] = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = Color3.fromRGB(25, 25, 25), life = L })
				end
				local function seg(p, a, b)
					p.CFrame = CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.pi / 2, 0)
				end
				S.loop(function(dt, t)
					if not trunk.Parent then
						return false
					end
					local j = side * math.sin(t * 40) * 0.25 * st.shake
					local B = Q + UP * st.y + j
					trunk.CFrame = CFrame.new(B + UP * (H / 2)) * CFrame.Angles(0, 0, math.pi / 2)
					dome.CFrame = CFrame.new(B + UP * H)
					local f = st.flower
					flower.Size = Vector3.new(0.2 + 1.6 * f, 0.2 + 1.6 * f, 0.2 + 1.6 * f)
					flower.CFrame = CFrame.new(B + UP * (H + 1.1))
					local h = st.hug
					for i = 1, 2 do
						local sg = (i == 1) and 1 or -1
						local sh = B + UP * 4.6 + side * sg * 1.1
						local da = (side * sg * 0.7 + UP * 0.7) * (1 - h) + (fwd * 0.85 + side * sg * 0.3) * h
						local el = sh + da.Unit * 2.6
						local df = UP * (1 - h) + (fwd * 0.3 - side * sg * 0.9) * h
						seg(arm[i], sh, el)
						seg(fore[i], el, el + df.Unit * 2.4)
						eye[i].CFrame = CFrame.new(B + UP * 6.4 + side * sg * 0.55 + fwd * 1.15)
					end
					return S.alive(rec)
				end, L)
				S.anim(0.35, function(a)
					st.y = (-H - 2) * (1 - S.ease.back(a))
				end)
				S.fx("uproot", { pos = Q, r = 3 })
				S.say(Q + UP * (H + 2.5), "ABBRACCIO GRATIS!", cG, 0.9)
				S.warn(P, 3.8, 0.9, c)
				-- l'abbraccio
				G.after(0.9, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.anim(0.18, function(a)
						st.hug = S.ease.out(a)
					end, function()
						if not S.alive(rec) then
							return
						end
						S.show("label", P + UP * 6, { tx = "STRIIINGI!", c = cG, size = 1.1 })
						S.show("glyphs", P + UP * 3, { tx = "♥", c = PINK, n = 6, mode = "burst" })
						S.hit(u, P, 3.8, 11 * k, { knock = 0, stun = 0.9, fx = item.fx, bag = rec })
						S.say(P + UP * 4, "AHIA! AHIA!", Color3.new(1, 1, 1), 0.8)
					end)
				end, "saguaro abbraccio")
				-- arrossisce e si scrolla
				G.after(1.5, function()
					if not S.alive(rec) then
						return
					end
					S.anim(0.3, function(a)
						st.flower = S.ease.back(a)
					end)
					S.say(Q + UP * (H + 3), "OPS... SCUSA!", PINK, 0.8)
					S.warn(Q, 6, 0.75, c)
					st.shake = 1
				end, "saguaro scusa")
				G.after(2.25, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					st.shake = 0
					S.anim(0.15, function(a)
						st.hug = 1 - a
					end)
					S.show("label", Q + UP * 5, { tx = "SCROLLATINA!", c = cG, size = 1 })
					S.show("props", Q + UP * 4, { mode = "wedge", c = cD, c2 = Color3.fromRGB(240, 240, 200), n = 14, size = 0.3 })
					S.fx("spikes", { pos = Q, r = 6, c = cG })
					S.hit(u, Q, 6, 6 * k, { knock = 34, up = 10, fx = item.fx, bag = rec })
				end, "saguaro spine")
				G.after(2.85, function()
					S.anim(0.45, function(a)
						st.y = (-H - 2) * a * a
					end)
				end, "saguaro giu")
			end, "saguaro")
		end,
	}
end
