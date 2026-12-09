-- AUTOLAVAGGIO (stella I, aura): spazzoloni e schiuma che spingono via restano. In piu' sul nemico arriva
-- un portale da autolavaggio con la scritta "LAVAGGIO SUPER!" e scorre lungo la corsia segnata: prima la
-- SCHIUMA rosa che lo rallenta, poi si ferma su di lui e due rulli blu girano a tutta ("STRAPAZZ!"),
-- infine il soffio dell'asciugatura "FIUUU!" lo spara via lucido e scintillante: "LUCIDO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FOAM = Color3.fromRGB(255, 180, 220)
	local BRUSH = Color3.fromRGB(40, 110, 230)
	local FRAME = Color3.fromRGB(250, 210, 50)

	local function wash(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(110, 200, 255))
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local W = 4 * sz
		local H = 7 * sz
		local R = 4 * sz
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		local A = P - d * 6
		local B = P + d * 7
		local fc = item.colors[2] or FRAME
		local parts = {
			{ S.part({ size = Vector3.new(0.8, H, 0.8), color = fc, life = 3.2 }), CFrame.new(-W, H / 2, 0) },
			{ S.part({ size = Vector3.new(0.8, H, 0.8), color = fc, life = 3.2 }), CFrame.new(W, H / 2, 0) },
			{ S.part({ size = Vector3.new(2 * W + 0.8, 1.2, 1.4), color = c, life = 3.2 }), CFrame.new(0, H, 0) },
		}
		local brushes = {}
		for s = -1, 1, 2 do
			local b = S.part({ shape = "Cylinder", size = Vector3.new(H - 1.5, 2, 2), color = BRUSH, mat = "Fabric", life = 3.2 })
			local strip = S.part({ size = Vector3.new(0.3, H - 1.5, 2.3), color = Color3.new(1, 1, 1), life = 3.2 })
			brushes[#brushes + 1] = { b = b, strip = strip, x = s * (W - 1.6) }
		end
		local st = { pos = A, y = 8, spin = 0, rate = 2 }
		S.loop(function(dt, t)
			if not parts[1][1].Parent then
				return false
			end
			st.spin = st.spin + dt * st.rate
			local cf = S.face(st.pos + UP * st.y, d)
			for i = 1, #parts do
				if parts[i][1].Parent then
					parts[i][1].CFrame = cf * parts[i][2]
				end
			end
			for i = 1, #brushes do
				local br = brushes[i]
				local bc = cf * CFrame.new(br.x, (H - 1.5) / 2 + 0.3, 0) * CFrame.Angles(0, st.spin * (i == 1 and 1 or -1), 0)
				br.b.CFrame = bc * CFrame.Angles(0, 0, math.pi / 2)
				br.strip.CFrame = bc
			end
			return t < 3.1
		end, 3.2)
		S.anim(0.3, function(a)
			st.y = 8 * (1 - S.ease.bounce(a))
		end)
		S.say(parts[3][1], "LAVAGGIO SUPER!", c, 1)
		local lane = S.part({ size = Vector3.new(2 * W, 0.1, 13), color = c, neon = true, transp = 0.6, life = 2.6, shadow = false,
			cf = S.face(P + UP * 0.08 + d * 0.5, d) })
		S.fade(lane, 2.5)
		S.warn(P, R, 1.6, c)
		-- avanza fino al nemico, spargendo schiuma
		G.after(0.4, function()
			if not parts[1][1].Parent then
				return
			end
			S.anim(0.6, function(a)
				st.pos = A:Lerp(P, S.ease.out(a))
			end)
			S.show("smoke", P + UP * 2, { c = FOAM, n = 8 })
		end, "autolavaggio avanti")
		G.after(1.0, function()
			if not u.alive then
				return
			end
			S.say(P + UP * 5, "SCHIUMA!", FOAM, 0.5)
			S.show("props", P + UP * 3, { mode = "ball", c = FOAM, c2 = Color3.new(1, 1, 1), n = 10, size = 0.6 })
			S.hit(u, P, R, 2 * k, { knock = 0, slow = 2, fx = item.fx, bag = bag })
		end, "autolavaggio schiuma")
		G.after(1.15, function()
			st.rate = 22
		end, "autolavaggio rulli")
		G.after(1.45, function()
			if not u.alive then
				return
			end
			S.show("label", P + UP * 6, { tx = "STRAPAZZ!", c = BRUSH, size = 1.2 })
			S.hit(u, P, R, 4 * k, { knock = 4, stun = 0.4, fx = item.fx, bag = bag })
			S.warn(P, R + 1, 0.55, Color3.new(1, 1, 1))
		end, "autolavaggio spazzole")
		G.after(2.05, function()
			if not u.alive then
				return
			end
			st.rate = 4
			S.say(parts[3][1], "FIUUU!", Color3.new(1, 1, 1), 0.6)
			S.fx("cone", { c = Color3.new(1, 1, 1), dir = d, from = P - d * 1 + UP * 3, range = 10 })
			S.hit(u, P, R + 1, 7 * k, { knock = 55, up = 8, fx = item.fx, bag = bag })
			S.show("label", P + d * 6 + UP * 5, { tx = "LUCIDO!", c = c, size = 1.3 })
			S.show("sparkle", P + d * 4 + UP * 2, { c = Color3.new(1, 1, 1), n = 14 })
			S.anim(0.6, function(a)
				st.pos = P:Lerp(B, a)
			end, function()
				for i = 1, #parts do
					S.fade(parts[i][1], 0.3)
				end
				for i = 1, #brushes do
					S.fade(brushes[i].b, 0.3)
					S.fade(brushes[i].strip, 0.3)
				end
			end)
		end, "autolavaggio asciuga")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			wash(ps, item)
		end,
	}
end
