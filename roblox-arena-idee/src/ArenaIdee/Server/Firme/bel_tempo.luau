-- BEL TEMPO (stella P, aura): il sole che scalda e fa guarire te e gli amici vicini resta. In piu' le
-- nuvole FANNO LE VALIGIE: quattro nuvolette con le gambette e una valigetta ciascuna scendono dal cielo,
-- "CIAO CIAO, CI VEDIAMO IN AUTUNNO!", e se ne vanno in fila... passando proprio sopra al nemico (la striscia
-- per terra e' l'avviso): "PERMESSO! SCUSI!", lo calpestano una dopo l'altra, e l'ultima, di fretta, gli
-- fa cadere la valigia in testa: "BONK!". Intanto sopra di te spunta il sole: "BUONGIORNO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 252, 255)
	local SUN = Color3.fromRGB(255, 215, 60)
	local CASE = Color3.fromRGB(200, 120, 70)
	local N = 4

	local function pack(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or SUN
		local cC = item.colors[2] or CASE
		local c = G.fxColor(item.fx, cS)
		local L = 3.8
		local O = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local A = O + d * 2.5
		local B = P + d * 7
		local sun = S.part({ shape = "Ball", size = Vector3.new(3, 3, 3), color = cS, neon = true, life = L })
		local clouds = {}
		for i = 1, N do
			local cl = {
				S.part({ shape = "Ball", size = Vector3.new(2.6, 1.8, 2), color = WHITE, life = L }),
				S.part({ shape = "Ball", size = Vector3.new(1.6, 1.4, 1.5), color = WHITE, life = L }),
				S.part({ size = Vector3.new(1.1, 0.8, 0.4), color = cC, life = L }),
				S.part({ size = Vector3.new(0.25, 0.9, 0.25), color = Color3.fromRGB(60, 60, 70), life = L }),
				S.part({ size = Vector3.new(0.25, 0.9, 0.25), color = Color3.fromRGB(60, 60, 70), life = L }),
			}
			-- a = punto del cammino (0..1), fall = discesa dal cielo, walk = sta camminando, caseOff = valigia lanciata
			cl.a, cl.fall, cl.walk = 0, 0, false
			cl.side = Vector3.new(-d.Z, 0, d.X) * ((i % 2 == 0) and 0.6 or -0.6)
			clouds[i] = cl
		end
		local seen = {}
		S.loop(function(dt, t)
			if not sun.Parent then
				return false
			end
			sun.CFrame = CFrame.new(O + UP * (14 - 4 * math.min(1, t / 2)))
			for i = 1, N do
				local cl = clouds[i]
				local p = A:Lerp(B, cl.a) + cl.side
				local hop = cl.walk and math.abs(math.sin(t * 12 + i)) * 0.4 or 0
				local y = 1.6 + hop + (1 - cl.fall) * 12
				local cf = CFrame.lookAt(p + UP * y, p + UP * y + d)
				local prev = cl[1].Position
				cl[1].CFrame = cf
				cl[2].CFrame = cf * CFrame.new(0.9, 0.6, 0.2)
				if not cl.caseOff then
					cl[3].CFrame = cf * CFrame.new(1.4, -0.5, 0)
				end
				local sw = cl.walk and math.sin(t * 12 + i) * 0.5 or 0
				cl[4].CFrame = cf * CFrame.new(-0.4, -1.2, 0) * CFrame.Angles(sw, 0, 0)
				cl[5].CFrame = cf * CFrame.new(0.4, -1.2, 0) * CFrame.Angles(-sw, 0, 0)
				if cl.walk and u.alive then
					seen[i] = seen[i] or {}
					S.sweep(u, prev - UP * y, cl[1].Position - UP * y, 1.8, 2 * k, { knock = 6, up = 6, fx = item.fx, bag = bag }, seen[i])
				end
			end
			return u.alive
		end, L)
		for i = 1, N do
			G.after((i - 1) * 0.12, function()
				S.anim(0.4, function(a)
					clouds[i].fall = S.ease.out(a)
				end)
			end, "nuvola scende")
		end
		S.say(A + UP * 6, "CIAO CIAO, CI VEDIAMO IN AUTUNNO!", WHITE, 0.9)
		G.after(0.45, function()
			local mid = A:Lerp(B, 0.5) + UP * 0.08
			local len = (B - A).Magnitude
			S.part({ size = Vector3.new(3.4, 0.1, len), cf = CFrame.lookAt(mid, mid + d), color = c, neon = true, transp = 0.65, life = 2.2 })
			S.warn(P, 3, 0.8, c)
		end, "nuvole avviso")
		for i = 1, N do
			G.after(1.05 + (i - 1) * 0.28, function()
				local cl = clouds[i]
				cl.walk = true
				S.anim(1.5, function(a)
					cl.a = a
				end, function()
					cl.walk = false
					S.fade(cl[1], 0.3)
					S.fade(cl[2], 0.3)
					S.fade(cl[3], 0.3)
					S.fade(cl[4], 0.3)
					S.fade(cl[5], 0.3)
				end)
			end, "nuvola cammina")
		end
		G.after(1.6, function()
			S.say(P + UP * 6, "PERMESSO! SCUSI!", WHITE, 0.8)
		end, "nuvole permesso")
		G.after(1.9, function()
			if not (u.alive and e.alive) then
				return
			end
			P = S.ground(G.pos(e))
			S.warn(P, 3.5, 0.7, c)
		end, "valigia avviso")
		G.after(2.25, function()
			local cl = clouds[N]
			if not (u.alive and cl[3].Parent) then
				return
			end
			cl.caseOff = true
			S.say(cl[1], "OPS, LA VALIGIA!", cC, 0.6)
			S.fly(cl[3], cl[3].Position, P + UP * 0.5, 0.35, 5, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "BONK!", c = cC, size = 1.3 })
				S.show("props", P + UP * 2, { mode = "cube", c = cC, c2 = cS, n = 6, size = 0.4 })
				S.hit(u, P, 3.5, 6 * k, { knock = 10, stun = 0.6, fx = item.fx, bag = bag })
			end)
		end, "valigia")
		G.after(2.9, function()
			if sun.Parent then
				S.say(sun, "BUONGIORNO!", cS, 0.8)
				S.show("sparkle", sun, { c = cS, n = 8 })
			end
		end, "sole")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			-- breve attesa: il bersaglio si sceglie dopo l'entrata
			G.after(0.2, function()
				pack(ps, item)
			end, "bel_tempo")
		end,
	}
end
