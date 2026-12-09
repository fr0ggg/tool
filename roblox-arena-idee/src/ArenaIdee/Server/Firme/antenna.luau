-- ANTENNA (stella S, build): la torre che disturba il segnale e confonde resta. In piu' dietro al nemico
-- spunta una vecchia ANTENNA A BAFFI gigante che cerca il canale: "UN PO' PIU' IN LA'..." e un baffo si
-- abbatte di traverso sul nemico (la striscia e' l'avviso), "COSI'?" e giu' anche l'altro. Sopra compare
-- il televisorino: "C'E' L'IMMAGINE!". Ma un uccellino si posa su un baffo, "CIP!", lo schermo torna tutto
-- a quadretti, "NOOO!", e un'ondata di neve televisiva lascia il nemico tutto confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREY = Color3.fromRGB(150, 155, 165)
	local DARK = Color3.fromRGB(60, 50, 50)
	local BIRD = Color3.fromRGB(255, 210, 60)
	local ROD = 12

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.6
			rec.expires = G.now() + 4.6
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cR = item.colors[1] or GREY
			local cD = item.colors[2] or DARK
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 80, 70))
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = Vector3.new(0, 0, -1)
				end
				local sd = d:Cross(UP).Unit
				local B = P + d * 4
				local LIFE = 4.1
				local dome = S.part({ shape = "Ball", size = Vector3.new(3.4, 3.4, 3.4), color = cD, life = LIFE })
				local rods = {
					S.part({ shape = "Cylinder", size = Vector3.new(ROD, 0.35, 0.35), color = cR, mat = "Metal", life = LIFE }),
					S.part({ shape = "Cylinder", size = Vector3.new(ROD, 0.35, 0.35), color = cR, mat = "Metal", life = LIFE }),
				}
				local tips = {
					S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = cR, mat = "Metal", life = LIFE }),
					S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = cR, mat = "Metal", life = LIFE }),
				}
				-- dove punta ogni baffo (vettore unitario), cosi' il ciclo li disegna
				local V = { (UP * 2 + sd).Unit, (UP * 2 - sd).Unit }
				local rise = { v = 0 }
				local H = B + UP * 1.2
				local function rodTip(i)
					return H + V[i] * ROD
				end
				S.loop(function()
					if not dome.Parent then
						return false
					end
					local low = UP * (-6 * (1 - rise.v))
					dome.CFrame = CFrame.new(B + low)
					for i = 1, 2 do
						local a, b = H + low, H + low + V[i] * ROD
						rods[i].CFrame = CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.pi / 2, 0)
						tips[i].CFrame = CFrame.new(b)
					end
					return S.alive(rec)
				end, LIFE)
				S.anim(0.3, function(a)
					rise.v = S.ease.back(a)
				end)
				-- un baffo che si abbatte lungo la direzione "to" (passa sul nemico)
				local function slam(i, to, t0, txt)
					G.after(t0, function()
						local from = V[i]
						local Q = (H + to * ROD)
						S.say(P + UP * 8, txt, cR, 0.7)
						S.warn(P, 3, 0.7, c)
						S.warn(H + to * ROD * 0.75, 2.4, 0.7, c)
						S.anim(0.25, function(a)
							V[i] = from:Lerp((UP * 3 + to).Unit, a).Unit
						end)
						G.after(0.6, function()
							local up0 = V[i]
							S.anim(0.12, function(a)
								V[i] = up0:Lerp(to, a * a).Unit
							end, function()
								if not (S.alive(rec) and u.alive) then
									return
								end
								S.show("label", P + UP * 4, { tx = "SDENG!", c = cR, size = 1 })
								S.fx("thud", { pos = P, r = 3 })
								S.line(u, H, Q, 1.6, 4 * k, { knock = 6, fx = item.fx, bag = rec })
								G.after(0.2, function()
									local low = V[i]
									S.anim(0.3, function(a)
										V[i] = low:Lerp(from, S.ease.out(a)).Unit
									end)
								end, "antenna su")
							end)
						end, "antenna giu'")
					end, "antenna baffo")
				end
				local toP = (P - H)
				toP = Vector3.new(toP.X, 0, toP.Z).Unit
				slam(1, (toP + sd * 0.25 - UP * 0.1).Unit, 0.3, "UN PO' PIU' IN LA'...")
				slam(2, (toP - sd * 0.25 - UP * 0.1).Unit, 1.2, "COSI'?")
				local tv, scr, bird
				S.seq({
					{ 2.3, function()
						tv = S.part({ size = Vector3.new(4, 3, 2), color = cD, life = 1.8, cf = CFrame.lookAt(B + UP * 9, B + UP * 9 - d) })
						scr = S.part({ size = Vector3.new(3.2, 2.2, 0.1), color = Color3.fromRGB(120, 220, 255), neon = true, life = 1.8, cf = tv.CFrame * CFrame.new(0, 0, -1.05) })
						S.say(tv, "C'E' L'IMMAGINE!", Color3.fromRGB(120, 220, 255), 0.7)
					end },
					{ 2.75, function()
						local T = rodTip(1) + UP * 0.6
						bird = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = BIRD, life = 1.6, cf = CFrame.new(T + UP * 8 + sd * 6) })
						S.fly(bird, bird.Position, T, 0.3, 2)
						S.warn(P, 6, 0.75, c)
						G.after(0.3, function()
							S.say(bird, "CIP!", BIRD, 0.5)
						end, "antenna cip")
					end },
					{ 3.15, function()
						if scr then
							scr.Color = Color3.fromRGB(200, 200, 200)
							S.show("glitch", scr, { c = Color3.new(1, 1, 1), c2 = cD, n = 10 })
						end
						S.say(P + UP * 9, "NOOO!", c, 0.6)
					end },
					{ 3.5, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 5, { tx = "SHHHHH!", c = Color3.fromRGB(230, 230, 230), size = 1.3 })
						S.show("ring", P + UP, { c = Color3.fromRGB(230, 230, 230), r = 6 })
						S.show("glyphs", P + UP * 2, { tx = "?!", c = Color3.new(1, 1, 1), n = 8, mode = "spin" })
						local n, list = S.hit(u, P, 6, 6 * k, { knock = 12, fx = item.fx, bag = rec })
						for i = 1, #(list or {}) do
							S.status(list[i].u, "confuse", 2, 1, u)
						end
						if bird then
							S.fly(bird, bird.Position, bird.Position + UP * 10 - sd * 8, 0.5, 1)
						end
					end },
					{ 3.8, function()
						for _, p in ipairs({ dome, rods[1], rods[2], tips[1], tips[2] }) do
							S.fade(p, 0.3)
						end
					end },
				})
			end, "antenna")
		end,
	}
end
