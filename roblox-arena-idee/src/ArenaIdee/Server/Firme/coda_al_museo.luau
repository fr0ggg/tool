-- CODA AL MUSEO (stella R, trap): le trappole della fila infinita restano a terra come sempre. In piu' il
-- nemico si ritrova proprio sotto l'INGRESSO di un museo, col cartello verde "APERTO", e dietro di lui si
-- mette in fila una coda di quattro visitatori col cappellino: e' il primo della fila! "AVANTI UN PASSO..."
-- e la coda si stringe due volte. Proprio quando tocca a lui il cartello gira sul rosso, "CHIUSO!" (il cerchio
-- e' l'avviso), e la SARACINESCA gli scende addosso: "SBRANG!". E la fila, tutta insieme: "UFFAAA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FRAME = Color3.fromRGB(235, 225, 200)
	local OPEN = Color3.fromRGB(70, 190, 90)
	local SHUT = Color3.fromRGB(220, 50, 50)
	local METAL = Color3.fromRGB(150, 155, 165)
	local PEOPLE = { Color3.fromRGB(255, 160, 80), Color3.fromRGB(120, 180, 255), Color3.fromRGB(180, 130, 230), Color3.fromRGB(120, 210, 160) }
	local N = 4

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cF = item.colors[2] or FRAME
				local c = G.fxColor(item.fx, SHUT)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local L = 3.8
				-- l'ingresso guarda verso di te: la fila parte dal nemico e viene indietro
				local look = CFrame.lookAt(P, P - d)
				local posts = {
					S.part({ size = Vector3.new(0.8, 8, 0.8), color = cF, mat = "Marble", life = L }),
					S.part({ size = Vector3.new(0.8, 8, 0.8), color = cF, mat = "Marble", life = L }),
				}
				local lintel = S.part({ size = Vector3.new(6.4, 1, 1.2), color = cF, mat = "Marble", life = L })
				local sign = S.part({ size = Vector3.new(2.6, 1, 0.2), color = OPEN, neon = true, life = L })
				local shutter = S.part({ size = Vector3.new(4.8, 7.4, 0.25), color = METAL, mat = "CorrugatedMetal", life = L })
				local folk = {}
				for i = 1, N do
					folk[i] = {
						S.part({ size = Vector3.new(1.3, 2.4, 0.9), color = PEOPLE[i], life = L }),
						S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = PEOPLE[i]:Lerp(Color3.new(1, 1, 1), 0.5), life = L }),
						S.part({ shape = "Cylinder", size = Vector3.new(0.35, 1.3, 1.3), color = PEOPLE[i]:Lerp(Color3.new(0, 0, 0), 0.3), life = L }),
					}
				end
				-- y: salita del portale; sy: altezza della saracinesca; flip: giro del cartello
				-- q: quanto si e' stretta la fila; lean: inchino in avanti; turn: si girano per andarsene
				local st = { y = -9, sy = 7.8, flip = 0, q = 0, lean = 0, turn = 0, out = 0 }
				S.loop(function(dt, t)
					if not lintel.Parent then
						return false
					end
					local base = look * CFrame.new(0, st.y, 0)
					posts[1].CFrame = base * CFrame.new(-2.8, 4, 0)
					posts[2].CFrame = base * CFrame.new(2.8, 4, 0)
					lintel.CFrame = base * CFrame.new(0, 8.3, 0)
					sign.CFrame = base * CFrame.new(0, 9.5, -0.2) * CFrame.Angles(st.flip, 0, 0)
					shutter.CFrame = base * CFrame.new(0, st.sy + 3.7, 0.1)
					for i = 1, N do
						local f = folk[i]
						local gap = 2.3 - st.q * 0.5
						local z = -(1.8 + gap * i) - st.out * i * 1.5
						local hop = math.abs(math.sin(t * 9 + i)) * 0.25 * st.lean
						local cf = look * CFrame.new(((i % 2) * 2 - 1) * 0.15, hop, z) * CFrame.Angles(0, st.turn, 0) * CFrame.Angles(-0.3 * st.lean, 0, 0)
						f[1].CFrame = cf * CFrame.new(0, 1.2, 0)
						f[2].CFrame = cf * CFrame.new(0, 2.95, 0)
						f[3].CFrame = cf * CFrame.new(0, 3.55, 0) * CFrame.Angles(0, 0, math.pi / 2)
					end
					return true
				end, L)
				S.anim(0.4, function(a)
					st.y = -9 * (1 - S.ease.back(a))
				end)
				S.say(sign, "APERTO", OPEN, 0.8)
				S.show("props", P - d * 6 + UP, { mode = "ball", c = PEOPLE[1], n = 5, size = 0.4 })
				S.warn(P, 3, 1.75, c)
				local function step(t)
					G.after(t, function()
						S.say(folk[1][2], "AVANTI UN PASSO...", PEOPLE[1], 0.5)
						S.anim(0.25, function(a)
							st.q = st.q + 0.04
							st.lean = math.sin(a * math.pi)
						end)
					end, "coda_al_museo")
				end
				step(0.5)
				step(0.95)
				S.seq({
					{ 1.3, function()
						S.anim(0.25, function(a)
							st.flip = a * math.pi * 2
						end)
						sign.Color = SHUT
						S.show("label", P + UP * 11, { tx = "CHIUSO!", c = SHUT, size = 1.2 })
					end },
					{ 1.75, function()
						S.anim(0.18, function(a)
							st.sy = 7.8 * (1 - a * a)
						end)
					end },
					{ 1.92, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "SBRANG!", c = c, size = 1.4 })
						S.fx("thud", { pos = P, r = 3 })
						S.shake(P, 0.6)
						S.hit(u, P, 3, 10 * k, { knock = 6, stun = 0.8, fx = item.fx, bag = rec })
					end },
					{ 2.3, function()
						for i = 1, N do
							S.say(folk[i][2], "UFFAAA!", PEOPLE[i], 0.6)
						end
						S.anim(0.3, function(a)
							st.turn = math.pi * a
						end)
					end },
					{ 2.65, function()
						S.anim(0.8, function(a)
							st.out = a
							st.lean = 0.6
						end)
					end },
					{ 3.2, function()
						for _, p in ipairs({ posts[1], posts[2], lintel, sign, shutter }) do
							S.fade(p, 0.4)
						end
						for i = 1, N do
							for j = 1, 3 do
								S.fade(folk[i][j], 0.4)
							end
						end
					end },
				})
			end, "coda_al_museo")
		end,
	}
end
