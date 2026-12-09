-- CARTINA PIEGHEVOLE (stella P, shield): la cartina aperta che ti copre come un muro resta. In piu' non si
-- ferma piu': si apre a fisarmonica verso il nemico, un pannello dopo l'altro, "FLAP! FLAP! FLAP!", e
-- l'ultimo gli si sbatte addosso (il cerchio e' l'avviso): "CAPOLINEA!". Poi provi a ripiegarla, "PIEGA...
-- NO... PIEGA...", ma non c'e' verso: la cartina si accartoccia tutta in una pallona di carta che gli
-- rimbalza in testa: "MAI PIU' PIEGATA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(245, 238, 215)
	local GREEN = Color3.fromRGB(120, 190, 110)
	local ROAD = Color3.fromRGB(230, 70, 60)
	local N = 5

	local function unfold(ps, item)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not (e and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cP = item.colors[1] or PAPER
		local cG = item.colors[2] or GREEN
		local c = G.fxColor(item.fx, ROAD)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local A = S.ground(G.pos(u)) + d * 2.5
		local total = math.max(6, (P - A).Magnitude + 1.5)
		local plen = total / N
		local M = A + d * (total / 2) + UP * 2.5
		local L = 3.4
		local panels, th = {}, {}
		for i = 1, N do
			panels[i] = S.part({ size = Vector3.new(4.5, 0.1, plen), color = (i % 2 == 0) and cG or cP, mat = "Fabric", transp = 1, life = L })
			th[i] = math.pi / 2
		end
		local road = S.part({ size = Vector3.new(0.4, 0.12, total), color = ROAD, transp = 1, life = L })
		local st = { crum = 0, lift = 0 }
		S.loop(function()
			if not panels[1].Parent then
				return false
			end
			for i = 1, N do
				local E = A + d * (i - 1) * plen + UP * 0.1
				local cf = CFrame.lookAt(E, E + d) * CFrame.Angles(math.max(th[i], st.lift * (1 + i * 0.2)), 0, 0) * CFrame.new(0, 0, -plen / 2)
				local s = 1 - 0.85 * st.crum
				panels[i].Size = Vector3.new(4.5 * s, 0.1 + st.crum, plen * s)
				panels[i].CFrame = cf:Lerp(CFrame.new(M), st.crum)
			end
			return true
		end, L)
		S.warn(P, 3.2, 1.0, c)
		S.say(u.model, "SI APRE...", cG, 0.6)
		for i = 1, N do
			G.after(0.15 + 0.17 * i, function()
				if not panels[i].Parent then
					return
				end
				panels[i].Transparency = 0
				S.anim(0.16, function(a)
					th[i] = math.pi / 2 * (1 - a)
				end)
				if i < N then
					S.show("label", A + d * (i - 0.5) * plen + UP * 3, { tx = "FLAP!", c = cG, size = 0.6 })
				end
			end, "cartina pannello")
		end
		local ball
		S.seq({
			{ 1.02, function()
				if not u.alive then
					return
				end
				road.Transparency = 0
				road.CFrame = CFrame.lookAt(A + d * (total / 2) + UP * 0.2, A + d * total + UP * 0.2)
				S.show("label", P + UP * 6, { tx = "CAPOLINEA!", c = ROAD, size = 1 })
				S.fx("thud", { pos = P, r = 3 })
				S.hit(u, P, 3.2, 6 * k, { knock = 8, stun = 0.5, fx = item.fx, bag = bag })
			end },
			-- provi a ripiegarla: si alza un po' e ricade, due volte
			{ 1.35, function()
				S.say(M + UP * 3, "PIEGA... NO... PIEGA...", cG, 0.8)
				S.anim(0.6, function(a)
					st.lift = 0.45 * math.abs(math.sin(a * math.pi * 2))
				end)
			end },
			{ 2.0, function()
				if not u.alive then
					return
				end
				S.warn(P, 3.5, 0.7, c)
				S.fade(road, 0.15)
				ball = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = cP, mat = "Fabric", pos = M, life = L })
				S.anim(0.2, function(a)
					st.crum = a
					if ball.Parent then
						ball.Size = Vector3.new(1, 1, 1) * (0.5 + 4 * a)
					end
				end, function()
					for i = 1, N do
						S.remove(panels[i])
					end
				end)
				S.show("label", M + UP * 3, { tx = "CRUNCH!", c = cP, size = 0.8 })
			end },
			{ 2.22, function()
				if ball and ball.Parent then
					S.fly(ball, M, P + UP * 2.5, 0.48, 6, nil, 2)
				end
			end },
			{ 2.7, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "MAI PIU' PIEGATA!", c = cG, size = 1.2 })
				S.hit(u, P, 3.5, 7 * k, { knock = 18, up = 10, fx = item.fx, bag = bag })
				if ball and ball.Parent then
					S.fly(ball, P + UP * 2.5, S.ground(P + d * 8) + UP * 2, 0.5, 5)
					S.fade(ball, 0.6)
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
				unfold(ps, item)
			end, "cartina_pieghevole")
		end,
	}
end
