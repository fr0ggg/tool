-- GIOVE (stella J, forza): il gigante gassoso scende lento sopra il nemico, con la sua grande macchia rossa
-- che lo guarda come un occhio. Le strisce del pianeta si sfilano una alla volta e gli cadono attorno come
-- cerchi del lancio degli anelli ("CLINK!", "CLINK!", "CLINK!"), rallentandolo. Poi la macchia rossa
-- strizza l'occhio, gli anelli si stringono e la gravita' lo schiaccia a terra: "STRIZZ!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local OCHRE = Color3.fromRGB(205, 150, 90)
	local CREAM = Color3.fromRGB(240, 220, 180)
	local SPOT = Color3.fromRGB(200, 70, 45)
	local SEG = 8

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 5
			rec.expires = G.now() + 5
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local cols = { item.colors[1] or OCHRE, item.colors[2] or CREAM, item.colors[1] or OCHRE }
			local c = G.fxColor(item.fx, cols[1])
			local sz = math.clamp(item.size or 1, 0.8, 1.4)
			local H = 7 * sz
			local P, d, planet, eye, pupil
			local rings = {}
			local st = { y = 22 }
			local function setRing(i, center, rad)
				local r = rings[i]
				local len = 2 * rad * math.sin(math.pi / SEG) + 0.3
				for j = 1, SEG do
					local a = j * math.pi * 2 / SEG
					local p = center + Vector3.new(math.cos(a) * rad, 0, math.sin(a) * rad)
					if r[j].Parent then
						r[j].Size = Vector3.new(0.6, 0.5, len)
						r[j].CFrame = CFrame.lookAt(p, p + Vector3.new(-math.sin(a), 0, math.cos(a)))
					end
				end
			end
			local function hoop(i)
				if not (S.alive(rec) and u.alive and planet and planet.Parent) then
					return
				end
				rings[i] = {}
				for j = 1, SEG do
					rings[i][j] = S.part({ size = Vector3.new(0.6, 0.5, 1), color = cols[i], life = 4.4 - i * 0.4 })
				end
				local top = P + UP * st.y
				local low = P + UP * (0.5 + (i - 1) * 0.9)
				S.warn(P, 4.5, 0.6, c)
				S.anim(0.6, function(a)
					setRing(i, top:Lerp(low, a * a), H * 0.55 + (4.5 - H * 0.55) * a)
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * (4 + i), { tx = "CLINK!", c = cols[i], size = 0.9 })
					S.hit(u, P, 4.5, 3 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = rec })
				end)
			end
			S.seq({
				{ 0.2, function()
					local e = S.enemy(u, 55)
					P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 16))
					d = G.flatDir(G.pos(u), P)
					planet = S.model(item, { height = H })
					eye = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.2, 1) * sz, color = SPOT, life = 4.6 })
					pupil = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.4) * sz, color = Color3.fromRGB(25, 20, 20), life = 4.6 })
					S.say(P + UP * 18, "UN PO' DI GRAVITA'...", cols[2], 1)
					S.loop(function(dt, t)
						if not (planet.Parent and S.alive(rec)) then
							return false
						end
						local p = P + UP * st.y
						S.place(planet, CFrame.new(p) * CFrame.Angles(0, t * 0.8, 0))
						local front = p - d * (H * 0.5) - UP * (H * 0.12)
						eye.CFrame = CFrame.lookAt(front, front - d)
						pupil.CFrame = CFrame.lookAt(front - d * 0.4, front - d) * CFrame.new(math.sin(t * 2) * 0.3, 0, 0)
						return true
					end, 4.6)
					S.anim(0.8, function(a)
						st.y = 22 - 8 * S.ease.out(a)
					end)
				end },
				{ 0.9, function() hoop(1) end },
				{ 1.4, function() hoop(2) end },
				{ 1.9, function() hoop(3) end },
				-- l'occhiolino e la stretta
				{ 2.5, function()
					if not (S.alive(rec) and u.alive and eye) then
						return
					end
					S.warn(P, 5, 0.7, SPOT)
					S.say(P + UP * 9, "OCCHIOLINO!", SPOT, 0.7)
					S.anim(0.3, function(a)
						if eye.Parent then
							eye.Size = Vector3.new(1.8, 1.2 * (1 - 0.9 * math.sin(a * math.pi)), 1) * sz
						end
					end)
				end },
				{ 3.2, function()
					if not (S.alive(rec) and u.alive and planet and planet.Parent) then
						return
					end
					S.anim(0.18, function(a)
						st.y = 14 - 5 * a
						for i = 1, #rings do
							setRing(i, P + UP * (0.5 + (i - 1) * 0.9), 4.5 - 3 * a)
						end
					end, function()
						S.show("label", P + UP * 6, { tx = "STRIZZ!", c = SPOT, size = 1.4 })
						S.fx("quake", { pos = P, r = 6 })
						S.hit(u, P, 5, 8 * k, { knock = 8, stun = 1, slow = 2, fx = item.fx, bag = rec })
						for i = 1, #rings do
							for j = 1, SEG do
								S.fade(rings[i][j], 0.5)
							end
						end
						S.anim(0.8, function(a)
							st.y = 9 + 20 * a
						end, function()
							S.fade(planet, 0.4)
							S.remove(eye)
							S.remove(pupil)
						end)
					end)
				end },
			})
		end,
	}
end
