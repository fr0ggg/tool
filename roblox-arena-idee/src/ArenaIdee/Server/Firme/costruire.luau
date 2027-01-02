-- COSTRUIRE (stella G, costruzione): il fortino di mattoncini si costruisce come sempre. In piu'
-- "CANTIERE APERTO!": attorno al nemico spuntano quattro coni a strisce (il cerchio d'avviso) e sopra di
-- lui si alza un'impalcatura gialla con appeso un grosso palo. Il battipalo sale e cala tre volte,
-- "TUM!", "TUM!", "TUUUM!": l'ultimo colpo pianta il nemico per terra, stordito. Poi "FINE LAVORI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(250, 200, 30)
	local ORANGE = Color3.fromRGB(255, 120, 20)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local TAGS = { "TUM!", "TUM!", "TUUUM!" }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			if not (u and u.alive and u.root) then
				return
			end
			-- il fortino normale
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(220, 40, 40))
			local st = {}
			S.seq({
				{ 0.3, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 45)
					local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 20))
					st.P = P
					local parts = {}
					st.parts = parts
					S.warn(P, 3.6, 2.6, ORANGE)
					S.say(P + UP * 9, "CANTIERE APERTO!", YELLOW, 1)
					-- coni a strisce e impalcatura che salgono da terra
					for i = 1, 4 do
						local a = (i - 0.5) * math.pi / 2
						local q = P + Vector3.new(math.cos(a), 0, math.sin(a)) * 4.5
						local cone = S.part({ size = Vector3.new(0.9, 1.6, 0.9), color = (i % 2 == 0) and WHITE or ORANGE, life = 3.6 })
						local pipe = S.part({ size = Vector3.new(0.4, 12, 0.4), color = YELLOW, mat = "Metal", life = 3.6 })
						parts[#parts + 1] = cone
						parts[#parts + 1] = pipe
						S.fly(cone, q - UP * 2, q + UP * 0.8, 0.3, 0)
						S.fly(pipe, q - UP * 6, q + UP * 6, 0.4, 0)
					end
					local beam = S.part({ size = Vector3.new(7, 0.6, 0.6), color = YELLOW, mat = "Metal", cf = CFrame.new(P + UP * 12), life = 3.6 })
					parts[#parts + 1] = beam
					local pile = S.part({ shape = "Cylinder", size = Vector3.new(4, 3.2, 3.2), color = c, mat = "Metal", life = 3.6,
						cf = CFrame.new(P + UP * 9.5) * CFrame.Angles(0, 0, math.pi / 2) })
					st.pile = pile
					parts[#parts + 1] = pile
					S.show("spot", P, { c = ORANGE, r = 3 })
				end },
			})
			-- il battipalo: sale piano (avviso), poi cade di colpo
			local function drop(i)
				local pile, P = st.pile, st.P
				if not (pile and pile.Parent and P and S.alive(rec) and u.alive) then
					return
				end
				local top = P + UP * 9.5
				local low = P + UP * 2.2
				local from = pile.Position
				S.say(pile, (i == 3) and "SU, SU, SU..." or "SU...", YELLOW, 0.4)
				S.anim(0.4, function(a)
					if pile.Parent then
						pile.CFrame = CFrame.new(from:Lerp(top + UP * (i == 3 and 3 or 0), S.ease.out(a))) * CFrame.Angles(0, 0, math.pi / 2)
					end
				end, function()
					S.anim(0.12, function(a)
						if pile.Parent then
							pile.CFrame = CFrame.new((top + UP * (i == 3 and 3 or 0)):Lerp(low, a * a)) * CFrame.Angles(0, 0, math.pi / 2)
						end
					end, function()
						if not S.alive(rec) then
							return
						end
						S.show("label", P + UP * 7, { tx = TAGS[i], c = YELLOW, size = (i == 3) and 1.6 or 1.1 })
						S.shake(P, (i == 3) and 1.6 or 0.8)
						S.fx("thud", { pos = P, r = 3.6 })
						if i == 3 then
							S.fx("crater", { pos = P, r = 3.6 })
							S.hit(u, P, 3.6, 10 * k, { knock = 10, stun = 1, slow = 1.5, fx = item.fx, bag = rec })
						else
							S.hit(u, P, 3.6, 5 * k, { knock = 10, slow = 0.8, fx = item.fx, bag = rec })
						end
					end)
				end)
			end
			S.seq({
				{ 0.85, function() drop(1) end },
				{ 1.6, function() drop(2) end },
				{ 2.35, function() drop(3) end },
				{ 3.3, function()
					if st.P then
						S.say(st.P + UP * 9, "FINE LAVORI!", YELLOW, 0.9)
						S.show("smoke", st.P, { c = Color3.fromRGB(200, 180, 140), n = 6, r = 4 })
					end
					local parts = st.parts or {}
					for i = 1, #parts do
						if parts[i].Parent then
							S.fade(parts[i], 0.4)
						end
					end
				end },
			})
		end,
	}
end
