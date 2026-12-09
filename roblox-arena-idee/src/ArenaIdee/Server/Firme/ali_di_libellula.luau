-- ALI DI LIBELLULA (stella S, move): le ali trasparenti che vibrano e ti fanno volare dritto restano. In piu'
-- arriva una libellula gigante che si ferma a mezz'aria proprio sopra il nemico e mostra il suo trucco vero:
-- muove le due coppie d'ali UNA ALLA VOLTA! "ALI DAVANTI!": le ali anteriori si abbassano, "FLAP!"; "ALI
-- DIETRO!": tocca alle posteriori, "FLOP!" (il cerchio e' l'avviso). Poi "TUTTE E QUATTRO...": le alza
-- tutte insieme e le sbatte giu' in un colpo solo, "DECOLLO!", e il nemico vola in alto. Lei schizza via di lato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TURQ = Color3.fromRGB(30, 210, 200)
	local GLASS = Color3.fromRGB(215, 240, 250)
	local EYE = Color3.fromRGB(40, 120, 200)

	local function go(ps, item)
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
		local cB = item.colors[2] or TURQ
		local cW = item.colors[1] or GLASS
		local c = G.fxColor(item.fx, cB)
		local P = S.ground(G.pos(e))
		local U = G.pos(u)
		local d = G.flatDir(U, P)
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.6
		local thorax = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = cB, life = L })
		local head = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = cB, life = L })
		local eyes = {}
		for i = 1, 2 do
			eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.85, 0.85, 0.85), color = EYE, mat = "Glass", life = L })
		end
		local tail = S.part({ shape = "Cylinder", size = Vector3.new(5, 0.45, 0.45), color = cB, life = L })
		local tip = S.part({ shape = "Ball", size = Vector3.new(0.55, 0.55, 0.55), color = Color3.fromRGB(20, 60, 80), life = L })
		-- ali: 1-2 anteriori (sinistra/destra), 3-4 posteriori
		local wings = {}
		for i = 1, 4 do
			wings[i] = S.part({ size = Vector3.new(4.6, 0.06, 1.1), color = cW, mat = "Glass", transp = 0.35, life = L })
		end
		-- pos = dove vola, f/b = angolo delle ali davanti/dietro (+ su, - giu'), buzz = vibrazione
		local st = { pos = U + UP * 4, f = 0.3, b = 0.3, buzz = 1 }
		S.loop(function(dt, t)
			if not thorax.Parent then
				return false
			end
			local bob = math.sin(t * 5) * 0.2
			local cf = CFrame.lookAt(st.pos + UP * bob, st.pos + UP * bob + d)
			thorax.CFrame = cf
			head.CFrame = cf * CFrame.new(0, 0.1, -1.05)
			eyes[1].CFrame = cf * CFrame.new(-0.42, 0.3, -1.25)
			eyes[2].CFrame = cf * CFrame.new(0.42, 0.3, -1.25)
			tail.CFrame = cf * CFrame.new(0, 0, 3.1) * CFrame.Angles(0, math.pi / 2, 0)
			tip.CFrame = cf * CFrame.new(0, 0, 5.6)
			local jit = math.sin(t * 70) * 0.18 * st.buzz
			for i = 1, 4 do
				local s = (i % 2 == 1) and -1 or 1
				local z = (i <= 2) and -0.3 or 0.45
				local ang = ((i <= 2) and st.f or st.b) + jit
				wings[i].CFrame = cf * CFrame.new(s * 0.5, 0.35, z) * CFrame.Angles(0, 0, s * ang) * CFrame.new(s * 2.3, 0, 0)
			end
			return u.alive
		end, L)
		local H = P + UP * 5.5
		S.say(thorax, "BZZZ... ARRIVO!", cB, 0.6)
		S.anim(0.45, function(a)
			st.pos = (U + UP * 4):Lerp(H, S.ease.out(a))
		end)
		local function flap(key, to, time)
			local from = st[key]
			S.anim(time, function(a)
				st[key] = from + (to - from) * a
			end)
		end
		S.seq({
			{ 0.5, function()
				S.say(thorax, "ALI DAVANTI!", cW, 0.6)
				S.warn(P, 4, 1.1, c)
				st.buzz = 0.3
				flap("f", 0.95, 0.4)
			end },
			{ 1.1, function()
				flap("f", -0.9, 0.12)
				if u.alive then
					S.show("label", P + UP * 4, { tx = "FLAP!", c = cB, size = 0.9 })
					S.show("ring", P + UP * 0.5, { c = cW, n = 1, r = 4 })
					S.hit(u, P, 4, 4 * k, { knock = 5, fx = item.fx, bag = bag })
				end
			end },
			{ 1.25, function()
				S.say(thorax, "ALI DIETRO!", cW, 0.5)
				flap("b", 0.95, 0.2)
			end },
			{ 1.55, function()
				flap("b", -0.9, 0.12)
				flap("f", 0.3, 0.3)
				if u.alive then
					S.show("label", P + UP * 4, { tx = "FLOP!", c = cB, size = 0.9 })
					S.show("ring", P + UP * 0.5, { c = cW, n = 1, r = 4 })
					S.hit(u, P, 4, 4 * k, { knock = 5, fx = item.fx, bag = bag })
				end
			end },
			{ 1.85, function()
				S.say(thorax, "TUTTE E QUATTRO...", c, 0.7)
				S.warn(P, 5, 0.75, c)
				flap("f", 1.15, 0.5)
				flap("b", 1.15, 0.5)
			end },
			{ 2.6, function()
				flap("f", -1, 0.1)
				flap("b", -1, 0.1)
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "DECOLLO!", c = cB, size = 1.3 })
				S.fx("cloud", { c = cW, pos = P + UP * 0.5, r = 5, time = 0.6 })
				S.hit(u, P, 5, 7 * k, { knock = 8, up = 24, fx = item.fx, bag = bag })
			end },
			{ 2.8, function()
				st.buzz = 1
				local from = st.pos
				S.anim(0.5, function(a)
					st.pos = from + side * 22 * a * a + UP * 3 * a
				end)
			end },
			{ 3.2, function()
				S.fade(thorax, 0.3)
				S.fade(head, 0.3)
				S.fade(tail, 0.3)
				S.fade(tip, 0.3)
				for i = 1, 2 do
					S.fade(eyes[i], 0.3)
				end
				for i = 1, 4 do
					S.fade(wings[i], 0.3)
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
			G.after(0.2, function()
				go(ps, item)
			end, "ali_di_libellula")
		end,
	}
end
