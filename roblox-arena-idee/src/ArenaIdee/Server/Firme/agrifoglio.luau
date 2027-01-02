-- AGRIFOGLIO (stella L, trap): le foglie pungenti restano a terra come sempre. In piu' un rametto gigante
-- cade sopra il nemico e le sue tre foglie si aprono come le pale di una GIRANDOLA, girando sempre piu'
-- forte (il cerchio e' l'avviso): "PUNGE PUNGE!". Poi le tre bacche rosse saltano in aria e ricadono
-- "SPLOT!": quella in mezzo e' tutta appiccicosa e lascia il nemico incollato per terra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LEAF = Color3.fromRGB(25, 95, 45)
	local BERRY = Color3.fromRGB(215, 25, 35)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4
			rec.expires = G.now() + 4
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cL = item.colors[1] or LEAF
			local cB = item.colors[2] or BERRY
			local c = G.fxColor(item.fx, cB)
			local R = 5 * math.clamp(item.size or 1, 0.8, 1.3)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local leaves, berries = {}, {}
				for i = 1, 3 do
					local L = { body = S.part({ size = Vector3.new(1.6, 0.25, R), color = cL, mat = "Grass", life = 3.4 }), spikes = {} }
					for j = 1, 3 do
						L.spikes[j] = S.part({ shape = "Wedge", size = Vector3.new(0.2, 0.7, 0.7), color = cL, life = 3.4 })
					end
					leaves[i] = L
					berries[i] = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = cB, life = 3.4 })
				end
				local st = { y = 16, open = 0, spin = 0, rate = 1, berries = true }
				S.loop(function(dt, t)
					if not leaves[1].body.Parent then
						return false
					end
					st.spin = st.spin + dt * st.rate
					local base = CFrame.new(P + UP * st.y)
					for i = 1, 3 do
						local a = st.spin + i * 2 * math.pi / 3
						-- la foglia si apre da verticale (chiusa) a orizzontale (pala)
						local cf = base * CFrame.Angles(0, a, 0) * CFrame.Angles(-(1 - st.open) * 1.3, 0, 0) * CFrame.new(0, 0, -R / 2)
						leaves[i].body.CFrame = cf
						for j = 1, 3 do
							local z = -R / 2 + j * R / 4
							leaves[i].spikes[j].CFrame = cf * CFrame.new(0.9, 0, z) * CFrame.Angles(0, 0, -math.pi / 2)
						end
						if st.berries and berries[i].Parent then
							local b = base * CFrame.Angles(0, a + 1, 0) * CFrame.new(0, 0.4, -0.5)
							berries[i].CFrame = b
						end
					end
					return S.alive(rec)
				end, 3.4)
				S.say(u.model, "OCCHIO AI PIEDI!", cB, 0.7)
				S.warn(P, R, 1.1, c)
				S.anim(0.45, function(a)
					st.y = 16 - 14.5 * S.ease.out(a)
				end)
				S.seq({
					{ 0.45, function()
						S.show("label", P + UP * 5, { tx = "FRRRR...", c = cL, size = 0.8 })
						S.anim(0.6, function(a)
							st.open = S.ease.back(a)
							st.rate = 1 + 18 * a
						end)
					end },
					{ 1.1, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "PUNGE PUNGE!", c = c, size = 1.1 })
						S.show("ring", P + UP * 1.5, { c = cL, r = R, dur = 0.4 })
						S.hit(u, P, R, 6 * k, { knock = 8, slow = 2, fx = item.fx, bag = rec })
						S.warn(P, 2.5, 0.75, cB)
					end },
					-- le bacche saltano e ricadono
					{ 1.2, function()
						st.berries = false
						for i = 1, 3 do
							local b = berries[i]
							if b.Parent then
								local a = i * 2 * math.pi / 3
								local to = (i == 1) and (P + UP * 0.5) or (P + Vector3.new(math.cos(a), 0, math.sin(a)) * R * 0.8 + UP * 0.5)
								S.fly(b, b.Position, to, 0.65, 7, nil, 2)
							end
						end
					end },
					{ 1.85, function()
						st.rate = 2
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 5, { tx = "SPLOT!", c = cB, size = 1.2 })
						for i = 1, 3 do
							local b = berries[i]
							if b.Parent then
								S.fx("pop", { c = cB, pos = b.Position, r = 2 })
								b.Shape = Enum.PartType.Cylinder
								b.Size = Vector3.new(0.2, 2.6, 2.6)
								b.CFrame = CFrame.new(S.ground(b.Position) + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2)
								S.fade(b, 1.2)
							end
						end
						local _, list = S.hit(u, P, 2.5, 6 * k, { knock = 0, fx = item.fx, bag = rec })
						for i = 1, #list do
							S.status(list[i].u, "glue", 1.2, 1, u)
						end
					end },
					{ 2.4, function()
						for i = 1, 3 do
							S.fade(leaves[i].body, 0.4)
							for j = 1, 3 do
								S.fade(leaves[i].spikes[j], 0.4)
							end
						end
					end },
				})
			end, "agrifoglio")
		end,
	}
end
