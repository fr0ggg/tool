-- FUMOGENO (stella E, bomba): il barattolo grigio rotola fischiando ("FIIIIU...") verso il nemico, con
-- la sicura che salta via e il cerchio d'avviso dove si fermera'. "PSSSH!": si apre una nuvola grigia
-- che resta qualche secondo. Se ci stai dentro diventi invisibile; chi ci entra tossisce ("COFF COFF!"),
-- resta confuso e la nuvola tradisce la sua sagoma: un'ombra bianca che lampeggia dove si trova.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREY = Color3.fromRGB(150, 150, 155)
	local PIN = Color3.fromRGB(230, 200, 60)
	local GHOST = Color3.fromRGB(245, 245, 255)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 7
			rec.expires = G.now() + 7
			if not (u and u.alive) then
				return
			end
			local k = S.mul(item)
			local smoke = G.fxColor(item.fx, item.colors[1] or GREY)
			local R = 8 * math.clamp(item.size or 1, 0.8, 1.6)
			dir = dir or S.dir(u)
			local start = S.ground(G.pos(u) + dir * 2) + UP * 0.6
			local can = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 0.9, 0.9), color = GREY, mat = "Metal", life = 2 })
			local cap = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 0.95, 0.95), color = PIN, neon = true, life = 2 })
			can.CFrame = CFrame.new(start)
			local land = nil
			local coughed = {}
			S.seq({
				-- la mira (quando il bot e' gia' davanti) e il rotolo fischiante
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 50)
					land = S.ground(e and G.pos(e) or (start + dir * 14))
					S.warn(land, R, 0.8, smoke)
					S.say(can, "FIIIIU...", GHOST, 0.8)
					local pin = S.part({ size = Vector3.new(0.2, 0.6, 0.2), color = PIN, neon = true, life = 1 })
					S.fly(pin, start + UP, start + UP * 2 + dir * 2, 0.6, 3, function()
						S.remove(pin)
					end, 3)
					local roll = G.flatDir(start, land)
					S.anim(0.8, function(a)
						local p = start:Lerp(land + UP * 0.6, S.ease.out(a))
						local cf = CFrame.lookAt(p, p + roll) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(-a * 14, 0, 0)
						if can.Parent then
							can.CFrame = cf
						end
						if cap.Parent then
							cap.CFrame = cf * CFrame.new(0.9, 0, 0)
						end
					end)
				end },
				-- PSSSH: la nuvola
				{ 1.0, function()
					S.remove(can)
					S.remove(cap)
					if not (S.alive(rec) and u.alive and land) then
						return
					end
					S.say(land + UP * 3, "PSSSH!", GHOST, 0.8)
					S.fx("cloud", { pos = land, r = R, c = smoke, time = 4.5 })
					S.show("smoke", land, { c = smoke, n = 14, dur = 4.5, r = R })
					local _, list = S.hit(u, land, R, 6 * k, { knock = 0, fx = item.fx, bag = rec })
					for i = 1, #list do
						S.status(list[i].u, "confuse", 1.5, 1, u)
					end
					local nextTick = 0.9
					S.loop(function(dt, t)
						if not (S.alive(rec) and u.alive) or t > 4.4 then
							return false
						end
						-- dentro la nuvola sei invisibile
						if (G.pos(u) - land).Magnitude <= R then
							G.buff(u, "invis", 1, 0.5)
						end
						if t >= nextTick then
							nextTick = t + 1.1
							for _, e in ipairs(S.targets(u.team, land, R)) do
								local v = e.u
								if (coughed[v] or 0) <= G.now() then
									coughed[v] = G.now() + 1
									S.say(G.pos(v) + UP * 2, "COFF COFF!", GHOST, 0.8)
									S.hitOne(u, v, 2 * k, { knock = 0, fx = item.fx, bag = rec })
									local shade = S.part({ size = Vector3.new(2, 5, 1), color = GHOST, neon = true, transp = 0.35, cf = CFrame.new(G.pos(v)), life = 0.8 })
									S.fade(shade, 0.7)
								end
							end
						end
						return true
					end, 4.5)
				end },
			})
		end,
	}
end
