-- RUOTA DEL CIRCO (stella M, mount): corri dentro la grande ruota e schiacci tutto come sempre. In piu'
-- proprio accanto al nemico sale da terra la RUOTA ACROBATICA del circo: un palo con un lungo braccio e una
-- ruota a ogni capo, con la lucina in cima ("RUOTA ACROBATICA!"). Il braccio comincia a girare come un
-- mulino, sempre piu' veloce, e a ogni giro una ruota passa rasoterra proprio dove sta lui (il cerchio
-- resta acceso): "WHOOSH!", "WHOOSH!" e al terzo passaggio "TA-DAAN!" lo sbalza in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(245, 200, 60)

	return {
		onSpawn = function(rec)
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local cA = item.colors[1] or Color3.fromRGB(220, 40, 40)
			local cB = item.colors[2] or Color3.fromRGB(200, 205, 215)
			local c = G.fxColor(item.fx, GOLD)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local A = S.ground(G.pos(u))
				local P = S.ground(e and G.pos(e) or S.front(u, 14))
				local d = G.flatDir(A, P)
				if d.Magnitude < 0.1 then
					d = S.dir(u)
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local WR, H = 1.6, 7
				local L = H - WR
				local T = 3.8
				local pole = S.part({ size = Vector3.new(0.8, H, 0.8), color = cB, mat = "Metal", life = T })
				local axle = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 0.5, 0.5), color = GOLD, mat = "Metal", life = T })
				local lamp = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = c, neon = true, life = T })
				local arm = S.part({ size = Vector3.new(0.5, 0.5, 2 * L), color = cA, life = T })
				local rims, hubs = {}, {}
				for i = 1, 2 do
					rims[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.7, WR * 2, WR * 2), color = cA, transp = 0.25, life = T })
					hubs[i] = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = GOLD, life = T })
				end
				local st = { th = math.pi / 2, rise = 0, n = 0 }
				local function put()
					local sink = UP * (-(H + 2) * (1 - st.rise))
					local piv = P + UP * H + sink
					pole.CFrame = CFrame.new(P + side * 1.6 + UP * (H / 2) + sink)
					axle.CFrame = CFrame.lookAt(piv + side * 0.9, piv + side * 2) * CFrame.Angles(0, math.pi / 2, 0)
					lamp.CFrame = CFrame.new(P + side * 1.6 + UP * (H + 0.6) + sink)
					local v = d * math.sin(st.th) + UP * math.cos(st.th)
					arm.CFrame = CFrame.lookAt(piv, piv + v, side)
					for i = 1, 2 do
						local s = (i == 1) and 1 or -1
						local wp = piv + v * L * s
						rims[i].CFrame = CFrame.lookAt(wp, wp + side) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(st.th * 3, 0, 0)
						hubs[i].CFrame = CFrame.new(wp)
					end
				end
				put()
				S.loop(function()
					if not arm.Parent then
						return false
					end
					put()
					return true
				end, T)
				S.fx("spawn", { c = GOLD, pos = P + side * 1.6, r = 3 })
				S.anim(0.4, function(a)
					st.rise = S.ease.back(a)
				end, function()
					st.rise = 1
					S.say(lamp, "RUOTA ACROBATICA!", GOLD, 0.9)
				end)
				S.warn(P, 3.2, 2.8, c)
				G.after(0.45, function()
					if not S.alive(rec) then
						return
					end
					S.anim(2.4, function(a)
						st.th = math.pi / 2 + 3 * math.pi * a * a
						local n = math.floor(st.th / math.pi)
						if n > st.n then
							st.n = n
							if not (S.alive(rec) and u.alive) then
								return
							end
							local last = (n >= 3)
							S.show("label", P + UP * 5, { tx = last and "TA-DAAN!" or "WHOOSH!", c = last and GOLD or cA, size = last and 1.3 or 0.9 })
							S.fx("pulse", { c = cA, pos = P, r = 3.2 })
							S.hit(u, P, 3.2, (last and 7 or 4) * k, { knock = last and 18 or 8, up = last and 16 or 4, fx = item.fx, bag = rec })
							if last then
								S.show("confetti", P + UP * 4, { c = cA, c2 = GOLD, n = 20 })
								S.shake(P, 0.7)
							end
						end
					end, function()
						S.anim(0.5, function(a)
							st.rise = 1 - a
						end, function()
							for _, p in ipairs({ pole, axle, lamp, arm, rims[1], rims[2], hubs[1], hubs[2] }) do
								S.remove(p)
							end
						end)
					end)
				end, "ruota giro")
			end, "ruota acrobatica")
		end,
	}
end
