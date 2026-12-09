-- ORGANO (stella R, aura): la musica che assorda e confonde resta. In piu' accanto a te sale dal pavimento
-- un ORGANO DA CINEMA, quello dei vecchi film: "DALLA BUCA DELL'ORCHESTRA!". Ha tre pomelli degli effetti
-- sonori e li tira uno alla volta, e ogni effetto compare davvero sul nemico (ogni volta il cerchio avvisa):
-- "CAMPANELLO!" (un campanello gigante, "DRIIIN!"), "CLACSON!" (una trombetta a pera, "PE-PEEE!") e per
-- finire "MOLLA!": sotto di lui scatta una molla enorme, "BOIOIOING!", e lo spara in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(90, 55, 35)
	local GOLD = Color3.fromRGB(230, 185, 70)
	local RED = Color3.fromRGB(220, 50, 50)
	local CREAM = Color3.fromRGB(250, 240, 215)
	local STOPS = { "CAMPANELLO!", "CLACSON!", "MOLLA!" }

	local function show(ps, item)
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
		local cW = item.colors[1] or WOOD
		local cG = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(e))
		local A = S.ground(G.pos(u))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local O = A + side * 5
		local L = 3.6
		local organ = S.prop("music", "organ", { cW, cG, CREAM }, 6)
		S.remove(organ, L)
		local knobs = {}
		for i = 1, 3 do
			knobs[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 0.7, 0.7), color = (i == 2) and RED or CREAM, life = L })
		end
		local bell = S.part({ shape = "Ball", size = Vector3.new(3, 2.4, 3), color = cG, mat = "Metal", transp = 1, life = L })
		local bulb = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), color = RED, transp = 1, life = L })
		local horn = S.part({ shape = "Cylinder", size = Vector3.new(3, 1.6, 1.6), color = cG, mat = "Metal", transp = 1, life = L })
		local coils = {}
		for i = 1, 4 do
			coils[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 4.5, 4.5), color = Color3.fromRGB(170, 170, 180), mat = "Metal", transp = 1, life = L })
		end
		-- rise: organo che sale; pull[i]: pomello tirato; ring: campanello che trilla; sq: pera schiacciata; spr: molla
		local st = { rise = 0, pull = { 0, 0, 0 }, ring = 0, sq = 0, spr = 0 }
		local H = side * -4
		S.loop(function(dt, t)
			if not knobs[1].Parent then
				return false
			end
			local base = CFrame.lookAt(O + UP * (-6 + 6 * st.rise), O + UP * (-6 + 6 * st.rise) - side)
			if organ.Parent then
				S.place(organ, base)
			end
			for i = 1, 3 do
				knobs[i].CFrame = base * CFrame.new((i - 2) * 1.2, 3.2, -1.6 - st.pull[i] * 0.9) * CFrame.Angles(0, math.pi / 2, 0)
			end
			bell.CFrame = CFrame.new(P + UP * 6.5) * CFrame.Angles(math.sin(t * 50) * 0.3 * st.ring, 0, 0)
			local hp = P + H + UP * 2
			horn.CFrame = CFrame.lookAt(hp, P + UP * 2) * CFrame.Angles(0, math.pi / 2, 0)
			local b = 2 * (1 - 0.45 * st.sq)
			bulb.Size = Vector3.new(b, b * (1 + 0.3 * st.sq), b)
			bulb.CFrame = CFrame.new(hp - (P - hp).Unit * 2.2)
			for i = 1, 4 do
				coils[i].CFrame = CFrame.new(P + UP * (0.2 + (i - 1) * (0.15 + 0.9 * st.spr))) * CFrame.Angles(0, 0, math.pi / 2)
			end
			return u.alive
		end, L)
		S.anim(0.4, function(a)
			st.rise = S.ease.back(a)
		end)
		S.say(O + UP * 8, "DALLA BUCA DELL'ORCHESTRA!", cG, 0.9)
		local function pull(i)
			S.anim(0.15, function(a)
				st.pull[i] = a
			end)
			S.say(knobs[i], STOPS[i], cG, 0.6)
		end
		S.seq({
			{ 0.35, function()
				pull(1)
				bell.Transparency = 0
				S.warn(P, 3.5, 0.55, c)
			end },
			{ 0.9, function()
				if not u.alive then
					return
				end
				st.ring = 1
				S.show("label", P + UP * 9, { tx = "DRIIIN!", c = cG, size = 1 })
				S.show("ring", P + UP * 6.5, { c = cG, r = 3 })
				S.hit(u, P, 3.5, 3 * k, { knock = 0, stun = 0.5, fx = item.fx, bag = bag })
				pull(2)
				bulb.Transparency = 0
				horn.Transparency = 0
				S.warn(P, 3.5, 0.55, c)
			end },
			{ 1.2, function()
				st.ring = 0
				S.fade(bell, 0.3)
			end },
			{ 1.45, function()
				if not u.alive then
					return
				end
				S.anim(0.25, function(a)
					st.sq = math.sin(a * math.pi)
				end)
				S.show("label", P + UP * 5, { tx = "PE-PEEE!", c = RED, size = 1 })
				S.fx("cone", { c = c, dir = -H.Unit, from = P + H + UP * 2, range = 7 })
				S.hit(u, P + H * 0.4, 4, 4 * k, { knock = 14, fx = item.fx, bag = bag })
				pull(3)
				S.warn(P, 4, 0.6, c)
			end },
			{ 1.7, function()
				S.fade(bulb, 0.3)
				S.fade(horn, 0.3)
				for i = 1, 4 do
					coils[i].Transparency = 0
				end
			end },
			{ 2.05, function()
				if not u.alive then
					return
				end
				S.anim(0.12, function(a)
					st.spr = a
				end)
				S.show("label", P + UP * 7, { tx = "BOIOIOING!", c = cG, size = 1.4 })
				S.show("confetti", P + UP * 3, { c = cG, c2 = RED, n = 10 })
				S.hit(u, P, 4, 7 * k, { knock = 4, up = 26, fx = item.fx, bag = bag })
			end },
			{ 2.6, function()
				S.say(O + UP * 8, "FINE DEL PRIMO TEMPO!", cG, 0.7)
				for i = 1, 4 do
					S.fade(coils[i], 0.3)
				end
				S.anim(0.6, function(a)
					st.rise = 1 - a
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				show(ps, item)
			end, "organo")
		end,
	}
end
