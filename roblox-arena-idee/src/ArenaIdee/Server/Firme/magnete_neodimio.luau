-- MAGNETE AL NEODIMIO (stella O, throw): il magnetino che si attacca e trascina resta. In piu' attorno al
-- nemico cala un TUBO DI RAME trasparente, alto come una casa, e dall'alto ci casca dentro un magnete
-- lucido: "PLIN!". Ma nel rame il magnete frena da solo e scende leeeento, con gli anelli arancioni delle
-- correnti che lo tengono su: "LEEEN... TOOO..." (il cerchio e' l'avviso). Alla fine "TOC!", gli arriva
-- in testa; e il tubo suona come una campana gigante: "DOOONG!", un'onda che lo spinge via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local COPPER = Color3.fromRGB(200, 115, 60)
	local GLOW = Color3.fromRGB(255, 150, 50)
	local TH = 12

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
			local cA = item.colors[1] or Color3.fromRGB(220, 225, 235)
			local c = G.fxColor(item.fx, GLOW)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local L = 3.4
				local tube = S.part({ shape = "Cylinder", size = Vector3.new(TH, 4.4, 4.4), color = COPPER, mat = "Glass", transp = 0.55, life = L })
				local rims = {}
				for i = 1, 2 do
					rims[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 4.8, 4.8), color = COPPER, mat = "Metal", life = L })
				end
				local mag = S.part({ shape = "Cylinder", size = Vector3.new(0.9, 1.6, 1.6), color = cA, mat = "Metal", transp = 1, life = L })
				local eddy = {}
				for i = 1, 2 do
					eddy[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 4.2, 4.2), color = c, neon = true, transp = 1, life = L })
				end
				local flat = CFrame.Angles(0, 0, math.pi / 2)
				-- ty = quota del tubo; my = quota del magnete; glow = anelli accesi; ring = tubo che vibra
				local st = { ty = 20, my = TH + 3, glow = 0, ring = 0 }
				S.loop(function(dt, t)
					if not tube.Parent then
						return false
					end
					local wob = 1 + st.ring * math.sin(t * 50) * 0.06
					tube.Size = Vector3.new(TH, 4.4 * wob, 4.4 * wob)
					tube.CFrame = CFrame.new(P + UP * (st.ty + TH / 2)) * flat
					rims[1].CFrame = CFrame.new(P + UP * (st.ty + 0.25)) * flat
					rims[2].CFrame = CFrame.new(P + UP * (st.ty + TH - 0.25)) * flat
					mag.CFrame = CFrame.new(P + UP * st.my) * CFrame.Angles(0, t * 2, 0) * flat
					for i = 1, 2 do
						local s = (i == 1) and 1 or -1
						eddy[i].Transparency = 1 - 0.6 * st.glow
						eddy[i].CFrame = CFrame.new(P + UP * (st.my + s * (0.9 + 0.3 * math.sin(t * 12)))) * flat
					end
					return S.alive(rec)
				end, L)
				S.anim(0.3, function(a)
					st.ty = 20 * (1 - a * a)
				end, function()
					S.fx("thud", { pos = P, r = 3 })
					S.say(P + UP * (TH + 2), "TUBO DI RAME!", COPPER, 0.6)
				end)
				S.seq({
					{ 0.5, function()
						if not S.alive(rec) then
							return
						end
						mag.Transparency = 0
						S.show("label", P + UP * (TH + 3), { tx = "PLIN!", c = cA, size = 0.9 })
						S.anim(0.15, function(a)
							st.my = TH + 3 - 2.5 * a
						end)
					end },
					{ 0.65, function()
						st.glow = 1
						S.anim(1.35, function(a)
							st.my = TH + 0.5 - (TH - 5.6) * a
						end)
					end },
					{ 0.9, function()
						S.show("label", P + UP * (TH + 2), { tx = "LEEEN...", c = c, size = 0.9 })
					end },
					{ 1.35, function()
						S.show("label", P + UP * (TH + 3), { tx = "...TOOO...", c = c, size = 1 })
						S.say(P + UP * (TH + 1), "FRENO MAGNETICO!", c, 0.6)
						S.warn(P, 2.6, 0.65, c)
					end },
					{ 2.0, function()
						st.glow = 0
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "TOC!", c = cA, size = 1.2 })
						S.hit(u, P, 2.6, 5 * k, { knock = 0, stun = 0.8, fx = item.fx, bag = rec })
						S.anim(0.12, function(a)
							st.my = 5.6 - 5 * a * a
						end)
					end },
					{ 2.1, function()
						S.warn(P, 4.5, 0.65, COPPER)
						S.anim(0.6, function(a)
							st.ring = a * 0.5
						end)
					end },
					{ 2.75, function()
						st.ring = 1
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * (TH + 2), { tx = "DOOONG!", c = COPPER, size = 1.5 })
						S.show("ring", P + UP * 3, { c = COPPER, r = 6 })
						S.show("ring", P + UP * 8, { c = c, r = 5 })
						S.hit(u, P, 4.5, 7 * k, { knock = 30, up = 10, fx = item.fx, bag = rec })
					end },
					{ 3.0, function()
						for _, p in ipairs({ tube, rims[1], rims[2], mag, eddy[1], eddy[2] }) do
							S.fade(p, 0.35)
						end
					end },
				})
			end, "magnete_neodimio")
		end,
	}
end
