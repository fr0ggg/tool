-- MERCURIO (stella I, mossa): scatti a velocita' orbitale come sempre. In piu' sotto il nemico si stende
-- una striscia di suolo di Mercurio, grigia e piena di crateri, e all'orizzonte sorge un piccolo sole: la
-- striscia diventa arancione e "MEZZOGIORNO: 430 GRADI!" scotta. Poi il sole tramonta, la striscia si
-- fa blu e "MEZZANOTTE: MENO 180!" gela. Il sole lo sa: "QUI UN GIORNO DURA SEI MESI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ROCK = Color3.fromRGB(120, 115, 110)
	local HOT = Color3.fromRGB(255, 120, 30)
	local COLD = Color3.fromRGB(90, 160, 255)
	local SUNC = Color3.fromRGB(255, 230, 120)

	local function dayNight(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local hot = G.fxColor(item.fx, HOT)
		local e = S.enemy(u, 55)
		local P = S.ground(e and G.pos(e) or S.front(u, 14, ps.aim))
		local d = e and G.flatDir(G.pos(u), P) or S.dir(u, ps.aim)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local L = 20
		local W = 5 * math.clamp(item.size or 1, 0.8, 1.4)
		local A, B = P - d * (L / 2), P + d * (L / 2)
		local strip = S.part({ size = Vector3.new(W, 0.12, L), color = item.colors[1] or ROCK, mat = "Slate", life = 3.4, cf = S.face(P + UP * 0.07, d) })
		local craters = {}
		for i = 1, 4 do
			local off = d * ((i - 2.5) * 4.2) + Vector3.new(-d.Z, 0, d.X) * ((i % 2 == 0) and 1 or -1)
			craters[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.16, 1.6, 1.6), color = Color3.fromRGB(80, 75, 70), life = 3.4,
				cf = CFrame.new(P + off + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2) })
		end
		local sun = S.part({ shape = "Ball", size = Vector3.new(3, 3, 3), color = SUNC, neon = true, life = 3.4 })
		local horizon = B + d * 6
		local st = { h = -2 }
		S.loop(function()
			if not sun.Parent then
				return false
			end
			sun.Position = horizon + UP * st.h
			return true
		end, 3.4)
		-- alba e mezzogiorno
		S.anim(0.6, function(a)
			st.h = -2 + 10 * S.ease.out(a)
			if strip.Parent then
				strip.Color = (item.colors[1] or ROCK):Lerp(hot, a)
			end
		end)
		S.say(sun, "SORGO!", SUNC, 0.6)
		S.warn(P, W, 0.75, hot)
		S.seq({
			{ 0.75, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "MEZZOGIORNO: 430 GRADI!", c = hot, size = 1 })
				S.show("smoke", P + UP, { c = Color3.fromRGB(255, 170, 90), n = 4 })
				S.line(u, A + UP * 2, B + UP * 2, W / 2 + 0.5, 6 * k, { knock = 8, burn = 2, fx = item.fx, bag = bag })
			end },
			-- tramonto: la striscia si fa blu (nuovo avviso)
			{ 1.0, function()
				if not u.alive then
					return
				end
				S.anim(0.6, function(a)
					st.h = 8 - 11 * a
					if strip.Parent then
						strip.Color = hot:Lerp(COLD, a)
					end
				end)
				S.warn(P, W, 0.75, COLD)
			end },
			{ 1.75, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "MEZZANOTTE: MENO 180!", c = COLD, size = 1 })
				S.show("sparkle", P + UP, { c = Color3.new(1, 1, 1), n = 12, r = 3 })
				S.line(u, A + UP * 2, B + UP * 2, W / 2 + 0.5, 5 * k, { knock = 6, slow = 2, freeze = 0.7, fx = item.fx, bag = bag })
				if strip.Parent then
					strip.Transparency = 0.25
				end
			end },
			{ 2.3, function()
				S.say(horizon + UP * 3, "QUI UN GIORNO DURA SEI MESI!", SUNC, 1)
				S.fade(strip, 0.8)
				for i = 1, 4 do
					S.fade(craters[i], 0.8)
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
				dayNight(ps, item)
			end, "mercurio")
		end,
	}
end
