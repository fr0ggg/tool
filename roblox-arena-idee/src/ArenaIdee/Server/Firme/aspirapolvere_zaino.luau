-- ASPIRAPOLVERE A ZAINO (stella N, move): inverti il flusso e voli via soffiando, come sempre. Ma mentre
-- sei in aria l'aspirapolvere vede per terra una SCIA DI BRICIOLE che porta fino al nemico: il tubo si
-- allunga come il collo di una gallina e se le pappa una dopo l'altra, "NOM! NOM! NOM!". L'ultima briciola
-- e' sotto i piedi del nemico (cerchio): "SLUUURP!", lo strattona, e il sacchetto pieno gli sbuffa polvere.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CRUMB = Color3.fromRGB(215, 170, 95)
	local DUST = Color3.fromRGB(150, 145, 140)

	return {
		route = "power",
		onUse = function(ps, item, w)
			local u = ps.unit
			if not (u and u.alive and u.root) then
				return
			end
			local bag = { item = item }
			local k = S.mul(item)
			local cR = item.colors[1] or Color3.fromRGB(210, 50, 50)
			local cG = item.colors[2] or Color3.fromRGB(120, 120, 125)
			local c = G.fxColor(item.fx, DUST)
			local e = S.enemy(u, 50)
			local E = S.ground(e and G.pos(e) or S.front(u, 14))
			local A = S.ground(G.pos(u))
			local N = 5
			local crumbs = {}
			for i = 1, N do
				local p = A:Lerp(E, i / N) + Vector3.new(math.sin(i * 1.7), 0, math.cos(i * 2.3)) * ((i < N) and 0.8 or 0)
				crumbs[i] = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.5, 0.7), color = CRUMB, mat = "Sand", cf = CFrame.new(p + UP * 0.25), life = 3.2 })
			end
			local hose = S.part({ shape = "Cylinder", size = Vector3.new(1, 0.6, 0.6), color = cG, mat = "Fabric", life = 3.2 })
			local mouth = S.part({ size = Vector3.new(1.6, 0.4, 0.9), color = cR, life = 3.2 })
			local sack = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.6, 1.4), color = cG, mat = "Fabric", life = 3.2 })
			local st = { tip = G.pos(u), fat = 0 }
			S.loop(function()
				if not (hose.Parent and u.alive and u.root) then
					S.remove(hose)
					S.remove(mouth)
					S.remove(sack)
					return false
				end
				local back = u.root.CFrame * CFrame.new(0, 0.5, 1.4)
				local a, b = back.Position, st.tip + UP * 0.6
				local len = math.max(0.3, (b - a).Magnitude)
				hose.Size = Vector3.new(len, 0.6, 0.6)
				hose.CFrame = CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.pi / 2, 0)
				mouth.CFrame = CFrame.lookAt(b, b - UP)
				local s = 1 + st.fat
				sack.Size = Vector3.new(1.4, 1.6, 1.4) * s
				sack.CFrame = back * CFrame.new(0, 1.4 + st.fat * 0.6, 0.4)
				return true
			end, 3.2)
			S.say(sack, "BRICIOLE!", CRUMB, 0.6)
			-- il tubo becca le briciole una a una (le prime sono solo scena)
			for i = 1, N - 1 do
				G.after(0.15 + i * 0.25, function()
					local cb = crumbs[i]
					if not (u.alive and cb and cb.Parent) then
						return
					end
					local from, to = st.tip, cb.Position
					S.anim(0.12, function(a)
						st.tip = from:Lerp(to, a)
					end, function()
						S.remove(cb)
						st.fat = st.fat + 0.12
						S.show("label", to + UP * 2.5, { tx = "NOM!", c = CRUMB, size = 0.6 })
					end)
				end, "zaino briciola")
			end
			-- l'ultima briciola e' sotto il nemico: avviso, poi risucchio
			local P
			G.after(1.1, function()
				if not u.alive then
					return
				end
				P = S.ground(e and e.alive and G.pos(e) or E)
				S.warn(P, 3.4, 0.7, CRUMB)
				S.say(P + UP * 5, "ULTIMA BRICIOLA...", CRUMB, 0.7)
			end, "zaino avviso")
			G.after(1.8, function()
				if not (u.alive and P) then
					return
				end
				local from = st.tip
				S.anim(0.12, function(a)
					st.tip = from:Lerp(P, a)
				end)
				S.remove(crumbs[N])
				S.fx("vortex", { c = c, pos = P + UP, r = 3.4, time = 0.5 })
				S.show("label", P + UP * 5, { tx = "SLUUURP!", c = cR, size = 1.2 })
				local _, list = S.hit(u, P, 3.4, 8 * k, { knock = 10, up = 18, fx = item.fx, bag = bag })
				for j = 1, #list do
					G.knock(list[j].u, G.flatDir(P, G.pos(u)) * 40)
				end
				st.fat = 0.9
			end, "zaino slurp")
			-- sacchetto pieno: sbuffo di polvere sul nemico (cerchio grigio prima)
			local Q
			G.after(1.85, function()
				if not (u.alive and P) then
					return
				end
				Q = S.ground(e and e.alive and G.pos(e) or P)
				S.warn(Q, 3.5, 0.55, DUST)
			end, "zaino avviso 2")
			G.after(2.4, function()
				if not (u.alive and Q) then
					return
				end
				st.fat = 0
				S.say(sack, "PIENO!", cG, 0.5)
				S.show("smoke", Q + UP * 2, { c = DUST, n = 8, r = 3 })
				S.fx("poof", { c = DUST, pos = Q + UP * 2, r = 3.5 })
				local _, list = S.hit(u, Q, 3.5, 3 * k, { knock = 6, fx = item.fx, bag = bag })
				for j = 1, #list do
					S.status(list[j].u, "confuse", 1.2)
				end
			end, "zaino sbuffo")
		end,
	}
end
