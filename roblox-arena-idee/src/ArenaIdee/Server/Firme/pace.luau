-- PACE (stella R, aura): un'onda di pace fa addormentare tranquillo chi ti sta vicino, come sempre. In piu'
-- ai due lati del nemico spuntano da terra due manone bianche col mignolo teso: "FACCIAMO PACE?". I mignoli
-- si agganciano sopra la sua testa e fanno la promessa scuotendosi su e giu', "PACE! PACE! PACE!", e a ogni
-- scossa le mani gli arrivano addosso (il cerchio e' l'avviso). "PACE FATTA!": le mani si aprono e ne
-- volano fuori tre colombe che girano in tondo, e il loro battito d'ali lo fa addormentare sereno.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 255)
	local SKY = Color3.fromRGB(150, 210, 255)

	local function peace(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 55)
		local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 16))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or WHITE
		local cS = item.colors[2] or SKY
		local c = G.fxColor(item.fx, cS)
		local L = 4
		local hands = {}
		for i = 1, 2 do
			hands[i] = {
				palm = S.part({ size = Vector3.new(2.6, 3.2, 1.2), color = cW, life = L }),
				pinky = S.part({ shape = "Cylinder", size = Vector3.new(2.2, 0.7, 0.7), color = cW, life = L }),
				sx = (i == 1) and 1 or -1,
			}
		end
		local doves = {}
		for i = 1, 3 do
			doves[i] = { body = S.part({ shape = "Ball", size = Vector3.new(1, 0.9, 1.5), color = WHITE, transp = 1, life = L }), wl = S.part({ size = Vector3.new(1.6, 0.15, 0.8), color = WHITE, transp = 1, life = L }), wr = S.part({ size = Vector3.new(1.6, 0.15, 0.8), color = WHITE, transp = 1, life = L }) }
		end
		local st = { rise = 0, close = 0, y = 0, fly = -1 }
		S.loop(function(dt, t)
			if not hands[1].palm.Parent then
				return false
			end
			for i = 1, 2 do
				local h = hands[i]
				local gap = 2.6 - 1.4 * st.close
				local p = P + side * h.sx * gap + UP * (-4 + 9 * st.rise + st.y)
				local cf = CFrame.lookAt(p, p - side * h.sx)
				h.palm.CFrame = cf
				h.pinky.CFrame = cf * CFrame.new(0, 1.2, -1.6) * CFrame.Angles(0, math.pi / 2, 0)
			end
			if st.fly >= 0 then
				for i = 1, 3 do
					local dv = doves[i]
					local a = t * 3 + i * 2.1
					local r = 2 + 4 * st.fly
					local p = P + UP * (5 + 3 * st.fly) + Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)
					local cf = CFrame.lookAt(p, p + Vector3.new(-math.sin(a), 0, math.cos(a)))
					local flap = math.sin(t * 22) * 0.7
					dv.body.CFrame = cf
					dv.wl.CFrame = cf * CFrame.new(-0.6, 0.2, 0) * CFrame.Angles(0, 0, flap) * CFrame.new(-0.7, 0, 0)
					dv.wr.CFrame = cf * CFrame.new(0.6, 0.2, 0) * CFrame.Angles(0, 0, -flap) * CFrame.new(0.7, 0, 0)
				end
			end
			return true
		end, L)
		S.say(P + UP * 8, "FACCIAMO PACE?", cS, 0.9)
		S.anim(0.45, function(a)
			st.rise = S.ease.back(a)
		end, function()
			S.anim(0.25, function(a)
				st.close = a
			end)
		end)
		-- tre scosse: giu' sulla sua testa, su
		local words = { "PACE!", "PACE!", "PACE!" }
		for i = 1, 3 do
			local t0 = 0.75 + (i - 1) * 0.45
			if i == 1 then
				G.after(0.2, function()
					S.warn(P, 3, 1.65, c)
				end, "pace")
			end
			G.after(t0, function()
				S.anim(0.18, function(a)
					st.y = -2.8 * a
				end, function()
					if u.alive then
						S.show("label", P + UP * 6, { tx = words[i], c = cS, size = 0.8 + i * 0.15 })
						S.hit(u, P, 3, 3 * k, { knock = 4, fx = item.fx, bag = bag })
					end
					S.anim(0.18, function(a)
						st.y = -2.8 * (1 - a)
					end)
				end)
			end, "pace")
		end
		S.seq({
			{ 2.15, function()
				S.say(P + UP * 9, "PACE FATTA!", cW, 1)
				S.warn(P, 5, 0.6, c)
				st.fly = 0
				for i = 1, 3 do
					doves[i].body.Transparency = 0
					doves[i].wl.Transparency = 0
					doves[i].wr.Transparency = 0
				end
				S.anim(0.3, function(a)
					st.close = 1 - a
				end)
				S.anim(1.6, function(a)
					st.fly = a
				end)
			end },
			{ 2.8, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "CRU CRU...", c = cW, size = 1 })
				S.show("ring", P + UP * 0.5, { c = cS, r = 5 })
				local n, list = S.hit(u, P, 5, 4 * k, { knock = 10, fx = item.fx, bag = bag })
				for j = 1, #list do
					S.status(list[j].u, "sleep", 1.2)
				end
			end },
			{ 2.9, function()
				S.anim(0.4, function(a)
					st.rise = 1 - a
				end)
			end },
			{ 3.5, function()
				for i = 1, 3 do
					S.fade(doves[i].body, 0.4)
					S.fade(doves[i].wl, 0.4)
					S.fade(doves[i].wr, 0.4)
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
				peace(ps, item)
			end, "pace")
		end,
	}
end
