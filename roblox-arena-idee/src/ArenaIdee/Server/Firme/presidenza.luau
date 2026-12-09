-- PRESIDENZA (stella P, trap): le trappole che spediscono lontano restano. In piu' dietro al nemico spunta
-- da terra la porta di legno scuro con la targhetta d'oro "PRESIDENZA". "TOC TOC!"... da dentro una voce:
-- "AVANTI!", e la porta si spalanca verso di lui con un bel "SBAM!" (il cerchio e' l'avviso). Dall'ufficio
-- esce un vortice di CIRCOLARI che gli girano attorno e lo rallentano, "CIRCOLARE N. 1, 2, 3...". Poi la
-- porta si richiude, ci resta appeso il cartello "TORNO SUBITO" e sprofonda nel pavimento.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(95, 60, 35)
	local GOLD = Color3.fromRGB(230, 185, 60)
	local SHEET = Color3.fromRGB(250, 250, 245)
	local W, H = 3.4, 6.5

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cW = item.colors[1] or WOOD
			local cG = item.colors[2] or GOLD
			local c = G.fxColor(item.fx, cG)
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
				local D = P + d * 2
				local hinge = D + side * (W / 2)
				local L = 3.9
				local postL = S.part({ size = Vector3.new(0.4, H + 0.4, 0.5), color = cW, mat = "Wood", life = L })
				local postR = S.part({ size = Vector3.new(0.4, H + 0.4, 0.5), color = cW, mat = "Wood", life = L })
				local top = S.part({ size = Vector3.new(W + 0.8, 0.4, 0.5), color = cW, mat = "Wood", life = L })
				local leaf = S.part({ size = Vector3.new(W, H, 0.3), color = cW, mat = "Wood", life = L })
				local plate = S.part({ size = Vector3.new(1.8, 0.5, 0.1), color = cG, mat = "Metal", life = L })
				local knob = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = cG, mat = "Metal", life = L })
				local sheets = {}
				for i = 1, 4 do
					sheets[i] = S.part({ size = Vector3.new(1.2, 0.08, 1.6), color = SHEET, transp = 1, life = L })
				end
				local st = { y = -H - 0.5, ang = 0, swirl = false }
				S.loop(function(dt, t)
					if not leaf.Parent then
						return false
					end
					local lift = UP * st.y
					postL.CFrame = S.face(D - side * (W / 2 + 0.2) + UP * (H / 2 + 0.2) + lift, -d)
					postR.CFrame = S.face(D + side * (W / 2 + 0.2) + UP * (H / 2 + 0.2) + lift, -d)
					top.CFrame = S.face(D + UP * (H + 0.4) + lift, -d)
					local ev = -side * math.cos(st.ang) - d * math.sin(st.ang)
					local ctr = hinge + ev * (W / 2) + UP * (H / 2) + lift
					local cf = CFrame.fromMatrix(ctr, ev, UP)
					leaf.CFrame = cf
					plate.CFrame = cf * CFrame.new(0, 1.8, -0.2)
					knob.CFrame = cf * CFrame.new(W / 2 - 0.4, -0.3, -0.3)
					if st.swirl then
						for i = 1, 4 do
							local an = t * 7 + i * math.pi / 2
							sheets[i].CFrame = CFrame.new(P + Vector3.new(math.cos(an) * 2.6, 1.5 + i * 0.6 + math.sin(t * 5 + i) * 0.4, math.sin(an) * 2.6)) * CFrame.Angles(t * 3 + i, an, 0.4)
						end
					end
					return true
				end, L)
				-- la porta esce dal pavimento
				S.anim(0.3, function(a)
					st.y = (-H - 0.5) * (1 - S.ease.out(a))
				end, function()
					S.show("label", D + UP * (H + 1.5), { tx = "PRESIDENZA", c = cG, size = 0.8 })
				end)
				S.warn(P, 3, 0.85, c)
				S.seq({
					{ 0.35, function()
						S.show("label", D + UP * 4 - d * 0.5, { tx = "TOC TOC!", c = cG, size = 0.8 })
					end },
					{ 0.65, function()
						S.say(D + UP * (H + 0.5), "AVANTI!", cG, 0.5)
					end },
					{ 0.85, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.15, function(a)
							st.ang = math.rad(105) * a
						end)
						S.show("label", P + UP * 5, { tx = "SBAM!", c = cG, size = 1.2 })
						S.hit(u, P, 3, 7 * k, { knock = 32, up = 10, fx = item.fx, bag = rec })
					end },
					{ 1.05, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.swirl = true
						for i = 1, 4 do
							sheets[i].Transparency = 0
						end
						S.warn(P, 3.4, 0.6, c)
						S.say(P + UP * 5, "CIRCOLARE N. 1!", SHEET, 0.5)
					end },
					{ 1.65, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "N. 2! N. 3! N. 4!", c = SHEET, size = 0.9 })
						S.hit(u, P, 3.4, 4 * k, { knock = 6, slow = 2, fx = item.fx, bag = rec })
					end },
					{ 2.3, function()
						st.swirl = false
						for i = 1, 4 do
							S.fade(sheets[i], 0.3)
						end
						S.anim(0.2, function(a)
							st.ang = math.rad(105) * (1 - a)
						end)
						S.show("label", D + UP * 3 - d * 0.5, { tx = "TORNO SUBITO", c = cG, size = 0.8 })
					end },
					{ 2.9, function()
						S.anim(0.4, function(a)
							st.y = (-H - 0.5) * a
						end)
					end },
				})
			end, "presidenza")
		end,
	}
end
