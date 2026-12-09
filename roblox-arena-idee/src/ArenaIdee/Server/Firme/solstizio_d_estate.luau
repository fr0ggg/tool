-- SOLSTIZIO D'ESTATE (stella P, buff): tu e i tuoi amici al massimo della forza, come sempre. In piu' e' il
-- giorno in cui il sole sta piu' in alto di tutto l'anno, e lui vuole il RECORD: davanti al nemico si alzano
-- i due ritti del SALTO IN ALTO con l'asticella altissima. Il sole con la fascetta da atleta prende la
-- rincorsa a saltelli, "IL SOLE PIU' ALTO DELL'ANNO!", stacca, scavalca l'asticella e atterra proprio sul
-- nemico, che fa da materasso (il cerchio e' l'avviso): "RECORD!". Coriandoli, e il sole fa l'inchino.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SUN = Color3.fromRGB(255, 215, 50)
	local ORANGE = Color3.fromRGB(255, 140, 30)
	local POLE = Color3.fromRGB(240, 240, 240)
	local BAND = Color3.fromRGB(230, 50, 60)

	local function record(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or SUN
		local c = G.fxColor(item.fx, item.colors[2] or ORANGE)
		local P = S.ground(e and G.pos(e) or S.front(u, 16, ps.aim))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.6
		local R = 3.2
		local BAR = P - d * 5
		local HB = 11
		local poles = {}
		for i = 1, 2 do
			local sx = (i == 1) and -1 or 1
			poles[i] = S.part({ size = Vector3.new(0.5, HB + 1, 0.5), cf = CFrame.new(BAR + side * sx * 4 + UP * (-HB / 2)), color = POLE, life = L })
		end
		local bar = S.part({ shape = "Cylinder", size = Vector3.new(8, 0.35, 0.35), cf = CFrame.lookAt(BAR + UP * HB, BAR + UP * HB + d) * CFrame.Angles(0, math.pi / 2, 0), color = BAND, transp = 1, life = L })
		local sun = S.part({ shape = "Ball", size = Vector3.new(R, R, R), color = cS, neon = true, life = L })
		local band = S.part({ shape = "Cylinder", size = Vector3.new(0.6, R * 1.02, R * 1.02), color = BAND, life = L })
		local eyes = {}
		for i = 1, 2 do
			eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.6, 0.5), color = Color3.fromRGB(50, 30, 10), life = L })
		end
		local all = { poles[1], poles[2], bar, sun, band, eyes[1], eyes[2] }
		-- pos = centro del sole, look = dove guarda, spin = giravolta
		local st = { pos = P - d * 19 + UP * (R / 2), look = d, spin = 0 }
		S.loop(function(dt, t)
			if not sun.Parent then
				return false
			end
			local cf = CFrame.lookAt(st.pos, st.pos + st.look) * CFrame.Angles(st.spin, 0, 0)
			sun.CFrame = cf
			band.CFrame = cf * CFrame.new(0, R * 0.22, 0) * CFrame.Angles(0, 0, math.pi / 2)
			for i = 1, 2 do
				local sx = (i == 1) and -1 or 1
				eyes[i].CFrame = cf * CFrame.new(sx * 0.6, 0.1, -R * 0.44)
			end
			return u.alive
		end, L)
		-- i ritti salgono da terra e l'asticella si accende
		S.anim(0.4, function(a)
			for i = 1, 2 do
				local sx = (i == 1) and -1 or 1
				poles[i].CFrame = CFrame.new(BAR + side * sx * 4 + UP * ((HB + 1) / 2 - (HB + 1) * (1 - a)))
			end
		end, function()
			bar.Transparency = 0
			S.show("label", BAR + UP * (HB + 3), { tx = "ASTICELLA ALTISSIMA!", c = BAND, size = 0.8 })
		end)
		S.say(st.pos + UP * 3, "IL SOLE PIU' ALTO DELL'ANNO!", cS, 0.9)
		-- rincorsa: tre saltelli fino allo stacco
		local A = P - d * 12 + UP * (R / 2)
		S.anim(0.75, function(a)
			local hop = math.abs(math.sin(a * 3 * math.pi)) * 1.6
			st.pos = (P - d * 19 + UP * (R / 2)):Lerp(A, a) + UP * hop
		end)
		S.seq({
			{ 0.8, function()
				if not u.alive then
					return
				end
				S.warn(P, 4, 0.9, c)
				S.show("label", A + UP * 4, { tx = "HOP!", c = cS, size = 0.9 })
				local B = P + UP * (R / 2 + 0.8)
				local M = BAR + UP * (HB + 2.5)
				local C = M * 2 - (A + B) * 0.5
				S.anim(0.85, function(a)
					local b = 1 - a
					st.pos = A * (b * b) + C * (2 * a * b) + B * (a * a)
					st.spin = -a * math.pi * 2
				end)
			end },
			{ 1.7, function()
				if not u.alive then
					return
				end
				st.spin = 0
				S.show("label", P + UP * 8, { tx = "RECORD!", c = cS, size = 1.5 })
				S.show("confetti", P + UP * 5, { c = cS, n = 14 })
				S.shake(P, 0.45)
				S.hit(u, P, 4, 11 * k, { knock = 10, up = 12, fx = item.fx, bag = bag })
			end },
			{ 2.1, function()
				st.look = -d
				S.say(sun, "MEDAGLIA DI SOLE!", cS, 0.7)
				S.anim(0.5, function(a)
					st.spin = 0.6 * math.sin(a * math.pi)
				end)
			end },
			{ 3.0, function()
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
				record(ps, item)
			end, "solstizio_d_estate")
		end,
	}
end
