-- PEONIA (stella Q, bomb): il bocciolo che scoppia in petali rosa resta. In piu' accanto al nemico spunta
-- un BOCCIOLO GIGANTE di peonia, tondo e duro, con tre formichine che ci camminano sopra come sulle peonie
-- vere: "FORMICHINE AL LAVORO!". Il bocciolo si gonfia e trema (il cerchio avvisa) e "SBOCCIA!" in un fiore
-- enorme tutto pieghettato che spinge via chi c'e' attorno. Ma una peonia aperta pesa tantissimo: la testa
-- ciondola, "TROPPO PESANTE...", e si affloscia di colpo proprio sul nemico: "FLOP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 140, 185)
	local LIGHT = Color3.fromRGB(255, 200, 220)
	local BUD = Color3.fromRGB(120, 175, 80)
	local ANT = Color3.fromRGB(40, 30, 30)
	local NP = 8

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cA = item.colors[1] or PINK
			local cB = item.colors[2] or LIGHT
			local c = G.fxColor(item.fx, cA)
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
				local B = P - d * 5.5
				local L = 3.8
				local st = { grow = 0.1, bloom = 0, tilt = 0, on = true, ants = true }
				local stem = S.part({ size = Vector3.new(0.6, 5, 0.6), color = BUD, mat = "Grass", life = L })
				local bud = S.part({ shape = "Ball", size = Vector3.new(3, 3, 3), color = BUD, life = L })
				local petals, ants = {}, {}
				for i = 1, NP do
					petals[i] = S.part({ size = Vector3.new(2.4, 0.3, 3.2), color = (i % 2 == 0) and cA or cB, transp = 1, life = L })
				end
				for i = 1, 3 do
					ants[i] = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.3, 0.7), color = ANT, life = L })
				end
				S.loop(function(dt, t)
					if not (st.on and bud.Parent) then
						return false
					end
					local g = st.grow
					local pivot = CFrame.lookAt(B, B + d) * CFrame.Angles(-st.tilt, 0, 0)
					stem.Size = Vector3.new(0.6, 5 * g, 0.6)
					stem.CFrame = pivot * CFrame.new(0, 2.5 * g, 0)
					local head = pivot * CFrame.new(0, 5 * g + 1.4, 0)
					local sw = 1 + 0.06 * math.sin(t * 25) * (st.bloom == 0 and g or 0)
					bud.Size = Vector3.new(3, 3, 3) * g * sw * (1 - 0.4 * st.bloom)
					bud.CFrame = head
					bud.Color = BUD:Lerp(cA, math.min(1, g * 0.6 + st.bloom))
					for i = 1, NP do
						local a = i * math.pi * 2 / NP
						petals[i].Transparency = st.bloom > 0 and 0 or 1
						petals[i].CFrame = head * CFrame.Angles(0, a, 0) * CFrame.Angles(0.9 - 0.7 * st.bloom + 0.2 * (i % 2), 0, 0) * CFrame.new(0, 0, -1.6 * (0.3 + st.bloom))
					end
					for i = 1, 3 do
						if st.ants then
							local a = t * 3 + i * 2.1
							ants[i].CFrame = head * CFrame.Angles(0, a, 0) * CFrame.Angles(math.sin(t * 2 + i) * 0.8, 0, 0) * CFrame.new(0, 0, -1.5 * g) * CFrame.Angles(0, math.pi / 2, 0)
						end
					end
					return S.alive(rec)
				end, L)
				S.anim(0.5, function(a)
					st.grow = 0.1 + 0.9 * S.ease.back(a)
				end)
				S.say(B + UP * 9, "FORMICHINE AL LAVORO!", ANT, 0.9)
				S.show("meter", B + UP * 8, { tx = "SBOCCIA", c = cA, dur = 1 })
				S.warn(B, 6.5, 1.1, c)
				S.seq({
					{ 1.1, function()
						st.ants = false
						for i = 1, 3 do
							S.fly(ants[i], ants[i].Position, S.ground(B + Vector3.new(math.random(-6, 6), 0, math.random(-6, 6))), 0.5, 3)
						end
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.25, function(a)
							st.bloom = S.ease.back(a)
						end)
						S.show("label", B + UP * 10, { tx = "SBOCCIA!", c = cA, size = 1.3 })
						S.fx("pop", { c = cA, pos = B + UP * 7, r = 4 })
						S.hit(u, B, 6.5, 6 * k, { knock = 14, fx = item.fx, bag = rec })
					end },
					{ 1.5, function()
						S.say(B + UP * 10, "TROPPO PESANTE...", cB, 0.8)
						S.warn(P, 3.6, 0.8, c)
						S.anim(0.6, function(a)
							st.tilt = 0.25 * math.sin(a * math.pi * 3)
						end)
					end },
					{ 2.15, function()
						S.anim(0.18, function(a)
							st.tilt = 1.45 * a * a
						end)
					end },
					{ 2.3, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 5, { tx = "FLOP!", c = cA, size = 1.4 })
						S.show("props", P + UP, { mode = "wedge", c = cA, c2 = cB, n = 12, size = 0.5 })
						S.fx("thud", { pos = P, r = 3.6 })
						S.hit(u, P, 3.6, 9 * k, { knock = 10, stun = 0.7, fx = item.fx, bag = rec })
					end },
					{ 3.1, function()
						st.on = false
						S.fade(stem, 0.5)
						S.fade(bud, 0.5)
						for i = 1, NP do
							S.fade(petals[i], 0.5)
						end
						for i = 1, 3 do
							S.fade(ants[i], 0.3)
						end
					end },
				})
			end, "peonia")
		end,
	}
end
