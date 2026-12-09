-- RETE ANTIUCCELLI (stella Q, trap): le reti che impigliano restano. In piu' sopra il nemico si tende una
-- rete verde fra quattro paletti, e i merli ci atterrano sopra uno alla volta, "CIP!", "CIP!", "CIP!": a
-- ogni merlo la rete si abbassa un po' (il cerchio e' l'avviso). Arriva per ultimo un passerotto minuscolo,
-- "E IO?", si posa... ed e' il peso di troppo: la rete sprofonda di colpo sul nemico, "PLAFF!", e lo
-- incolla a terra. I merli se ne vanno saltellando e la rete risale piano piano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(70, 150, 70)
	local WOOD = Color3.fromRGB(150, 110, 70)
	local BLACK = Color3.fromRGB(35, 35, 40)
	local BEAK = Color3.fromRGB(255, 170, 40)
	local BROWN = Color3.fromRGB(150, 105, 70)

	local function bar(p, a, b)
		local len = (b - a).Magnitude
		if len > 0.05 then
			p.Size = Vector3.new(0.35, 0.35, len)
			p.CFrame = CFrame.lookAt((a + b) / 2, b)
		end
	end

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
			local k = S.mul(item)
			local cN = item.colors[1] or GREEN
			local c = G.fxColor(item.fx, cN)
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
				local W = 7
				local H = 6.5
				local poles, strips = {}, {}
				for i = 1, 4 do
					poles[i] = S.part({ size = Vector3.new(0.35, 0.35, 1), color = WOOD, mat = "Wood", life = L })
				end
				local net = S.part({ size = Vector3.new(W, 0.12, W), color = cN, mat = "Fabric", transp = 0.55, life = L })
				for i = 1, 4 do
					strips[i] = S.part({ size = Vector3.new(0.12, 0.12, W), color = cN, life = L })
				end
				-- quattro uccelli: tre merli e il passerotto (l'ultimo, piccolo)
				local spots = { side * 1.6 + d * 1.2, -side * 1.6 + d * 0.8, side * 0.2 - d * 1.6, Vector3.new(0, 0, 0) }
				local birds = {}
				for i = 1, 4 do
					local s = (i == 4) and 0.55 or 1
					local col = (i == 4) and BROWN or BLACK
					birds[i] = {
						body = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.1, 1.6) * s, color = col, life = L }),
						head = S.part({ shape = "Ball", size = Vector3.new(0.85, 0.85, 0.85) * s, color = col, life = L }),
						beak = S.part({ size = Vector3.new(0.25, 0.25, 0.6) * s, color = BEAK, life = L }),
						s = s,
						pos = P + UP * 24 - d * 16 + side * (i - 2.5) * 6,
						on = false,
					}
				end
				local st = { pole = 0, sag = 0 }
				S.loop(function(dt, t)
					if not net.Parent then
						return false
					end
					local ph = H * st.pole
					for i = 1, 4 do
						local sx = (i == 1 or i == 4) and 1 or -1
						local sz = (i <= 2) and 1 or -1
						local base = P + side * sx * W / 2 + d * sz * W / 2
						bar(poles[i], base, base + UP * math.max(0.4, ph))
					end
					local C = P + UP * math.max(0.3, ph - st.sag)
					net.CFrame = CFrame.lookAt(C, C + d)
					for i = 1, 4 do
						local o = ((i - 1) % 2 - 0.5) * W / 2
						local cf = (i <= 2) and CFrame.lookAt(C + side * o, C + side * o + d) or CFrame.lookAt(C + d * o, C + d * o + side)
						strips[i].CFrame = cf * CFrame.new(0, 0.08, 0)
					end
					for i = 1, 4 do
						local b = birds[i]
						local bp = b.on and (C + spots[i] + UP * 0.6 * b.s) or b.pos
						local cf = CFrame.lookAt(bp, bp + d)
						b.body.CFrame = cf
						b.head.CFrame = cf * CFrame.new(0, 0.45 * b.s, -0.75 * b.s)
						b.beak.CFrame = cf * CFrame.new(0, 0.4 * b.s, -1.3 * b.s)
					end
					return true
				end, L)
				S.anim(0.3, function(a)
					st.pole = S.ease.back(a)
				end)
				local function land(i, txt)
					local b = birds[i]
					local from = b.pos
					local to = P + UP * (H - st.sag) + spots[i]
					S.anim(0.3, function(a)
						b.pos = from:Lerp(to, S.ease.out(a)) + UP * math.sin(a * math.pi) * 2
					end, function()
						b.on = true
						S.say(b.body, txt, BEAK, 0.45)
						local s0 = st.sag
						S.anim(0.15, function(a)
							st.sag = s0 + 0.9 * S.ease.back(a)
						end)
					end)
				end
				S.warn(P, 3.6, 1.65, c)
				S.seq({
					{ 0.15, function()
						land(1, "CIP!")
					end },
					{ 0.45, function()
						land(2, "CIP!")
					end },
					{ 0.75, function()
						land(3, "CIP!")
					end },
					{ 1.1, function()
						land(4, "E IO?")
					end },
					{ 1.65, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						-- il peso di troppo: la rete va giu' fino a terra
						local s0 = st.sag
						S.anim(0.12, function(a)
							st.sag = s0 + (H - 0.5 - s0) * a
						end)
						S.show("label", P + UP * 5, { tx = "PLAFF!", c = cN, size = 1.3 })
						S.shake(P, 0.4)
						S.fx("thud", { pos = P, r = 3.5 })
						local _, list = S.hit(u, P, 3.6, 10 * k, { knock = 2, stun = 0.5, fx = item.fx, bag = rec })
						for i = 1, #(list or {}) do
							S.status(list[i].u, "glue", 1)
						end
					end },
					{ 2.3, function()
						-- i merli se ne vanno uno alla volta e la rete risale piano
						for i = 1, 4 do
							G.after(i * 0.12, function()
								local b = birds[i]
								b.pos = b.body.Position
								b.on = false
								local from = b.pos
								S.anim(0.7, function(a)
									b.pos = from + UP * a * 14 + side * (i - 2.5) * a * 6 - d * a * 8
								end)
							end, "rete merli")
						end
						S.say(P + UP * 4, "CIP CIP!", BEAK, 0.6)
						local s0 = st.sag
						S.anim(0.8, function(a)
							st.sag = s0 * (1 - a)
						end)
					end },
					{ 3.3, function()
						for i = 1, 4 do
							S.fade(poles[i], 0.4)
							S.fade(strips[i], 0.4)
							S.fade(birds[i].body, 0.3)
							S.fade(birds[i].head, 0.3)
							S.fade(birds[i].beak, 0.3)
						end
						S.fade(net, 0.4)
					end },
				})
			end, "rete_antiuccelli")
		end,
	}
end
