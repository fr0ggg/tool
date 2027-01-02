-- LIQUIRIZIA (stella H, arma): le frustate normali restano. Al primo colpo e poi ogni quattro, "ROTELLA!":
-- la frusta vola sotto il nemico e si arrotola per terra in una grande spirale nera con la caramellina
-- colorata al centro (la spirale e' l'avviso). Poi si stringe come una molla carica e "BOING!": scatta e
-- lancia in aria chi ci sta sopra, che ricade lento con il retrogusto amaro in bocca: "AMARO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(25, 22, 25)
	local CANDY = Color3.fromRGB(255, 90, 170)
	local N = 16

	local function coil(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local cb = item.colors[1] or BLACK
		local c = G.fxColor(item.fx, CANDY)
		local P = S.ground(G.pos(e))
		local R = 7
		S.say(u.model, "ROTELLA!", c, 0.8)
		S.warn(P, R, 1.2, c)
		local segs = {}
		local st = { scale = 1, lift = 0, spin = 0 }
		local function place()
			for i = 1, N do
				local s = segs[i]
				if s and s.Parent then
					local f = i / N
					local ang = f * math.pi * 4 + st.spin
					local r = R * f * st.scale
					local p = P + Vector3.new(math.cos(ang) * r, 0.4 + st.lift * (1 - f), math.sin(ang) * r)
					s.CFrame = CFrame.lookAt(p, p + Vector3.new(-math.sin(ang), 0, math.cos(ang)))
				end
			end
		end
		local center = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = c, neon = true, life = 2.4, cf = CFrame.new(P + UP * 0.6) })
		local hand = G.pos(u) + UP
		-- la stringa si srotola dalla mano e si posa a spirale, un pezzo dopo l'altro
		for i = N, 1, -1 do
			G.after((N - i) * 0.025, function()
				if not u.alive then
					return
				end
				local f = i / N
				local s = S.part({ size = Vector3.new(0.5, 0.5, math.max(1, R * f * 0.9)), color = cb, life = 2.4 })
				segs[i] = s
				S.anim(0.2, function(a)
					if s.Parent then
						local ang = f * math.pi * 4
						local goal = P + Vector3.new(math.cos(ang) * R * f, 0.4, math.sin(ang) * R * f)
						s.CFrame = CFrame.new(hand:Lerp(goal, a))
					end
				end)
			end, "liquirizia")
		end
		S.seq({
			{ 0.6, function()
				-- la molla si carica: la spirale si stringe e gira
				S.say(center, "CRIIIC...", Color3.new(1, 1, 1), 0.6)
				S.anim(0.55, function(a)
					st.scale = 1 - 0.55 * a
					st.spin = a * 2
					place()
				end)
			end },
			{ 1.2, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "BOING!", c = c, size = 1.3 })
				S.fx("pulse", { c = c, pos = P, r = R })
				local _, list = S.hit(u, P, R, 7 * k, { knock = 10, up = 45, stun = 0.6, fx = item.fx, bag = w })
				for i = 1, #list do
					S.status(list[i].u, "slow", 1.8, 1, u)
					S.say(G.pos(list[i].u) + UP * 6, "AMARO!", Color3.fromRGB(120, 200, 120), 0.9)
				end
				S.anim(0.35, function(a)
					st.lift = 7 * math.sin(a * math.pi)
					st.scale = 0.45 + 0.4 * a
					place()
					if center.Parent then
						center.CFrame = CFrame.new(P + UP * (0.6 + 8 * math.sin(a * math.pi)))
					end
				end, function()
					for i = 1, N do
						if segs[i] and segs[i].Parent then
							S.fade(segs[i], 0.4)
						end
					end
					S.fade(center, 0.4)
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			coil(ps, item, w)
		end,
	}
end
