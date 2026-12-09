-- MATERASSINO GONFIABILE (stella P, trap): i materassini che sparano in aria come un trampolino restano.
-- In piu' sotto il nemico scivola un materassino a righe (il cerchio e' l'avviso) che lo raccoglie sdraiato:
-- "CHE RELAX... ZZZ". Lui si addormenta al sole e il materassino va ALLA DERIVA in tondo, dondolando sulle
-- onde. Poi trema tutto ("OH-OH...") e si CAPOVOLGE di colpo: "SPLASH!", sveglia brusca e volo in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SEA = Color3.fromRGB(70, 170, 235)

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
			local cA = item.colors[1] or Color3.fromRGB(110, 190, 250)
			local cB = item.colors[2] or Color3.fromRGB(250, 250, 250)
			local c = G.fxColor(item.fx, SEA)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local L = 4
				local tubes = {}
				for i = 1, 5 do
					tubes[i] = S.part({ shape = "Cylinder", size = Vector3.new(3.6, 1, 1), color = (i % 2 == 0) and cB or cA, life = L })
				end
				local pillow = S.part({ shape = "Cylinder", size = Vector3.new(3.6, 1.5, 1.5), color = cA, life = L })
				local water = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 11, 11), color = SEA, mat = "Glass", transp = 0.35, life = L })
				-- c0 = centro, ang = giro alla deriva, roll = capovolta (0..1), bob = onde
				local st = { c0 = G.pos(u) + d * 3, ang = 0, roll = 0, bob = 0, drift = 0 }
				local mat = tubes[3]
				S.loop(function(dt, t)
					if not tubes[1].Parent then
						return false
					end
					local ctr = st.c0
					if st.drift > 0 then
						ctr = P + Vector3.new(math.cos(st.ang), 0, math.sin(st.ang)) * 2.5 * st.drift
					end
					local cf = S.face(ctr + UP * (0.6 + math.sin(t * 4) * 0.3 * st.bob), d) * CFrame.Angles(0, st.ang * 0.5, 0)
					cf = cf * CFrame.Angles(0, 0, st.roll * math.pi) * CFrame.Angles(math.sin(t * 3) * 0.08 * st.bob, 0, 0)
					for i = 1, 5 do
						tubes[i].CFrame = cf * CFrame.new(0, 0, (i - 3) * 1)
					end
					pillow.CFrame = cf * CFrame.new(0, 0.3, -2.9)
					water.CFrame = CFrame.new(P + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2)
					return S.alive(rec)
				end, L)
				S.warn(P, 4, 0.75, c)
				S.say(P + UP * 3, "SDRAIATI QUI...", cA, 0.6)
				local from = st.c0
				S.anim(0.7, function(a)
					st.c0 = from:Lerp(P, S.ease.out(a))
				end)
				local caught
				S.seq({
					{ 0.75, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local n, list = S.hit(u, P, 4, 3 * k, { knock = 0, fx = item.fx, bag = rec })
						caught = list[1] and list[1].u
						if caught then
							S.status(caught, "sleep", 1.4)
							S.ride(caught, mat, 1.4)
						end
						S.show("label", P + UP * 6, { tx = "CHE RELAX... ZZZ", c = cB, size = 0.9 })
						st.bob = 1
						S.anim(1.4, function(a)
							st.drift = math.min(1, a * 3)
							st.ang = a * math.pi * 1.6
						end)
					end },
					{ 1.55, function()
						S.say(P + UP * 4, "OH-OH...", cA, 0.6)
						S.warn(P, 5.5, 0.6, c)
						st.bob = 3
					end },
					{ 2.15, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						if caught then
							S.unride(caught)
						end
						S.anim(0.3, function(a)
							st.roll = S.ease.out(a)
						end)
						S.show("label", P + UP * 8, { tx = "SPLASH!", c = SEA, size = 1.4 })
						S.fx("geyser", { c = SEA, pos = P, r = 4 })
						S.hit(u, P, 5.5, 9 * k, { knock = 12, up = 24, fx = item.fx, bag = rec })
					end },
					{ 3.2, function()
						for i = 1, 5 do
							S.fade(tubes[i], 0.4)
						end
						S.fade(pillow, 0.4)
						S.fade(water, 0.4)
					end },
				})
			end, "materassino")
		end,
	}
end
