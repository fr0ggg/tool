-- NATURA MORTA (stella P, strike): la pioggia di frutta dipinta resta. In piu' accanto a te sale da terra un
-- quadro con la cornice d'oro: un tavolino, una mela, una pera e una brocca blu. Dalla tela si sporge un
-- PENNELLO gigante che vuole dipingere anche il nemico: lo intinge nella mela dipinta, "UN PO' DI ROSSO...",
-- e gli passa una pennellata addosso; poi nella pera, "UN PO' DI VERDE...", e un'altra (ogni pennellata ha
-- il suo cerchio e lo impiastriccia). Per finire "UN TOCCO DI LUCE!": un puntino bianco brillante che scoppia.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(225, 180, 60)
	local CANVAS = Color3.fromRGB(240, 228, 200)
	local WOOD = Color3.fromRGB(140, 90, 50)
	local PEAR = Color3.fromRGB(170, 210, 70)
	local BLUE = Color3.fromRGB(60, 120, 220)
	local LIGHT = Color3.fromRGB(255, 255, 240)
	local VERT = CFrame.Angles(0, 0, math.pi / 2)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			if not (u and u.alive and u.root) then
				return
			end
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cR = item.colors[1] or Color3.fromRGB(220, 40, 40)
			local cG = item.colors[2] or PEAR
			local c = G.fxColor(item.fx, GOLD)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 4
				local foot = S.ground(G.pos(u) + d * 4 + side * 3.5)
				local F = foot + UP * 3.6
				local B = CFrame.lookAt(F, Vector3.new(P.X, F.Y, P.Z))
				local mk = function(spec)
					spec.life = L
					return S.part(spec)
				end
				local frame = {
					{ mk({ size = Vector3.new(7.4, 0.5, 0.5), color = GOLD, mat = "Metal" }), CFrame.new(0, 3.1, 0) },
					{ mk({ size = Vector3.new(7.4, 0.5, 0.5), color = GOLD, mat = "Metal" }), CFrame.new(0, -3.1, 0) },
					{ mk({ size = Vector3.new(0.5, 6.7, 0.5), color = GOLD, mat = "Metal" }), CFrame.new(-3.45, 0, 0) },
					{ mk({ size = Vector3.new(0.5, 6.7, 0.5), color = GOLD, mat = "Metal" }), CFrame.new(3.45, 0, 0) },
					{ mk({ size = Vector3.new(6.6, 6, 0.15), color = CANVAS, mat = "Fabric" }), CFrame.new(0, 0, 0.2) },
					{ mk({ size = Vector3.new(5, 0.3, 1.2), color = WOOD, mat = "Wood" }), CFrame.new(0, -1.6, -0.6) },
					{ mk({ shape = "Cylinder", size = Vector3.new(1.6, 1.2, 1.2), color = item.colors[3] or BLUE }), CFrame.new(-1.9, -0.65, -0.7) * VERT },
					{ mk({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = cR }), CFrame.new(-0.3, -0.9, -0.7) },
					{ mk({ shape = "Ball", size = Vector3.new(1, 1.3, 1), color = cG }), CFrame.new(1.6, -0.85, -0.7) },
				}
				-- il pennello: manico, ghiera e punta; st.tip = dove sta la punta, st.paint = colore della punta
				local handle = mk({ size = Vector3.new(0.35, 0.35, 4), color = WOOD, mat = "Wood" })
				local ferrule = mk({ size = Vector3.new(0.5, 0.5, 0.7), color = Color3.fromRGB(200, 200, 210), mat = "Metal" })
				local tip = mk({ shape = "Ball", size = Vector3.new(0.75, 0.75, 1.1), color = Color3.fromRGB(120, 85, 50) })
				local st = { rise = -7, tip = F - d * 0.5, wag = 0 }
				S.loop(function(dt, t)
					if not tip.Parent then
						return false
					end
					local base = B + UP * st.rise
					for i = 1, #frame do
						frame[i][1].CFrame = base * frame[i][2]
					end
					local hv = (UP * 0.8 - d * 0.6 + side * (0.3 * math.sin(t * 9) * st.wag)).Unit
					tip.CFrame = CFrame.lookAt(st.tip, st.tip + hv)
					ferrule.CFrame = CFrame.lookAt(st.tip + hv * 0.75, st.tip + hv * 2)
					handle.CFrame = CFrame.lookAt(st.tip + hv * 3, st.tip + hv * 5)
					return S.alive(rec)
				end, L)
				S.anim(0.35, function(a)
					st.rise = -7 + 7 * S.ease.back(a)
				end)
				local function move(to, t)
					local from = st.tip
					S.anim(t, function(a)
						st.tip = from:Lerp(to, S.ease.inOut(a)) + UP * (1.2 * math.sin(a * math.pi))
					end)
				end
				-- una pennellata: la punta attraversa il nemico e lascia una striscia di colore
				local function stroke(a0, b0, col, word, dmg, opts)
					local strip = mk({ size = Vector3.new(0.2, 0.9, 0.15), color = col, mat = "SmoothPlastic" })
					st.wag = 1
					S.anim(0.3, function(a)
						st.tip = a0:Lerp(b0, a)
						local mid = a0:Lerp(st.tip, 0.5)
						local len = math.max(0.2, (st.tip - a0).Magnitude)
						strip.Size = Vector3.new(len, 0.9, 0.15)
						strip.CFrame = CFrame.fromMatrix(mid, Vector3.new(b0.X - a0.X, 0, b0.Z - a0.Z).Unit, UP)
					end, function()
						st.wag = 0
						S.fade(strip, 0.9)
						if S.alive(rec) and u.alive then
							S.show("label", P + UP * 5, { tx = word, c = col, size = 0.9 })
							S.show("props", P + UP * 2.5, { mode = "ball", c = col, n = 6, size = 0.35 })
							S.hit(u, P, 3.2, dmg, opts)
						end
					end)
				end
				local apple = frame[8][1]
				local pear = frame[9][1]
				S.seq({
					{ 0.45, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						-- intinge nella mela dipinta
						move(apple.Position - d * 0.4, 0.25)
						S.say(F + UP * 4, "UN PO' DI ROSSO...", cR, 0.7)
						S.warn(P, 3.2, 0.9, c)
					end },
					{ 0.7, function()
						tip.Color = cR
						move(P - side * 3.2 + UP * 2.8, 0.3)
					end },
					{ 1.05, function()
						stroke(P - side * 3.2 + UP * 2.8, P + side * 3.2 + UP * 2.4, cR, "ROSSO!", 4 * k, { knock = 4, slow = 1, fx = item.fx, bag = rec })
					end },
					{ 1.4, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						move(pear.Position - d * 0.4, 0.3)
						S.say(F + UP * 4, "UN PO' DI VERDE...", cG, 0.7)
						S.warn(P, 3.2, 1, c)
					end },
					{ 1.75, function()
						tip.Color = cG
						move(P + side * 3.2 + UP * 1.8, 0.3)
					end },
					{ 2.1, function()
						stroke(P + side * 3.2 + UP * 1.8, P - side * 3.2 + UP * 2.2, cG, "VERDE!", 4 * k, { knock = 4, slow = 1.5, fx = item.fx, bag = rec })
					end },
					{ 2.45, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						tip.Color = LIGHT
						tip.Material = Enum.Material.Neon
						move(P - d * 1.6 + UP * 3, 0.3)
						S.say(F + UP * 4, "E ADESSO...", LIGHT, 0.5)
						S.warn(P, 3.6, 0.8, c)
					end },
					{ 3.25, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local from = st.tip
						S.anim(0.1, function(a)
							st.tip = from:Lerp(P + UP * 2.6, a)
						end)
						local star = mk({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = LIGHT, neon = true })
						S.anim(0.3, function(a)
							local r = 0.4 + 3.6 * S.ease.out(a)
							star.Size = Vector3.new(r, r, r)
							star.CFrame = CFrame.new(P + UP * 2.6)
						end, function()
							S.fade(star, 0.2)
						end)
						S.show("label", P + UP * 7, { tx = "UN TOCCO DI LUCE!", c = GOLD, size = 1.3 })
						S.show("sparkle", P + UP * 2.6, { c = LIGHT, n = 10 })
						S.flash(P + UP * 2.6, LIGHT, 6)
						S.hit(u, P, 3.6, 9 * k, { knock = 24, up = 10, stun = 0.3, fx = item.fx, bag = rec })
					end },
					{ 3.65, function()
						for i = 1, #frame do
							S.fade(frame[i][1], 0.3)
						end
						S.fade(handle, 0.3)
						S.fade(ferrule, 0.3)
						S.fade(tip, 0.3)
					end },
				})
			end, "natura_morta")
		end,
	}
end
