-- PREVISIONI DEL TEMPO (stella M, strike): accanto a te sale dal terreno la MAPPA DEL METEO della TV, con il
-- nemico segnato da un puntino rosso e tre icone sopra. Una bacchetta indica le icone una alla volta e ognuna
-- salta fuori dallo schermo e si avvera: la nuvoletta diventa un nuvolone sopra il nemico, il fulmine dell'icona
-- gli cade in testa due volte ("FULMINI: 100%!") e alla fine il sole sorridente scende e lo cuoce: "SOLLEONE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(40, 110, 220)
	local LAND = Color3.fromRGB(90, 190, 90)
	local YEL = Color3.fromRGB(255, 220, 50)
	local WHITE = Color3.fromRGB(245, 245, 250)
	local GREY = Color3.fromRGB(120, 125, 140)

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
			local k = S.mul(item)
			local cS = item.colors[1] or BLUE
			local cB = G.fxColor(item.fx, item.colors[2] or YEL)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local E = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), E)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local M = S.ground(G.pos(u) + d * 5 + side * 6) + UP * 5
				local L = 4
				local frame = S.part({ size = Vector3.new(9.6, 6.1, 0.3), color = Color3.fromRGB(40, 40, 50), life = L })
				local screen = S.part({ size = Vector3.new(9, 5.5, 0.2), color = cS, neon = true, transp = 0.15, life = L })
				local land1 = S.part({ size = Vector3.new(3.6, 2.2, 0.1), color = LAND, life = L })
				local land2 = S.part({ size = Vector3.new(2.2, 3.2, 0.1), color = LAND, life = L })
				local dot = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = Color3.fromRGB(255, 50, 50), neon = true, life = L })
				local icons = {
					{ p = S.part({ shape = "Ball", size = Vector3.new(1.4, 1, 1), color = WHITE, life = L }), x = -3, y = 1.6 },
					{ p = S.part({ size = Vector3.new(0.5, 1.4, 0.2), color = cB, neon = true, life = L }), x = 0, y = 1.6 },
					{ p = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = YEL, neon = true, life = L }), x = 3, y = 1.6 },
				}
				local stick = S.part({ size = Vector3.new(0.15, 0.15, 4), color = Color3.fromRGB(150, 100, 60), mat = "Wood", life = L })
				local st = { rise = 0, tx = 3.5, ty = -2.5 }
				local cf0 = CFrame.lookAt(M, M - d)
				local function scf()
					return cf0 - UP * (7 * (1 - st.rise))
				end
				S.loop(function()
					if not screen.Parent then
						return false
					end
					local c = scf()
					frame.CFrame = c * CFrame.new(0, 0, 0.15)
					screen.CFrame = c
					land1.CFrame = c * CFrame.new(-1.5, -0.6, -0.12) * CFrame.Angles(0, 0, 0.3)
					land2.CFrame = c * CFrame.new(1.8, -0.9, -0.12) * CFrame.Angles(0, 0, -0.4)
					dot.CFrame = c * CFrame.new(1.6, -0.7, -0.25)
					for i = 1, 3 do
						local ic = icons[i]
						if not ic.out then
							ic.p.CFrame = c * CFrame.new(ic.x, ic.y + 0.15 * math.sin(G.now() * 5 + i), -0.3) * CFrame.Angles(0, 0, i == 2 and 0.4 or 0)
						end
					end
					local tip = (c * CFrame.new(st.tx, st.ty, -0.5)).Position
					local base = (c * CFrame.new(5.5, -3.5, -1)).Position
					stick.Size = Vector3.new(0.15, 0.15, math.max(0.5, (tip - base).Magnitude))
					stick.CFrame = CFrame.lookAt((tip + base) / 2, tip)
					return true
				end, L)
				S.anim(0.4, function(a)
					st.rise = S.ease.back(a)
				end)
				S.show("label", M + UP * 4.5, { tx = "PREVISIONI DEL TEMPO", c = WHITE, size = 1 })
				S.say(screen, "OGGI SU DI TE...", WHITE, 0.8)
				local function point(i)
					local ic = icons[i]
					local fx0, fy0 = st.tx, st.ty
					S.anim(0.2, function(a)
						st.tx = fx0 + (ic.x + 0.8 - fx0) * a
						st.ty = fy0 + (ic.y - 0.8 - fy0) * a
					end)
				end
				-- l'icona salta fuori dallo schermo e vola sopra il nemico
				local function launch(i, to, t, done)
					local ic = icons[i]
					ic.out = true
					S.fly(ic.p, ic.p.Position, to, t, 4, done)
				end
				local sky = E + UP * 9
				local cloud
				local function zap(P, dmg)
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.fx("bolt", { big = true, c = cB, from = sky, to = P })
					S.show("label", P + UP * 6, { tx = "ZAP!", c = cB, size = 0.9 })
					S.hit(u, P, 4.5, dmg * k, { stun = 0.4, knock = 2, fx = item.fx, bag = rec })
				end
				S.seq({
					{ 0.45, function()
						point(1)
						S.say(icons[1].p, "NUVOLONI!", WHITE, 0.7)
					end },
					{ 0.65, function()
						launch(1, sky, 0.4, function()
							cloud = icons[1].p
							S.anim(0.25, function(a)
								if cloud.Parent then
									cloud.Size = Vector3.new(1.4 + 6 * a, 1 + 2.6 * a, 1 + 5 * a)
									cloud.Color = WHITE:Lerp(GREY, a)
								end
							end)
							S.fx("cloud", { c = GREY, pos = sky, r = 5, time = 2.2 })
						end)
					end },
					{ 1.0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						point(2)
						S.say(screen, "FULMINI: 100%!", cB, 0.9)
						S.warn(E, 4.5, 0.6, cB)
						launch(2, sky, 0.4)
					end },
					{ 1.6, function()
						zap(E, 8)
					end },
					{ 1.75, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						E = S.ground(e and e.alive and G.pos(e) or E)
						sky = E + UP * 9
						if cloud and cloud.Parent then
							S.anim(0.2, function(a)
								if cloud.Parent then
									cloud.CFrame = cloud.CFrame:Lerp(CFrame.new(sky), a)
								end
							end)
						end
						S.warn(E, 4.5, 0.6, cB)
					end },
					{ 2.35, function()
						zap(E, 6)
					end },
					{ 2.4, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						point(3)
						S.say(screen, "DOMANI: SOLE!", YEL, 0.9)
						if cloud and cloud.Parent then
							S.fade(cloud, 0.4)
						end
						E = S.ground(e and e.alive and G.pos(e) or E)
						S.warn(E, 5, 0.75, Color3.fromRGB(255, 140, 40))
						local sun = icons[3].p
						launch(3, E + UP * 8, 0.4, function()
							S.anim(0.3, function(a)
								if sun.Parent then
									sun.Size = Vector3.new(1.3, 1.3, 1.3) * (1 + 3 * a)
								end
							end)
							S.say(sun, ":)", Color3.fromRGB(120, 70, 0), 0.6)
						end)
					end },
					{ 3.15, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", E + UP * 7, { tx = "SOLLEONE!", c = YEL, size = 1.3 })
						S.fx("nova", { c = Color3.fromRGB(255, 160, 40), pos = E, r = 5 })
						S.hit(u, E, 5, 7 * k, { knock = 22, burn = 1.5, fx = item.fx, bag = rec })
						S.fade(icons[3].p, 0.4)
						S.fade(icons[2].p, 0.2)
					end },
					{ 3.5, function()
						S.anim(0.4, function(a)
							st.rise = 1 - a
						end)
					end },
				})
			end, "previsioni_meteo")
		end,
	}
end
