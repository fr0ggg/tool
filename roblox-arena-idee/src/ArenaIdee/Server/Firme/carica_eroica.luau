-- CARICA EROICA (stella Q, move): corri a testa bassa e travolgi la fila come sempre. Ma alla fine della corsa
-- il mantello si slaccia da solo: "VAI, MANTELLO!". Vola avanti sbattendo come una coperta volante e si
-- avvolge attorno al nemico (il cerchio e' l'avviso), con tanto di fiocco in cima: "IMPACCHETTATO!".
-- Poi il mantello viene tirato via di colpo verso l'alto, come il trucco della tovaglia: il nemico gira
-- su se stesso tutto confuso, "GIRAAA!", e il mantello torna svolazzando sulle tue spalle.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(210, 35, 45)
	local BLUE = Color3.fromRGB(40, 80, 200)
	local GOLD = Color3.fromRGB(255, 210, 60)

	local function cape(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or RED
		local cB = item.colors[2] or BLUE
		local c = G.fxColor(item.fx, GOLD)
		local L = 3.4
		local segs = {}
		for i = 1, 3 do
			segs[i] = S.part({ size = Vector3.new(3.4, 0.15, 1.5), color = cR, mat = "Fabric", life = L })
		end
		local wrap = S.part({ shape = "Cylinder", size = Vector3.new(5, 3.6, 3.6), color = cR, mat = "Fabric", transp = 1, life = L })
		local bowA = S.part({ shape = "Ball", size = Vector3.new(1.4, 1, 1), color = cB, transp = 1, life = L })
		local bowB = S.part({ shape = "Ball", size = Vector3.new(1.4, 1, 1), color = cB, transp = 1, life = L })
		-- mode: "back" sulle spalle, "fly" in volo, "wrap" avvolto, "yank" tirato via
		local st = { mode = "back", p = G.pos(u), d = Vector3.new(0, 0, -1), spin = 0 }
		local P
		S.loop(function(dt, t)
			if not (segs[1].Parent and u.alive) then
				return false
			end
			if st.mode == "back" then
				local cf = u.root.CFrame
				st.d = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z)
				st.p = cf.Position + UP * 1.6 - st.d * 0.6
			end
			local base = S.face(st.p, st.d)
			for i = 1, 3 do
				local wave = math.sin(t * 14 - i) * 0.35
				if st.mode == "back" then
					segs[i].CFrame = base * CFrame.new(0, -i * 0.9, i * 0.5) * CFrame.Angles(1.1 + wave, 0, 0)
				else
					segs[i].CFrame = base * CFrame.new(0, wave * 1.5, (i - 2) * 1.5) * CFrame.Angles(0, st.spin, 0)
				end
			end
			if st.mode == "wrap" and P then
				wrap.CFrame = CFrame.new(P + UP * 2.6) * CFrame.Angles(0, st.spin, math.pi / 2)
				bowA.CFrame = CFrame.new(P + UP * 5.4) * CFrame.Angles(0, st.spin, 0.5) * CFrame.new(-0.6, 0, 0)
				bowB.CFrame = CFrame.new(P + UP * 5.4) * CFrame.Angles(0, st.spin, -0.5) * CFrame.new(0.6, 0, 0)
			end
			return true
		end, L)
		local function show(on)
			local tr = on and 0 or 1
			wrap.Transparency = tr
			bowA.Transparency = tr
			bowB.Transparency = tr
			for i = 1, 3 do
				segs[i].Transparency = 1 - tr
			end
		end
		S.seq({
			{ 0.35, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 45)
				P = S.ground(e and G.pos(e) or (G.pos(u) + st.d * 14))
				S.say(u.model, "VAI, MANTELLO!", cR, 0.7)
				S.warn(P, 3.8, 0.75, c)
				st.mode = "fly"
				local from = st.p
				st.d = G.flatDir(from, P)
				S.anim(0.7, function(a)
					st.p = from:Lerp(P + UP * 3, a) + UP * (3 * math.sin(a * math.pi))
				end)
			end },
			{ 1.1, function()
				if not (P and u.alive) then
					return
				end
				st.mode = "wrap"
				show(true)
				S.show("label", P + UP * 8, { tx = "IMPACCHETTATO!", c = cB, size = 1.1 })
				S.hit(u, P, 3.8, 6 * k, { knock = 0, stun = 1, fx = item.fx, bag = bag })
				S.warn(P, 4.2, 0.8, Color3.fromRGB(255, 120, 60))
			end },
			{ 1.9, function()
				if not (P and u.alive) then
					return
				end
				show(false)
				st.mode = "yank"
				S.show("label", P + UP * 8, { tx = "GIRAAA!", c = c, size = 1.3 })
				S.fx("vortex", { c = cR, pos = P, r = 4, time = 0.6 })
				S.hit(u, P, 4.2, 9 * k, { knock = 30, up = 14, fx = item.fx, bag = bag })
				local list = S.targets(u.team, P, 4.2)
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1.5)
				end
				local from = st.p
				S.anim(0.5, function(a)
					st.p = from + UP * 8 * S.ease.out(a)
					st.spin = a * math.pi * 6
				end)
			end },
			{ 2.45, function()
				if not u.alive then
					return
				end
				local from = st.p
				S.anim(0.5, function(a)
					st.p = from:Lerp(u.root.Position + UP * 1.6, a)
				end, function()
					st.mode = "back"
					st.spin = 0
					S.say(u.model, "BENTORNATO!", cB, 0.6)
				end)
			end },
			{ 3.2, function()
				for i = 1, 3 do
					S.fade(segs[i], 0.2)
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
			cape(ps, item)
		end,
	}
end
