-- CAMION DEI TRASLOCHI (stella M, strike): la pioggia di scatoloni, lampade e divani resta. In piu' dietro
-- al nemico parcheggia il camion del trasloco e alza la sua SCALA MONTAMOBILI verso il cielo. Giu' per la
-- scala scende di corsa la piattaforma con sopra una POLTRONA: "SCENDE LA POLTRONA!". In fondo la piattaforma
-- frena di colpo, "STOP!", ma la poltrona no: vola via e atterra sul nemico, "TONF! ACCOMODATI!" (il cerchio
-- e' l'avviso). Poi le molle cedono, la poltrona salta e ricade: "...ERA DELLA NONNA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CARD = Color3.fromRGB(200, 160, 110)
	local METAL = Color3.fromRGB(190, 195, 200)
	local VELVET = Color3.fromRGB(150, 50, 70)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cB = item.colors[1] or CARD
			local cV = item.colors[2] or VELVET
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 180, 60))
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir or Vector3.new(0, 0, -1)
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local T = 3.8
				-- il camion e' oltre il nemico, col muso di lato; la scala sale all'indietro
				local K = S.ground(P + d * 11)
				local bot = K + UP * 5.2
				local top = bot + d * 6 + UP * 11
				local axis = (top - bot).Unit
				local truck = S.part({ size = Vector3.new(5, 5, 8), color = cB, cf = S.face(K + UP * 2.5, side), life = T })
				local cab = S.part({ size = Vector3.new(4.6, 3.4, 2.6), color = Color3.fromRGB(240, 240, 235), cf = S.face(K + UP * 1.7 + side * 5.2, side), life = T })
				local rails, rungs = {}, {}
				for i = 1, 2 do
					rails[i] = S.part({ size = Vector3.new(0.3, 0.3, 1), color = METAL, mat = "Metal", life = T })
				end
				for i = 1, 4 do
					rungs[i] = S.part({ size = Vector3.new(2.2, 0.2, 0.2), color = METAL, mat = "Metal", life = T })
				end
				local plat = S.part({ size = Vector3.new(2.6, 0.3, 2.6), color = Color3.fromRGB(90, 90, 95), mat = "DiamondPlate", life = T })
				local chair = {
					{ S.part({ size = Vector3.new(2.6, 1, 2.4), color = cV, mat = "Fabric", life = T }), CFrame.new(0, 0.5, 0) },
					{ S.part({ size = Vector3.new(2.6, 2.2, 0.6), color = cV, mat = "Fabric", life = T }), CFrame.new(0, 1.6, 0.9) },
					{ S.part({ size = Vector3.new(0.5, 1.4, 2.4), color = cV, mat = "Fabric", life = T }), CFrame.new(-1.3, 1, 0) },
					{ S.part({ size = Vector3.new(0.5, 1.4, 2.4), color = cV, mat = "Fabric", life = T }), CFrame.new(1.3, 1, 0) },
				}
				local st = { ext = 0, slide = 1, chair = nil, spin = 0, held = true }
				S.loop(function(dt, t)
					if not (truck.Parent and S.alive(rec)) then
						return false
					end
					local len = 13 * st.ext
					local tip = bot + axis * len
					for i = 1, 2 do
						local s = (i == 1) and 1.1 or -1.1
						rails[i].Size = Vector3.new(0.3, 0.3, math.max(len, 0.2))
						rails[i].CFrame = CFrame.lookAt((bot + tip) / 2 + side * s, tip + side * s)
					end
					for i = 1, 4 do
						rungs[i].CFrame = CFrame.lookAt(bot + axis * (len * i / 5), bot + axis * (len * i / 5) + axis)
					end
					local pp = bot + axis * (len * st.slide) + UP * 0.3
					plat.CFrame = S.face(pp, -d)
					local ccf = st.held and S.face(pp + UP * 0.15, -d) or st.chair
					if ccf then
						ccf = ccf * CFrame.Angles(st.spin, 0, 0)
						for i = 1, #chair do
							chair[i][1].CFrame = ccf * chair[i][2]
						end
					end
					return true
				end, T)
				S.say(truck, "TRASLOCO IN CORSO!", cB, 0.8)
				S.anim(0.35, function(a)
					st.ext = S.ease.out(a)
				end)
				S.warn(P, 4, 1.45, c)
				S.seq({
					{ 0.35, function()
						S.say(plat, "SCENDE LA POLTRONA!", cV, 0.7)
						S.anim(0.6, function(a)
							st.slide = 1 - a * a
						end)
					end },
					{ 0.95, function()
						if not S.alive(rec) then
							return
						end
						S.show("label", bot + UP * 3, { tx = "STOP!", c = METAL, size = 1 })
						st.held = false
						local A = bot + UP * 0.45
						S.anim(0.5, function(a)
							local p = A:Lerp(P, a) + UP * (5 * 4 * a * (1 - a))
							st.chair = S.face(p, -d)
							st.spin = a * math.pi * 2
						end)
					end },
					{ 1.45, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.spin = 0
						st.chair = S.face(P, -d)
						S.show("label", P + UP * 6, { tx = "TONF! ACCOMODATI!", c = cV, size = 1.1 })
						S.fx("thud", { pos = P, r = 4 })
						S.shake(P, 0.6)
						S.hit(u, P, 4, 8 * k, { knock = 4, stun = 0.7, fx = item.fx, bag = rec })
						S.warn(P, 4.5, 0.75, c)
					end },
					{ 1.8, function()
						S.say(P + UP * 4, "BOING?", METAL, 0.4)
						S.anim(0.4, function(a)
							st.chair = S.face(P + UP * (6 * 4 * a * (1 - a)), -d)
							st.spin = a * math.pi * 2
						end)
					end },
					{ 2.2, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.spin = 0
						S.show("label", P + UP * 6, { tx = "...ERA DELLA NONNA!", c = cB, size = 1 })
						S.show("props", P + UP * 1.5, { mode = "cyl", c = METAL, n = 6, size = 0.4 })
						S.show("props", P + UP * 1.5, { mode = "cube", c = cV, n = 6, size = 0.6 })
						S.hit(u, P, 4.5, 6 * k, { knock = 12, up = 14, fx = item.fx, bag = rec })
						for i = 1, #chair do
							S.fade(chair[i][1], 0.3)
						end
					end },
					{ 2.6, function()
						S.anim(0.5, function(a)
							st.ext = 1 - a
						end, function()
							S.fade(truck, 0.3)
							S.fade(cab, 0.3)
							S.fade(plat, 0.3)
							for i = 1, 2 do
								S.fade(rails[i], 0.3)
							end
							for i = 1, 4 do
								S.fade(rungs[i], 0.3)
							end
						end)
					end },
				})
			end, "camion traslochi")
		end,
	}
end
