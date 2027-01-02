-- LAMPADARIO (stella F, colpo dal cielo): sopra il nemico scende dal nulla una catena con il lampadario
-- di cristallo, che comincia a dondolare come un'altalena. In cima a ogni oscillazione scaglia una goccia
-- di cristallo verso il nemico (cerchietto d'avviso, "DLIN!"). Poi "CRAC!": la catena si spezza, sotto
-- c'e' il cerchio grande e il lampadario si schianta in mille scintille, con le candele che rotolano via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CHAIN = Color3.fromRGB(90, 80, 60)
	local GLASS = Color3.fromRGB(190, 235, 255)
	local CANDLE = Color3.fromRGB(255, 245, 220)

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
			local gold = item.colors[1] or Color3.fromRGB(230, 190, 80)
			local c = G.fxColor(item.fx, GLASS)
			local R = 6 * math.clamp(item.size or 1, 0.8, 1.5)
			local L = 9
			local center, pivot, swing
			local lamp = S.model(item, { height = 3.5 * math.clamp(item.size or 1, 0.8, 1.5) })
			S.remove(lamp, 5)
			S.place(lamp, CFrame.new(G.pos(u) + UP * 60))
			local h = S.height(lamp)
			local chain = S.part({ size = Vector3.new(0.35, 0.35, L), color = CHAIN, mat = "Metal", life = 5 })
			local ang, drop, broken, t0 = 0, 30, false, G.now()
			local function tip()
				local off = swing * (math.sin(ang) * L) - UP * (math.cos(ang) * L + drop)
				return pivot + off
			end
			S.seq({
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local t = G.nearestEnemy(u.team, G.pos(u), 60)
					center = t and S.ground(G.pos(t)) or S.front(u, 14, rec.ps.aim)
					local d = G.flatDir(G.pos(u), center)
					swing = d.Magnitude > 0.01 and d or Vector3.new(1, 0, 0)
					pivot = center + UP * (L + h + 6)
					t0 = G.now()
					S.say(center + UP * 8, "DLIN DLON...", gold, 1)
					S.loop(function()
						if broken or not (lamp.Parent and chain.Parent) then
							return false
						end
						local tt = G.now() - t0
						drop = math.max(0, 30 * (1 - tt / 0.3))
						ang = math.rad(40) * math.sin(tt * 5.236) * math.min(1, tt / 0.3)
						local e = tip()
						local top = pivot - UP * drop
						chain.CFrame = CFrame.lookAt((top + e) / 2, e)
						S.place(lamp, CFrame.new(e) * CFrame.fromAxisAngle(swing:Cross(UP), -ang) * CFrame.new(0, -h, 0))
						return true
					end, 4)
					S.warn(center, R, 2.4, gold)
				end },
			})
			-- tre gocce di cristallo, una in cima a ogni oscillazione
			for i = 1, 3 do
				S.seq({ { 0.5 + (i - 1) * 0.6, function()
					if not (pivot and S.alive(rec) and u.alive and lamp.Parent) then
						return
					end
					local t = G.nearestEnemy(u.team, center, 30)
					local land = t and S.ground(G.pos(t)) or center
					local from = tip() - UP * h
					S.warn(land, 3, 0.6, c)
					local gem = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = c, neon = true, life = 1.2 })
					S.say(from, "DLIN!", c, 0.5)
					S.fly(gem, from, land + UP * 0.5, 0.6, 3, function()
						S.remove(gem)
						if S.alive(rec) and u.alive then
							S.hit(u, land, 3, 4 * k, { knock = 12, fx = item.fx, bag = rec })
							S.show("sparkle", land, { c = c, n = 8 })
						end
					end)
				end } })
			end
			S.seq({
				{ 2.3, function()
					if not (pivot and S.alive(rec) and u.alive and lamp.Parent) then
						return
					end
					broken = true
					S.say(pivot - UP * L, "CRAC!", CHAIN, 0.7)
					S.flash(chain.Position, gold, 3)
					S.fade(chain, 0.3)
					local from = S.cf(lamp)
					S.anim(0.25, function(a)
						if lamp.Parent then
							S.place(lamp, from - UP * ((from.Position.Y - center.Y) * a * a))
						end
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.fx("boom", { c = gold, pos = center, r = R })
						S.show("sparkle", center + UP, { c = c, n = 20 })
						S.show("label", center + UP * 5, { tx = "CRASH!", c = gold })
						S.shake(center, 1.5)
						S.hit(u, center, R, 12 * k, { knock = 45, up = 20, stun = 0.6, fx = item.fx, bag = rec })
						for j = 1, 3 do
							local cd = Vector3.new(math.cos(j * 2.1), 0, math.sin(j * 2.1))
							local cnd = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 0.5, 0.5), color = CANDLE, life = 1.6 })
							S.fly(cnd, center + UP, S.ground(center + cd * (R + 2)) + UP * 0.3, 0.7, 2, function()
								S.fade(cnd, 0.6)
							end, 2)
						end
						S.fade(lamp, 0.9)
					end)
				end },
			})
		end,
	}
end
