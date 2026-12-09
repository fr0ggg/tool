-- BMX (stella J, move): fai l'impennata e il salto acrobatico come sempre, con la bici sotto i piedi.
-- Ma a mezz'aria "OPS, LA RUOTA!": la ruota davanti si svita e se ne va da sola! Vola ad arco sul nemico
-- (cerchio dove cade), lo centra "BOING!", rimbalza una seconda volta poco piu' in la' (secondo cerchio)
-- e poi torna rotolando da te: "TORNA QUI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TIRE = Color3.fromRGB(30, 30, 30)

	local function wheelie(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cF = item.colors[1] or Color3.fromRGB(80, 255, 90)
		local cM = item.colors[3] or Color3.fromRGB(200, 200, 210)
		local c = G.fxColor(item.fx, cF)
		-- la bici sotto i piedi: telaio, manubrio, due ruote
		local frame = S.part({ size = Vector3.new(0.3, 0.3, 2.6), color = cF, mat = "Metal", life = 1.8 })
		local bar = S.part({ size = Vector3.new(1.6, 0.2, 0.2), color = cM, mat = "Metal", life = 1.8 })
		local back = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.8, 1.8), color = TIRE, life = 1.8 })
		local front = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.8, 1.8), color = TIRE, life = 3.4 })
		local hub = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = cF, neon = true, life = 3.4 })
		local st = { free = false, wp = nil, roll = 0 }
		S.loop(function(dt, t)
			if not (front.Parent and u.alive and u.root) then
				return false
			end
			st.roll = st.roll + dt * 18
			local look = S.dir(u, ps.aim)
			local base = S.face(u.root.Position - UP * 2.6, look)
			if t < 1.6 and frame.Parent then
				local spin = (t > 0.2 and t < 0.75) and (t - 0.2) * 11.4 or 0
				local B = base * CFrame.Angles(-0.3, spin, 0)
				frame.CFrame = B
				bar.CFrame = B * CFrame.new(0, 1, -1.2)
				back.CFrame = B * CFrame.new(0, -0.4, 1.3) * CFrame.Angles(st.roll, 0, 0) * CFrame.Angles(0, 0, math.pi / 2)
				if not st.free then
					st.wp = (B * CFrame.new(0, -0.4, -1.3)).Position
				end
			elseif frame.Parent then
				S.fade(frame, 0.2)
				S.fade(bar, 0.2)
				S.fade(back, 0.2)
			end
			front.CFrame = CFrame.lookAt(st.wp, st.wp + look) * CFrame.Angles(st.roll, 0, 0) * CFrame.Angles(0, 0, math.pi / 2)
			hub.CFrame = CFrame.new(st.wp)
			return t < 3.3
		end, 3.4)
		local e = S.enemy(u, 55)
		if not e then
			G.after(1.6, function()
				S.fade(front, 0.2)
				S.fade(hub, 0.2)
			end, "bmx")
			return
		end
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local P2 = S.ground(P + d * 6)
		local function hop(from, to, time, arc, done)
			local h = S.anim(time, function(a)
				st.wp = from:Lerp(to, a) + UP * (arc * 4 * a * (1 - a))
			end, done)
			return h
		end
		S.warn(P, 3, 0.9, c)
		G.after(0.35, function()
			if not (u.alive and front.Parent) then
				return
			end
			st.free = true
			S.say(front, "OPS, LA RUOTA!", c, 0.7)
			hop(st.wp, P + UP * 0.9, 0.55, 7, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "BOING!", c = c, size = 1.1 })
				S.fx("thud", { pos = P, r = 3 })
				S.hit(u, P, 3, 8 * k, { knock = 14, up = 8, stun = 0.6, fx = item.fx, bag = bag })
				S.warn(P2, 2.6, 0.55, c)
				hop(P + UP * 0.9, P2 + UP * 0.9, 0.55, 5, function()
					if not u.alive then
						return
					end
					S.show("label", P2 + UP * 4, { tx = "BOING!", c = cM, size = 0.9 })
					S.hit(u, P2, 2.6, 5 * k, { knock = 18, fx = item.fx, bag = bag })
					S.say(front, "TORNA QUI!", cF, 0.6)
					local home = S.ground(G.pos(u)) + UP * 0.9
					hop(P2 + UP * 0.9, home, 0.8, 1.5, function()
						S.fx("poof", { c = cF, pos = home, r = 1.5 })
						S.remove(front)
						S.remove(hub)
					end)
				end)
			end)
		end, "bmx ruota")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			wheelie(ps, item)
		end,
	}
end
