-- ASSE DEL PIRATA (stella P, trap): la trappola che spedisce lontanissimo resta. In piu' attorno al nemico
-- si allarga un pezzo di MARE dipinto per terra e sotto i suoi piedi spunta l'asse della nave. Arriva in
-- volo un pappagallo che si posa sulla punta e strilla "SALTA! SALTA!". L'asse scricchiola, "CRICK...
-- CRICK..." (il cerchio e' l'avviso), e si spezza in due: "CRACK!", lui finisce in acqua, "SPLOSH!".
-- Poi dal mare sale uno spruzzo che lo spedisce lontanissimo, e il pappagallo ripete: "SPLOSH! SPLOSH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(165, 115, 65)
	local SEA = Color3.fromRGB(40, 130, 220)
	local WHITE = Color3.fromRGB(245, 245, 250)
	local PARROT = Color3.fromRGB(60, 190, 80)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cW = item.colors[1] or WOOD
			local cD = item.colors[2] or Color3.fromRGB(110, 75, 40)
			local c = G.fxColor(item.fx, SEA)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.8
				local B = P - d * 4.5
				local sea = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 1, 1), color = c, transp = 0.2, mat = "Glass", life = L })
				local foam = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 1, 1), color = WHITE, life = L })
				local block = S.part({ size = Vector3.new(3, 1.4, 2), cf = S.face(B + UP * 0.7, d), color = cD, mat = "Wood", life = L })
				local halfA = S.part({ size = Vector3.new(2.4, 0.35, 4.5), color = cW, mat = "Wood", life = L })
				local halfB = S.part({ size = Vector3.new(2.4, 0.35, 4.5), color = cW, mat = "Wood", life = L })
				-- il pappagallo: corpo, testa, becco, coda
				local pb = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.4, 1.1), color = PARROT, life = L })
				local ph = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = Color3.fromRGB(230, 60, 50), life = L })
				local pk = S.part({ shape = "Wedge", size = Vector3.new(0.3, 0.4, 0.5), color = Color3.fromRGB(255, 200, 60), life = L })
				local pt = S.part({ shape = "Wedge", size = Vector3.new(0.3, 0.3, 1.4), color = Color3.fromRGB(40, 110, 230), life = L })
				-- sea = mare (0..1), wob = scricchiolio, br = rottura (0..1), bird = posizione del pappagallo
				local st = { sea = 0, wob = 0, br = 0, bird = P + d * 20 + UP * 12, flap = 1 }
				local hinge = B + UP * 0.9
				S.loop(function(dt, t)
					if not halfA.Parent then
						return false
					end
					local D = 1 + 13 * st.sea
					sea.Size = Vector3.new(0.12, D, D)
					sea.CFrame = CFrame.new(P + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2)
					foam.Size = Vector3.new(0.1, D + 0.8, D + 0.8)
					foam.CFrame = CFrame.new(P + UP * 0.06) * CFrame.Angles(0, 0, math.pi / 2)
					local w = math.sin(t * 34) * 0.05 * st.wob
					local cfA = S.face(hinge, d) * CFrame.Angles(w - 0.5 * st.br, 0, 0) * CFrame.new(0, 0, -2.25)
					halfA.CFrame = cfA
					local mid = hinge + d * 4.5
					local cfB = S.face(mid - UP * 1.2 * st.br, d) * CFrame.Angles(-w + 0.6 * st.br, 0, 0) * CFrame.new(0, 0, -2.25)
					halfB.CFrame = cfB
					local tipCF = cfB * CFrame.new(0, 0, -1.6)
					local perch = tipCF.Position + UP * 1
					local bp = st.bird
					if st.perched then
						bp = perch
					end
					local bcf = CFrame.lookAt(bp, bp - d) * CFrame.Angles(0, 0, math.sin(t * 20) * 0.15 * st.flap)
					pb.CFrame = bcf
					ph.CFrame = bcf * CFrame.new(0, 0.95, -0.2)
					pk.CFrame = bcf * CFrame.new(0, 0.9, -0.75) * CFrame.Angles(math.pi, 0, 0)
					pt.CFrame = bcf * CFrame.new(0, -0.6, 0.8) * CFrame.Angles(-0.6, 0, 0)
					st.perchPos = perch
					return S.alive(rec)
				end, L)
				S.anim(0.4, function(a)
					st.sea = S.ease.out(a)
				end)
				local from = st.bird
				S.anim(0.5, function(a)
					st.bird = from:Lerp((st.perchPos or P) , S.ease.out(a))
				end, function()
					st.perched = true
					st.flap = 0.2
					S.say(pb, "SALTA! SALTA!", PARROT, 0.8)
				end)
				S.warn(P, 3.6, 1.35, c)
				S.seq({
					{ 0.65, function()
						st.wob = 1
						S.say(halfA, "CRICK...", cD, 0.4)
					end },
					{ 1.05, function()
						st.wob = 2
						S.say(halfB, "CRICK...", cD, 0.4)
					end },
					{ 1.35, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.wob = 0
						S.anim(0.2, function(a)
							st.br = S.ease.out(a)
						end)
						S.show("label", P + UP * 5, { tx = "CRACK!", c = cW, size = 1.1 })
						S.show("props", P + UP * 1, { mode = "wedge", c = cW, n = 6, size = 0.5 })
						S.show("label", P + UP * 7.5, { tx = "SPLOSH!", c = c, size = 1.3 })
						S.show("ring", P + UP * 0.2, { c = c, c2 = WHITE, r = 5, n = 2 })
						S.hit(u, P, 3.6, 6 * k, { knock = 4, slow = 1, stun = 0.4, fx = item.fx, bag = rec })
						st.perched = false
						st.bird = st.perchPos or P
						st.flap = 1
						local b0 = st.bird
						S.anim(0.4, function(a)
							st.bird = b0 + UP * 4 * a - d * 3 * a
						end)
						S.warn(P, 4.5, 0.75, c)
					end },
					{ 2.1, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.fx("geyser", { c = c, pos = P, r = 4 })
						S.show("label", P + UP * 9, { tx = "FIUUU!", c = WHITE, size = 1.2 })
						S.hit(u, P, 4.5, 8 * k, { knock = 30, up = 30, fx = item.fx, bag = rec })
					end },
					{ 2.5, function()
						S.say(pb, "SPLOSH! SPLOSH!", PARROT, 0.8)
					end },
					{ 3.3, function()
						for _, p in ipairs({ sea, foam, block, halfA, halfB, pb, ph, pk, pt }) do
							S.fade(p, 0.4)
						end
					end },
				})
			end, "asse_pirata")
		end,
	}
end
