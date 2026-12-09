-- SPAZZANEVE (stella F, spinta): accanto a te arriva lo spazzaneve con la lama giu', suona "PII PII!" e
-- parte dritto in avanti (la corsia si accende): davanti alla lama la neve si ammucchia in un cumulo che
-- cresce e spinge via chi trova. Poi frena di colpo, la turbina sul tetto gira "VRRRUM!" e spara tutto
-- il cumulo in un grande arco sul nemico: dove cade (cerchio azzurro) resta congelato. "SPALATO!"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SNOW = Color3.fromRGB(245, 250, 255)
	local ICE = Color3.fromRGB(150, 210, 255)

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
			local c = G.fxColor(item.fx, ICE)
			dir = S.dir(u, rec.ps.aim)
			local side = Vector3.new(-dir.Z, 0, dir.X)
			local start = S.ground(G.pos(u) + side * 4 - dir * 1)
			local truck = S.model(item, { height = 5 * math.clamp(item.size or 1, 0.8, 1.5) })
			S.remove(truck, 4.5)
			S.place(truck, S.face(start, dir))
			S.fx("spawn", { pos = start, r = 4, c = item.colors[1] or c })
			S.say(truck, "PII PII!", item.colors[1] or c, 0.8)
			local run = 15
			for i = 1, 3 do
				S.warn(start + dir * (run * i / 3), 3.5, 0.6, c)
			end
			-- il cumulo davanti alla lama e la turbina sul tetto
			local pile = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = SNOW, mat = "Snow", life = 4 })
			local fan = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 2.2, 2.2), color = item.colors[2] or SNOW, mat = "Metal", life = 3.5 })
			local function fanCf(cf, spin)
				return cf * CFrame.new(0, 5.6, 0.8) * CFrame.Angles(0, 0, math.pi / 2) * CFrame.Angles(spin, 0, 0)
			end
			fan.CFrame = fanCf(S.face(start, dir), 0)
			local pos = start
			local seen = {}
			-- 1) corsa in avanti: il cumulo cresce e spinge
			S.seq({ { 0.6, function()
				if not S.alive(rec) then
					return
				end
				local prev = start + dir * 3
				S.anim(1.1, function(a)
					if not truck.Parent then
						return
					end
					pos = S.ground(start + dir * run * S.ease.out(a))
					local cf = S.face(pos, dir)
					S.place(truck, cf)
					fan.CFrame = fanCf(cf, 0)
					local sz = 1 + 3.5 * a
					local front = pos + dir * (3.2 + sz / 2) + UP * (sz / 2)
					pile.Size = Vector3.new(sz, sz, sz)
					pile.CFrame = CFrame.new(front)
					if u.alive then
						S.sweep(u, prev, front, 2.5 + sz / 2, 5 * k, { knock = 60, slow = 1.5, fx = item.fx, bag = rec }, seen)
					end
					prev = front
				end)
			end } })
			-- 2) frena, la turbina gira e spara il cumulo ad arco sul nemico
			S.seq({
				{ 1.75, function()
					if not (S.alive(rec) and u.alive and truck.Parent) then
						return
					end
					S.say(truck, "VRRRUM!", c, 0.8)
					S.show("smoke", fan, { c = SNOW, n = 6 })
					local cf = S.face(pos, dir)
					S.anim(0.5, function(a)
						if fan.Parent then
							fan.CFrame = fanCf(cf, a * 20)
						end
					end)
				end },
				{ 2.0, function()
					if not (S.alive(rec) and u.alive and pile.Parent) then
						return
					end
					local foe = G.nearestEnemy(u.team, pos, 40)
					local land = foe and S.ground(G.pos(foe)) or S.ground(pos + dir * 10)
					S.warn(land, 4.5, 0.8, c)
					S.fly(pile, pile.Position, fan.Position + UP * 1.5, 0.15, 0, function()
						S.fly(pile, pile.Position, land + UP * 1, 0.65, 12, function()
							if not S.alive(rec) then
								return
							end
							S.fx("poof", { pos = land + UP, r = 4.5, c = SNOW })
							S.show("label", land + UP * 4, { tx = "SPALATO!", c = c })
							S.hit(u, land, 4.5, 9 * k, { knock = 20, freeze = 1, fx = item.fx, bag = rec })
							pile.Size = Vector3.new(4.5, 2.2, 4.5)
							pile.CFrame = CFrame.new(land + UP * 0.6)
							S.fade(pile, 1.2)
						end)
					end)
				end },
				{ 3.4, function()
					if truck.Parent then
						S.fade(truck, 0.6)
					end
					if fan.Parent then
						S.fade(fan, 0.6)
					end
				end },
			})
		end,
	}
end
