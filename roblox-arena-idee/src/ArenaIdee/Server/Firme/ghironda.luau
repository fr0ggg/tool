-- GHIRONDA (stella I, build): la ghironda che suona da sola e rallenta tutti resta. In piu' accanto a te
-- spunta la sua grande RUOTA DI LEGNO con la manovella, e una corda dorata si tende fino al nemico (cerchio
-- d'avviso). La manovella gira sempre piu' svelta, la corda vibra "NIIIII... AAAAA..." e lo impasta di
-- lentezza; quando la manovella va a tutta birra: "TWANG!", la corda si spezza e lo sbalza via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(140, 85, 40)
	local GOLD = Color3.fromRGB(235, 190, 70)
	local NSEG = 7

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.4
			rec.expires = G.now() + 3.4
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[2] or GOLD)
			local wood = item.colors[1] or WOOD
			local side = Vector3.new(-dir.Z, 0, dir.X)
			local W = S.ground(G.pos(u) + side * 3.5 + dir * 1.5) + UP * 2.4
			local F = S.face(W, dir)
			local wheel = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 3.6, 3.6), cf = F, color = wood, mat = "Wood", life = 3.4 })
			local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.7, 1.2, 1.2), cf = F, color = c, mat = "Metal", life = 3.4 })
			local arm = S.part({ size = Vector3.new(0.3, 1.6, 0.3), color = Color3.fromRGB(70, 45, 25), life = 3.4 })
			local knob = S.part({ shape = "Cylinder", size = Vector3.new(1, 0.45, 0.45), color = c, life = 3.4 })
			local segs = {}
			for i = 1, NSEG do
				segs[i] = S.part({ size = Vector3.new(0.18, 0.18, 1), color = c, neon = true, transp = 1, life = 3.4 })
			end
			S.say(wheel, "GIRA... GIRA...", c, 0.9)
			local st = { rot = 0, speed = 2, amp = 0, T = nil, on = true }
			S.loop(function(dt, t)
				if not (wheel.Parent and st.on) then
					return false
				end
				st.rot = st.rot + dt * st.speed
				local cf = F * CFrame.Angles(st.rot, 0, 0)
				wheel.CFrame = cf
				rim.CFrame = cf
				arm.CFrame = cf * CFrame.new(0.6, 0.8, 0)
				knob.CFrame = cf * CFrame.new(1.1, 1.55, 0)
				if st.T then
					-- la corda tesa vibra come un'onda tra la ruota e il nemico
					local pts = {}
					for i = 0, NSEG do
						local f = i / NSEG
						local wob = math.sin(f * math.pi) * st.amp * math.sin(t * 38 + f * 3)
						pts[i] = W:Lerp(st.T, f) + UP * wob + side * wob * 0.4
					end
					for i = 1, NSEG do
						local a, b = pts[i - 1], pts[i]
						segs[i].Size = Vector3.new(0.18, 0.18, math.max(0.1, (b - a).Magnitude))
						segs[i].CFrame = CFrame.lookAt((a + b) / 2, b)
					end
				end
				return t < 3.3
			end, 3.4)
			local P
			S.seq({
				{ 0.3, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 50)
					P = S.ground(e and G.pos(e) or (W + dir * 14))
					st.T = P + UP * 2.5
					st.speed = 5
					st.amp = 0.3
					for i = 1, NSEG do
						segs[i].Transparency = 0.1
					end
					S.warn(P, 5, 1, c)
					S.show("label", P + UP * 6, { tx = "NIIIII...", c = c, size = 0.8 })
				end },
				{ 0.9, function()
					if not (P and S.alive(rec) and u.alive) then
						return
					end
					st.speed = 10
					st.amp = 0.65
					S.show("ring", P + UP * 0.3, { c = c, r = 5, dur = 0.5 })
					S.hit(u, P, 5, 2 * k, { knock = 0, slow = 2, fx = item.fx, bag = rec })
					S.warn(P, 6, 1, GOLD)
					S.say(wheel, "AAAAA...", c, 0.6)
				end },
				{ 1.5, function()
					if not (P and S.alive(rec) and u.alive) then
						return
					end
					st.speed = 18
					st.amp = 1.1
					S.show("glyphs", st.T, { tx = "♪♫", c = c, n = 6, mode = "burst", dur = 0.5 })
					S.hit(u, P, 5, 2 * k, { knock = 0, slow = 2, fx = item.fx, bag = rec })
				end },
				-- a tutta birra: la corda si spezza
				{ 1.95, function()
					if not (P and S.alive(rec) and u.alive) then
						return
					end
					st.on = false
					S.show("label", P + UP * 7, { tx = "TWANG!", c = GOLD, size = 1.4 })
					S.fx("nova", { c = c, pos = P + UP, r = 6 })
					S.hit(u, P, 6, 8 * k, { knock = 30, up = 14, slow = 2.5, fx = item.fx, bag = rec })
					for i = 1, NSEG do
						local s = segs[i]
						local to = s.Position + Vector3.new(math.random(-5, 5), math.random(3, 7), math.random(-5, 5))
						S.fly(s, s.Position, to, 0.5, 2, function()
							S.remove(s)
						end)
					end
					S.spin(wheel, 2, 0.8, "x")
					S.fade(wheel, 0.9)
					S.fade(rim, 0.9)
					S.fade(arm, 0.5)
					S.fade(knob, 0.5)
				end },
			})
		end,
	}
end
