-- TATA ROBOT (stella N, aura): la ninna nanna elettronica che fa dormire resta. In piu' accanto a te arriva
-- la tata robot: "E' ORA DELLA NANNA!". Abbassa l'interruttore che ha sul petto, "CLIC!", e sul nemico cala
-- una cupola di BUIO con le stelline (il cerchio avvisa): lui si addormenta. Poi la tata accende la lucina
-- notturna per non fargli paura... ma la regola al massimo: "1000 WATT!", un lampo accecante lo sveglia e
-- lo spinge via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 150, 200)
	local NIGHT = Color3.fromRGB(25, 25, 70)
	local STAR = Color3.fromRGB(255, 240, 150)
	local WHITE = Color3.fromRGB(250, 250, 250)

	local function bedtime(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cP = item.colors[1] or PINK
		local cW = item.colors[2] or WHITE
		local c = G.fxColor(item.fx, STAR)
		local e = S.enemy(u, 45)
		local P = S.ground(e and G.pos(e) or S.front(u, 14, ps.aim))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local R = S.ground(G.pos(u) - side * 4)
		local L = 3.4
		local bot = S.prop("biped", "robot", { cP, cW, cP }, 4.2)
		S.place(bot, S.face(R + UP * 2.1, d))
		S.remove(bot, L)
		local switch = S.part({ size = Vector3.new(0.4, 1.2, 0.4), color = Color3.fromRGB(230, 60, 60), life = L })
		local dome = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = NIGHT, transp = 0.3, life = L })
		local stem = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 0.6, 0.6), color = cW, life = L })
		local cap = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.2, 1.8), color = c, neon = true, transp = 0.4, life = L })
		local stars = {}
		for i = 1, 4 do
			stars[i] = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = STAR, neon = true, transp = 1, life = L })
		end
		local lamp = P + side * 4.5
		local st = { flip = 0, dome = 0, lamp = -2, t = 0, glow = 0 }
		S.loop(function(dt)
			if not (dome.Parent and bot.Parent) then
				return false
			end
			st.t = st.t + dt
			switch.CFrame = S.face(R + UP * 3.2, d) * CFrame.new(0, 0, -0.9) * CFrame.Angles(-0.7 + st.flip * 1.4, 0, 0) * CFrame.new(0, 0.4, 0)
			local s = 14 * st.dome + 0.2
			dome.Size = Vector3.new(s, s, s)
			dome.CFrame = CFrame.new(P)
			for i = 1, 4 do
				local a = st.t * 1.5 + i * math.pi / 2
				stars[i].Transparency = st.dome > 0.5 and 0 or 1
				stars[i].CFrame = CFrame.new(P + UP * (3 + (i % 2)) + Vector3.new(math.cos(a), 0, math.sin(a)) * 3.5)
			end
			stem.CFrame = CFrame.new(lamp + UP * (st.lamp + 0.7)) * CFrame.Angles(0, 0, math.pi / 2)
			local g = 1.8 + st.glow * 2.5
			cap.Size = Vector3.new(g, g * 0.65, g)
			cap.CFrame = CFrame.new(lamp + UP * (st.lamp + 1.5))
			cap.Transparency = 0.4 - 0.4 * st.glow
			return true
		end, L)
		S.show("bubble", bot, { tx = "E' ORA DELLA NANNA!", c = cP, dur = 1.2 })
		S.warn(P, 5, 0.7, NIGHT)
		S.seq({
			{ 0.4, function()
				S.anim(0.15, function(a)
					st.flip = a
				end)
				S.show("label", R + UP * 5, { tx = "CLIC!", c = cP, size = 0.8 })
			end },
			{ 0.7, function()
				if not u.alive then
					return
				end
				S.anim(0.25, function(a)
					st.dome = S.ease.out(a)
				end)
				local _, list = S.hit(u, P, 5, 3 * k, { knock = 0, fx = item.fx, bag = bag })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "sleep", 1.6, 1, u)
				end
				S.show("glyphs", P + UP * 2, { tx = "Zz", c = STAR, n = 8, r = 3, dur = 1.4, mode = "rise" })
			end },
			{ 1.0, function()
				S.anim(0.35, function(a)
					st.lamp = -2 + 2 * S.ease.back(a)
				end)
				S.say(bot, "LUCINA NOTTURNA: ON", cW, 0.8)
			end },
			{ 1.25, function()
				if not u.alive then
					return
				end
				S.show("meter", lamp + UP * 2, { tx = "WATT", c = c, dur = 0.8 })
				S.warn(P, 6, 0.8, c)
				S.anim(0.8, function(a)
					st.glow = a * a
				end)
			end },
			{ 2.05, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "1000 WATT!", c = c, size = 1.3 })
				S.show("flash", P, { c = WHITE, r = 16 })
				S.flash(lamp + UP * 1.5, c, 10)
				S.fade(dome, 0.2)
				S.hit(u, P, 6, 9 * k, { knock = 35, up = 8, stun = 0.8, fx = item.fx, bag = bag })
			end },
			{ 2.45, function()
				S.say(bot, "OPS... TROPPO?", cP, 0.5)
				S.anim(0.4, function(a)
					st.glow = 1 - a
					st.lamp = -2.5 * a
				end)
				S.remove(cap, 0.45)
				S.remove(stem, 0.45)
				S.fade(switch, 0.4)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			bedtime(ps, item)
		end,
	}
end
