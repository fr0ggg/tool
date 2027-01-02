-- FULMINE A CIEL SERENO (stella M, strike): la saetta dal cielo azzurro cade come sempre. In piu' sopra il
-- nemico si apre una CARTOLINA DI BEL TEMPO: un sole sorridente con gli occhiali scuri e due uccellini che
-- gli girano attorno cantando "CIP CIP!": "CHE BELLA GIORNATA!". Nemmeno una nuvola... finche' gli uccellini
-- tacciono e compare un "?" (il cerchietto e' l'avviso): "ZAC!", un fulmine dal nulla. Gli uccellini restano
-- tutti arruffati e neri di fuliggine, al sole cadono gli occhiali: "EH?!", e ne arriva pure un secondo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SUN = Color3.fromRGB(255, 220, 70)
	local SKY = Color3.fromRGB(130, 200, 255)
	local BIRD = Color3.fromRGB(120, 180, 240)
	local BEAK = Color3.fromRGB(255, 160, 40)
	local SOOT = Color3.fromRGB(45, 45, 50)
	local BLACK = Color3.fromRGB(20, 20, 25)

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
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cS = item.colors[1] or SUN
			local c = G.fxColor(item.fx, cS)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.4
				local sunPos = P + UP * 13 + side * 4
				local sun = S.part({ shape = "Ball", size = Vector3.new(3.2, 3.2, 3.2), color = cS, neon = true, life = L, cf = CFrame.new(sunPos) })
				local lenses = {
					S.part({ size = Vector3.new(0.9, 0.6, 0.2), color = BLACK, life = L }),
					S.part({ size = Vector3.new(0.9, 0.6, 0.2), color = BLACK, life = L }),
				}
				local birds = {}
				for i = 1, 2 do
					birds[i] = {
						body = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = item.colors[2] or BIRD, life = L }),
						wing = S.part({ size = Vector3.new(0.9, 0.12, 0.5), color = item.colors[2] or BIRD, life = L }),
						beak = S.part({ shape = "Wedge", size = Vector3.new(0.25, 0.25, 0.4), color = BEAK, life = L }),
					}
				end
				local st = { glide = 1, drop = 0, sing = true, ang = 0 }
				S.loop(function(dt, t)
					if not sun.Parent then
						return false
					end
					local face = CFrame.lookAt(sunPos, Vector3.new(G.pos(u).X, sunPos.Y, G.pos(u).Z))
					sun.CFrame = face * CFrame.Angles(0, 0, math.sin(t * 2) * 0.1)
					for i = 1, 2 do
						lenses[i].CFrame = face * CFrame.new((i - 1.5) * 1, 0.3 - st.drop * 9, -1.55) * CFrame.Angles(st.drop * 4, 0, 0)
					end
					st.ang = st.ang + (dt or 0.03) * 2.2 * st.glide
					for i = 1, 2 do
						local b = birds[i]
						local a = st.ang + i * math.pi
						local p = P + Vector3.new(math.cos(a), 0, math.sin(a)) * 3 + UP * (6 + math.sin(t * 5 + i) * 0.4 - st.drop * 4)
						local tang = Vector3.new(-math.sin(a), 0, math.cos(a))
						local cf = CFrame.lookAt(p, p + tang)
						b.body.CFrame = cf
						b.wing.CFrame = cf * CFrame.new(0, 0.3, 0) * CFrame.Angles(0, 0, math.sin(t * 22) * 0.6 * st.glide)
						b.beak.CFrame = cf * CFrame.new(0, 0, -0.55) * CFrame.Angles(math.pi, 0, 0)
					end
					return S.alive(rec)
				end, L)
				S.show("bubble", sun, { tx = "CHE BELLA GIORNATA!", c = cS })
				S.say(birds[1].body, "CIP CIP!", SKY, 0.6)
				S.seq({
					{ 0.5, function()
						S.say(birds[2].body, "CIP!", SKY, 0.4)
					end },
					{ 0.8, function()
						st.glide = 0.2
						S.say(P + UP * 9, "?", SKY, 0.6)
						S.warn(P, 3.6, 0.65, SKY)
					end },
					{ 1.45, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.fx("bolt", { big = true, c = c, from = P + UP * 45, to = P })
						S.show("label", P + UP * 8, { tx = "ZAC!", c = c, size = 1.4 })
						S.show("flash", P, { c = Color3.fromRGB(255, 255, 255), r = 10 })
						S.hit(u, P, 3.6, 9 * k, { knock = 10, up = 8, stun = 0.8, fx = item.fx, bag = rec })
						for i = 1, 2 do
							birds[i].body.Color = SOOT
							birds[i].wing.Color = SOOT
							S.show("props", birds[i].body.Position, { mode = "wedge", c = SOOT, c2 = BIRD, n = 4, size = 0.3 })
						end
						S.anim(0.4, function(a)
							st.drop = a
						end)
					end },
					{ 1.7, function()
						S.say(sun, "EH?!", cS, 0.6)
						local Q = S.ground(e and e.alive and G.pos(e) or P)
						P = Q
						S.warn(Q, 3.6, 0.7, SKY)
					end },
					{ 2.4, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.fx("bolt", { c = c, from = P + UP * 45, to = P })
						S.show("label", P + UP * 7, { tx = "BIS!", c = c, size = 1.1 })
						S.hit(u, P, 3.6, 6 * k, { knock = 18, stun = 0.4, fx = item.fx, bag = rec })
					end },
					{ 2.8, function()
						S.fade(sun, 0.4)
						S.fade(lenses[1], 0.3)
						S.fade(lenses[2], 0.3)
						for i = 1, 2 do
							S.fade(birds[i].body, 0.4)
							S.fade(birds[i].wing, 0.4)
							S.fade(birds[i].beak, 0.4)
						end
					end },
				})
			end, "fulmine_a_ciel_sereno")
		end,
	}
end
