-- FAGIOLINI (stella S, shoot): le raffiche di fagiolini come freccette restano. Al primo tiro e poi ogni
-- cinque, ai due lati del nemico saltano fuori due FAGIOLINI con gli occhietti che tengono un fagiolino
-- lunghissimo e sottile: e' una CORDA PER SALTARE! "SALTA!", e la corda verde comincia a girare attorno a
-- lui sempre piu' veloce (il cerchio e' l'avviso): ogni volta che passa rasoterra, "UNO!", "DUE!", gli
-- sgambetta i piedi e lo fa saltellare. Al terzo giro "DOPPIO GIRO!": la frustata lo lancia in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BEAN = Color3.fromRGB(90, 170, 70)
	local LIGHT = Color3.fromRGB(150, 210, 110)
	local INK = Color3.fromRGB(25, 30, 25)
	local NS = 10
	local HH = 3.2
	local AMP = 3.1
	local WORDS = { "UNO!", "DUE!", "DOPPIO GIRO!" }

	local function go(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		w.fagioliniT = G.now() + 3.4
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or BEAN
		local cR = item.colors[2] or LIGHT
		local c = G.fxColor(item.fx, cR)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.4
		local pals, eyes, segs, hands = {}, {}, {}, {}
		for i = 1, 2 do
			pals[i] = S.part({ shape = "Ball", size = Vector3.new(1.3, 4, 1.3), color = cB, life = L })
			for j = 1, 2 do
				eyes[#eyes + 1] = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = INK, life = L })
			end
		end
		for i = 1, NS do
			segs[i] = S.part({ size = Vector3.new(0.5, 0.5, 1), color = cR, life = L })
		end
		-- theta = giro della corda (0 = in alto, pi = rasoterra), y = salto di entrata
		local st = { theta = 0, w = 0, y = 6, n = 0 }
		S.loop(function(dt, t)
			if not pals[1].Parent then
				return false
			end
			for i = 1, 2 do
				local s = (i == 1) and 1 or -1
				local base = P + side * 5 * s + UP * (2 + st.y)
				pals[i].CFrame = CFrame.lookAt(base, base - side * s) * CFrame.Angles(0, 0, math.sin(st.theta) * 0.15 * s)
				hands[i] = base + UP * 1.2 - side * s * 0.8
				for j = 1, 2 do
					eyes[(i - 1) * 2 + j].CFrame = CFrame.new(base + UP * 1.1 - d * 0.6 + side * s * ((j - 1.5) * 0.5 - 0.2))
				end
			end
			local off = UP * math.cos(st.theta) + d * math.sin(st.theta)
			local last = hands[1]
			for i = 1, NS do
				local f = i / NS
				local p = hands[1]:Lerp(hands[2], f) + off * AMP * math.sin(f * math.pi)
				local mid = (last + p) / 2
				segs[i].CFrame = CFrame.lookAt(mid, p)
				segs[i].Size = Vector3.new(0.5, 0.5, (p - last).Magnitude + 0.2)
				last = p
			end
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.y = 6 * (1 - a) * (1 - a)
		end, function()
			S.say(pals[1], "SALTA!", cB, 0.8)
		end)
		S.warn(P, 3.4, 2.5, c)
		-- la corda accelera; ogni passaggio rasoterra (theta = pi, 3pi, 5pi) e' un colpo
		local tau = 0
		S.seq({
			{ 0.3, function()
				S.loop(function(dt)
					tau = tau + dt
					local th = 3.5 * tau + 1.25 * tau * tau
					st.theta = th
					local n = math.floor((th - math.pi) / (math.pi * 2)) + 1
					if n > st.n and st.n < 3 then
						st.n = st.n + 1
						local big = st.n == 3
						if u.alive then
							S.show("label", P + UP * 6, { tx = WORDS[st.n], c = big and cB or cR, size = big and 1.2 or 0.8 })
							S.fx("thud", { pos = P, r = 3 })
							if big then
								S.hit(u, P - d * 1, 3.6, 6 * k, { knock = 22, up = 18, stun = 0.6, fx = item.fx, bag = bag })
							else
								S.hit(u, P, 3.4, 3 * k, { knock = 2, up = 12, fx = item.fx, bag = bag })
							end
						end
						if big then
							S.seq({ { 0.45, function()
								st.stop = true
							end } })
						end
					end
					return not st.stop and u.alive and pals[1].Parent ~= nil
				end, 3)
			end },
			{ 2.0, function()
				S.warn(P, 3.6, 0.7, cB)
			end },
			{ 3.1, function()
				for i = 1, 2 do
					S.fade(pals[i], 0.25)
				end
				for i = 1, #eyes do
					S.fade(eyes[i], 0.25)
				end
				for i = 1, NS do
					S.fade(segs[i], 0.25)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 or G.now() < (w.fagioliniT or 0) then
				return
			end
			go(ps, item, w)
		end,
	}
end
