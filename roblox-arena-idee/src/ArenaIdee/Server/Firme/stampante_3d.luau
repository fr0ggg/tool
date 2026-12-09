-- STAMPANTE 3D (stella L, build): il fortino stampato in pochi secondi resta. In piu' l'ugello della
-- stampante si stacca e sfreccia a zig zag sul pavimento fino al nemico, "STAMPA IN CORSO...", lasciando
-- due file di pilastrini di plastica bianchi e arancioni alti un dito. Poi "ONDA DI STAMPA!": i pilastrini
-- si alzano e si riabbassano uno dopo l'altro come l'ola dello stadio, l'onda corre fino al nemico (il
-- cerchio avvisa) e lo spinge via. "STAMPA COMPLETATA!"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(240, 240, 240)
	local ORANGE = Color3.fromRGB(255, 130, 30)
	local N = 9

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cW = item.colors[1] or WHITE
			local cO = item.colors[2] or ORANGE
			local c = G.fxColor(item.fx, cO)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local f = G.flatDir(G.pos(u), P)
				if f.Magnitude < 0.1 then
					f = Vector3.new(0, 0, -1)
				end
				local side = Vector3.new(-f.Z, 0, f.X)
				local A = S.ground(G.pos(u) + f * 3)
				local len = math.max(4, (P - A).Magnitude)
				local L = 3.2
				local R = 3.4
				local nozzle = S.part({ size = Vector3.new(0.9, 1.1, 0.9), color = cO, mat = "Metal", life = L })
				local hot = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = Color3.fromRGB(255, 90, 40), neon = true, life = L })
				-- pilastrini: due file lungo la strada; row = posizione 0..1, h = altezza attuale
				local pins = {}
				local st = { print = 0, wave = -1, np = A + UP * 2 }
				S.loop(function(dt, t)
					if not nozzle.Parent then
						return false
					end
					nozzle.CFrame = CFrame.new(st.np)
					hot.CFrame = CFrame.new(st.np - UP * 0.65)
					for i = 1, #pins do
						local pn = pins[i]
						if pn.p.Parent then
							local h = 0.4
							local dw = math.abs(pn.row - st.wave)
							if dw < 0.18 then
								h = 0.4 + 4.2 * (1 - dw / 0.18)
							end
							pn.p.Size = Vector3.new(0.8, h, 0.8)
							pn.p.CFrame = CFrame.new(pn.at + UP * (h / 2))
						end
					end
					return S.alive(rec)
				end, L)
				S.say(A + UP * 4, "STAMPA IN CORSO...", cO, 0.9)
				-- l'ugello corre a zig zag e lascia i pilastrini
				S.anim(0.7, function(a)
					local zig = math.sin(a * math.pi * N) * 1.2
					st.np = A + f * (len + 1.5) * a + side * zig + UP * 1.2
				end)
				for i = 1, N do
					G.after(0.7 * (i - 0.5) / N, function()
						if not S.alive(rec) then
							return
						end
						local row = (i - 0.5) / N
						for s = -1, 1, 2 do
							local at = A + f * (len + 1.5) * row + side * (s * 1.2)
							pins[#pins + 1] = { row = row, at = at, p = S.part({ size = Vector3.new(0.8, 0.4, 0.8), color = (i % 2 == 0) and cO or cW, life = L - 0.1, cf = CFrame.new(at + UP * 0.2) }) }
						end
					end, "stampante_3d pilastro")
				end
				S.warn(P, R, 1.25, c)
				S.seq({
					{ 0.8, function()
						S.show("label", A + f * (len / 2) + UP * 6, { tx = "ONDA DI STAMPA!", c = cO, size = 1.2 })
						S.fade(hot, 0.3)
						local p0 = st.np
						S.anim(0.4, function(a)
							st.np = p0:Lerp(A + UP * 3, a) + UP * (2 * math.sin(a * math.pi))
						end)
					end },
					{ 0.85, function()
						if S.alive(rec) and u.alive then
							S.hit(u, P, R, 0, { knock = 0, slow = 1, bag = rec })
						end
						-- l'ola corre dal tuo lato fino al nemico
						S.anim(1, function(a)
							st.wave = -0.1 + 1.2 * a
						end)
					end },
					{ 1.25, function()
						S.say(nozzle, "OLA!", cW, 0.4)
					end },
					{ 1.65, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("props", P + UP * 2, { mode = "cube", c = cW, c2 = cO, n = 8, size = 0.5 })
						S.fx("poof", { c = cW, pos = P + UP, r = R })
						S.hit(u, P, R, 13 * k, { knock = 30, up = 10, stun = 0.4, fx = item.fx, bag = rec })
					end },
					{ 2.3, function()
						S.show("label", P + UP * 5, { tx = "STAMPA COMPLETATA!", c = cO, size = 1 })
						for i = 1, #pins do
							S.fade(pins[i].p, 0.4)
						end
						S.fade(nozzle, 0.3)
					end },
				})
			end, "stampante_3d")
		end,
	}
end
