-- SOLE DI MEZZANOTTE (stella P, aura): il sole che non tramonta brucia i mostri e ti rimette in forze come
-- sempre. In piu' sopra il nemico arriva il sole, sveglissimo, e sopra di lui una lunetta in berretto da
-- notte: "E' MEZZANOTTE: A NANNA!". La luna lo spinge giu' sotto terra come una palla in piscina... ma il
-- sole non ci sta: "NON HO SONNO!" e riaffiora di colpo proprio sotto il nemico, "BOING!" (prima si accende
-- il cerchio). Tre volte! Alla terza schizza altissimo, la luna si arrende ("UFFA...") e il sole ti scalda.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SUN = Color3.fromRGB(255, 170, 50)
	local MOON = Color3.fromRGB(225, 230, 245)
	local CAP = Color3.fromRGB(60, 70, 150)

	local function noSleep(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or SUN
		local c = G.fxColor(item.fx, cS)
		local P = S.ground(e and G.pos(e) or S.front(u, 16, ps.aim))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 4.2
		local R = 4
		local sun = S.part({ shape = "Ball", size = Vector3.new(R, R, R), color = cS, neon = true, life = L })
		local eyes = {}
		for i = 1, 2 do
			eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.9, 0.7), color = Color3.fromRGB(40, 25, 10), life = L })
		end
		local moon = S.part({ shape = "Ball", size = Vector3.new(2.4, 2.4, 2.4), color = MOON, mat = "Slate", life = L })
		local cap = S.part({ shape = "Wedge", size = Vector3.new(1.4, 1.8, 1.8), color = item.colors[2] or CAP, life = L })
		local pom = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = Color3.new(1, 1, 1), life = L })
		local all = { sun, eyes[1], eyes[2], moon, cap, pom }
		-- y = altezza del sole (centro) sopra il nemico, my = luna sopra il sole, mx = luna spostata di lato
		local st = { y = 9, my = R / 2 + 1.2, mx = 0 }
		S.loop(function(dt, t)
			if not sun.Parent then
				return false
			end
			local sp = P + UP * st.y
			sun.CFrame = CFrame.new(sp)
			for i = 1, 2 do
				local sx = (i == 1) and -1 or 1
				eyes[i].CFrame = CFrame.new(sp - d * R * 0.44 + side * sx * 0.7 + UP * 0.5)
			end
			local mp = sp + UP * st.my + side * st.mx
			moon.CFrame = CFrame.new(mp)
			cap.CFrame = CFrame.lookAt(mp + UP * 1.4, mp + UP * 1.4 + side) * CFrame.Angles(0, 0, 0.3)
			pom.CFrame = CFrame.new(mp + UP * 2.4 + side * 0.6)
			return u.alive
		end, L)
		S.say(P + UP * 15, "E' MEZZANOTTE: A NANNA!", MOON, 0.9)
		local function push(at)
			G.after(at, function()
				S.show("label", P + UP * 10, { tx = "GIU'!", c = MOON, size = 0.8 })
				local from = st.y
				S.anim(0.35, function(a)
					st.y = from + (-R / 2 - 1.5 - from) * S.ease.inOut(a)
				end)
			end, "mezzanotte spinta")
		end
		local function pop(at, dmg, up, last)
			G.after(at - 0.7, function()
				if u.alive then
					S.warn(P, 3.8, 0.7, c)
					S.say(P + UP * 4, "NON HO SONNO!", cS, 0.6)
				end
			end, "mezzanotte avviso")
			G.after(at, function()
				if not u.alive then
					return
				end
				local top = last and 14 or 6
				S.anim(0.2, function(a)
					st.y = (-R / 2 - 1.5) + (top + R / 2 + 1.5) * S.ease.out(a)
				end)
				S.show("label", P + UP * 8, { tx = last and "SVEGLISSIMO!" or "BOING!", c = cS, size = last and 1.4 or 1 })
				S.show("ring", P + UP * 0.4, { c = cS, r = 4, n = 1, dur = 0.35 })
				S.hit(u, P, 3.8, dmg, { knock = last and 12 or 4, up = up, fx = item.fx, bag = bag })
			end, "mezzanotte boing")
		end
		push(0.35)
		pop(1.3, 5 * k, 14, false)
		push(1.55)
		pop(2.3, 5 * k, 14, false)
		push(2.55)
		pop(3.3, 8 * k, 22, true)
		S.seq({
			{ 3.5, function()
				S.say(moon, "UFFA...", MOON, 0.6)
				S.anim(0.6, function(a)
					st.mx = 8 * a
					st.my = R / 2 + 1.2 + 4 * a
				end)
				S.show("sparkle", P + UP * 14, { c = cS, n = 8 })
				if u.alive then
					G.heal(u, 4 * k, u)
				end
			end },
			{ 3.9, function()
				for i = 1, #all do
					if all[i].Parent then
						S.fade(all[i], 0.3)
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
				noSleep(ps, item)
			end, "sole_di_mezzanotte")
		end,
	}
end
