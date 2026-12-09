-- PHO (stella T, aura): il profumo del brodo che cura te e chi ti sta vicino resta. In piu' davanti al nemico
-- spunta una CIOTOLONA di pho tiepido con i noodles di riso che penzolano dal bordo e due foglie di basilico
-- che galleggiano. Il brodo comincia a dondolare avanti e indietro come in una piscina a onde: "SCIAF!",
-- "SCIAF!", ogni ondata scavalca il bordo e gli bagna i piedi (il cerchio e' l'avviso). Alla terza, "ONDA
-- LUNGA!", il brodo esce tutto insieme in un'onda tiepida che lo porta via tra foglioline verdi.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BOWL = Color3.fromRGB(245, 245, 240)
	local BROTH = Color3.fromRGB(225, 185, 110)
	local NOODLE = Color3.fromRGB(250, 248, 235)
	local BASIL = Color3.fromRGB(70, 160, 70)

	local function go(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or BROTH
		local cG = item.colors[2] or BASIL
		local c = G.fxColor(item.fx, cB)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local sd = Vector3.new(-d.Z, 0, d.X)
		local C = P - d * 5.5
		local L = 3.6
		local bowl = S.part({ shape = "Cylinder", size = Vector3.new(2.2, 6.5, 6.5), color = BOWL, mat = "SmoothPlastic", life = L })
		local foot = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 3.5, 3.5), color = BOWL, life = L })
		local broth = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 5.8, 5.8), color = cB, mat = "Glass", transp = 0.15, life = L })
		local noodles, leaves = {}, {}
		for i = 1, 3 do
			noodles[i] = S.part({ size = Vector3.new(0.35, 2.4, 0.12), color = NOODLE, life = L })
		end
		for i = 1, 2 do
			leaves[i] = S.part({ size = Vector3.new(1.2, 0.12, 0.7), color = cG, life = L })
		end
		-- y: uscita da terra; amp: ampiezza del dondolio
		local st = { y = -4, amp = 0.05, w = 6 }
		S.loop(function(dt, t)
			if not bowl.Parent then
				return false
			end
			local base = C + UP * st.y
			foot.CFrame = CFrame.new(base + UP * 0.3) * CFrame.Angles(0, 0, math.pi / 2)
			bowl.CFrame = CFrame.new(base + UP * 1.6) * CFrame.Angles(0, 0, math.pi / 2)
			local tilt = math.sin(t * st.w) * st.amp
			local top = CFrame.lookAt(base + UP * 2.6, base + UP * 2.6 + d) * CFrame.Angles(tilt, 0, 0)
			broth.CFrame = top * CFrame.Angles(0, 0, math.pi / 2)
			for i = 1, 2 do
				local s = (i == 1) and -1 or 1
				leaves[i].CFrame = top * CFrame.new(s * 1.3, 0.25, s * 0.8) * CFrame.Angles(0, t * 0.8 * s, 0)
			end
			for i = 1, 3 do
				local a = (i - 2) * 0.7
				local o = sd * math.sin(a) * 3.2 - d * math.cos(a) * 3.2
				local flop = math.sin(t * st.w + i) * st.amp * 1.5
				noodles[i].CFrame = CFrame.lookAt(base + o + UP * 2.2, base + o * 2 + UP * 2.2) * CFrame.Angles(flop, 0, 0)
			end
			return u.alive
		end, L)
		S.anim(0.35, function(a)
			st.y = -4 * (1 - S.ease.back(a))
		end)
		S.say(C + UP * 5, "TIEPIDO E BUONO!", cG, 0.8)
		S.anim(1.0, function(a)
			st.amp = 0.05 + 0.3 * a
		end)
		local function wave(tx, r, dmg, opts)
			if not u.alive then
				return
			end
			S.show("label", P + UP * 5, { tx = tx, c = cB, size = 1 })
			S.show("props", C + UP * 3 + d * 2, { c = cB, c2 = cG, mode = "ball", n = 5, r = 2 })
			opts.fx = item.fx
			opts.bag = bag
			S.hit(u, P, r, dmg * k, opts)
		end
		S.warn(P, 4, 0.9, c)
		S.seq({
			{ 0.9, function()
				wave("SCIAF!", 4, 3, { knock = 8, slow = 1 })
			end },
			{ 1.1, function()
				if e.alive and (G.pos(e) - P).Magnitude < 7 then
					P = S.ground(G.pos(e))
				end
				S.warn(P, 4, 0.6, c)
				st.amp = 0.45
			end },
			{ 1.7, function()
				wave("SCIAF!", 4, 3, { knock = 10, slow = 1 })
			end },
			{ 1.9, function()
				S.say(C + UP * 5, "ONDA LUNGA!", cB, 0.8)
				st.amp = 0.7
				st.w = 9
				S.warn(P, 5.5, 0.8, c)
			end },
			{ 2.7, function()
				if not u.alive then
					return
				end
				st.amp = 0.05
				st.w = 3
				local w = S.part({ size = Vector3.new(7, 2.4, 1.6), color = cB, mat = "Glass", transp = 0.3, life = 0.8 })
				S.fly(w, C + UP * 1.5, P + d * 7 + UP * 1, 0.45, 0.6)
				S.fade(w, 0.5)
				S.show("props", P + UP * 2, { c = cG, c2 = NOODLE, mode = "wedge", n = 8, r = 4 })
				S.show("label", P + UP * 7, { tx = "SPLAAASH!", c = cB, size = 1.3 })
				S.line(u, C, P + d * 7, 5, 8 * k, { knock = 26, up = 8, fx = item.fx, bag = bag })
			end },
			{ 3.1, function()
				for _, p in ipairs({ bowl, foot, broth, noodles[1], noodles[2], noodles[3], leaves[1], leaves[2] }) do
					S.fade(p, 0.4)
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
				go(ps, item)
			end, "pho")
		end,
	}
end
