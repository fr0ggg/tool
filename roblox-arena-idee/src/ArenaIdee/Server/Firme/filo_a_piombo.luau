-- FILO A PIOMBO (stella T, strike): il piombino che cade perfettamente in verticale resta. In piu' sopra
-- il nemico resta appeso un PIOMBINO gigante che non vuole saperne di stare fermo: "DOV'E' LA VERTICALE?".
-- Comincia a girargli attorno in tondo, sempre piu' stretto, e il filo gli si avvolge addosso come un
-- lazo (il cerchio e' l'avviso): "GIRA... GIRA...", e lui resta legato come un salame. Poi "TROVATA!":
-- il filo si riavvolge di scatto verso l'alto come uno yo-yo e lo tira su in aria: "ZIIIP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BRASS = Color3.fromRGB(205, 165, 70)
	local LINE = Color3.fromRGB(240, 235, 215)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.9
			rec.expires = G.now() + 3.9
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cB = item.colors[1] or BRASS
				local cL = item.colors[2] or LINE
				local c = G.fxColor(item.fx, Color3.fromRGB(255, 220, 90))
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir or Vector3.new(0, 0, -1)
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local A = P + UP * 18
				local L = 3.4
				local bob = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), color = cB, mat = "Metal", life = L })
				local tip = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = cB, mat = "Metal", life = L })
				local rope = S.part({ size = Vector3.new(0.14, 0.14, 1), color = cL, mat = "Fabric", life = L })
				local st = { pos = A }
				S.loop(function()
					if not bob.Parent then
						return false
					end
					bob.CFrame = CFrame.new(st.pos)
					tip.CFrame = CFrame.new(st.pos - UP * 1.05)
					local top = A
					local v = st.pos - top
					if v.Magnitude > 0.2 then
						rope.Size = Vector3.new(0.14, 0.14, v.Magnitude)
						rope.CFrame = CFrame.lookAt(top + v / 2, st.pos)
					end
					return S.alive(rec)
				end, L)
				local start = P + side * 7 + UP * 3
				S.say(A - UP * 4, "DOV'E' LA VERTICALE?", cB, 0.8)
				S.anim(0.4, function(a)
					st.pos = A:Lerp(start, S.ease.out(a))
				end)
				S.warn(P, 3, 1.6, c)
				local coils = {}
				S.seq({
					{ 0.4, function()
						S.show("label", P + UP * 7, { tx = "GIRA... GIRA...", c = cL, size = 0.9 })
						S.anim(1.15, function(a)
							local ang = a * math.pi * 6
							local r = 7 - 5.1 * a
							local off = side * math.cos(ang) + d * math.sin(ang)
							st.pos = P + off * r + UP * (3 + 1.4 * a)
						end)
					end },
					{ 1.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						-- le spire del filo: due esagoni attorno al nemico
						for h = 1, 2 do
							for j = 1, 6 do
								local a1 = (j - 1) * math.pi / 3
								local a2 = j * math.pi / 3
								local p1 = P + UP * (1.6 + h * 1.3) + (side * math.cos(a1) + d * math.sin(a1)) * 1.9
								local p2 = P + UP * (1.6 + h * 1.3) + (side * math.cos(a2) + d * math.sin(a2)) * 1.9
								local seg = S.part({ size = Vector3.new(0.18, 0.18, (p2 - p1).Magnitude), color = cL, mat = "Fabric", life = 1.6 })
								seg.CFrame = CFrame.lookAt((p1 + p2) / 2, p2)
								coils[#coils + 1] = seg
							end
						end
						S.show("label", P + UP * 6, { tx = "LEGATO!", c = cB, size = 1 })
						local _, list = S.hit(u, P, 3, 5 * k, { knock = 0, bag = rec })
						for i = 1, #(list or {}) do
							S.status(list[i].u, "glue", 1, 1, u)
						end
					end },
					{ 1.75, function()
						S.say(bob, "TROVATA!", cB, 0.6)
						S.warn(P, 3.2, 0.7, c)
					end },
					{ 2.45, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local from = st.pos
						S.anim(0.25, function(a)
							st.pos = from:Lerp(A - UP * 2, S.ease.out(a))
						end)
						for i = 1, #coils do
							local s = coils[i]
							if s.Parent then
								S.fly(s, s.Position, s.Position + UP * 12, 0.3, 0)
								S.fade(s, 0.3)
							end
						end
						S.show("label", P + UP * 8, { tx = "ZIIIP!", c = cL, size = 1.3 })
						S.hit(u, P, 3.5, 9 * k, { knock = 2, up = 40, fx = item.fx, bag = rec })
					end },
					{ 3.0, function()
						S.fade(bob, 0.3)
						S.fade(tip, 0.3)
						S.fade(rope, 0.3)
					end },
				})
			end, "filo a piombo")
		end,
	}
end
