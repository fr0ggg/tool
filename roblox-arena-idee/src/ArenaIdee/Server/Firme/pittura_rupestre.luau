-- PITTURA RUPESTRE (stella R, summon): i bisonti dipinti escono dalla roccia e caricano, come sempre. In piu'
-- accanto a te spunta dal terreno la PARETE DELLA CAVERNA con i suoi disegni color ocra: un sole, un
-- bisonte e l'impronta di una mano. L'impronta si stacca dalla roccia, saluta, "CIAO!", e diventa enorme:
-- vola sopra il nemico (il cerchio e' l'avviso) e gli da' una manata dall'alto, "PAM!", lasciando a terra
-- la sua impronta di ocra fresca che appiccica i piedi. Poi torna a dormire sulla parete: "...DI NUOVO DISEGNO".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ROCK = Color3.fromRGB(165, 140, 115)
	local OCHRE = Color3.fromRGB(205, 120, 45)
	local RED = Color3.fromRGB(150, 50, 35)
	local FING = { { -0.75, 1.35, 0.95 }, { -0.28, 1.6, 1.15 }, { 0.2, 1.6, 1.15 }, { 0.62, 1.4, 1.0 }, { 0.95, 0.2, 0.8 } }

	return {
		onSpawn = function(rec)
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			G.after(0.3, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cO = item.colors[1] or OCHRE
				local cR = item.colors[2] or RED
				local c = G.fxColor(item.fx, cO)
				local O = S.ground(G.pos(u))
				local e = S.enemy(u, 55)
				local d = S.dir(u, rec.ps and rec.ps.aim)
				local P = S.ground(e and G.pos(e) or (O + d * 16))
				d = G.flatDir(O, P)
				if d.Magnitude < 0.1 then
					d = Vector3.new(0, 0, -1)
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local W = O + side * 6
				local L = 3.8
				local wall = S.part({ size = Vector3.new(8, 6, 1.2), color = item.colors[3] or ROCK, mat = "Slate", life = L })
				local sun = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 1.6, 1.6), color = cO, life = L })
				local bison = S.part({ size = Vector3.new(2.2, 1.1, 0.1), color = cR, life = L })
				local bhead = S.part({ size = Vector3.new(0.8, 0.7, 0.1), color = cR, life = L })
				local palm = S.part({ size = Vector3.new(1.6, 1.7, 0.1), color = cO, life = L })
				local fing = {}
				for i = 1, 5 do
					fing[i] = S.part({ size = Vector3.new(0.38, FING[i][3], 0.1), color = cO, life = L })
				end
				local st = { rise = 0, hand = nil, s = 1, wave = 0 }
				local function wcf()
					return CFrame.lookAt(W, W + d) * CFrame.new(0, 3 - 6.5 * (1 - st.rise), 0)
				end
				local function putHand(cf, s)
					palm.Size = Vector3.new(1.6 * s, 1.7 * s, 0.1 * math.max(1, s * 0.5))
					palm.CFrame = cf
					for i = 1, 5 do
						local f = FING[i]
						local tilt = (i == 5) and -0.7 or (i - 3) * 0.12
						fing[i].Size = Vector3.new(0.38 * s, f[3] * s, 0.1 * math.max(1, s * 0.5))
						fing[i].CFrame = cf * CFrame.new(f[1] * s, f[2] * s, 0) * CFrame.Angles(0, 0, tilt + math.sin(st.wave + i) * 0.15 * st.s)
					end
				end
				S.loop(function()
					if not wall.Parent then
						return false
					end
					local cf = wcf()
					wall.CFrame = cf
					local front = cf * CFrame.new(0, 0, -0.66)
					sun.CFrame = front * CFrame.new(-2.6, 1.6, 0) * CFrame.Angles(0, math.pi / 2, 0)
					bison.CFrame = front * CFrame.new(0.2, -1.2, 0)
					bhead.CFrame = front * CFrame.new(1.5, -0.9, 0)
					if st.hand then
						putHand(st.hand, st.s)
					else
						putHand(front * CFrame.new(2.4, 0.9, 0) * CFrame.Angles(0, 0, math.sin(st.wave) * 0.4), 1)
					end
					return S.alive(rec)
				end, L)
				S.fx("uproot", { pos = W, r = 4 })
				S.anim(0.45, function(a)
					st.rise = S.ease.back(a)
				end)
				S.warn(P, 4.5, 1.5, c)
				local over = CFrame.new(P + UP * 7) * CFrame.lookAt(Vector3.new(), d) * CFrame.Angles(-math.pi / 2, 0, 0)
				S.seq({
					{ 0.45, function()
						S.say(palm, "CIAO!", cO, 0.6)
						S.anim(0.5, function(a)
							st.wave = a * math.pi * 4
						end)
					end },
					{ 0.95, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local from = wcf() * CFrame.new(2.4, 0.9, -0.66)
						st.hand = from
						S.show("sparkle", palm, { c = cO, n = 8 })
						S.anim(0.5, function(a)
							local b = S.ease.inOut(a)
							st.hand = from:Lerp(over, b) + UP * math.sin(a * math.pi) * 4
							st.s = 1 + 2.4 * b
						end)
					end },
					{ 1.55, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.15, function(a)
							st.hand = over - UP * 6.6 * a * a
						end, function()
							S.show("label", P + UP * 6, { tx = "PAM!", c = cO, size = 1.4 })
							S.fx("thud", { pos = P, r = 4 })
							S.shake(P, 1)
							local n, list = S.hit(u, P, 4.5, 9 * k, { knock = 8, stun = 0.5, fx = item.fx, bag = rec })
							for i = 1, #list do
								S.status(list[i].u, "glue", 1.2)
							end
						end)
					end },
					{ 1.85, function()
						local stamp = S.part({ size = Vector3.new(3.8, 0.08, 4), color = cO, transp = 0.2, life = 1.8, cf = S.face(P + UP * 0.05, d) })
						S.fade(stamp, 1.6)
						S.say(P + UP * 5, "OCRA FRESCA!", cO, 0.6)
					end },
					{ 2.3, function()
						local from = st.hand
						if not from then
							return
						end
						S.anim(0.5, function(a)
							local to = wcf() * CFrame.new(2.4, 0.9, -0.66)
							st.hand = from:Lerp(to, S.ease.inOut(a))
							st.s = 3.4 - 2.4 * a
						end, function()
							st.hand = nil
							st.s = 1
						end)
					end },
					{ 2.9, function()
						S.say(wall, "...DI NUOVO DISEGNO", cR, 0.6)
						S.anim(0.5, function(a)
							st.rise = 1 - a
						end)
					end },
				})
			end, "pittura_rupestre")
		end,
	}
end
