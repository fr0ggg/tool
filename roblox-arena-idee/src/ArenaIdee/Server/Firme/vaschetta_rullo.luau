-- VASCHETTA DEL RULLO (stella Q, throw): l'onda di pittura lanciata resta. In piu' accanto a te atterra
-- la vaschetta gigante piena di azzurro: la pittura dentro fa "SCIAC... SCIAC..." avanti e indietro,
-- sempre piu' alta, mentre si accende la corsia fino al nemico (l'avviso). Poi la vaschetta si impenna e
-- l'ultima ondata esce come un'onda da surf che si arriccia e rotola fino a lui: "CAVALLONE!". Chi la
-- prende resta lento, confuso e tutto azzurro.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREY = Color3.fromRGB(150, 155, 160)
	local BLUE = Color3.fromRGB(90, 170, 240)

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
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cT = item.colors[1] or GREY
				local c = G.fxColor(item.fx, item.colors[2] or BLUE)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local O = S.ground(G.pos(u))
				local d = G.flatDir(O, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local T = O + d * 4
				local D = math.max(6, (Vector3.new(P.X, 0, P.Z) - Vector3.new(T.X, 0, T.Z)).Magnitude + 3)
				local L = 3.3
				local tray = S.part({ size = Vector3.new(5, 0.4, 6), color = cT, mat = "Metal", life = L })
				local lip = S.part({ size = Vector3.new(5, 1.4, 0.4), color = cT, mat = "Metal", life = L })
				local paint = S.part({ size = Vector3.new(4.6, 0.3, 5.4), color = c, mat = "Glass", transp = 0.1, life = L })
				local lane = S.part({ size = Vector3.new(5, 0.12, D), color = c, neon = true, transp = 0.6, cf = S.face(T + d * (D / 2) + UP * 0.06, d), life = 1.6 })
				local st = { slosh = 0, rear = 0, drop = 8 }
				local base = S.face(T, d)
				S.loop(function()
					if not tray.Parent then
						return false
					end
					-- la vaschetta si impenna sul bordo davanti; la pittura ondeggia avanti e indietro
					local cf = base * CFrame.new(0, 0.2 + st.drop, -3) * CFrame.Angles(st.rear, 0, 0) * CFrame.new(0, 0, 3)
					tray.CFrame = cf
					lip.CFrame = cf * CFrame.new(0, 0.6, 2.8)
					paint.CFrame = cf * CFrame.new(0, 0.35, 0) * CFrame.Angles(st.slosh, 0, 0)
					return S.alive(rec)
				end, L)
				S.anim(0.3, function(a)
					st.drop = 8 * (1 - S.ease.bounce(a))
				end)
				S.warn(P, 4, 1.35, c)
				S.anim(1.2, function(a)
					st.slosh = math.sin(a * math.pi * 4) * (0.12 + a * 0.4)
				end)
				for i = 1, 2 do
					G.after(0.2 + i * 0.35, function()
						S.show("label", T + UP * (3 + i), { tx = "SCIAC...", c = c, size = 0.6 + i * 0.2 })
					end, "vaschetta sciac")
				end
				S.seq({
					{ 1.2, function()
						S.anim(0.2, function(a)
							st.rear = -0.7 * S.ease.out(a)
							st.slosh = -0.5 * a
						end)
						paint.Transparency = 1
						S.say(T + UP * 6, "CAVALLONE!", c, 0.7)
					end },
					{ 1.35, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						-- l'onda: una parete che si arriccia in cima e rotola lungo la corsia
						local wall = S.part({ size = Vector3.new(5.4, 3.2, 1.2), color = c, mat = "Glass", transp = 0.15, life = 1.2 })
						local crest = S.part({ shape = "Cylinder", size = Vector3.new(5.6, 1.8, 1.8), color = Color3.new(1, 1, 1), mat = "Glass", transp = 0.2, life = 1.2 })
						local seen = {}
						local prev = T
						S.anim(0.6, function(a)
							local p = T + d * (D * a)
							local roll = a * 8
							wall.CFrame = S.face(p + UP * 1.6, d) * CFrame.Angles(-0.25, 0, 0)
							crest.CFrame = S.face(p + UP * 3.3 + d * 0.8, d) * CFrame.Angles(-roll, 0, 0)
							if u.alive then
								local hit = S.sweep(u, prev + UP, p + UP, 2.8, 8 * k, { knock = 16, slow = 2, fx = item.fx, bag = rec }, seen)
								for i = 1, #hit do
									S.status(hit[i], "confuse", 1.2)
									S.show("tint", hit[i], { c = c, dur = 1.2 })
								end
							end
							prev = p
						end, function()
							S.show("props", T + d * D + UP, { mode = "ball", c = c, n = 8, size = 0.5 })
							S.show("label", T + d * D + UP * 5, { tx = "SPLASH!", c = c, size = 1.1 })
							S.fade(wall, 0.3)
							S.fade(crest, 0.3)
						end)
					end },
					{ 2.7, function()
						S.fade(tray, 0.4)
						S.fade(lip, 0.4)
						S.fade(lane, 0.2)
					end },
				})
			end, "vaschetta_rullo")
		end,
	}
end
