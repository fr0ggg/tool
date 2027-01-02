-- STIVALI (stella F, colpo): un paio di stivali vuoti salta fuori accanto a te e batte la punta per terra,
-- impaziente: "TAP TAP!". Poi partono da soli verso il nemico a passi lunghi, lasciando impronte di fango.
-- Arrivati (cerchio marrone a terra) saltano altissimi e ricadono a piedi uniti: "STOMP!". Subito dopo le
-- impronte si accendono e schizzano su una dopo l'altra in sbuffi di terra, a ritroso fino a te.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LEATHER = Color3.fromRGB(120, 75, 40)
	local SOLE = Color3.fromRGB(35, 30, 28)
	local MUD = Color3.fromRGB(85, 60, 35)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 5
			rec.expires = G.now() + 5
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local c = G.fxColor(item.fx, MUD)
			local R = 5 * math.clamp(item.size or 1, 0.8, 1.5)
			-- due stivali: gambale + piede
			local boots = {}
			for i = 1, 2 do
				boots[i] = {
					shaft = S.part({ size = Vector3.new(0.9, 1.8, 0.9), color = item.colors[1] or LEATHER, life = 3.6 }),
					foot = S.part({ size = Vector3.new(0.95, 0.5, 1.7), color = item.colors[2] or SOLE, life = 3.6 }),
				}
			end
			local face = S.dir(u, rec.ps.aim)
			local function put(i, pos, tilt)
				local b = boots[i]
				local cf = CFrame.lookAt(pos, pos + face) * CFrame.Angles(tilt or 0, 0, 0)
				b.foot.CFrame = cf * CFrame.new(0, 0.25, -0.35)
				b.shaft.CFrame = cf * CFrame.new(0, 1.15, 0.05)
			end
			local start = S.front(u, 3, rec.ps.aim)
			local side = Vector3.new(-face.Z, 0, face.X)
			local pos = { start + side * 0.7, start - side * 0.7 }
			S.say(boots[1].shaft, "TAP TAP!", LEATHER, 0.7)
			S.anim(0.5, function(a)
				put(1, pos[1], 0)
				put(2, pos[2], -math.abs(math.sin(a * math.pi * 4)) * 0.4)
			end)
			local prints = {}
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 45)
				local at = S.ground(e and G.pos(e) or S.aim(u, rec.ps.aim, 40))
				local d0 = G.flatDir(start, at)
				face = d0
				side = Vector3.new(-d0.Z, 0, d0.X)
				local dist = (Vector3.new(at.X, start.Y, at.Z) - start).Magnitude
				S.warn(at, R, 1.5, c)
				-- sei passi alternati fino al nemico, ognuno lascia un'impronta
				for s = 1, 6 do
					S.seq({ { 0.3 + (s - 1) * 0.16, function()
						local i = (s % 2 == 1) and 1 or 2
						local goal = S.ground(start + d0 * (dist * s / 6.5) + side * (i == 1 and 0.7 or -0.7))
						local p0 = pos[i]
						S.anim(0.15, function(a)
							pos[i] = p0:Lerp(goal, a) + UP * (1.5 * 4 * a * (1 - a))
							put(i, pos[i], -0.3 * math.sin(a * math.pi))
						end, function()
							prints[#prints + 1] = S.part({ size = Vector3.new(1, 0.08, 1.8), cf = S.face(goal + UP * 0.05, d0), color = MUD, life = 3.4 })
						end)
					end } })
				end
				-- il salto e lo STOMP a piedi uniti
				S.seq({ { 1.3, function()
					local p1, p2 = pos[1], pos[2]
					S.anim(0.4, function(a)
						local y = (a < 0.6) and (10 * S.ease.out(a / 0.6)) or (10 * (1 - (a - 0.6) / 0.4))
						pos[1] = p1:Lerp(at + side * 0.7, a) + UP * y
						pos[2] = p2:Lerp(at - side * 0.7, a) + UP * y
						put(1, pos[1], 0)
						put(2, pos[2], 0)
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.hit(u, at, R, 12 * k, { knock = 25, up = 10, stun = 0.4, fx = item.fx, bag = rec })
						S.fx("quake", { pos = at, r = R + 2 })
						S.shake(at, 1.5)
						S.show("label", at + UP * 4, { tx = "STOMP!", c = LEATHER, size = 1.3 })
						-- le impronte si accendono (avviso) e poi schizzano a ritroso
						for j = 1, #prints do
							local p = prints[j]
							if p.Parent then
								p.Material = Enum.Material.Neon
								p.Color = c
							end
						end
						for j = #prints, 1, -1 do
							local p = prints[j]
							G.after(0.55 + (#prints - j) * 0.12, function()
								if p.Parent and S.alive(rec) and u.alive then
									S.fx("geyser", { c = MUD, pos = p.Position, r = 1.5 })
									S.hit(u, p.Position, 2.5, 2 * k, { knock = 12, up = 8, fx = item.fx, bag = rec })
									S.remove(p)
								end
							end, "stivali impronta")
						end
						for i = 1, 2 do
							S.fade(boots[i].shaft, 0.8)
							S.fade(boots[i].foot, 0.8)
						end
					end)
				end } })
			end, "stivali")
		end,
	}
end
