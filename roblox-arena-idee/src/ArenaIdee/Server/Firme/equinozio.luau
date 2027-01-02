-- EQUINOZIO (stella K, buff): via tutti gli stati brutti, come sempre. In piu' sotto il nemico il terreno
-- si divide in due: meta' GIORNO (gialla) e meta' NOTTE (blu), e sopra di lui un sole e una luna girano
-- in tondo come le lancette. Il sole scende sulla meta' gialla, "GIORNO!", poi la luna fa piovere stelline
-- sulla meta' blu, "NOTTE!" (ogni meta' si accende prima). Alla fine sole e luna si incontrano al centro:
-- "PARI!", e un anello di luce mezzo oro e mezzo blu lo spinge via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SUN = Color3.fromRGB(255, 210, 60)
	local NIGHT = Color3.fromRGB(35, 45, 120)
	local MOON = Color3.fromRGB(210, 220, 255)

	local function balance(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 14))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local k = S.mul(item)
		local bag = { item = item }
		local cD = item.colors[1] or SUN
		local cN = item.colors[2] or NIGHT
		local L = 3.2
		local dayP, nightP = P + side * 2, P - side * 2
		local day = S.part({ size = Vector3.new(4, 0.15, 7), color = cD, neon = true, transp = 0.55, life = L, cf = S.face(dayP + UP * 0.1, d) })
		local night = S.part({ size = Vector3.new(4, 0.15, 7), color = cN, neon = true, transp = 0.45, life = L, cf = S.face(nightP + UP * 0.1, d) })
		local sun = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), color = SUN, neon = true, life = L })
		local moon = S.part({ shape = "Ball", size = Vector3.new(1.5, 1.5, 1.5), color = MOON, neon = true, life = L })
		local bite = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = cN, life = L })
		local axle = S.part({ size = Vector3.new(0.25, 0.25, 5), color = Color3.fromRGB(240, 240, 240), mat = "Metal", life = L })
		-- st.a = angolo delle lancette, st.r = raggio, st.h = quota, st.sunDip / st.moonDip = discesa sul proprio lato
		local st = { a = 0, r = 2.5, h = 7, spin = 2, sunDip = 0, moonDip = 0 }
		S.loop(function(dt, t)
			if not sun.Parent then
				return false
			end
			st.a = st.a + dt * st.spin
			local C = P + UP * st.h
			local o = side * math.cos(st.a) + UP * math.sin(st.a)
			local sp = C + o * st.r
			local mp = C - o * st.r
			sp = sp:Lerp(dayP + UP * 2, st.sunDip)
			mp = mp:Lerp(nightP + UP * 3.5, st.moonDip)
			sun.CFrame = CFrame.new(sp)
			moon.CFrame = CFrame.new(mp)
			bite.CFrame = CFrame.new(mp + side * 0.55 - d * 0.3)
			local mid = (sp + mp) / 2
			local seg = sp - mp
			axle.Size = Vector3.new(0.25, 0.25, math.max(0.3, seg.Magnitude))
			if seg.Magnitude > 0.1 then
				axle.CFrame = CFrame.lookAt(mid, sp)
			end
			return t < L
		end, L)
		S.show("sparkle", u.model, { c = cD, n = 8 })
		S.seq({
			{ 0, function()
				S.say(P + UP * 9.5, "GIORNO...", cD, 0.6)
				S.warn(dayP, 2.8, 0.65, cD)
			end },
			{ 0.4, function()
				S.anim(0.25, function(a)
					st.sunDip = a
				end)
			end },
			{ 0.65, function()
				if not u.alive then
					return
				end
				S.show("label", dayP + UP * 5, { tx = "GIORNO!", c = cD, size = 1 })
				S.fx("pulse", { c = cD, pos = dayP + UP, r = 3 })
				S.hit(u, dayP, 2.8, 4 * k, { knock = 6, fx = item.fx, bag = bag })
				S.anim(0.25, function(a)
					st.sunDip = 1 - a
				end)
				S.say(P + UP * 9.5, "...NOTTE", MOON, 0.6)
				S.warn(nightP, 2.8, 0.65, MOON)
			end },
			{ 1.05, function()
				S.anim(0.25, function(a)
					st.moonDip = a
				end)
				for i = 1, 3 do
					local s = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = MOON, neon = true, life = 0.6 })
					local g = nightP + side * ((i - 2) * 1.2) + d * ((i % 2) - 0.5)
					S.fly(s, g + UP * 7, g + UP * 0.3, 0.3 + i * 0.05, 0, function()
						S.remove(s)
					end)
				end
			end },
			{ 1.35, function()
				if not u.alive then
					return
				end
				S.show("label", nightP + UP * 5, { tx = "NOTTE!", c = MOON, size = 1 })
				S.show("glyphs", nightP + UP * 2, { tx = "*", c = MOON, n = 6, mode = "burst", dur = 0.5 })
				S.hit(u, nightP, 2.8, 4 * k, { slow = 1.2, fx = item.fx, bag = bag })
				S.anim(0.25, function(a)
					st.moonDip = 1 - a
				end)
			end },
			{ 1.6, function()
				S.say(P + UP * 9.5, "EQUILIBRIO...", Color3.fromRGB(255, 255, 255), 0.7)
				S.warn(P, 4.2, 0.75, Color3.fromRGB(255, 255, 255))
				st.spin = 9
				S.anim(0.7, function(a)
					st.r = 2.5 * (1 - a)
					st.h = 7 - 4.5 * a * a
				end)
			end },
			{ 2.35, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "PARI!", c = cD, size = 1.4 })
				S.show("ring", P + UP, { c = cD, c2 = MOON, r = 6 })
				S.fx("nova", { c = cD, pos = P + UP, r = 5 })
				S.hit(u, P, 4.2, 7 * k, { knock = 24, up = 10, fx = item.fx, bag = bag })
				for _, p in ipairs({ day, night, sun, moon, bite, axle }) do
					S.fade(p, 0.5)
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
			G.after(0.25, function()
				balance(ps, item)
			end, "equinozio")
		end,
	}
end
