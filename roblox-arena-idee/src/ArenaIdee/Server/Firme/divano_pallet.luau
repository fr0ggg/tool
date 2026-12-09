-- DIVANO DI PALLET (stella S, build): la rampa fai-da-te di bancali resta. In piu' dietro al nemico arriva
-- rotolando sulle sue ruotine un DIVANO DI BANCALI coi cuscini azzurri: "SI ACCOMODI!" (il cerchio avvisa).
-- Gli prende le ginocchia da dietro e lui si ritrova seduto: "AH, CHE COMODO...". Poi la leva di lato si
-- tira da sola: "RECLINABILE!", lo schienale scatta all'indietro, il cuscino fa da trampolino e il nemico
-- vola via a gambe all'aria. Il divano se ne va rotolando: "FATTO IN CASA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(215, 175, 120)
	local DARK = Color3.fromRGB(120, 85, 50)
	local CUSHION = Color3.fromRGB(120, 180, 225)
	local BLACK = Color3.fromRGB(35, 35, 40)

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
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cW = item.colors[1] or WOOD
			local cC = item.colors[2] or CUSHION
			local c = G.fxColor(item.fx, cC)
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
				local START = P + d * 10
				local STOP = P + d * 1.2
				local L = 3.6
				local layer1 = S.part({ size = Vector3.new(6, 0.35, 3.2), color = cW, mat = "WoodPlanks", life = L })
				local core1 = S.part({ size = Vector3.new(5.6, 0.4, 2.8), color = DARK, mat = "Wood", life = L })
				local layer2 = S.part({ size = Vector3.new(6, 0.35, 3.2), color = cW, mat = "WoodPlanks", life = L })
				local core2 = S.part({ size = Vector3.new(5.6, 0.4, 2.8), color = DARK, mat = "Wood", life = L })
				local back = S.part({ size = Vector3.new(6, 3, 0.45), color = cW, mat = "WoodPlanks", life = L })
				local seatC = S.part({ size = Vector3.new(5.6, 0.7, 2.7), color = cC, mat = "Fabric", life = L })
				local backC = S.part({ size = Vector3.new(5.4, 2.3, 0.6), color = cC, mat = "Fabric", life = L })
				local lever = S.part({ size = Vector3.new(0.25, 1.6, 0.25), color = BLACK, mat = "Metal", life = L })
				local knob = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = Color3.fromRGB(220, 50, 40), life = L })
				local wheels = {}
				local WP = { Vector3.new(-2.6, 0.3, -1.2), Vector3.new(2.6, 0.3, -1.2), Vector3.new(-2.6, 0.3, 1.2), Vector3.new(2.6, 0.3, 1.2) }
				for i = 1, 4 do
					wheels[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 0.6, 0.6), color = BLACK, life = L })
				end
				-- pos = dove sta il divano, roll = giro delle ruote, recl = schienale reclinato, lev = leva, pop = cuscino
				local st = { pos = START, roll = 0, recl = 0, lev = 0, pop = 0 }
				S.loop(function(dt)
					if not layer1.Parent then
						return false
					end
					local F = CFrame.lookAt(st.pos, st.pos - d)
					layer1.CFrame = F * CFrame.new(0, 0.8, 0)
					core1.CFrame = F * CFrame.new(0, 1.15, 0)
					layer2.CFrame = F * CFrame.new(0, 1.5, 0)
					core2.CFrame = F * CFrame.new(0, 1.85, 0)
					local hinge = F * CFrame.new(0, 2.05, 1.4) * CFrame.Angles(st.recl * 1.3, 0, 0)
					back.CFrame = hinge * CFrame.new(0, 1.5, 0)
					backC.CFrame = hinge * CFrame.new(0, 1.4, -0.55)
					seatC.CFrame = F * CFrame.new(0, 2.4 + st.pop * 1.6, -0.1) * CFrame.Angles(-st.pop * 0.5, 0, 0)
					local lv = F * CFrame.new(3.2, 1.6, 0) * CFrame.Angles(st.lev * 1.1, 0, 0)
					lever.CFrame = lv * CFrame.new(0, 0.8, 0)
					knob.CFrame = lv * CFrame.new(0, 1.65, 0)
					for i = 1, 4 do
						wheels[i].CFrame = F * CFrame.new(WP[i]) * CFrame.Angles(st.roll, 0, 0)
					end
					return S.alive(rec)
				end, L)
				S.say(START + UP * 6, "SI ACCOMODI!", cC, 0.8)
				S.warn(P, 3.5, 0.85, c)
				S.anim(0.85, function(a, dt)
					st.pos = START:Lerp(STOP, S.ease.inOut(a))
					st.roll = st.roll + dt * 14
				end, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 5, { tx = "SEDUTO!", c = cW, size = 1 })
					S.hit(u, P, 3.5, 4 * k, { knock = 2, stun = 1.1, fx = item.fx, bag = rec })
					S.say(P + UP * 6, "AH, CHE COMODO...", cC, 0.7)
				end)
				S.seq({
					{ 1.35, function()
						S.say(STOP + UP * 6, "TIRA LA LEVA...", cW, 0.6)
						S.warn(P, 4.2, 0.75, c)
						S.anim(0.6, function(a)
							st.lev = a
						end)
					end },
					{ 2.1, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.12, function(a)
							st.recl = a
							st.pop = math.sin(a * math.pi / 2)
						end, function()
							S.anim(0.3, function(a)
								st.pop = 1 - a
							end)
						end)
						S.show("label", P + UP * 6, { tx = "RECLINABILE!", c = c, size = 1.3 })
						S.shake(P, 0.3)
						S.hit(u, P - d * 2, 5, 11 * k, { knock = 22, up = 30, fx = item.fx, bag = rec })
					end },
					{ 2.6, function()
						S.say(STOP + UP * 6, "FATTO IN CASA!", cW, 0.7)
						S.anim(0.4, function(a)
							st.recl = 1 - a
							st.lev = 1 - a
						end)
						local from = st.pos
						S.anim(0.7, function(a, dt)
							st.pos = from:Lerp(from + d * 8, a * a)
							st.roll = st.roll - dt * 14
						end)
					end },
					{ 3.1, function()
						for _, p in ipairs({ layer1, core1, layer2, core2, back, seatC, backC, lever, knob, wheels[1], wheels[2], wheels[3], wheels[4] }) do
							S.fade(p, 0.3)
						end
					end },
				})
			end, "divano_pallet")
		end,
	}
end
