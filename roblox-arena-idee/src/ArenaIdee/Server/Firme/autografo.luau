-- AUTOGRAFO (stella K, throw): la foto firmata vola come sempre. In piu' "FIRMA QUI!": una penna d'oro
-- gigante scende accanto al nemico e gli scarabocchia attorno, per terra, una FIRMA enorme tutta riccioli.
-- Poi "ASCIUGHIAMO!": dal cielo cala il TAMPONE ASCIUGAINCHIOSTRO, un dondolo tondo col pomello, proprio
-- sulla firma fresca (il cerchio e' l'avviso), e dondola avanti e indietro sopra il nemico: "DONDOLA!",
-- "ASCIUGATO!". Si rialza e sotto c'e' la firma stampata al contrario, "AMRIF!", e lui diventa tuo fan.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local INK = Color3.fromRGB(25, 25, 35)
	local GOLD = Color3.fromRGB(245, 200, 70)
	local PINK = Color3.fromRGB(255, 110, 170)
	local N = 16

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cI = item.colors[2] or INK
			local c = G.fxColor(item.fx, PINK)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				-- i punti della firma: riccioli lungo una riga che passa sotto il nemico
				local pts = {}
				for i = 0, N do
					local a = i / N
					local th = a * 3.5 * 2 * math.pi
					pts[i] = P + side * (-6 + 12 * a - 1.6 * math.sin(th)) + d * (2 * math.cos(th) - 0.4) + UP * 0.25
				end
				local pen = S.part({ shape = "Cylinder", size = Vector3.new(4, 0.6, 0.6), color = GOLD, mat = "Metal", life = 3.4 })
				local nib = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = cI, life = 3.4 })
				local segs = {}
				local st = { tip = pts[0] + UP * 6 }
				local function place(p, a, b)
					local m = (a + b) / 2
					if (b - a).Magnitude < 0.05 then
						return
					end
					p.Size = Vector3.new(0.45, 0.2, (b - a).Magnitude + 0.3)
					p.CFrame = CFrame.lookAt(m, b)
				end
				S.loop(function(dt, t)
					if not pen.Parent then
						return false
					end
					pen.CFrame = CFrame.new(st.tip + UP * 2) * CFrame.Angles(0, 0, math.pi / 2 - 0.4)
					nib.CFrame = CFrame.new(st.tip)
					return S.alive(rec)
				end, 3.4)
				S.say(pts[0] + UP * 5, "FIRMA QUI!", GOLD, 0.8)
				-- la penna scrive un tratto alla volta
				S.anim(1.1, function(a)
					local f = a * N
					local i = math.min(N, math.floor(f) + 1)
					st.tip = pts[i - 1]:Lerp(pts[i], f - (i - 1))
					while #segs < i - 1 do
						local j = #segs + 1
						local p = S.part({ size = Vector3.new(0.45, 0.2, 1), color = cI, life = 3.2 })
						place(p, pts[j - 1], pts[j])
						segs[j] = p
					end
				end, function()
					local p = S.part({ size = Vector3.new(0.45, 0.2, 1), color = cI, life = 3.2 })
					place(p, pts[N - 1], pts[N])
					segs[N] = p
					S.show("label", pts[N] + UP * 4, { tx = "SVOLAZZO!", c = GOLD, size = 0.9 })
					S.say(pen, "INCHIOSTRO FRESCO!", GOLD, 0.5)
				end)
				-- il tampone asciugainchiostro: un dondolo tondo col manico, rotola avanti e indietro sulla firma
				local R = 2.4
				local blot = S.part({ shape = "Cylinder", size = Vector3.new(5, 2 * R, 2 * R), color = PINK, mat = "Fabric", life = 3.4 })
				local top = S.part({ size = Vector3.new(5.2, 0.8, 3.4), color = GOLD, mat = "Wood", life = 3.4 })
				local knob = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = cI, life = 3.4 })
				local bs = { th = 0, y = 40, flip = 0 }
				local function placeBlot()
					if not blot.Parent then
						return
					end
					local ctr = P + UP * (R + bs.y) + d * (-R * bs.th)
					local cf = S.face(ctr, d) * CFrame.Angles(bs.th + bs.flip, 0, 0)
					blot.CFrame = cf
					top.CFrame = cf * CFrame.new(0, R + 0.2, 0)
					knob.CFrame = cf * CFrame.new(0, R + 1.1, 0)
				end
				placeBlot()
				local function rock(a0, a1, t, dmg, opts, word)
					S.anim(t, function(a)
						bs.th = a0 + (a1 - a0) * S.ease.inOut(a)
						placeBlot()
					end, function()
						if dmg <= 0 or not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = word, c = c, size = dmg > 5 and 1.2 or 0.8 })
						opts.fx = item.fx
						opts.bag = rec
						local _, list = S.hit(u, P, 4, dmg * k, opts)
						if dmg > 5 then
							for i = 1, #(list or {}) do
								S.status(list[i].u, "charm", 1.5, 1, u)
								S.show("glyphs", list[i].u, { tx = "♥", c = PINK, n = 6 })
							end
						end
					end)
				end
				S.seq({
					{ 1.2, function()
						S.say(pen, "ASCIUGHIAMO!", GOLD, 0.6)
						S.warn(P, 4, 1.5, c)
						S.fade(pen, 0.4)
						S.fade(nib, 0.4)
					end },
					{ 1.45, function()
						S.anim(0.25, function(a)
							bs.y = 12 * (1 - a * a)
							placeBlot()
						end)
					end },
					{ 1.7, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 5, { tx = "PUF!", c = PINK, size = 0.8 })
						S.hit(u, P, 4, 3 * k, { knock = 2, stun = 0.4, fx = item.fx, bag = rec })
						S.say(top, "DONDOLA...", GOLD, 0.8)
						rock(0, 0.7, 0.3, 0, {}, "")
					end },
					{ 2.0, function()
						rock(0.7, -0.7, 0.4, 3, { knock = 3, stun = 0.4 }, "DONDOLA!")
					end },
					{ 2.4, function()
						rock(-0.7, 0.9, 0.35, 7, { knock = 16, up = 6 }, "ASCIUGATO!")
					end },
					{ 2.8, function()
						S.anim(0.35, function(a)
							bs.y = 3 * S.ease.out(a)
							bs.flip = math.pi * a
							placeBlot()
						end, function()
							S.show("label", P + UP * 7, { tx = "AMRIF!", c = cI, size = 1.1 })
							S.say(top, "...AL CONTRARIO!", GOLD, 0.6)
							S.fade(blot, 0.4)
							S.fade(top, 0.4)
							S.fade(knob, 0.4)
						end)
						for i = 1, #segs do
							if segs[i].Parent then
								S.fade(segs[i], 0.4)
							end
						end
					end },
				})
			end, "autografo")
		end,
	}
end
