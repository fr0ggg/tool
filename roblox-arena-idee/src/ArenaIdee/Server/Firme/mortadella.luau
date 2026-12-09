-- MORTADELLA (stella H, lancio): davanti a te compare la mortadella con una lama tonda che gira:
-- "AFFETTIAMO!". Quattro fette rosa partono come dischi e si piantano in cerchio attorno al nemico
-- (ogni fetta ha il suo cerchietto d'avviso). Poi ai due lati spuntano due mezze pagnotte giganti che
-- si chiudono di colpo su di lui con le fette in mezzo: "PANINO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(240, 150, 160)
	local FAT = Color3.fromRGB(255, 235, 235)
	local BREAD = Color3.fromRGB(215, 160, 90)
	local STEEL = Color3.fromRGB(200, 205, 215)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local s = math.clamp(item.size or 1, 0.8, 1.6)
			local cp = item.colors[1] or PINK
			local c = G.fxColor(item.fx, cp)
			local fwd = dir or S.dir(u, rec.ps.aim)
			local side = Vector3.new(-fwd.Z, 0, fwd.X)
			local R = 1.6 * s
			local L0 = S.ground(G.pos(u) + fwd * 3) + UP * (R + 0.3)
			-- la mortadella sdraiata e la lama tonda che gira
			local log = S.part({ shape = "Cylinder", size = Vector3.new(4 * s, R * 2, R * 2), color = cp, cf = S.face(L0, side), life = 2 })
			local blade = S.part({ shape = "Cylinder", size = Vector3.new(0.2, R * 2.6, R * 2.6), color = STEEL, mat = "Metal", life = 2 })
			S.loop(function(dt, t)
				if not blade.Parent then
					return false
				end
				blade.CFrame = S.face(L0 + side * 2.2 * s, side) * CFrame.Angles(t * 20, 0, 0)
				return true
			end, 2)
			S.say(u.model, "AFFETTIAMO!", cp, 0.8)
			local T
			local slices = {}
			S.seq({
				{ 0.25, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 50)
					T = S.ground(e and G.pos(e) or (G.pos(u) + fwd * 18))
					for i = 1, 4 do
						local ang = (i - 1) * math.pi / 2 + math.pi / 4
						local P = S.ground(T + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 2.2)
						S.warn(P, 2.4, 0.6 + (i - 1) * 0.18, c)
						G.after((i - 1) * 0.18, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							local sl = S.part({ shape = "Cylinder", size = Vector3.new(0.3, R * 2, R * 2), color = cp, life = 3 })
							local dot = S.part({ shape = "Cylinder", size = Vector3.new(0.34, R * 0.5, R * 0.5), color = FAT, life = 3 })
							slices[#slices + 1] = sl
							slices[#slices + 1] = dot
							local from = L0 + side * 2.2 * s
							local to = P + UP * R
							S.anim(0.6, function(a)
								if sl.Parent then
									local p = from:Lerp(to, a) + UP * (5 * 4 * a * (1 - a))
									local cf = CFrame.lookAt(p, p + G.flatDir(from, to)) * CFrame.Angles(0, 0, a * 20)
									if a >= 1 then
										cf = S.face(p, G.flatDir(T, P)) * CFrame.Angles(0, math.rad(90), 0)
									end
									sl.CFrame = cf
									dot.CFrame = cf * CFrame.new(0, R * 0.3, R * 0.2)
								end
							end, function()
								if S.alive(rec) then
									S.fx("pop", { c = cp, pos = P, r = 2 })
									S.hit(u, P, 2.4, 3 * k, { knock = 5, slow = 1, fx = item.fx, bag = rec })
								end
							end)
						end, "mortadella fetta")
					end
				end },
				{ 1.6, function()
					if not (T and S.alive(rec)) then
						return
					end
					S.warn(T, 4.5, 0.7, c)
					S.say(T + UP * 7, "MANCA QUALCOSA...", BREAD, 0.7)
					local buns = {}
					for j = 1, 2 do
						local sgn = (j == 1) and 1 or -1
						local b = S.part({ shape = "Cylinder", size = Vector3.new(3, 6.5, 6.5) * s, color = item.colors[3] or BREAD, life = 1.8 })
						buns[j] = b
						local p0 = T + side * sgn * 7 + UP * 3 * s
						local p1 = T + side * sgn * 1.6 * s + UP * 3 * s
						S.anim(0.4, function(a)
							if b.Parent then
								b.CFrame = S.face(p0 + UP * (1 - a) * 3, fwd)
							end
						end)
						S.seq({ { 0.7, function()
							S.anim(0.12, function(a)
								if b.Parent then
									b.CFrame = S.face(p0:Lerp(p1, a), fwd)
								end
							end)
						end } })
					end
					S.seq({ { 0.82, function()
						if not S.alive(rec) then
							return
						end
						S.show("label", T + UP * 8, { tx = "PANINO!", c = cp, size = 1.4 })
						S.fx("pop", { c = BREAD, pos = T + UP * 2, r = 4 })
						S.hit(u, T, 4.5, 8 * k, { knock = 0, up = 15, stun = 1, fx = item.fx, bag = rec })
					end }, { 1.3, function()
						for j = 1, 2 do
							if buns[j].Parent then
								S.fade(buns[j], 0.4)
							end
						end
						for i = 1, #slices do
							if slices[i].Parent then
								S.fade(slices[i], 0.4)
							end
						end
					end } })
				end },
			})
		end,
	}
end
