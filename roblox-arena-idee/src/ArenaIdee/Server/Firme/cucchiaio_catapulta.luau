-- CUCCHIAIO CATAPULTA (stella M, throw): la cucchiaiata di pappa appiccicosa parte come sempre. In piu'
-- il cucchiaione ti sfugge di mano e parte facendo la ruota, punta-manico-punta, lungo la striscia
-- accesa per terra: arriva sotto il nemico e lo raccoglie come una polpetta, "CUCCHIAIATA!", lui resta
-- appiccicato nella conca. Poi il cucchiaio si piega all'indietro tremando ("...E VIA!", cerchio d'avviso)
-- e scatta: "TOING!", lo rilancia altissimo. Infine torna da te facendo la ruota: "TORNO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(205, 210, 220)
	local MUSH = Color3.fromRGB(250, 235, 180)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.4
			rec.expires = G.now() + 3.4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cS = item.colors[1] or SILVER
			local cM = item.colors[2] or MUSH
			local c = G.fxColor(item.fx, cM)
			local L = 3.2
			local handle = S.part({ size = Vector3.new(0.6, 0.3, 6), color = cS, mat = "Metal", life = L })
			local bowl = S.part({ shape = "Ball", size = Vector3.new(3, 1.1, 3.4), color = cS, mat = "Metal", life = L })
			local mush = S.part({ shape = "Ball", size = Vector3.new(2.2, 0.8, 2.4), color = cM, life = L })
			local d = dir
			if not d or d.Magnitude < 0.1 then
				d = Vector3.new(0, 0, -1)
			end
			-- pos = centro del cucchiaio; roll = capriola; bend = piegato all'indietro (catapulta)
			local st = { pos = G.pos(u) + UP * 3, roll = 0, bend = 0, shake = 0 }
			S.loop(function(dt, t)
				if not handle.Parent then
					return false
				end
				local cf = S.face(st.pos, d) * CFrame.Angles(st.roll + st.bend + math.sin(t * 60) * 0.05 * st.shake, 0, 0)
				handle.CFrame = cf * CFrame.new(0, 0, -2)
				bowl.CFrame = cf * CFrame.new(0, 0, 2.2)
				mush.CFrame = cf * CFrame.new(0, 0.45, 2.2)
				return S.alive(rec)
			end, L)
			S.say(u.model, "OPS, MI SCAPPA!", cS, 0.6)
			local P = S.ground(spot)
			S.seq({
				{ 0.15, function()
					local e = S.enemy(u, 50)
					P = S.ground(e and G.pos(e) or spot)
					local dd = G.flatDir(G.pos(u), P)
					if dd.Magnitude > 0.1 then
						d = dd
					end
					local A = S.ground(G.pos(u))
					local len = (P - A).Magnitude
					S.part({ size = Vector3.new(2.6, 0.06, len), color = c, neon = true, transp = 0.5, life = 0.75, cf = S.face(A:Lerp(P, 0.5) + UP * 0.08, d) })
					S.warn(P, 4, 0.75, c)
					local from = st.pos
					S.anim(0.7, function(a)
						st.pos = from:Lerp(P + UP * 1.2, a) + UP * math.abs(math.sin(a * math.pi * 3)) * 2.5
						st.roll = -a * math.pi * 6
					end, function()
						st.roll = 0
					end)
				end },
				{ 0.9, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 6, { tx = "CUCCHIAIATA!", c = cM, size = 1.1 })
					S.fx("pop", { c = cM, pos = P + UP, r = 3 })
					local _, list = S.hit(u, P, 4, 6 * k, { knock = 3, up = 10, fx = item.fx, bag = rec })
					for i = 1, #list do
						S.status(list[i].u, "sticky", 1.5)
					end
				end },
				{ 1.1, function()
					S.say(P + UP * 7, "...E VIA!", cS, 0.6)
					S.warn(P, 4.5, 0.65, c)
					st.shake = 1
					S.anim(0.6, function(a)
						st.bend = 0.9 * S.ease.out(a)
					end)
				end },
				{ 1.75, function()
					st.shake = 0
					S.anim(0.12, function(a)
						st.bend = 0.9 - 2.1 * a
					end, function()
						S.anim(0.3, function(a)
							st.bend = -1.2 * (1 - S.ease.bounce(a))
						end)
					end)
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 8, { tx = "TOING!", c = cS, size = 1.4 })
					S.show("ring", P + UP * 0.5, { c = c, r = 5 })
					S.hit(u, P, 4.5, 8 * k, { knock = 14, up = 18, fx = item.fx, bag = rec })
				end },
				{ 2.3, function()
					S.say(st.pos + UP * 3, "TORNO!", cS, 0.6)
					local from = st.pos
					S.anim(0.6, function(a)
						st.pos = from:Lerp(G.pos(u) + UP * 3, a) + UP * math.abs(math.sin(a * math.pi * 2)) * 2
						st.roll = a * math.pi * 4
					end)
				end },
				{ 2.8, function()
					S.fade(handle, 0.3)
					S.fade(bowl, 0.3)
					S.fade(mush, 0.3)
				end },
			})
		end,
	}
end
