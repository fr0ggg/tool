-- PASTICCERE (stella R, throw): la torta in faccia che appiccica resta. In piu' sotto il nemico si apre
-- un'ALZATINA GIREVOLE da pasticceria gigante (il cerchio e' l'avviso): "SI DECORA!", e lui ci resta sopra
-- a girare. Il pasticcere la fa ruotare sempre piu' in fretta mentre la sac a poche dall'alto gli disegna
-- attorno una corona di ciuffetti di panna, "SPRITZ! SPRITZ!". All'ultimo ciuffetto "CAPOLAVORO!": il piatto
-- da' uno scatto e lo spara via girando come una trottola.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CREAM = Color3.fromRGB(255, 245, 225)
	local PINK = Color3.fromRGB(255, 160, 190)
	local SILVER = Color3.fromRGB(215, 215, 225)
	local R = 3.7
	local NR = 7

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local k = S.mul(item)
				local cC = item.colors[1] or CREAM
				local cP = item.colors[2] or PINK
				local c = G.fxColor(item.fx, cP)
				local L = 3.2
				local plate = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 9, 9), color = SILVER, mat = "Metal", life = L })
				local lace = S.part({ shape = "Cylinder", size = Vector3.new(0.42, 8.2, 8.2), color = cP, transp = 0.3, life = L })
				local stem = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 1.4, 1.4), color = SILVER, mat = "Metal", life = L, cf = CFrame.new(P + UP * 0.3) * CFrame.Angles(0, 0, math.pi / 2) })
				local bag = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 1.7, 1.7), color = Color3.new(1, 1, 1), mat = "Fabric", life = L })
				local tip = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = SILVER, mat = "Metal", life = L })
				local roses = {}
				-- ang = rotazione del piatto, spd = velocita', y = quota (sale da terra)
				local st = { ang = 0, spd = 1, y = -1 }
				S.loop(function(dt, t)
					if not plate.Parent then
						return false
					end
					st.ang = st.ang + st.spd * dt
					local base = CFrame.new(P + UP * (0.8 + st.y)) * CFrame.Angles(0, st.ang, 0)
					plate.CFrame = base * CFrame.Angles(0, 0, math.pi / 2)
					lace.CFrame = plate.CFrame
					for i = 1, #roses do
						local a = (i - 1) / NR * math.pi * 2
						roses[i].CFrame = base * CFrame.new(math.cos(a) * R, 0.5, math.sin(a) * R)
					end
					local bp = P + UP * (4.5 + math.sin(t * 9) * 0.25) + dir * -R
					bag.CFrame = CFrame.new(bp) * CFrame.Angles(0, 0, math.pi / 2)
					tip.CFrame = CFrame.new(bp - UP * 1.5)
					return S.alive(rec)
				end, L)
				S.anim(0.4, function(a)
					st.y = -1 + S.ease.back(a)
				end)
				S.say(P + UP * 5, "SI DECORA!", cP, 0.8)
				S.warn(P, 4.5, 0.7, c)
				S.seq({
					{ 0.7, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.hit(u, P, 4.5, 3 * k, { knock = 0, fx = item.fx, bag = rec })
						if e and e.alive then
							S.status(e, "confuse", 1.6)
						end
						S.show("label", P + UP * 5, { tx = "GIRA!", c = cP, size = 0.9 })
						S.anim(1.5, function(a)
							st.spd = 1 + 11 * a
						end)
					end },
					{ 0.85, function()
						for i = 1, NR do
							G.after((i - 1) * 0.18, function()
								if not (plate.Parent and S.alive(rec)) then
									return
								end
								roses[i] = S.part({ shape = "Ball", size = Vector3.new(1.1, 0.9, 1.1), color = (i % 2 == 0) and cP or cC, life = L - 0.9 })
								if i % 2 == 1 then
									S.show("label", P + UP * 4 - dir * R, { tx = "SPRITZ!", c = cC, size = 0.6 })
								end
							end, "pasticcere ciuffo")
						end
					end },
					{ 1.6, function()
						S.warn(P, 4.8, 0.65, c)
						S.say(P + UP * 5.5, "UN TOCCO DI CLASSE...", cC, 0.6)
					end },
					{ 2.25, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "CAPOLAVORO!", c = cP, size = 1.3 })
						S.show("confetti", P + UP * 3, { c = cC, c2 = cP, n = 12 })
						S.hit(u, P, 4.8, 9 * k, { knock = 20, up = 10, fx = item.fx, bag = rec })
						st.spd = 25
					end },
					{ 2.7, function()
						for _, p in ipairs({ plate, lace, stem, bag, tip }) do
							S.fade(p, 0.4)
						end
						for i = 1, #roses do
							S.fade(roses[i], 0.3)
						end
					end },
				})
			end, "pasticcere")
		end,
	}
end
