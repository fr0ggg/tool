-- MOTO PERPETUO (stella O, buff): la ruota che non si ferma mai ti cura piano per tantissimo, come sempre.
-- In piu' accanto a te si monta la macchina del moto perpetuo: una grande ruota di legno con sei palline
-- d'oro sul bordo che gira da sola, "NON SI FERMA MAI!", e gira sempre piu' forte... TROPPO forte! Le
-- palline schizzano via una dopo l'altra sul nemico (il cerchio e' l'avviso), "BONK! BONK! BONK!", e la
-- ruota, rimasta senza palline, rallenta, cigola e si ferma: "...QUASI PERPETUO".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(150, 100, 55)
	local GOLD = Color3.fromRGB(255, 200, 50)
	local NB = 6

	local function machine(ps, item)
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
		local cW = item.colors[2] or WOOD
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local W = S.ground(G.pos(u)) + side * 5 + UP * 3.6
		local L = 3.3
		local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 5.4, 5.4), color = cW, mat = "Wood", life = L })
		local hub = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 1, 1), color = cG, mat = "Metal", life = L })
		local legs = {}
		for i = 1, 2 do
			local sg = i == 1 and 1 or -1
			local foot = W - UP * 3.6 + d * sg * 2
			local mid = (W + foot) / 2
			legs[i] = S.part({ size = Vector3.new(0.4, (W - foot).Magnitude, 0.4), color = cW, mat = "Wood", life = L, cf = CFrame.lookAt(mid, W) * CFrame.Angles(math.pi / 2, 0, 0) })
		end
		local balls = {}
		for i = 1, NB do
			balls[i] = { p = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = cG, mat = "Metal", life = L }), on = true }
		end
		local st = { ang = 0, speed = 2, tilt = 0 }
		S.loop(function(dt, t)
			if not disc.Parent then
				return false
			end
			st.ang = st.ang + st.speed * dt
			local base = CFrame.lookAt(W, W + d) * CFrame.Angles(0, 0, st.tilt)
			disc.CFrame = base * CFrame.Angles(st.ang, 0, 0)
			hub.CFrame = base
			for i = 1, NB do
				if balls[i].on then
					balls[i].p.CFrame = base * CFrame.Angles(st.ang + i * math.pi * 2 / NB, 0, 0) * CFrame.new(0, 3, 0)
				end
			end
			return u.alive
		end, L)
		S.say(disc, "NON SI FERMA MAI!", cG, 0.8)
		S.show("meter", W + UP * 3, { tx = "GIRI", c = cG, dur = 1 })
		S.anim(1.1, function(a)
			st.speed = 2 + a * a * 22
		end)
		G.after(0.6, function()
			S.warn(P, 4, 1.3, c)
			S.show("shake", W, { r = 10, size = 0.4 })
			S.say(disc, "TROPPO VELOCE!", c, 0.5)
		end, "perpetuo avviso")
		local fired = 0
		for n = 1, 3 do
			G.after(1.2 + (n - 1) * 0.22, function()
				-- la pallina che in quel momento e' piu' in alto parte per prima
				local best, bi = -1e9, nil
				for i = 1, NB do
					if balls[i].on and balls[i].p.Position.Y > best then
						best = balls[i].p.Position.Y
						bi = i
					end
				end
				if not bi then
					return
				end
				balls[bi].on = false
				local b = balls[bi].p
				local q = P + side * (n - 2) * 1.2 + UP * 0.5
				S.fly(b, b.Position, q, 0.35, 6, function()
					fired = fired + 1
					S.show("label", q + UP * (4 + n * 0.6), { tx = "BONK!", c = cG, size = 0.8 + n * 0.15 })
					S.fx("pop", { c = cG, pos = q, r = 1.5 })
					S.hit(u, P, 4, 4 * k, { knock = 6 + n * 4, up = 4, fx = item.fx, bag = bag })
					S.remove(b, 0.1)
				end)
			end, "perpetuo pallina")
		end
		G.after(2.1, function()
			local s0 = st.speed
			S.say(disc, "...QUASI PERPETUO", cW, 0.8)
			S.anim(0.9, function(a)
				st.speed = s0 * (1 - a)
				st.tilt = S.ease.inOut(a) * 1.4
			end)
		end, "perpetuo rallenta")
		G.after(3.05, function()
			S.fx("poof", { c = cW, pos = W, r = 3 })
		end, "perpetuo via")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.1, function()
				machine(ps, item)
			end, "moto perpetuo")
		end,
	}
end
