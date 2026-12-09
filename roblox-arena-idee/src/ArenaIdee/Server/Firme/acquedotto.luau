-- ACQUEDOTTO (stella T, build): gli archi di pietra che sparano getti d'acqua restano. In piu' tra te e il
-- nemico spuntano tre ARCHI in fila, uno dopo l'altro, "TUNF! TUNF! TUNF!", e in cima l'acqua comincia a
-- correre nel canale: "ARRIVA L'ACQUA!". In fondo, accanto al nemico, c'e' una grande RUOTA DA MULINO di
-- legno: l'acqua ci cade sopra e le pale girano sempre piu' forte (il cerchio e' l'avviso), "CIAF! CIAF!",
-- schiaffeggiandolo. Ma il canale e' troppo pieno: "TRABOCCA!", un'onda si rovescia giu' e lo porta via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STONE = Color3.fromRGB(205, 190, 160)
	local CREAM = Color3.fromRGB(235, 225, 195)
	local WATER = Color3.fromRGB(80, 170, 240)
	local WOOD = Color3.fromRGB(130, 90, 55)
	local NP = 6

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
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cS = item.colors[1] or STONE
				local cC = item.colors[2] or CREAM
				local cW = item.colors[3] or WATER
				local c = G.fxColor(item.fx, cW)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir or Vector3.new(0, 0, -1)
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 4
				local W = P - d * 2.2 + UP * 4.6
				-- archi: tre portali (due pilastri e un architrave) lungo d, il primo vicino alla ruota
				local arches, rise = {}, { 0, 0, 0 }
				for i = 1, 3 do
					arches[i] = {
						S.part({ size = Vector3.new(0.9, 7, 1.6), color = cS, mat = "Slate", life = L }),
						S.part({ size = Vector3.new(0.9, 7, 1.6), color = cS, mat = "Slate", life = L }),
						S.part({ size = Vector3.new(4.4, 1.2, 2), color = cC, mat = "Slate", life = L }),
					}
				end
				local function archAt(i)
					return P - d * (4 + 4 * i)
				end
				local C0 = archAt(3) - d * 2 + UP * 8
				local C1 = W - d * 1.4 + UP * 3.4
				local clen = (C1 - C0).Magnitude
				local channel = S.part({ size = Vector3.new(1.8, 0.6, clen), color = cC, mat = "Slate", life = L, transp = 1 })
				local water = S.part({ size = Vector3.new(1.2, 0.3, 0.2), color = cW, mat = "Glass", transp = 0.2, life = L })
				local hub = S.part({ shape = "Cylinder", size = Vector3.new(3, 1.4, 1.4), color = WOOD, mat = "Wood", life = L, transp = 1 })
				local paddles = {}
				for j = 1, NP do
					paddles[j] = S.part({ size = Vector3.new(0.3, 2.8, 2.6), color = WOOD, mat = "WoodPlanks", life = L, transp = 1 })
				end
				local st = { rot = 0, spin = 0, flow = 0, wheel = 0 }
				S.loop(function(dt)
					if not hub.Parent then
						return false
					end
					for i = 1, 3 do
						local X = archAt(i) + UP * (-7.5 * (1 - rise[i]))
						local a = arches[i]
						a[1].CFrame = CFrame.lookAt(X + side * 1.6 + UP * 3.5, X + side * 1.6 + UP * 3.5 + d)
						a[2].CFrame = CFrame.lookAt(X - side * 1.6 + UP * 3.5, X - side * 1.6 + UP * 3.5 + d)
						a[3].CFrame = CFrame.lookAt(X + UP * 7.4, X + UP * 7.4 + d)
					end
					local look = (C1 - C0).Unit
					channel.CFrame = CFrame.lookAt((C0 + C1) / 2, C1)
					local wl = math.max(0.2, clen * st.flow)
					water.Size = Vector3.new(1.2, 0.3, wl)
					local wm = C0 + look * (wl / 2) + UP * 0.35
					water.CFrame = CFrame.lookAt(wm, wm + look)
					st.rot = st.rot + dt * st.spin
					local hc = W + UP * (-9 * (1 - st.wheel))
					hub.CFrame = CFrame.lookAt(hc, hc + side) * CFrame.Angles(0, math.pi / 2, 0)
					for j = 1, NP do
						local th = st.rot + j * math.pi * 2 / NP
						local rj = UP * math.cos(th) + d * math.sin(th)
						local pc = hc + rj * 3.2
						paddles[j].CFrame = CFrame.lookAt(pc, pc + rj, side)
					end
					return S.alive(rec)
				end, L)
				for i = 3, 1, -1 do
					G.after(0.25 * (3 - i), function()
						S.anim(0.3, function(a)
							rise[i] = S.ease.back(a)
						end)
						S.fx("build", { c = cS, pos = archAt(i), r = 2.5 })
						S.say(archAt(i) + UP * 10, "TUNF!", cS, 0.4)
					end, "acquedotto arco")
				end
				S.seq({
					{ 0.55, function()
						channel.Transparency = 0
						hub.Transparency = 0
						for j = 1, NP do
							paddles[j].Transparency = 0
						end
						S.anim(0.3, function(a)
							st.wheel = S.ease.back(a)
						end)
					end },
					{ 0.85, function()
						S.say(C0 + UP * 3, "ARRIVA L'ACQUA!", cW, 0.8)
						S.warn(P, 4, 1.0, c)
						S.anim(0.6, function(a)
							st.flow = a
						end)
					end },
					{ 1.45, function()
						st.spin = 3
						S.show("props", C1, { c = cW, c2 = Color3.new(1, 1, 1), mode = "ball", n = 6, r = 2 })
					end },
					{ 1.85, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.spin = 6
						S.show("label", P + UP * 5, { tx = "CIAF!", c = cW, size = 1 })
						print("DBG ciaf", S.hit(u, P, 4, 4 * k, { knock = 8, bag = rec }), k)
						S.warn(P, 4, 0.5, c)
					end },
					{ 2.35, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.spin = 9
						S.show("label", P + UP * 6, { tx = "CIAF!", c = cW, size = 1.1 })
						print("DBG ciaf", S.hit(u, P, 4, 4 * k, { knock = 8, bag = rec }), k)
					end },
					{ 2.45, function()
						S.say(C1 + UP * 2, "TRABOCCA!", cW, 0.7)
						S.warn(P, 5, 0.65, c)
					end },
					{ 3.1, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local G0 = S.ground(W)
						local wave = S.part({ size = Vector3.new(6, 2.2, 1.6), color = cW, mat = "Glass", transp = 0.3, life = 0.8 })
						S.fly(wave, G0 + UP * 1, G0 + d * 10 + UP * 1, 0.45, 0.5)
						S.fade(wave, 0.5)
						S.fx("geyser", { c = cW, pos = G0, r = 3 })
						S.show("label", P + UP * 7, { tx = "SPLASH!", c = cW, size = 1.3 })
						print("DBG wave", S.line(u, G0, G0 + d * 10, 5, 7 * k, { knock = 28, fx = item.fx, bag = rec }), S.alive(rec))
						st.spin = 2
					end },
					{ 3.6, function()
						for i = 1, 3 do
							for j = 1, 3 do
								S.fade(arches[i][j], 0.3)
							end
						end
						S.fade(channel, 0.3)
						S.fade(water, 0.3)
						S.fade(hub, 0.3)
						for j = 1, NP do
							S.fade(paddles[j], 0.3)
						end
					end },
				})
			end, "acquedotto")
		end,
	}
end
