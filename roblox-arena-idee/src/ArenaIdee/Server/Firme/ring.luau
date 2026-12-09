-- RING DI PUGILATO (stella S, build): il ring che chiude il nemico arriva come sempre. In piu' attorno a lui
-- spuntano quattro paletti con le corde di un secondo ring, piccolino. Le corde diventano ELASTICI: quella
-- dietro di lui si tende all'indietro, "TIRA... TIRA...", si illumina (l'avviso) e lo rimbalza in avanti,
-- "BOING!"; poi quella davanti lo rimanda indietro, "BOING!". Al terzo giro tutte e quattro le corde si
-- abbassano insieme e lo sparano in alto come un trampolino: "FUORI DAL QUADRATO!". Poi il ring si richiude.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local POST = Color3.fromRGB(230, 230, 235)
	local RED = Color3.fromRGB(220, 50, 50)
	local BLUE = Color3.fromRGB(50, 90, 220)
	local R = 5

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cA = item.colors[1] or BLUE
			local cB = item.colors[2] or RED
			local c = G.fxColor(item.fx, cB)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = Vector3.new(0, 0, -1)
				end
				local sd = Vector3.new(-d.Z, 0, d.X)
				local L = 3.4
				-- angoli in ordine: dietro-sx, dietro-dx, davanti-dx, davanti-sx (dietro = lontano da te)
				local corner = { P + d * R - sd * R, P + d * R + sd * R, P - d * R + sd * R, P - d * R - sd * R }
				local posts, ropes = {}, {}
				for i = 1, 4 do
					posts[i] = S.part({ shape = "Cylinder", size = Vector3.new(4, 0.5, 0.5), color = (i % 2 == 0) and cA or cB, mat = "Metal", life = L })
					ropes[2 * i - 1] = S.part({ size = Vector3.new(0.25, 0.25, 1), color = POST, life = L })
					ropes[2 * i] = S.part({ size = Vector3.new(0.25, 0.25, 1), color = POST, life = L })
				end
				-- lato i va dall'angolo i all'angolo i+1; b[i] = quanto la corda si piega verso il centro
				local st = { rise = -4, b = { 0, 0, 0, 0 }, h = 2.5, lean = 0 }
				S.loop(function()
					if not posts[1].Parent then
						return false
					end
					for i = 1, 4 do
						local q = corner[i]:Lerp(P, st.lean) + UP * st.rise
						posts[i].CFrame = CFrame.new(q + UP * 2) * CFrame.Angles(0, 0, math.pi / 2)
					end
					for i = 1, 4 do
						local a = corner[i]:Lerp(P, st.lean) + UP * (st.rise + st.h)
						local b = corner[i % 4 + 1]:Lerp(P, st.lean) + UP * (st.rise + st.h)
						local m = (a + b) / 2
						local inward = G.flatDir(m, P)
						m = m + inward * st.b[i] * (1 - st.lean)
						local r1, r2 = ropes[2 * i - 1], ropes[2 * i]
						r1.Size = Vector3.new(0.25, 0.25, (m - a).Magnitude + 0.1)
						r1.CFrame = CFrame.lookAt((a + m) / 2, m)
						r2.Size = Vector3.new(0.25, 0.25, (b - m).Magnitude + 0.1)
						r2.CFrame = CFrame.lookAt((m + b) / 2, b)
					end
					return true
				end, L)
				S.anim(0.3, function(a)
					st.rise = -4 * (1 - S.ease.back(a))
				end)
				S.show("label", P + UP * 5, { tx = "TOC TOC TOC TOC", c = POST, size = 0.8 })
				local function glow(i, on)
					ropes[2 * i - 1].Material = on and Enum.Material.Neon or Enum.Material.SmoothPlastic
					ropes[2 * i].Material = ropes[2 * i - 1].Material
					ropes[2 * i - 1].Color = on and c or POST
					ropes[2 * i].Color = ropes[2 * i - 1].Color
				end
				local function stretch(i, word)
					glow(i, true)
					S.say(P + UP * 6, word, c, 0.5)
					S.anim(0.55, function(a)
						st.b[i] = -3 * S.ease.out(a)
					end)
				end
				local function snap(i, hitPos, dmg)
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.anim(0.18, function(a)
						st.b[i] = -3 + (3 + R * 0.9) * a
					end, function()
						S.anim(0.4, function(a)
							st.b[i] = R * 0.9 * (1 - S.ease.elastic(a))
						end)
						glow(i, false)
					end)
					S.show("label", P + UP * 4, { tx = "BOING!", c = cA, size = 1 })
					S.hit(u, hitPos, 4.5, dmg, { knock = 18, fx = item.fx, bag = rec })
				end
				S.seq({
					{ 0.3, function()
						stretch(1, "TIRA... TIRA...")
						S.warn(P, 4, 0.6, c)
					end },
					{ 0.9, function()
						snap(1, P + d * 2.2, 5 * k)
					end },
					{ 1.2, function()
						stretch(3, "E DI QUA!")
						S.warn(P, 4, 0.6, c)
					end },
					{ 1.8, function()
						snap(3, P - d * 2.2, 5 * k)
					end },
					{ 2.0, function()
						for i = 1, 4 do
							glow(i, true)
						end
						S.anim(0.6, function(a)
							st.h = 2.5 - 1.8 * S.ease.out(a)
						end)
						S.warn(P, R, 0.65, c)
					end },
					{ 2.65, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.25, function(a)
							st.h = 0.7 + 3.3 * S.ease.out(a)
						end)
						S.show("label", P + UP * 7, { tx = "FUORI DAL QUADRATO!", c = cB, size = 1.3 })
						S.fx("jump", { c = c, pos = P })
						S.hit(u, P, R, 9 * k, { knock = 10, up = 26, fx = item.fx, bag = rec })
					end },
					{ 3.0, function()
						for i = 1, 4 do
							glow(i, false)
						end
						S.anim(0.35, function(a)
							st.lean = 0.85 * a
							st.rise = -4 * a
						end)
					end },
				})
			end, "ring")
		end,
	}
end
