-- SLITTA (stella D): accanto a te compare lo slittino ("SALI!"), ci salti sopra e parti a tutta velocita'
-- verso il nemico: davanti alla slitta si stende da sola una pista di neve (la corsia si accende prima).
-- Chi si trova davanti viene raccolto sul muso della slitta ("EHI! FERMA!") e trascinato via. In fondo
-- "FRENO!": la slitta inchioda di traverso, alza un'onda di neve in avanti (il cerchio e' l'avviso) e
-- scaraventa lontano tutti quelli che aveva raccolto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SNOW = Color3.fromRGB(245, 250, 255)
	local ICE = Color3.fromRGB(180, 220, 255)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			local k = S.mul(item)
			local c = G.fxColor(item.fx, ICE)
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			local sled = S.model(item, { height = 2 * math.clamp(item.size or 1, 0.8, 1.5) })
			S.remove(sled, 5)
			local start = S.ground(G.pos(u))
			S.place(sled, S.face(start, dir))
			S.fx("spawn", { c = c, pos = start, r = 3 })
			S.say(sled, "SALI!", c, 0.7)
			local len = 34
			local track = {}
			S.seq({
				{ 0.25, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local foe = S.enemy(u, 50)
					if foe then
						dir = G.flatDir(G.pos(u), G.pos(foe))
					end
					start = S.ground(G.pos(u))
					S.place(sled, S.face(start, dir))
					for i = 1, 5 do
						S.warn(S.ground(start + dir * (i * 6.5)), 3, 0.6 + i * 0.3, c)
					end
					S.ride(u, sled, 2.3)
				end },
				{ 0.6, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local scooped, order = {}, {}
					local endPos = S.ground(start + dir * len)
					local warned = false
					S.anim(1.8, function(a)
						if not (S.alive(rec) and sled.Parent) then
							return
						end
						local p = S.ground(start + dir * len * S.ease.inOut(a))
						S.place(sled, S.face(p, dir) * CFrame.Angles(0, 0, math.sin(a * 30) * 0.04))
						-- la pista di neve si stende davanti
						local want = math.min(6, math.floor(a * 6) + 2)
						while #track < want do
							local i = #track + 1
							track[i] = S.part({ size = Vector3.new(3.4, 0.2, 6), cf = S.face(S.ground(start + dir * ((i - 0.5) * 6)) + UP * 0.1, dir), color = SNOW, mat = "Snow", life = 4 })
						end
						-- raccoglie chi sta davanti
						local front = p + dir * 2.6
						for _, e in ipairs(S.targets(u.team, front, 3.2)) do
							local o = e.u
							if not scooped[o] then
								scooped[o] = true
								order[#order + 1] = o
								S.say(G.pos(o) + UP * 3, "EHI! FERMA!", c, 0.9)
								S.hitOne(u, o, 4 * k, { knock = 0, fx = item.fx, bag = rec })
							end
						end
						for j = 1, #order do
							local o = order[j]
							if o.alive then
								local tp = G.pos(o)
								local goal = front + dir * 1.2
								G.pull(o, Vector3.new(goal.X - tp.X, 0, goal.Z - tp.Z) * 0.6)
							end
						end
						if a >= 0.66 and not warned then
							warned = true
							S.warn(endPos + dir * 9, 7, 0.6, c)
						end
					end, function()
						S.unride(u)
						if not (S.alive(rec) and u.alive) then
							return
						end
						-- FRENO! di traverso, onda di neve e lancio
						S.say(sled, "FRENO!", c, 0.8)
						local side = Vector3.new(-dir.Z, 0, dir.X)
						S.anim(0.25, function(a)
							if sled.Parent then
								S.place(sled, S.face(endPos + dir * a, dir:Lerp(side, a * 0.9)))
							end
						end)
						S.fx("cone", { c = SNOW, dir = dir, from = endPos + UP, range = 14 })
						S.show("smoke", endPos + dir * 4, { c = SNOW, n = 5 })
						S.hit(u, endPos + dir * 9, 7, 8 * k, { knock = 50, fx = item.fx, bag = rec })
						for j = 1, #order do
							local o = order[j]
							if o.alive then
								S.hitOne(u, o, 5 * k, { knock = 0, fx = item.fx, bag = rec })
								G.knock(o, dir * 85 + UP * 35)
							end
						end
						if #order > 0 then
							S.show("label", endPos + dir * 5 + UP * 4, { tx = "VOLA!", c = c })
						end
						G.after(0.9, function()
							if sled.Parent then
								S.fade(sled, 0.5)
							end
							for i = 1, #track do
								if track[i].Parent then
									S.fade(track[i], 0.6)
								end
							end
						end, "slitta")
					end)
				end },
			})
		end,
	}
end
