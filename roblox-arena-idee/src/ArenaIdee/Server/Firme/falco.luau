-- FALCO (stella F, colpo dal cielo): sul tuo braccio compare un guanto da falconiere con il falco
-- incappucciato. "CAPPUCCIO VIA!": il cappuccio vola, il falco strilla e sale. Poi fa TRE passate
-- radenti che si incrociano a stella sul nemico: prima di ognuna a terra si accende la striscia
-- (l'avviso), poi lui sfreccia lungo la striscia graffiando chi c'e' sopra. Alla fine torna sul guanto: "KIIK!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLOVE = Color3.fromRGB(120, 80, 45)
	local HOOD = Color3.fromRGB(150, 40, 40)

	local function rot(v, ang)
		return Vector3.new(v.X * math.cos(ang) - v.Z * math.sin(ang), 0, v.X * math.sin(ang) + v.Z * math.cos(ang))
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 6
			rec.expires = G.now() + 6
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(255, 230, 170))
			local function arm()
				local cf = u.root.CFrame
				return cf.Position + cf.RightVector * 1.8 + UP * 1.2 + cf.LookVector * 0.6
			end
			local glove = S.part({ size = Vector3.new(0.9, 0.9, 2.2), color = GLOVE, mat = "Fabric", life = 6 })
			local bird = S.model(item, { height = 2.2 * math.clamp(item.size or 1, 0.7, 1.5) })
			S.remove(bird, 6)
			local hood = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = HOOD, mat = "Fabric", life = 2 })
			local onArm = true
			S.loop(function()
				if not (u.alive and bird.Parent and glove.Parent) then
					return false
				end
				local p = arm()
				local look = u.root.CFrame.LookVector
				glove.CFrame = CFrame.lookAt(p, p + look)
				if onArm then
					S.place(bird, S.face(p + UP * 0.5, look))
					if hood.Parent then
						hood.CFrame = CFrame.new(p + UP * (0.4 + S.height(bird)) + look * 0.3)
					end
				end
				return S.alive(rec)
			end, 6.5)
			S.say(u.model, "CAPPUCCIO VIA!", c, 0.8)
			local d0 = S.dir(u, rec.ps.aim)
			local center = S.front(u, 14, rec.ps.aim)
			local seen
			local function flap(deg)
				S.pose(bird, "WingL", CFrame.Angles(0, 0, math.rad(deg)), 0.15)
				S.pose(bird, "WingR", CFrame.Angles(0, 0, math.rad(-deg)), 0.15)
			end
			local function pass(i)
				if not (S.alive(rec) and u.alive and bird.Parent) then
					return
				end
				local t = G.nearestEnemy(u.team, G.pos(u), 60)
				if t then
					center = S.ground(G.pos(t))
				end
				local d = rot(d0, (i - 1) * math.pi / 3)
				local a, b = center - d * 13, center + d * 13
				-- la striscia d'avviso: resta accesa 0,6 s prima della passata
				S.part({ size = Vector3.new(4.5, 0.2, 26), cf = CFrame.lookAt(center + UP * 0.1, center + UP * 0.1 + d), color = c, neon = true, transp = 0.45, life = 0.85 })
				S.warn(center, 3, 0.6, c)
				onArm = false
				flap(45)
				S.fly(bird, S.cf(bird).Position, a + UP * 2.5, 0.55, 5, function()
					seen = {}
					local prev = a + UP * 2.5
					flap(-20)
					S.say(bird, i == 3 and "KRIIIIH!" or "KRII!", c, 0.5)
					S.anim(0.25, function(e)
						if not (bird.Parent and u.alive) then
							return
						end
						local cur = a:Lerp(b, e) + UP * 2.5
						S.place(bird, S.face(cur, d))
						S.sweep(u, prev, cur, 2.5, (i == 3 and 9 or 6) * k, { knock = 25, up = i == 3 and 25 or 8, fx = item.fx, bag = rec }, seen)
						prev = cur
					end, function()
						S.fx("line", { c = c, from = a + UP * 2.5, to = b + UP * 2.5, w = 0.4 })
					end)
				end)
			end
			S.seq({
				{ 0.3, function()
					if hood.Parent then
						S.fly(hood, hood.Position, hood.Position + UP * 5 - d0 * 3, 0.5, 2, function() S.remove(hood) end, 2)
					end
					S.say(bird, "KRII!", c, 0.6)
					S.show("sparkle", arm(), { c = c, n = 6 })
				end },
				{ 0.6, function() pass(1) end },
				{ 1.5, function() pass(2) end },
				{ 2.4, function() pass(3) end },
				{ 3.4, function()
					if not (bird.Parent and u.alive) then
						return
					end
					S.fly(bird, S.cf(bird).Position, arm() + UP * 0.5, 0.6, 4, function()
						onArm = true
						flap(0)
						S.say(bird, "KIIK!", c, 0.8)
					end)
				end },
				{ 5.2, function()
					S.fade(bird, 0.6)
					S.fade(glove, 0.6)
				end },
			})
		end,
	}
end
