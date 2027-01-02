-- DIVANO DI PALLET (stella S, build): la rampa fai-da-te di bancali resta. In piu' dietro al nemico arriva
-- rotolando sulle sue ruotine un DIVANO DI BANCALI coi cuscini azzurri: "SI ACCOMODI!" (il cerchio avvisa).
-- Gli prende le ginocchia da dietro e lui si ritrova seduto. Ma i bancali vanno spostati: arriva il
-- TRANSPALLET giallo, infila le forche sotto il divano e pompa, "PUMP! PUMP!", lo alza... poi parte di
-- scatto, "VIA!", e inchioda: "FRENATA!". Il divano si impenna in avanti e il nemico vola giu' dal sedile.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(215, 175, 120)
	local DARK = Color3.fromRGB(120, 85, 50)
	local CUSHION = Color3.fromRGB(120, 180, 225)
	local BLACK = Color3.fromRGB(35, 35, 40)
	local YELLOW = Color3.fromRGB(245, 200, 40)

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
				local side = Vector3.new(-d.Z, 0, d.X)
				local START = P + d * 10
				local STOP = P + d * 1.2
				local L = 3.6
				local function mk(spec)
					spec.life = L
					return S.part(spec)
				end
				local sofa = {
					{ mk({ size = Vector3.new(6, 0.35, 3.2), color = cW, mat = "WoodPlanks" }), CFrame.new(0, 0.8, 0) },
					{ mk({ size = Vector3.new(5.6, 0.4, 2.8), color = DARK, mat = "Wood" }), CFrame.new(0, 1.15, 0) },
					{ mk({ size = Vector3.new(6, 0.35, 3.2), color = cW, mat = "WoodPlanks" }), CFrame.new(0, 1.5, 0) },
					{ mk({ size = Vector3.new(6, 3, 0.45), color = cW, mat = "WoodPlanks" }), CFrame.new(0, 3.2, 1.4) },
					{ mk({ size = Vector3.new(5.6, 0.7, 2.7), color = cC, mat = "Fabric" }), CFrame.new(0, 2, -0.1) },
					{ mk({ size = Vector3.new(5.4, 2.3, 0.6), color = cC, mat = "Fabric" }), CFrame.new(0, 3.1, 0.9) },
				}
				local WP = { Vector3.new(-2.6, 0.3, -1.2), Vector3.new(2.6, 0.3, -1.2), Vector3.new(-2.6, 0.3, 1.2), Vector3.new(2.6, 0.3, 1.2) }
				local wheels = {}
				for i = 1, 4 do
					wheels[i] = mk({ shape = "Cylinder", size = Vector3.new(0.4, 0.6, 0.6), color = BLACK })
				end
				-- il transpallet: due forche, il timone e la manopola
				local forkL = mk({ size = Vector3.new(0.6, 0.3, 4), color = YELLOW, mat = "Metal" })
				local forkR = mk({ size = Vector3.new(0.6, 0.3, 4), color = YELLOW, mat = "Metal" })
				local bodyJ = mk({ size = Vector3.new(2.2, 1, 0.8), color = YELLOW, mat = "Metal" })
				local bar = mk({ size = Vector3.new(0.25, 3, 0.25), color = BLACK, mat = "Metal" })
				local grip = mk({ size = Vector3.new(1.2, 0.3, 0.3), color = Color3.fromRGB(220, 50, 40) })
				-- pos/roll = divano; lift = alzato; tip = impennata in avanti; jp = transpallet; pump = timone
				local st = { pos = START, roll = 0, lift = 0, tip = 0, jp = P - side * 12 + d * 1.2, pump = 0 }
				S.loop(function(dt)
					if not bodyJ.Parent then
						return false
					end
					local F = CFrame.lookAt(st.pos, st.pos - d) * CFrame.new(0, st.lift, -1.6) * CFrame.Angles(-st.tip, 0, 0) * CFrame.new(0, 0, 1.6)
					for i = 1, #sofa do
						sofa[i][1].CFrame = F * sofa[i][2]
					end
					for i = 1, 4 do
						wheels[i].CFrame = F * CFrame.new(WP[i]) * CFrame.Angles(st.roll, 0, 0)
					end
					local J = CFrame.lookAt(st.jp, st.jp + side)
					forkL.CFrame = J * CFrame.new(-0.9, 0.35 + st.lift, -2)
					forkR.CFrame = J * CFrame.new(0.9, 0.35 + st.lift, -2)
					bodyJ.CFrame = J * CFrame.new(0, 0.6, 0.4)
					local hb = J * CFrame.new(0, 1, 0.6) * CFrame.Angles(0.35 + st.pump * 0.6, 0, 0)
					bar.CFrame = hb * CFrame.new(0, 1.5, 0)
					grip.CFrame = hb * CFrame.new(0, 3, 0)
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
					S.hit(u, P, 3.5, 3 * k, { knock = 2, stun = 1.6, fx = item.fx, bag = rec })
					S.say(P + UP * 6, "AH, CHE COMODO...", cC, 0.6)
				end)
				S.seq({
					{ 0.9, function()
						local from = st.jp
						S.say(from + UP * 4, "BIP BIP! MERCE DA SPOSTARE!", YELLOW, 0.6)
						S.anim(0.5, function(a)
							st.jp = from:Lerp(STOP - side * 3.6, S.ease.out(a))
						end)
					end },
					{ 1.45, function()
						S.warn(P, 4.2, 1.05, c)
						for i = 1, 2 do
							G.after((i - 1) * 0.3, function()
								S.show("label", st.jp + UP * 5, { tx = "PUMP!", c = YELLOW, size = 0.8 })
								S.anim(0.28, function(a)
									st.pump = math.sin(a * math.pi)
									st.lift = 0.3 * (i - 1) + 0.3 * a
								end)
							end, "divano pump")
						end
					end },
					{ 2.1, function()
						S.say(st.jp + UP * 5, "VIA!", YELLOW, 0.4)
						local a0, j0 = st.pos, st.jp
						S.anim(0.3, function(a, dt)
							st.pos = a0 - d * 1.5 * a * a
							st.jp = j0 - d * 1.5 * a * a
							st.roll = st.roll + dt * 20
						end)
					end },
					{ 2.5, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "FRENATA!", c = c, size = 1.3 })
						S.say(st.jp + UP * 4, "IIIIH!", YELLOW, 0.4)
						S.anim(0.15, function(a)
							st.tip = 0.45 * a
						end, function()
							S.anim(0.35, function(a)
								st.tip = 0.45 * (1 - S.ease.bounce(a))
							end)
						end)
						S.shake(P, 0.4)
						S.hit(u, P + d * 2, 5, 10 * k, { knock = 24, up = 14, fx = item.fx, bag = rec })
					end },
					{ 2.95, function()
						S.say(st.jp + UP * 5, "FATTO IN CASA!", cW, 0.6)
						local a0, j0 = st.pos, st.jp
						S.anim(0.5, function(a, dt)
							st.pos = a0 + side * 8 * a * a
							st.jp = j0 + side * 8 * a * a
							st.roll = st.roll - dt * 14
						end)
					end },
					{ 3.3, function()
						for i = 1, #sofa do
							S.fade(sofa[i][1], 0.25)
						end
						for _, p in ipairs({ wheels[1], wheels[2], wheels[3], wheels[4], forkL, forkR, bodyJ, bar, grip }) do
							S.fade(p, 0.25)
						end
					end },
				})
			end, "divano_pallet")
		end,
	}
end
