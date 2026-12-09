-- TRONCO (stella E, lancio): lanci un tronco con tre rametti che cade di traverso davanti a te ("TUD!")
-- e parte a rotolare lungo la corsia segnata verso il nemico, perdendo i rami per strada ("CRAC!").
-- Il primo che travolge non cade: si ritrova seduto a cavalcioni sul tronco che continua a rotolare e se
-- lo porta via ("FERMATEVI!"), finche' in fondo alla corsia il tronco sbatte e lo disarciona ("TONF!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BARK = Color3.fromRGB(110, 75, 45)
	local LEAF = Color3.fromRGB(90, 170, 70)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			if not (u and u.alive) then
				return
			end
			local k = S.mul(item)
			local bark = item.colors[1] or BARK
			local s = math.clamp(item.size or 1, 0.8, 1.6)
			local D = 1.8 * s
			dir = dir or S.dir(u)
			local log = S.part({ shape = "Cylinder", size = Vector3.new(5 * s, D, D), color = bark, mat = "Wood", life = 4.4 })
			local twigs = {}
			for i = 1, 3 do
				twigs[i] = S.part({ size = Vector3.new(0.3, 1.6, 0.3), color = (i == 2) and LEAF or bark, mat = "Wood", life = 4.4 })
			end
			local roll = 0
			local off = {}
			local axis = dir
			local function place(p)
				local cf = CFrame.lookAt(p, p + axis) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(roll, 0, 0)
				log.CFrame = cf
				for i = 1, 3 do
					if twigs[i].Parent and not off[i] then
						twigs[i].CFrame = cf * CFrame.new((i - 2) * 1.5 * s, 0, 0) * CFrame.Angles(i * 2.1, 0, 0) * CFrame.new(0, D * 0.5 + 0.6, 0)
					end
				end
			end
			local from = S.ground(G.pos(u) + dir * 2) + UP * 2
			place(from)
			S.seq({
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 50)
					local tp = S.ground(e and G.pos(e) or (from + dir * 16))
					local d = G.flatDir(from, tp)
					local land = S.ground(G.pos(u) + d * 5) + UP * D * 0.5
					local stop = S.ground(tp + d * 7) + UP * D * 0.5
					axis = Vector3.new(-d.Z, 0, d.X)
					local len = (stop - land).Magnitude
					for i = 0, 4 do
						S.warn(S.ground(land:Lerp(stop, i / 4)), 2.8 * s, 0.6 + i * 0.12, bark)
					end
					S.anim(0.5, function(a)
						if log.Parent then
							place(from:Lerp(land, a) + UP * (5 * 4 * a * (1 - a)))
						end
					end, function()
						if not (S.alive(rec) and u.alive and log.Parent) then
							return
						end
						S.say(land + UP * 2, "TUD!", bark, 0.5)
						S.fx("thud", { pos = land, r = 3 })
						local seen, rider, lost = {}, nil, 0
						local prev = land
						S.anim(math.clamp(len / 22, 0.6, 1.4), function(a, dt)
							if not log.Parent then
								return
							end
							local p = land:Lerp(stop, a)
							roll = roll - (p - prev).Magnitude / (D * 0.5)
							place(p)
							-- i rami si staccano per strada
							if a > (lost + 1) * 0.28 and lost < 3 then
								lost = lost + 1
								local tw = twigs[lost]
								off[lost] = true
								S.say(tw, "CRAC!", bark, 0.4)
								S.fly(tw, tw.Position, S.ground(p + axis * math.random(-4, 4) - d * 2), 0.5, 3, function()
									S.fade(tw, 0.5)
								end, 2)
							end
							if u.alive then
								local got = S.sweep(u, prev, p, D * 0.5 + 0.8, 9 * k, { knock = 0, fx = item.fx, bag = rec }, seen)
								for i = 1, #got do
									local v = got[i]
									if not rider then
										rider = v
										S.ride(v, log, 1.4)
										S.say(G.pos(v) + UP * 3, "FERMATEVI!", Color3.new(1, 1, 1), 1)
									else
										G.knock(v, axis * 40 + UP * 20)
									end
								end
							end
							prev = p
						end, function()
							S.say(stop + UP * 2, "TONF!", bark, 0.6)
							S.fx("thud", { pos = stop, r = 4 })
							S.show("props", stop + UP, { c = bark, n = 6, mode = "cyl" })
							if rider and rider.alive then
								S.unride(rider)
								G.knock(rider, d * 60 + UP * 40)
							end
							S.fade(log, 0.4)
							for i = 1, 3 do
								if twigs[i].Parent then
									S.fade(twigs[i], 0.4)
								end
							end
						end)
					end)
				end },
			})
		end,
	}
end
