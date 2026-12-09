-- WAFFLE (stella F, costruzione): davanti a te si alza un muro di waffle a quadretti. I proiettili nemici
-- che lo colpiscono restano incastrati nei quadretti ("GNAM!"). Dall'alto una bottiglia versa lo
-- sciroppo che cola sul muro, poi "PIASTRA!": il muro si piega in avanti come una piastra che si chiude
-- (cerchi d'avviso davanti) e schiaccia chi c'e' sotto. Ogni proiettile incastrato rende il colpo piu' forte.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DOUGH = Color3.fromRGB(225, 170, 90)
	local SYRUP = Color3.fromRGB(150, 80, 20)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c1 = item.colors[1] or DOUGH
			local c2 = item.colors[2] or SYRUP
			dir = S.dir(u, rec.ps.aim)
			local sz = math.clamp(item.size or 1, 0.9, 1.4)
			local W, H = 9 * sz, 8 * sz
			local base = S.front(u, 7, rec.ps.aim)
			local hinge = S.face(base, dir)
			-- il muro (solido) e la griglia dei quadretti, in coordinate del muro
			local wall = S.part({ size = Vector3.new(W, H, 1), color = c1, mat = "Wood", solid = true, life = 4.5 })
			local bits = {}
			for i = -1, 1 do
				bits[#bits + 1] = { part = S.part({ size = Vector3.new(0.5, H, 0.3), color = c2, life = 4.5 }), off = CFrame.new(i * W / 4, 0, -0.6) }
			end
			for j = -1, 1, 2 do
				bits[#bits + 1] = { part = S.part({ size = Vector3.new(W, 0.5, 0.3), color = c2, life = 4.5 }), off = CFrame.new(0, j * H / 6, -0.6) }
			end
			local st = { ang = 0, rise = 0, stuck = 0, fold = false }
			local function wallCf()
				return hinge * CFrame.Angles(-st.ang, 0, 0) * CFrame.new(0, H / 2 - H * (1 - st.rise), 0)
			end
			S.loop(function()
				if not (S.alive(rec) and wall.Parent) then
					return false
				end
				local cf = wallCf()
				wall.CFrame = cf
				for i = 1, #bits do
					if bits[i].part.Parent then
						bits[i].part.CFrame = cf * bits[i].off
					end
				end
				-- i proiettili nemici restano incastrati nei quadretti
				if not st.fold and st.stuck < 6 then
					local list = S.projectiles(u, cf.Position, W * 0.7)
					for i = 1, #list do
						local p = list[i]
						local rel = cf:PointToObjectSpace(p.pos)
						if math.abs(rel.Z) < 2.5 and math.abs(rel.X) < W / 2 and st.stuck < 6 then
							S.absorb(p)
							st.stuck = st.stuck + 1
							local ball = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = Color3.fromRGB(255, 90, 70), neon = true, life = 4.5 })
							bits[#bits + 1] = { part = ball, off = CFrame.new(math.clamp(rel.X, -W / 2, W / 2), math.clamp(rel.Y, -H / 2, H / 2), -0.7) }
							S.say(cf.Position + UP * (H / 2), "GNAM!", c1, 0.6)
						end
					end
				end
				return true
			end, 5)
			S.anim(0.4, function(a)
				st.rise = S.ease.back(a)
			end)
			S.fx("build", { pos = base, r = 5, c = c1 })
			-- sciroppo dall'alto
			S.seq({
				{ 0.6, function()
					if not S.alive(rec) then
						return
					end
					local top = base + UP * (H + 3)
					local bottle = S.part({ shape = "Cylinder", size = Vector3.new(2.4, 1.2, 1.2), color = c2, mat = "Glass", transp = 0.2, life = 1.4, cf = CFrame.new(top) * CFrame.Angles(0, 0, math.pi / 2) })
					S.say(bottle, "SCIROPPO!", c2, 0.9)
					S.anim(0.4, function(a)
						if bottle.Parent then
							bottle.CFrame = CFrame.new(top) * CFrame.Angles(0, 0, math.pi / 2 + a * 2.2)
						end
					end)
					for i = 1, 3 do
						local x = (i - 2) * W / 4
						local drop = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.9, 0.7), color = c2, life = 1.2 })
						local from = (hinge * CFrame.new(x, H, -0.8)).Position
						S.fly(drop, from, from - UP * H * 0.7, 0.9 + i * 0.1, 0)
					end
				end },
				{ 1.4, function()
					if not S.alive(rec) then
						return
					end
					S.say(wall, "PIASTRA!", c1, 0.9)
					for i = 1, 3 do
						S.warn(base + dir * (H * i / 3 - 1), W * 0.32, 0.8, c2)
					end
				end },
				-- la piastra si chiude
				{ 2.2, function()
					if not S.alive(rec) then
						return
					end
					st.fold = true
					S.anim(0.3, function(a)
						st.ang = (math.pi / 2) * a * a
					end, function()
						wall.CanCollide = false
						S.shake(base + dir * H / 2, 1)
						S.show("label", base + dir * H / 2 + UP * 3, { tx = (st.stuck > 0) and ("SCIAF! x" .. st.stuck) or "SCIAF!", c = c1 })
						S.fx("crater", { pos = base + dir * H / 2, r = 4 })
						if u.alive then
							S.line(u, base + dir * 1, base + dir * H, W / 2, (8 + 3 * st.stuck) * k, { knock = 25, slow = 2, fx = item.fx, bag = rec })
						end
					end)
				end },
				{ 3.3, function()
					S.fade(wall, 0.5)
					for i = 1, #bits do
						if bits[i].part.Parent then
							S.fade(bits[i].part, 0.5)
						end
					end
				end },
			})
		end,
	}
end
