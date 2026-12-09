-- TUNNEL DI STOFFA (stella O, move): ti infili nel tunnel colorato e sbuchi dall'altra parte, come sempre.
-- Poi il tunnel fa il suo trucco da tunnel a molla: "TWIST... TWIST...", si attorciglia e si chiude in un
-- DISCO piatto, che vola come un frisbee fino al nemico (il cerchio a terra avvisa). Li' si riapre di
-- scatto in piedi, "POP!", e lui resta chiuso dentro un camino di stoffa: "DOV'E' L'USCITA?". Le molle
-- si schiacciano... "BOING!": il tunnel lo spara fuori dall'alto e poi cade e rotola via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local N = 5

	return {
		route = "power",
		onUse = function(ps, item, w)
			local u = ps.unit
			if not (u and u.alive and u.root) then
				return
			end
			local bag = { item = item }
			local k = S.mul(item)
			local cA = item.colors[1] or Color3.fromRGB(220, 50, 50)
			local cB = item.colors[2] or Color3.fromRGB(50, 110, 220)
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 210, 60))
			local L = 3.2
			local seg = {}
			for i = 1, N do
				seg[i] = S.part({ shape = "Cylinder", size = Vector3.new(2, 4.2, 4.2), color = (i % 2 == 0) and cB or cA, mat = "Fabric", transp = 0.25, life = L })
			end
			local d = S.dir(u, ps.aim)
			-- cf = asse del tunnel (asse X del cilindro), len = lunghezza di ogni pezzo aperto, tw = attorcigliamento
			local st = { cf = CFrame.lookAt(u.root.Position - d * 4, u.root.Position - d * 4 + d) * CFrame.Angles(0, math.pi / 2, 0), len = 2, tw = 0, done = false }
			S.loop(function()
				if st.done or not seg[1].Parent then
					return false
				end
				for i = 1, N do
					local off = (i - (N + 1) / 2) * st.len
					seg[i].Size = Vector3.new(math.max(0.25, st.len * 1.05), 4.2, 4.2)
					seg[i].CFrame = st.cf * CFrame.new(off, 0, 0) * CFrame.Angles(st.tw * (i - 3), 0, 0)
				end
				return true
			end, L)
			S.say(u.root.Position + UP * 6, "TWIST... TWIST...", cA, 0.5)
			S.anim(0.4, function(a)
				st.len = 2 * (1 - a) + 0.05
				st.tw = a * 0.6
			end)
			local P, e
			G.after(0.45, function()
				if not u.alive then
					return
				end
				e = S.enemy(u, 55)
				P = S.ground(e and G.pos(e) or S.front(u, 14))
				S.warn(P, 4, 0.95, c)
				local from = st.cf.Position
				local hover = P + UP * 6
				S.anim(0.5, function(a, dt)
					local p = from:Lerp(hover, a) + UP * math.sin(a * math.pi) * 5
					st.cf = CFrame.new(p) * CFrame.Angles(0, a * 25, 0) * CFrame.Angles(0, 0, math.pi / 2)
				end, function()
					S.show("glyphs", hover + UP * 2, { tx = "...", c = cB, n = 3 })
				end)
			end, "tunnel frisbee")
			-- POP: si riapre in piedi attorno al nemico
			G.after(1.4, function()
				if not (u.alive and P) then
					return
				end
				st.tw = 0
				S.anim(0.15, function(a)
					st.len = 0.05 + 1.95 * S.ease.back(a)
					st.cf = CFrame.new(P + UP * (6 - 1 * a)) * CFrame.Angles(0, 0, math.pi / 2)
				end)
				S.show("label", P + UP * 12, { tx = "POP!", c = cA, size = 1.2 })
				S.hit(u, P, 3, 4 * k, { knock = 0, stun = 0.7, fx = item.fx, bag = bag })
				S.say(P + UP * 13, "DOV'E' L'USCITA?", cB, 0.7)
			end, "tunnel pop")
			G.after(1.6, function()
				if not (u.alive and P) then
					return
				end
				S.warn(P, 4, 0.7, Color3.fromRGB(255, 70, 50))
				S.anim(0.6, function(a)
					st.len = 2 - 1.2 * a
					st.cf = CFrame.new(P + UP * (5 - 2.4 * a)) * CFrame.Angles(0, 0, math.pi / 2) * CFrame.Angles(math.sin(a * 30) * 0.1, 0, 0)
				end)
			end, "tunnel molle")
			G.after(2.3, function()
				if not (u.alive and P) then
					return
				end
				S.show("label", P + UP * 8, { tx = "BOING!", c = cA, size = 1.4 })
				S.show("ring", P + UP, { c = c, n = 2, r = 4 })
				S.hit(u, P, 3.5, 7 * k, { knock = 4, up = 26, fx = item.fx, bag = bag })
				S.anim(0.2, function(a)
					st.len = 0.8 + 1.6 * a
					st.cf = CFrame.new(P + UP * (2.6 + 3 * a)) * CFrame.Angles(0, 0, math.pi / 2)
				end, function()
					-- cade su un fianco e rotola via
					local from = P + UP * 5.6
					local away = S.ground(P + d * 7) + UP * 2.1
					S.anim(0.6, function(a)
						st.cf = CFrame.new(from:Lerp(away, a)) * CFrame.Angles(0, 0, math.pi / 2 * (1 - a)) * CFrame.Angles(a * 8, 0, 0)
					end, function()
						st.done = true
						for i = 1, N do
							S.fade(seg[i], 0.2)
						end
					end)
				end)
			end, "tunnel boing")
		end,
	}
end
