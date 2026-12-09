-- LUCI RGB (stella O, aura): le luci ti danno forza e confondono chi ti sta vicino, come sempre. In piu'
-- attorno al nemico si srotola per terra una STRISCIA LED che cambia colore e fa girare la luce in tondo,
-- sempre piu' veloce: "+30 FPS!", "+60 FPS!", "+144 FPS!" (piu' luci = piu' veloce, si sa). Al giro
-- troppo veloce la striscia va in "+999 FPS!", si surriscalda e salta in aria a coriandoli di luce:
-- chi c'e' dentro resta abbagliato e confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local N = 12
	local R = 4.5

	return {
		route = "power",
		onUse = function(ps, item, w)
			local u = ps.unit
			if not (u and u.alive and u.root) then
				return
			end
			local bag = { item = item }
			local k = S.mul(item)
			local c1 = item.colors[2] or Color3.fromRGB(170, 60, 255)
			local cF = G.fxColor(item.fx, c1)
			local L = 3.2
			local leds = {}
			for i = 1, N do
				leds[i] = S.part({ size = Vector3.new(0.5, 0.25, 2.3), color = c1, neon = true, transp = 1, life = L })
			end
			local st = { P = nil, unroll = 0, speed = 0.4, phase = 0, pop = 0 }
			S.loop(function(dt, t)
				if st.done or not (leds[1].Parent and u.alive) then
					return false
				end
				if not st.P then
					return true
				end
				st.phase = st.phase + st.speed * (dt or 0.03)
				local head = math.floor((st.phase % 1) * N) + 1
				for i = 1, N do
					local a = (i - 0.5) / N * math.pi * 2
					local p = st.P + Vector3.new(math.cos(a) * R, 0.2 + st.pop * math.abs(math.sin(i * 1.7)) * 4, math.sin(a) * R)
					leds[i].CFrame = CFrame.lookAt(p, p + Vector3.new(-math.sin(a), 0, math.cos(a))) * CFrame.Angles(st.pop * i, 0, 0)
					leds[i].Transparency = (i <= st.unroll * N) and 0 or 1
					local hue = ((i / N) + st.phase) % 1
					leds[i].Color = (i == head) and Color3.new(1, 1, 1) or Color3.fromHSV(hue, 1, 1)
				end
				return true
			end, L)
			local P
			G.after(0.2, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 45)
				P = S.ground(e and G.pos(e) or S.front(u, 14))
				st.P = P
				S.anim(0.3, function(a)
					st.unroll = a
				end)
				S.say(P + UP * 6, "RGB ATTIVO!", c1, 0.6)
				S.warn(P, R + 0.5, 0.9, cF)
			end, "rgb srotola")
			local labels = { { 0.55, "+30 FPS!", 1.2 }, { 0.85, "+60 FPS!", 2.4 }, { 1.1, "+144 FPS!", 4 } }
			for i = 1, #labels do
				local lb = labels[i]
				G.after(lb[1], function()
					if not (u.alive and P) then
						return
					end
					st.speed = lb[3]
					S.show("label", P + UP * (5 + i * 0.6), { tx = lb[2], c = Color3.fromHSV(i / 4, 1, 1), size = 0.6 + i * 0.15 })
				end, "rgb fps")
			end
			-- primo colpo: il lampo bianco della luce che gira troppo forte
			G.after(1.1, function()
				if not (u.alive and P) then
					return
				end
				S.show("flash", P + UP * 2, { c = Color3.new(1, 1, 1), r = 10 })
				S.hit(u, P, R + 0.5, 4 * k, { knock = 2, fx = item.fx, bag = bag })
				S.warn(P, R + 0.5, 0.75, Color3.fromRGB(255, 80, 40))
			end, "rgb lampo")
			G.after(1.4, function()
				if not (u.alive and P) then
					return
				end
				st.speed = 9
				S.show("label", P + UP * 7.5, { tx = "+999 FPS!", c = Color3.fromRGB(255, 80, 40), size = 1.2 })
				S.show("smoke", P + UP, { c = Color3.fromRGB(120, 120, 130), n = 5, r = R })
			end, "rgb caldo")
			G.after(1.85, function()
				if not (u.alive and P) then
					return
				end
				S.anim(0.4, function(a)
					st.pop = a
				end)
				S.show("confetti", P + UP * 2, { n = 30 })
				S.show("sparkle", P + UP * 2, { c = cF, n = 14 })
				S.fx("nova", { c = cF, pos = P + UP, r = R + 1 })
				local _, list = S.hit(u, P, R + 0.5, 8 * k, { knock = 14, up = 10, fx = item.fx, bag = bag })
				for j = 1, #list do
					S.status(list[j].u, "confuse", 1.5)
				end
				S.say(P + UP * 4, "SURRISCALDATO!", c1, 0.7)
			end, "rgb scoppio")
			G.after(2.4, function()
				st.done = true
				for i = 1, N do
					S.fade(leds[i], 0.4)
				end
			end, "rgb fine")
		end,
	}
end
