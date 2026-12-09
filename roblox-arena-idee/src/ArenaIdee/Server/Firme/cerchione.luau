-- CERCHIONE (stella Q, throw): il copricerchio che rotola e taglia le caviglie resta. In piu' attorno al
-- nemico spuntano quattro BIRILLI stradali a quadrato e sull'asfalto si accende il percorso. Un cerchione
-- gigante scappa via come una ruota impazzita e fa la carambola da un birillo all'altro, "TOC!", "TOC!",
-- passandogli in mezzo due volte. All'ultimo colpo il birillo vola in aria e gli atterra in testa a punta in
-- su: "CAPPELLO NUOVO!". Il cerchione intanto se ne va traballando per conto suo: "CIAO CIAO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(205, 210, 220)
	local DARK = Color3.fromRGB(70, 75, 85)
	local ORANGE = Color3.fromRGB(255, 120, 30)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local RD = 2.2 -- raggio del cerchione

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.9
			rec.expires = G.now() + 3.9
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cS = item.colors[1] or SILVER
				local cD = item.colors[2] or DARK
				local c = G.fxColor(item.fx, ORANGE)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.4
				-- quattro birilli agli angoli: 1 e 3, 2 e 4 sono in diagonale (passano dal nemico)
				local C = { P - d * 6 + side * 6, P - d * 6 - side * 6, P + d * 6 - side * 6, P + d * 6 + side * 6 }
				local cones = {}
				for i = 1, 4 do
					local cn = { pos = S.ground(C[i]), rot = CFrame.new(), y = -3 }
					cn.parts = {
						{ S.part({ size = Vector3.new(2, 0.3, 2), color = Color3.fromRGB(30, 30, 30), life = L }), CFrame.new(0, 0.15, 0) },
						{ S.part({ shape = "Cylinder", size = Vector3.new(1.4, 1.5, 1.5), color = ORANGE, life = L }), CFrame.new(0, 1, 0) * CFrame.Angles(0, 0, math.pi / 2) },
						{ S.part({ shape = "Cylinder", size = Vector3.new(0.6, 1.1, 1.1), color = WHITE, life = L }), CFrame.new(0, 2, 0) * CFrame.Angles(0, 0, math.pi / 2) },
						{ S.part({ shape = "Cylinder", size = Vector3.new(0.8, 0.7, 0.7), color = ORANGE, life = L }), CFrame.new(0, 2.7, 0) * CFrame.Angles(0, 0, math.pi / 2) },
					}
					cones[i] = cn
				end
				local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.5, RD * 2, RD * 2), color = cS, mat = "Metal", life = L })
				local inner = S.part({ shape = "Cylinder", size = Vector3.new(0.6, RD * 1.5, RD * 1.5), color = cD, mat = "Metal", life = L })
				local hub = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 1, 1), color = cS, mat = "Metal", life = L })
				local S0 = S.ground(P - d * 13)
				local st = { pos = S0 + UP * 12, look = d, spin = 0, wob = 0 }
				S.loop(function(dt, t)
					if not rim.Parent then
						return false
					end
					local cf = CFrame.lookAt(st.pos, st.pos + st.look) * CFrame.Angles(0, 0, math.sin(t * 25) * st.wob) * CFrame.Angles(st.spin, 0, 0)
					rim.CFrame = cf
					inner.CFrame = cf
					hub.CFrame = cf
					for i = 1, 4 do
						local cn = cones[i]
						local base = CFrame.new(cn.pos + UP * cn.y) * cn.rot
						for j = 1, #cn.parts do
							local pp = cn.parts[j]
							if pp[1].Parent then
								pp[1].CFrame = base * pp[2]
							end
						end
					end
					return S.alive(rec)
				end, L)
				-- i birilli spuntano e il percorso si accende (l'avviso)
				S.anim(0.3, function(a)
					for i = 1, 4 do
						cones[i].y = -3 * (1 - S.ease.back(a))
					end
				end)
				local route = { S0, C[1], C[3], C[2], C[4] }
				for i = 2, 4 do
					local a, b = S.ground(route[i]), S.ground(route[i + 1])
					S.part({ size = Vector3.new(2.2, 0.1, (b - a).Magnitude), color = c, neon = true, transp = 0.6, life = 2.2, cf = CFrame.lookAt((a + b) / 2 + UP * 0.08, b + UP * 0.08) })
				end
				S.warn(P, 3, 1.1, c)
				S.say(S0 + UP * 5, "SCAPPA LA RUOTA!", cS, 0.6)
				S.anim(0.3, function(a)
					st.pos = S0 + UP * (RD + 12 * (1 - a * a))
				end)
				-- un tratto della carambola: rotola da A a B, colpisce chi c'e' in mezzo
				local function leg(i, t0, dur)
					G.after(t0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local a = S.ground(route[i]) + UP * RD
						local b = S.ground(route[i + 1]) + UP * RD
						st.look = G.flatDir(a, b)
						local seen, last = {}, a
						S.anim(dur, function(x)
							st.pos = a:Lerp(b, x)
							st.spin = st.spin - 0.5
							if i > 1 and S.alive(rec) and u.alive then
								S.sweep(u, last, st.pos, 1.8, 4 * k, { knock = 12, fx = item.fx, bag = rec }, seen)
							end
							last = st.pos
						end, function()
							if i < 4 then
								S.show("label", b + UP * 3, { tx = "TOC!", c = ORANGE, size = 0.9 })
								local cn = cones[i]
								S.anim(0.3, function(x)
									cn.rot = CFrame.Angles(math.sin(x * 12) * 0.3 * (1 - x), 0, 0)
								end)
							end
						end)
					end, "cerchione carambola")
				end
				leg(1, 0.55, 0.3)
				leg(2, 0.85, 0.35)
				leg(3, 1.2, 0.3)
				leg(4, 1.5, 0.35)
				S.seq({
					{ 1.7, function()
						S.warn(P, 3, 0.7, c)
					end },
					{ 1.85, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", C[4] + UP * 4, { tx = "TOC!", c = ORANGE, size = 1.1 })
						-- l'ultimo birillo vola sulla testa del nemico
						local cn = cones[4]
						local from = cn.pos
						S.anim(0.55, function(x)
							cn.pos = from:Lerp(P, x)
							cn.y = 9 * x * (1 - x) * 4 * 0.5 + 2.5 * x
							cn.rot = CFrame.Angles(x * math.pi * 3, 0, 0)
						end, function()
							cn.rot = CFrame.new()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 7, { tx = "CAPPELLO NUOVO!", c = ORANGE, size = 1.2 })
							S.fx("thud", { pos = P, r = 3 })
							local n, list = S.hit(u, P, 3, 7 * k, { knock = 6, stun = 0.5, fx = item.fx, bag = rec })
							for j = 1, #(list or {}) do
								S.status(list[j].u, "confuse", 1.2, 1, u)
							end
						end)
						-- il cerchione se ne va traballando
						st.wob = 0.25
						local a = st.pos
						local away = st.look
						S.anim(1, function(x)
							st.pos = a + away * 14 * x
							st.spin = st.spin - 0.3
						end, function()
							S.say(rim, "CIAO CIAO!", cS, 0.4)
							S.fade(rim, 0.3)
							S.fade(inner, 0.3)
							S.fade(hub, 0.3)
						end)
					end },
					{ 2.9, function()
						for i = 1, 4 do
							for j = 1, #cones[i].parts do
								S.fade(cones[i].parts[j][1], 0.4)
							end
						end
					end },
				})
			end, "cerchione")
		end,
	}
end
