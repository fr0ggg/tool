-- PALMA DEL RESORT (stella P, uproot): sradichi la palma e la scagli, come sempre. In piu' accanto al nemico
-- atterra una seconda palma, quella a bordo piscina con la ciambella rosa attorno al tronco: "STONC!". Le
-- foglie cominciano a girare come un ventilatore, "CHE ARIETTA..." (il cerchio e' l'avviso), sempre piu'
-- veloci finche' "TROPPA ARIA!": il vortice lo solleva e gli fa girare la testa. Poi la palma decolla come
-- un elicottero e se ne va, e la folata lo butta lontano: "ARIA DI VACANZA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BARK = Color3.fromRGB(150, 105, 60)
	local LEAF = Color3.fromRGB(60, 170, 70)
	local PINK = Color3.fromRGB(255, 120, 180)
	local NF = 6

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cB = item.colors[1] or BARK
			local cL = item.colors[2] or LEAF
			local c = G.fxColor(item.fx, Color3.fromRGB(150, 230, 255))
			G.after(0.25, function()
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
				local B = S.ground(P + side * 4)
				local L = 3.6
				local trunk = {}
				for j = 1, 4 do
					trunk[j] = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 1.2 - j * 0.08, 1.2 - j * 0.08), color = cB, mat = "Wood", life = L })
				end
				local fronds = {}
				for i = 1, NF do
					fronds[i] = S.part({ size = Vector3.new(1.3, 0.2, 5.5), color = cL, mat = "Grass", life = L })
				end
				local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 2.6, 2.6), color = PINK, life = L })
				local nut = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = Color3.fromRGB(110, 70, 40), life = L })
				local st = { h = 30, spin = 0, spd = 0.6, droop = 0.45, sway = 0 }
				S.loop(function(dt, t)
					if not ring.Parent then
						return false
					end
					st.spin = st.spin + dt * st.spd
					local base = B + UP * st.h
					local p = base
					for j = 1, 4 do
						local lean = side * (0.15 * j * j * 0.1) + side * math.sin(t * 2) * 0.05 * j
						local q = base + UP * (j * 2.5) + lean
						local mid = (p + q) / 2
						trunk[j].CFrame = CFrame.lookAt(mid, q) * CFrame.Angles(0, math.pi / 2, 0)
						p = q
					end
					local top = p + UP * 0.3
					for i = 1, NF do
						fronds[i].CFrame = CFrame.new(top) * CFrame.Angles(0, st.spin + i * 2 * math.pi / NF, 0) * CFrame.Angles(-st.droop, 0, 0) * CFrame.new(0, 0, -2.7)
					end
					ring.CFrame = CFrame.new(base + UP * 2.4) * CFrame.Angles(0, 0, math.pi / 2 + 0.15)
					nut.CFrame = CFrame.new(top - UP * 0.7 + side * 0.5)
					return S.alive(rec)
				end, L)
				S.anim(0.35, function(a)
					st.h = 30 * (1 - a * a)
				end, function()
					S.show("label", B + UP * 12, { tx = "STONC!", c = cB, size = 1.2 })
					S.fx("thud", { pos = B, r = 3 })
				end)
				S.seq({
					{ 0.45, function()
						S.say(B + UP * 12, "CHE ARIETTA...", cL, 0.8)
						S.warn(P, 4.5, 1.2, c)
						S.anim(1.2, function(a)
							st.spd = 0.6 + 22 * a * a
							st.droop = 0.45 * (1 - a) + 0.05
						end)
						S.fx("vortex", { c = c, pos = P, r = 4.5, time = 1.4 })
					end },
					{ 1.65, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "TROPPA ARIA!", c = c, size = 1.2 })
						local _, list = S.hit(u, P, 4.5, 6 * k, { knock = 0, up = 18, fx = item.fx, bag = rec })
						for i = 1, #(list or {}) do
							S.status(list[i].u, "confuse", 1)
						end
						S.warn(B, 7, 0.9, c)
					end },
					{ 1.9, function()
						S.say(B + UP * 14, "ARIA DI VACANZA!", PINK, 0.8)
						S.anim(1.4, function(a)
							st.h = 18 * a * a
							st.spd = 22 + 10 * a
						end)
					end },
					{ 2.55, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.fx("blast", { c = c, pos = B, r = 7 })
						S.show("smoke", B + UP, { c = Color3.fromRGB(235, 220, 180), n = 6 })
						S.hit(u, B, 7, 8 * k, { knock = 26, up = 8, fx = item.fx, bag = rec })
					end },
					{ 3.1, function()
						for j = 1, 4 do
							S.fade(trunk[j], 0.4)
						end
						for i = 1, NF do
							S.fade(fronds[i], 0.4)
						end
						S.fade(ring, 0.4)
						S.fade(nut, 0.4)
					end },
				})
			end, "palma_del_resort")
		end,
	}
end
