-- CALDERONE (stella E, costruzione): il calderone si pianta davanti a te e bolle ("BLUB BLUB"): bollicine
-- verdi e rosa salgono e scoppiano sul bordo. A turno ne lancia una grossa: le VERDI volano sul nemico
-- (cerchio verde 0,7 s) e scoppiano in una nube velenosa ("BLEAH!"), le ROSA volano da te e ti curano.
-- Se un nemico gli si avvicina troppo lo rovescia ("OPS!"): un cerchio largo, il pentolone si inclina e
-- un'onda di brodaglia si allarga e rallenta tutti i nemici attorno. Se nessuno lo tocca, alla fine si
-- rovescia da solo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(110, 230, 70)
	local PINK = Color3.fromRGB(255, 120, 200)
	local BROTH = Color3.fromRGB(120, 140, 60)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 9
			rec.expires = G.now() + 9
			if not (u and u.alive) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, GREEN)
			dir = dir or S.dir(u)
			local at = S.ground(spot or (G.pos(u) + dir * 7))
			local pot = S.model(item, { height = 3 })
			S.remove(pot, 9)
			local tilt, tdir, tipped = 0, dir, false
			local tip -- (sotto)
			S.fx("build", { pos = at, r = 3, c = c })
			S.say(pot, "BLUB BLUB", c, 0.9)
			local rim = at + UP * 3
			S.loop(function(dt, t)
				if not (S.alive(rec) and pot.Parent) then
					return false
				end
				S.place(pot, S.face(at, tdir) * CFrame.Angles(-tilt, 0, 0))
				if not tipped and t % 0.3 < dt then
					local b = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = (math.random() < 0.5) and c or PINK, neon = true, life = 0.6 })
					local p0 = rim + Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * 1.6
					S.fly(b, p0, p0 + UP * 1.5, 0.5, 0)
				end
				-- un nemico troppo vicino lo rovescia
				if not tipped and t > 0.8 and S.targets(u.team, at, 4)[1] then
					tipped = true
					local v = S.targets(u.team, at, 4)[1].u
					tdir = G.flatDir(G.pos(v), at)
					if tdir.Magnitude < 0.1 then
						tdir = dir
					end
					tip()
				end
				return true
			end, 9)

			tip = function()
				tipped = true
				S.say(pot, "OPS!", BROTH, 0.7)
				S.warn(at, 8, 0.7, BROTH)
				S.anim(0.6, function(a)
					tilt = S.ease.back(a) * 1.4
				end)
				G.after(0.7, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local wave = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 2, 2), color = BROTH, mat = "Glass", transp = 0.2, life = 1.6 })
					S.anim(0.5, function(a)
						if wave.Parent then
							wave.Size = Vector3.new(0.4, 2 + a * 14, 2 + a * 14)
							wave.CFrame = CFrame.new(at + UP * 0.2) * CFrame.Angles(0, 0, math.pi / 2)
						end
					end, function()
						S.fade(wave, 0.8)
					end)
					S.show("label", at + UP * 4, { tx = "SPLASH!", c = BROTH, size = 1.3 })
					S.hit(u, at, 8, 6 * k, { knock = 20, slow = 3, fx = item.fx, bag = rec })
				end, "calderone")
			end

			local function shot(green)
				if tipped or not (S.alive(rec) and u.alive) then
					return
				end
				local P, col
				if green then
					local t = S.enemy(u, 35)
					if not t then
						return
					end
					P, col = S.ground(G.pos(t)), c
					S.warn(P, 3.5, 0.7, c)
				else
					P, col = G.pos(u), PINK
				end
				local ball = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = col, mat = "Glass", transp = 0.3, life = 1.5 })
				S.fly(ball, rim, P + UP, 0.7, 6, function()
					S.remove(ball)
					if not (S.alive(rec) and u.alive) then
						return
					end
					if green then
						S.fx("cloud", { pos = P + UP, r = 3.5, c = c, time = 1.4 })
						local _, list = S.hit(u, P, 3.5, 5 * k, { knock = 4, fx = item.fx, bag = rec })
						for i = 1, #list do
							S.show("label", list[i].u, { tx = "BLEAH!", c = c })
						end
					else
						G.heal(u, 6 * math.min(k, 1.5), u)
						S.show("glyphs", u, { tx = "♥", c = PINK, n = 4, mode = "rise" })
					end
				end)
			end

			S.seq({
				{ 0.8, function() shot(true) end },
				{ 1.9, function() shot(false) end },
				{ 2.6, function() shot(true) end },
				{ 3.7, function() shot(false) end },
				{ 4.4, function() shot(true) end },
				{ 5.5, function() shot(false) end },
				{ 7.2, function()
					if not tipped and S.alive(rec) then
						tip()
					end
				end },
			})
		end,
	}
end
