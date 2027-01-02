-- LEGIONARIO (stella J, shield): la cupola di scudi resta. In piu' davanti a te si forma una piccola
-- TESTUGGINE che marcia da sola: quattro scudi rossi e oro in quadrato con il tetto e sotto tante
-- gambette che vanno a tempo, "SINISTR! DESTR!", fino al nemico, e lo chiude dentro. "ALT!", a terra si
-- accende il cerchio e al grido "SCUDI FUORI!" i quattro scudi si spalancano a fiore e spingono via tutti;
-- il tetto vola in alto e gli ricade in testa: "TONK!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(190, 30, 35)
	local GOLD = Color3.fromRGB(240, 190, 60)
	local LEG = Color3.fromRGB(120, 80, 50)

	local function march(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or RED
		local c2 = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, c2)
		local e = S.enemy(u, 45)
		local P = S.ground(e and G.pos(e) or S.front(u, 14))
		local from = S.ground(G.pos(u) + G.flatDir(G.pos(u), P) * 3)
		local d = G.flatDir(from, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local L = 3.4
		local shields, bands, feet = {}, {}, {}
		for i = 1, 4 do
			shields[i] = S.part({ size = Vector3.new(3.4, 3, 0.3), color = c1, life = L })
			bands[i] = S.part({ size = Vector3.new(0.5, 3.05, 0.35), color = c2, mat = "Metal", life = L })
		end
		local roof = S.part({ size = Vector3.new(3.8, 0.3, 3.8), color = c1, life = L })
		local boss = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = c2, mat = "Metal", life = L })
		for i = 1, 8 do
			feet[i] = S.part({ size = Vector3.new(0.45, 0.8, 0.6), color = LEG, life = L })
		end
		local st = { C = from, open = 0, roofY = 0, spin = 0, walk = 1 }
		S.loop(function(dt, t)
			if not roof.Parent then
				return false
			end
			local base = S.face(st.C, d)
			for i = 1, 4 do
				local cf = base * CFrame.Angles(0, (i - 1) * math.pi / 2, 0) * CFrame.new(0, 0.6, -1.8)
					* CFrame.Angles(-st.open * 1.3, 0, 0) * CFrame.new(0, 1.5, 0)
				shields[i].CFrame = cf
				bands[i].CFrame = cf * CFrame.new(0, 0, -0.05)
			end
			local rc = base * CFrame.new(0, 3.3 + st.roofY, 0) * CFrame.Angles(0, st.spin, 0)
			roof.CFrame = rc
			boss.CFrame = rc * CFrame.new(0, 0.3, 0)
			for i = 1, 8 do
				local ang = (i - 1) * math.pi / 4
				local lift = math.max(0, math.sin(t * 14 + (i % 2) * math.pi)) * 0.5 * st.walk
				feet[i].CFrame = base * CFrame.new(math.cos(ang) * 1.3, 0.4 + lift, math.sin(ang) * 1.3)
			end
			return true
		end, L)
		-- la marcia fino al nemico
		S.anim(1.2, function(a)
			st.C = from:Lerp(P, a)
		end, function()
			st.walk = 0
		end)
		for n = 0, 3 do
			G.after(n * 0.3, function()
				if roof.Parent then
					S.show("label", st.C + UP * 5, { tx = (n % 2 == 0) and "SINISTR!" or "DESTR!", c = c2, size = 0.7 })
				end
			end, "legionario passo")
		end
		S.seq({
			{ 1.0, function()
				S.warn(P, 5.5, 0.8, c)
			end },
			{ 1.2, function()
				S.say(P + UP * 6, "ALT!", c2, 0.5)
			end },
			{ 1.8, function()
				if not u.alive then
					return
				end
				S.anim(0.2, function(a)
					st.open = S.ease.back(a)
					st.roofY = 5 * S.ease.out(a)
					st.spin = a * 3
				end)
				S.show("label", P + UP * 6, { tx = "SCUDI FUORI!", c = c1, size = 1.2 })
				S.fx("nova", { c = c, pos = P + UP, r = 5.5, big = false })
				S.hit(u, P, 5.5, 8 * k, { knock = 40, fx = item.fx, bag = bag })
				S.warn(P, 3, 0.7, c1)
			end },
			{ 2.2, function()
				S.anim(0.3, function(a)
					st.roofY = 5 * (1 - a * a)
				end)
			end },
			{ 2.5, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "TONK!", c = c2, size = 1 })
				S.fx("thud", { pos = P, r = 3 })
				S.hit(u, P, 3, 4 * k, { knock = 5, stun = 0.8, fx = item.fx, bag = bag })
			end },
			{ 3.0, function()
				for i = 1, 4 do
					S.fade(shields[i], 0.3)
					S.fade(bands[i], 0.3)
				end
				S.fade(roof, 0.3)
				S.fade(boss, 0.3)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			march(ps, item)
		end,
	}
end
