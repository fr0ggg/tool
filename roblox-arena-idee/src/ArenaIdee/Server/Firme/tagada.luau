-- TAGADA (stella I, force): il vortice normale resta. In piu' sotto il nemico spunta la pedana rotonda
-- della giostra che sobbalza, con le lucine sul bordo che corrono: "TUTTI IN PEDANA!". Ogni volta che le
-- luci diventano rosse e la pedana si abbassa, arriva il sobbalzo: "HOP!", "HOP!", "PIU' FORTE!" e chi
-- c'e' sopra salta in aria. Alla fine la pedana si inclina e gira come una trottola impazzita: "GIRO
-- FINALE!" e chi e' rimasto sopra viene scaraventato fuori tutto confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(230, 40, 50)
	local YELLOW = Color3.fromRGB(255, 210, 50)
	local NL = 10
	local WORDS = { "HOP!", "HOP!", "PIU' FORTE!" }

	local function ride(ps, item)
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
		local red = item.colors[1] or RED
		local yellow = item.colors[2] or YELLOW
		local c = G.fxColor(item.fx, yellow)
		local P = S.ground(G.pos(e))
		local R = 7
		local L = 3.8
		local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.8, R * 2, R * 2), color = red, mat = "Metal", life = L })
		local hub = S.part({ shape = "Cylinder", size = Vector3.new(0.9, R, R), color = yellow, life = L })
		local lights = {}
		for i = 1, NL do
			lights[i] = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = yellow, neon = true, life = L })
		end
		local st = { h = -1.5, spin = 0, tilt = 0, red = false, done = false }
		local function draw(t)
			local cf = CFrame.new(P + UP * st.h) * CFrame.Angles(st.tilt, 0, 0) * CFrame.Angles(0, st.spin, 0)
			disc.CFrame = cf * CFrame.Angles(0, 0, math.pi / 2)
			hub.CFrame = cf * CFrame.new(0, 0.1, 0) * CFrame.Angles(0, 0, math.pi / 2)
			for i = 1, NL do
				local a = (i - 1) * math.pi * 2 / NL
				local l = lights[i]
				if l.Parent then
					l.CFrame = cf * CFrame.new(math.cos(a) * (R - 0.5), 0.6, math.sin(a) * (R - 0.5))
					if st.red then
						l.Color = red
					else
						l.Color = (math.floor(t * 12 + i) % 3 == 0) and Color3.new(1, 1, 1) or yellow
					end
				end
			end
		end
		S.say(P + UP * 6, "TUTTI IN PEDANA!", yellow, 0.9)
		S.warn(P, R, 0.9, c)
		S.loop(function(dt, t)
			if not (u.alive and disc.Parent) or st.done then
				return false
			end
			if t < 0.3 then
				st.h = -1.5 + 1.9 * (t / 0.3)
			end
			st.spin = st.spin + dt * (1.5 + ((t > 2.3) and 9 or 0))
			draw(t)
			return true
		end, 3.6)
		local function jolt(i)
			if not (u.alive and disc.Parent) then
				return
			end
			st.red = true
			S.anim(0.5, function(a)
				st.h = 0.4 - 0.6 * a
			end, function()
				if not (u.alive and disc.Parent) then
					return
				end
				st.red = false
				S.show("label", P + UP * (5 + i), { tx = WORDS[i], c = yellow, size = 0.8 + i * 0.15 })
				S.shake(P, 0.5)
				S.hit(u, P, R, 3 * k, { knock = 0, up = 24, fx = item.fx, bag = bag })
				S.anim(0.25, function(a)
					st.h = -0.2 + 1.6 * math.sin(a * math.pi)
				end)
			end)
		end
		S.seq({
			{ 0.4, function() jolt(1) end },
			{ 1.05, function() jolt(2) end },
			{ 1.7, function() jolt(3) end },
			{ 2.3, function()
				if not (u.alive and disc.Parent) then
					return
				end
				S.warn(P, R, 0.65, red)
				S.show("label", P + UP * 8, { tx = "GIRO FINALE!", c = red, size = 1.1 })
				S.anim(0.6, function(a)
					st.tilt = 0.5 * S.ease.out(a)
					st.h = 0.4 + a
				end)
			end },
			{ 2.95, function()
				if not (u.alive and disc.Parent) then
					return
				end
				S.fx("vortex", { c = c, pos = P, r = R, time = 0.6 })
				S.show("confetti", P + UP * 3, { c = red, c2 = yellow, n = 14 })
				local _, list = S.hit(u, P, R, 7 * k, { knock = 48, up = 16, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1.6, 1, u)
				end
				st.done = true
				S.fade(disc, 0.5)
				S.fade(hub, 0.5)
				for i = 1, NL do
					S.fade(lights[i], 0.5)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or G.now() - (w.tagT or -10) < 4 then
				return
			end
			w.tagT = G.now()
			ride(ps, item)
		end,
	}
end
