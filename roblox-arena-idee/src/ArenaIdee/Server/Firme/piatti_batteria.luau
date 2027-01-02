-- PIATTI DELLA BATTERIA (stella P, aura): il CRASH che stordisce chi ti sta vicino resta. In piu' accanto
-- al nemico cade un piatto gigante, "DLANG!", che invece di stare fermo si mette a girare sul bordo come una
-- moneta lasciata cadere sul tavolo: gira attorno al nemico sempre piu' stretto e piu' sdraiato, "WOM...
-- WOM.. WOMWOMWOM" (il cerchio e' l'avviso), sempre piu' veloce... finche' si schiaccia di piatto proprio su
-- di lui: "SHHHAAANG!", un'onda di suono che lo lascia stordito mentre il piatto trema ancora.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(225, 180, 70)

	local function rad0(st)
		return Vector3.new(math.cos(st.th), 0, math.sin(st.th))
	end

	local function coin(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or GOLD
		local cB = item.colors[2] or Color3.fromRGB(190, 120, 60)
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 240, 150))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local L = 3.3
		local RD = 3.6 -- raggio del piatto
		local plate = S.part({ shape = "Cylinder", size = Vector3.new(0.3, RD * 2, RD * 2), color = cG, mat = "Metal", life = L })
		local bell = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 2, 2), color = cB, mat = "Metal", life = L })
		local mark = S.part({ size = Vector3.new(0.34, RD * 1.6, 0.25), color = cB, mat = "Metal", life = L })
		-- th = angolo del giro attorno al nemico, R = distanza, lean = inclinazione (pi/2 dritto, 0 sdraiato)
		local st = { th = math.atan2(-d.Z, -d.X), R = 6, lean = 1.45, roll = 0, y = 0, tremble = 0 }
		S.loop(function(dt, t)
			if not plate.Parent then
				return false
			end
			local rad = Vector3.new(math.cos(st.th), 0, math.sin(st.th))
			local tan = Vector3.new(-rad.Z, 0, rad.X)
			local n = UP * math.cos(st.lean) + rad * math.sin(st.lean)
			local pos = P + rad * st.R + UP * (RD * math.sin(st.lean) + 0.2 + st.y + math.sin(t * 70) * st.tremble)
			local cf = CFrame.fromMatrix(pos, n, tan)
			plate.CFrame = cf
			bell.CFrame = cf * CFrame.new(0.3, 0, 0)
			mark.CFrame = cf * CFrame.Angles(st.roll, 0, 0)
			return u.alive
		end, L)
		-- 1) cade dal cielo e atterra sul bordo
		st.y = 14
		S.anim(0.35, function(a)
			st.y = 14 * (1 - a * a)
		end, function()
			S.show("label", P + rad0(st) * 6 + UP * 7, { tx = "DLANG!", c = cG, size = 1 })
		end)
		S.say(P + UP * 10, "GIRA... GIRA...", cG, 0.9)
		-- 2) gira come una moneta, sempre piu' stretto, sdraiato e veloce
		G.after(0.35, function()
			if not u.alive then
				return
			end
			local w = 4
			S.anim(1.65, function(a, dt)
				w = 4 + 22 * a * a
				st.th = st.th + w * dt
				st.roll = st.roll + w * 0.5 * dt
				st.R = 6 * (1 - a) + 0.2
				st.lean = 1.45 * (1 - a) ^ 1.4
			end)
			S.show("meter", P + UP * 9, { tx = "WOMWOMWOM", c = c, dur = 1.6 })
			S.show("label", P + UP * 6, { tx = "WOM...", c = cG, size = 0.8 })
			G.after(0.8, function()
				S.show("label", P + UP * 6, { tx = "WOMWOMWOM", c = cG, size = 1 })
			end, "piatti wom")
		end, "piatti gira")
		G.after(0.85, function()
			S.warn(P, 5, 1.15, c)
		end, "piatti avviso")
		-- 3) si schiaccia di piatto: SHHHAAANG!
		G.after(2.02, function()
			if not u.alive then
				return
			end
			st.tremble = 0.12
			S.show("label", P + UP * 8, { tx = "SHHHAAANG!", c = c, size = 1.5 })
			S.show("ring", P + UP * 1, { c = c, n = 4 })
			S.shake(P, 1.2)
			S.hit(u, P, 5, 8 * k, { knock = 26, stun = 1, fx = item.fx, bag = bag })
			S.anim(0.9, function(a)
				st.tremble = 0.12 * (1 - a)
			end)
		end, "piatti crash")
		G.after(3, function()
			S.fade(plate, 0.3)
			S.fade(bell, 0.3)
			S.fade(mark, 0.3)
		end, "piatti via")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.1, function()
				coin(ps, item)
			end, "piatti")
		end,
	}
end
