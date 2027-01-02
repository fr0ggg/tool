-- SECCHIO (stella J, strike): il vecchio scherzo del secchio d'acqua, in grande. Da te al nemico saltano
-- fuori quattro secchi in fila che si passano l'acqua come una catena di pompieri: "PASSA! PASSA! PASSA!",
-- ognuno si rovescia nel successivo con uno schizzo. L'ultimo salta sopra il nemico (cerchio d'avviso), gli
-- rovescia addosso tutta l'acqua, "SPLASH!", e poi gli cala in testa a cappello: "DONG!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(90, 170, 230)
	local WATER = Color3.fromRGB(120, 200, 255)
	local METAL = Color3.fromRGB(150, 155, 165)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local cB = item.colors[1] or BLUE
			local c = G.fxColor(item.fx, WATER)
			local st = { b = {} }
			local function place(i)
				local b = st.b[i]
				local cf = CFrame.new(b.pos) * b.yaw * CFrame.Angles(b.tilt, 0, 0)
				local upr = CFrame.Angles(0, 0, math.pi / 2)
				b.body.CFrame = cf * CFrame.new(0, 1, 0) * upr
				b.rim.CFrame = cf * CFrame.new(0, 2.05, 0) * upr
				b.handle.CFrame = cf * CFrame.new(0, 2.6, 0)
			end
			local function pour(i, to, time, arc)
				local b = st.b[i]
				S.anim(0.2, function(a)
					b.tilt = -1.9 * a
					place(i)
				end)
				local drop = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = c, transp = 0.25, life = time + 0.3 })
				S.fly(drop, b.pos + UP * 2.4, to, time, arc)
			end
			S.seq({
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 55)
					st.P = S.ground(e and G.pos(e) or spot)
					local from = S.ground(G.pos(u))
					local d = G.flatDir(from, st.P)
					if d.Magnitude < 0.1 then
						d = dir
					end
					local yaw = CFrame.lookAt(Vector3.new(), d)
					for i = 1, 4 do
						local pos = S.ground(from:Lerp(st.P, 0.15 + i * 0.13))
						st.b[i] = {
							pos = pos, yaw = yaw, tilt = 0,
							body = S.part({ shape = "Cylinder", size = Vector3.new(2, 2, 2), color = cB, mat = "Metal", life = 3.4 }),
							rim = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 2.3, 2.3), color = METAL, mat = "Metal", life = 3.4 }),
							handle = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 2.3, 0.12), color = METAL, life = 3.4 }),
						}
						place(i)
						S.fx("spawn", { c = cB, pos = pos, r = 1.5 })
					end
				end },
				{ 0.5, function() if st.b[1] then pour(1, st.b[2].pos + UP * 2, 0.25, 2); S.say(st.b[1].body, "PASSA!", cB, 0.5) end end },
				{ 0.8, function() if st.b[2] then pour(2, st.b[3].pos + UP * 2, 0.25, 2); S.say(st.b[2].body, "PASSA!", cB, 0.5) end end },
				{ 1.1, function()
					if not (S.alive(rec) and u.alive and st.b[4]) then
						return
					end
					pour(3, st.b[4].pos + UP * 2, 0.25, 2)
					S.say(st.b[3].body, "PASSA!", cB, 0.5)
					S.warn(st.P, 3.5, 0.9, c)
				end },
				{ 1.4, function()
					if not st.b[4] then
						return
					end
					-- l'ultimo secchio salta sopra il nemico
					local b = st.b[4]
					local p0 = b.pos
					S.anim(0.4, function(a)
						b.pos = p0:Lerp(st.P + UP * 6, a) + UP * (4 * a * (1 - a))
						place(4)
					end)
				end },
				{ 2.0, function()
					if not (S.alive(rec) and u.alive and st.b[4]) then
						return
					end
					local b = st.b[4]
					S.anim(0.15, function(a)
						b.tilt = -math.pi * a
						place(4)
					end)
					S.show("label", st.P + UP * 8, { tx = "SPLASH!", c = c, size = 1.4 })
					S.fx("geyser", { c = c, pos = st.P, r = 3.5 })
					S.hit(u, st.P, 3.5, 7 * k, { knock = 4, slow = 2, fx = item.fx, bag = rec })
					S.warn(st.P, 2.6, 0.55, cB)
				end },
				{ 2.55, function()
					if not (S.alive(rec) and u.alive and st.b[4]) then
						return
					end
					local b = st.b[4]
					local p0 = b.pos
					S.anim(0.15, function(a)
						b.pos = p0:Lerp(st.P + UP * 4.8, a * a)
						place(4)
					end, function()
						if not u.alive then
							return
						end
						S.show("label", st.P + UP * 7, { tx = "DONG!", c = METAL, size = 1.3 })
						S.hit(u, st.P, 2.6, 6 * k, { knock = 6, stun = 0.8, fx = item.fx, bag = rec })
						S.show("glyphs", st.P + UP * 5, { tx = "*", c = Color3.fromRGB(255, 230, 90), n = 4 })
					end)
				end },
				{ 3.1, function()
					for i = 1, #st.b do
						S.fade(st.b[i].body, 0.4)
						S.fade(st.b[i].rim, 0.4)
						S.fade(st.b[i].handle, 0.4)
					end
				end },
			})
		end,
	}
end
