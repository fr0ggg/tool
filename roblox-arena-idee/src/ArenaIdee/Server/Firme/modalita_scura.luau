-- MODALITA SCURA (stella O, aura): il buio che acceca i nemici vicini resta. In piu' per terra sotto il nemico
-- compare un INTERRUTTORE A SLITTA gigante, con il sole da una parte e la luna dall'altra (la corsia e'
-- l'avviso): "SOLE... O LUNA?". Il pomellone rotola dal sole alla luna e lo travolge, "TEMA SCURO!", e su di
-- lui cala una cupola nera. Poi qualcuno ci ripensa, "TROPPO BUIO!": il pomello torna indietro e "TEMA
-- CHIARO!", un lampo bianco accecante lo lascia stordito.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREY = Color3.fromRGB(70, 70, 80)
	local SUN = Color3.fromRGB(255, 210, 60)
	local MOON = Color3.fromRGB(235, 235, 255)
	local NIGHT = Color3.fromRGB(15, 15, 25)

	local function slide(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		local k = S.mul(item)
		local bag = { item = item }
		local cT = item.colors[2] or GREY
		local cN = item.colors[1] or NIGHT
		local c = G.fxColor(item.fx, MOON)
		local P = S.ground(e and G.pos(e) or S.front(u, 16, ps.aim))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local S1, S2 = P - side * 8, P + side * 8
		local L = 3.4
		local flat = CFrame.lookAt(P, P + side)
		local all = {}
		all[#all + 1] = S.part({ size = Vector3.new(3.4, 0.4, 16), cf = flat * CFrame.new(0, 0.2, 0), color = cT, life = L })
		local strip = S.part({ size = Vector3.new(1, 0.1, 15), cf = flat * CFrame.new(0, 0.45, 0), color = c, neon = true, transp = 0.4, life = L })
		all[#all + 1] = strip
		for s = -1, 1, 2 do
			all[#all + 1] = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 3.4, 3.4), cf = CFrame.new(P + side * s * 8 + UP * 0.2) * CFrame.Angles(0, 0, math.pi / 2), color = cT, life = L })
		end
		all[#all + 1] = S.part({ shape = "Ball", size = Vector3.new(2.4, 2.4, 2.4), pos = S1 - side * 2 + UP * 3, color = SUN, neon = true, life = L })
		local mp = S2 + side * 2 + UP * 3
		all[#all + 1] = S.part({ shape = "Ball", size = Vector3.new(2.4, 2.4, 2.4), pos = mp, color = MOON, neon = true, life = L })
		all[#all + 1] = S.part({ shape = "Ball", size = Vector3.new(2.2, 2.2, 2.2), pos = mp + side * 0.8 - d * 0.5, color = cN, life = L })
		local knob = S.part({ shape = "Ball", size = Vector3.new(3.4, 3.4, 3.4), color = MOON, life = L })
		local dome = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), pos = P, color = cN, transp = 0.25, life = L })
		all[#all + 1] = knob
		all[#all + 1] = dome
		local st = { x = -8, roll = 0 }
		S.loop(function()
			if not knob.Parent then
				return false
			end
			knob.CFrame = CFrame.new(P + side * st.x + UP * 2.1) * CFrame.fromAxisAngle(d, -st.x / 1.7)
			return u.alive
		end, L)
		S.warn(P, 3.4, 0.75, c)
		S.say(P + UP * 7, "SOLE... O LUNA?", MOON, 0.8)
		S.seq({
			{ 0.75, function()
				if not u.alive then
					return
				end
				local seen = {}
				local prev = S1
				S.anim(0.4, function(a)
					st.x = -8 + 16 * S.ease.inOut(a)
					knob.Color = MOON:Lerp(cN, a)
					local cur = P + side * st.x
					S.sweep(u, prev + UP * 1.5, cur + UP * 1.5, 2.6, 6 * k, { knock = 16, fx = item.fx, bag = bag }, seen)
					prev = cur
				end)
			end },
			{ 1.15, function()
				S.show("label", P + UP * 8, { tx = "TEMA SCURO!", c = MOON, size = 1.2 })
				strip.Color = cN
				S.anim(0.3, function(a)
					local s = 0.5 + 12 * S.ease.back(a)
					dome.Size = Vector3.new(s, s, s)
				end)
				if e and e.alive then
					S.show("tint", e, { c = cN, dur = 1.2 })
				end
			end },
			{ 1.65, function()
				S.show("bubble", P + UP * 9, { tx = "TROPPO BUIO!", c = MOON })
				S.warn(P, 6, 0.75, c)
			end },
			{ 2.1, function()
				S.anim(0.3, function(a)
					st.x = 8 - 16 * S.ease.inOut(a)
					knob.Color = cN:Lerp(SUN, a)
				end)
			end },
			{ 2.4, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "TEMA CHIARO!", c = SUN, size = 1.3 })
				S.show("flash", P, { c = Color3.new(1, 1, 1), r = 16 })
				S.flash(P + UP * 3, Color3.new(1, 1, 1), 8)
				strip.Color = SUN
				dome.Color = Color3.new(1, 1, 1)
				S.fade(dome, 0.3)
				S.hit(u, P, 6, 6 * k, { knock = 8, stun = 0.8, fx = item.fx, bag = bag })
			end },
			{ 2.9, function()
				for i = 1, #all do
					if all[i].Parent then
						S.fade(all[i], 0.4)
					end
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				slide(ps, item)
			end, "modalita_scura")
		end,
	}
end
