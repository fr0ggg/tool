-- TRILOBITE (stella I, trappola): i trilobiti nascosti nella sabbia afferrano le caviglie come sempre. In
-- piu' il trilobite piu' grosso sbuca fuori e mostra i suoi veri OCCHI DI CRISTALLO (erano fatti di
-- calcite!): raccolgono la luce del sole come una lente e la stringono in un puntino sul nemico, che
-- si rimpicciolisce ("MESSA A FUOCO..."). "ZOT!": scotta. Poi si arrotola a palla e sparisce sotto terra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CRYSTAL = Color3.fromRGB(200, 240, 255)
	local SUN = Color3.fromRGB(255, 220, 120)

	local function lens(rec)
		local u = S.owner(rec)
		local item = rec.item
		if not (u and u.alive) then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, SUN)
		local H = 1.6 * math.clamp(item.size or 1, 0.8, 1.6)
		local O = S.ground(rec.pos or S.front(u, 6))
		local bug = S.model(item, { height = H })
		S.remove(bug, 3.6)
		local eyes = {
			S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = CRYSTAL, mat = "Glass", transp = 0.2, life = 3.4 }),
			S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = CRYSTAL, mat = "Glass", transp = 0.2, life = 3.4 }),
		}
		local dot = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 6, 6), color = c, neon = true, transp = 1, life = 2.2 })
		local ray = S.part({ size = Vector3.new(0.3, 0.3, 1), color = c, neon = true, transp = 1, life = 2.2 })
		local st = { y = -H, roll = 0, P = nil, r = 6, face = Vector3.new(0, 0, -1) }
		S.loop(function(dt, t)
			if not (bug.Parent and S.alive(rec)) then
				return false
			end
			local e = (not st.P) and t > 0.25 and S.enemy(u, 50)
			if e then
				st.P = S.ground(G.pos(e))
				st.face = G.flatDir(O, st.P)
				S.warn(st.P, 3, 1.1, c)
				S.say(st.P + UP * 4, "MESSA A FUOCO...", c, 1)
				st.lock = t
			end
			if st.y < 0 and not st.out then
				st.y = math.min(0, st.y + dt * H * 3)
			end
			local cf = S.face(O + UP * st.y, st.face) * CFrame.Angles(st.roll, 0, 0)
			S.place(bug, cf)
			local side = Vector3.new(-st.face.Z, 0, st.face.X)
			local eye = O + UP * (st.y + H * 0.8) + st.face * (H * 0.5)
			if eyes[1].Parent then
				local glint = 0.2 + 0.15 * math.sin(t * 12)
				eyes[1].Position = eye + side * 0.45
				eyes[2].Position = eye - side * 0.45
				eyes[1].Transparency = glint
				eyes[2].Transparency = glint
			end
			if st.P and dot.Parent and not st.fired then
				-- la lente stringe la luce: il puntino si rimpicciolisce
				local a = math.min(1, (t - st.lock) / 1.1)
				st.r = 6 - 4.5 * a
				dot.Size = Vector3.new(0.1, st.r * 2, st.r * 2)
				dot.CFrame = CFrame.new(st.P + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2)
				dot.Transparency = 0.6 - 0.4 * a
				ray.Size = Vector3.new(0.2 + 0.3 * a, 0.2 + 0.3 * a, (st.P - eye).Magnitude)
				ray.CFrame = CFrame.lookAt((eye + st.P) / 2, st.P)
				ray.Transparency = 0.4
				if a >= 1 and not st.fired then
					st.fired = true
					S.show("label", st.P + UP * 5, { tx = "ZOT!", c = c, size = 1.2 })
					S.show("smoke", st.P + UP, { c = Color3.fromRGB(90, 90, 90), n = 4 })
					S.flash(st.P, c, 4)
					S.hit(u, st.P, 3.5, 9 * k, { knock = 12, burn = 2, fx = item.fx, bag = rec })
					S.fade(dot, 0.3)
					S.fade(ray, 0.3)
					st.out = t
				end
			end
			if st.out and t > st.out + 0.6 then
				-- si arrotola a palla e affonda
				st.roll = math.min(math.pi * 0.9, st.roll + dt * 6)
				st.y = st.y - dt * H * 1.2
				if not st.bye then
					st.bye = true
					S.say(bug, "BUONANOTTE...", CRYSTAL, 0.8)
					S.fx("poof", { pos = O, r = 2, c = item.colors[3] or SUN })
				end
				if t > st.out + 1.6 then
					S.remove(bug)
					S.remove(eyes[1])
					S.remove(eyes[2])
					return false
				end
			end
			return t < 3.4
		end, 3.5)
		S.fx("uproot", { pos = O, r = 2 })
		S.say(O + UP * 3, "OCCHI DI CRISTALLO!", CRYSTAL, 0.9)
	end

	return {
		onSpawn = function(rec)
			G.after(0.2, function()
				if S.alive(rec) then
					lens(rec)
				end
			end, "trilobite")
		end,
	}
end
