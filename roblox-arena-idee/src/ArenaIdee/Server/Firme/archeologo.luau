-- ARCHEOLOGO (stella R, throw): il fossile che fa tremare il suolo resta. In piu' tra te e il nemico si
-- pianta uno SCAVO con i picchetti e lo spago a quadrato. Un pennellino gigante spolvera la terra, "PIANO,
-- PIANO...", e dal buco saltano fuori le ossa di un animale mai visto, che si montano da sole come un
-- puzzle: "CLIC! CLAC!". Ecco il RIDACCHIOSAURO, con gli occhioni e la coda a ricciolo! Scodinzola e gioca
-- a acchiapparella: corre lungo la striscia accesa (l'avviso) e travolge il nemico, "TI PRENDO!", poi
-- gira la coda come un'elica (il cerchio) e lo spazza via. Stanco, si smonta in un mucchietto: "DOMANI
-- MI RIMONTO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SAND = Color3.fromRGB(215, 190, 140)
	local BONE = Color3.fromRGB(240, 232, 210)
	local STRING = Color3.fromRGB(240, 60, 60)
	local WHITE = Color3.fromRGB(255, 255, 255)
	local BLACK = Color3.fromRGB(25, 25, 25)
	local W = 3.5
	-- pezzi dello scheletro: { forma, misura, posto, colore }
	local BONES = {
		{ "Ball", Vector3.new(1.9, 1.7, 2.1), CFrame.new(0, 3.3, -2.4), BONE },
		{ "Ball", Vector3.new(0.8, 0.8, 0.8), CFrame.new(-0.5, 3.7, -3.3), WHITE },
		{ "Ball", Vector3.new(0.8, 0.8, 0.8), CFrame.new(0.5, 3.7, -3.3), WHITE },
		{ "Ball", Vector3.new(0.38, 0.38, 0.38), CFrame.new(-0.5, 3.75, -3.7), BLACK },
		{ "Ball", Vector3.new(0.38, 0.38, 0.38), CFrame.new(0.5, 3.75, -3.7), BLACK },
		{ "Ball", Vector3.new(1.2, 1.2, 1.2), CFrame.new(0, 2.7, -1.1), BONE },
		{ "Ball", Vector3.new(1.3, 1.3, 1.3), CFrame.new(0, 2.6, 0), BONE },
		{ "Ball", Vector3.new(1.1, 1.1, 1.1), CFrame.new(0, 2.7, 1.1), BONE },
		{ "Block", Vector3.new(2.2, 1.3, 0.25), CFrame.new(0, 2.1, -0.5), BONE },
		{ "Block", Vector3.new(2, 1.2, 0.25), CFrame.new(0, 2.1, 0.5), BONE },
	}
	local LEGS = { CFrame.new(0, 1.1, -1), CFrame.new(0, 1.1, 1) }
	local TAIL = { CFrame.new(0, 3, 1.9), CFrame.new(0, 3.6, 2.6) }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.8
			rec.expires = G.now() + 4.8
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
				local cB = item.colors[1] or BONE
				local cS = item.colors[2] or SAND
				local c = G.fxColor(item.fx, STRING)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local O = S.ground(G.pos(u))
				local d = G.flatDir(O, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local D = S.ground(P - d * 8)
				local L = 4.4
				local F = CFrame.fromMatrix(D, Vector3.new(-d.Z, 0, d.X), UP)
				local corners = { Vector3.new(W, 0, W), Vector3.new(-W, 0, W), Vector3.new(-W, 0, -W), Vector3.new(W, 0, -W) }
				local dig = {}
				for i = 1, 4 do
					local a = F * corners[i]
					local b = F * corners[(i % 4) + 1]
					dig[#dig + 1] = S.part({ size = Vector3.new(0.3, 1.6, 0.3), color = Color3.fromRGB(150, 110, 70), mat = "Wood", cf = CFrame.new(a + UP * 0.8), life = L })
					dig[#dig + 1] = S.part({ size = Vector3.new(0.1, 0.1, W * 2), color = STRING, neon = true, cf = CFrame.lookAt((a + b) / 2 + UP * 1.3, b + UP * 1.3), life = L })
				end
				local dirt = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 5, 5), color = cS, mat = "Sand", life = L })
				dirt.CFrame = CFrame.new(D + UP * 0.15) * CFrame.Angles(0, 0, math.pi / 2)
				dig[#dig + 1] = dirt
				local handle = S.part({ size = Vector3.new(0.4, 3, 0.4), color = Color3.fromRGB(200, 60, 50), life = 1.1 })
				local brush = S.part({ size = Vector3.new(1.8, 0.8, 0.5), color = Color3.fromRGB(240, 220, 160), life = 1.1 })
				S.loop(function(dt, t)
					if not handle.Parent then
						return false
					end
					local cf = CFrame.new(D + F.XVector * math.sin(t * 9) * 2 + UP * 2) * CFrame.Angles(0, 0, math.sin(t * 9) * 0.5)
					handle.CFrame = cf * CFrame.new(0, 1.2, 0)
					brush.CFrame = cf * CFrame.new(0, -0.6, 0)
					return true
				end, 1.1)
				S.say(D + UP * 6, "PIANO, PIANO...", cS, 0.9)
				for i = 1, 3 do
					G.after(i * 0.25, function()
						S.show("smoke", D + UP * 0.5, { c = cS, n = 3 })
					end, "archeologo polvere")
				end
				-- lo scheletro: ogni pezzo ha il suo posto e un "quanto e' arrivato" (0 = nel buco)
				local pieces = {}
				for i = 1, #BONES do
					local b = BONES[i]
					local p = S.part({ shape = (b[1] == "Ball") and "Ball" or nil, size = b[2], color = (b[4] == BONE) and cB or b[4], mat = (b[4] == BONE) and "Slate" or nil, transp = 1, life = L })
					pieces[#pieces + 1] = { p = p, off = b[3], f = 0, kind = "bone" }
				end
				for i = 1, 2 do
					pieces[#pieces + 1] = { p = S.part({ size = Vector3.new(0.45, 2.2, 0.45), color = cB, mat = "Slate", transp = 1, life = L }), off = LEGS[i], f = 0, kind = "leg", n = i }
				end
				for i = 1, 2 do
					pieces[#pieces + 1] = { p = S.part({ shape = "Ball", size = Vector3.new(0.9 - i * 0.15, 0.9 - i * 0.15, 1.2), color = cB, mat = "Slate", transp = 1, life = L }), off = TAIL[i], f = 0, kind = "tail" }
				end
				local st = { pos = D, look = d, walk = 0, wag = 0, spin = 0, fall = 0 }
				S.loop(function(dt, t)
					if not pieces[1].p.Parent then
						return false
					end
					local C = CFrame.lookAt(st.pos, st.pos + st.look)
					local tail = CFrame.new(0, 3, 1.4) * CFrame.Angles(0, math.sin(t * 14) * 0.5 * st.wag + st.spin, 0) * CFrame.new(0, -3, -1.4)
					for i = 1, #pieces do
						local q = pieces[i]
						local off = q.off
						if q.kind == "leg" then
							off = off * CFrame.Angles(math.sin(t * 16 + q.n * math.pi) * 0.6 * st.walk, 0, 0)
						elseif q.kind == "tail" then
							off = tail * off
						end
						local slot = C * off
						local pos = slot.Position
						if st.fall > 0 then
							local rel = slot.Position - st.pos
							local g = st.pos + Vector3.new(rel.X * 1.3, 0.4, rel.Z * 1.3)
							pos = pos:Lerp(g, st.fall)
						end
						if q.f < 1 then
							pos = (D + UP * 0.3):Lerp(pos, q.f) + UP * math.sin(q.f * math.pi) * 4
						end
						q.p.CFrame = CFrame.new(pos) * slot.Rotation
					end
					return true
				end, L)
				local E = P + d * 6
				S.seq({
					{ 0.9, function()
						S.say(D + UP * 6, "OSSA! TANTE OSSA!", cB, 0.6)
						for i = 1, #pieces do
							G.after(i * 0.035, function()
								local q = pieces[i]
								q.p.Transparency = 0
								S.anim(0.3, function(a)
									q.f = a
								end)
							end, "archeologo osso")
						end
					end },
					{ 1.3, function()
						S.show("label", D + UP * 6, { tx = "CLIC! CLAC!", c = cB, size = 1 })
					end },
					{ 1.65, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						if e and e.alive then
							P = S.ground(G.pos(e))
						end
						local d2 = G.flatDir(D, P)
						if d2.Magnitude > 0.1 then
							st.look = d2
						end
						E = P + st.look * 6
						st.wag = 1
						S.show("label", D + UP * 7, { tx = "RIDACCHIOSAURO!", c = cB, size = 1.2 })
						S.part({ size = Vector3.new(3.5, 0.12, (E - D).Magnitude), cf = CFrame.lookAt((D + E) / 2 + UP * 0.1, E + UP * 0.1), color = c, neon = true, transp = 0.5, life = 1.3 })
						S.warn(P, 3, 0.75, c)
					end },
					{ 2.4, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(pieces[1].p, "TI PRENDO!", cB, 0.6)
						st.walk = 1
						local seen = {}
						local last = D
						S.anim(0.6, function(a)
							local g = D:Lerp(E, a)
							st.pos = g + UP * math.abs(math.sin(a * math.pi * 3)) * 0.8
							if S.alive(rec) and u.alive then
								-- il tratto all'altezza del corpo (il centro del bersaglio e' ~3 sopra il suolo)
								S.sweep(u, last + UP * 3, g + UP * 3, 2.6, 8 * k, { knock = 14, up = 6, fx = item.fx, bag = rec }, seen)
							end
							if e then print('DBG', a, tostring(g), tostring(G.pos(e)), e.alive) end
							last = g
						end, function()
							st.walk = 0
							st.pos = E
							st.look = -st.look
							S.say(pieces[1].p, "CODA A ELICA!", cB, 0.6)
							S.warn(E, 4.5, 0.6, c)
						end)
					end },
					{ 3.65, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.4, function(a)
							st.spin = a * math.pi * 4
						end)
						S.show("label", E + UP * 6, { tx = "FRRRUSH!", c = cS, size = 1.1 })
						print('DBG2', tostring(E), e and tostring(G.pos(e)))
						S.hit(u, E, 4.5, 5 * k, { knock = 18, fx = item.fx, bag = rec })
					end },
					{ 4.05, function()
						st.wag = 0
						S.anim(0.25, function(a)
							st.fall = a
						end)
						S.say(E + UP * 4, "DOMANI MI RIMONTO!", cB, 0.6)
						for i = 1, #pieces do
							S.fade(pieces[i].p, 0.35)
						end
						for i = 1, #dig do
							S.fade(dig[i], 0.35)
						end
					end },
				})
			end, "archeologo")
		end,
	}
end
