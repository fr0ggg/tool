-- MONSONE (stella I, strike): sopra il nemico arriva il nuvolone nero e scroscia la pioggia che rallenta.
-- Accanto a lui spunta un PLUVIOMETRO gigante, un cilindro di vetro con le tacche, che si riempie a
-- vista d'occhio: "10 mm... 50 mm... 200 mm!". Quando e' pieno trema, "TRABOCCA!", si rovescia verso
-- il nemico e l'acqua lo travolge come un'onda.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CLOUD = Color3.fromRGB(70, 75, 90)
	local WATER = Color3.fromRGB(60, 150, 230)
	local GLASS = Color3.fromRGB(210, 235, 255)
	local MARKS = { "10 mm...", "50 mm...", "200 mm!" }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[2] or WATER)
			local R = 5 * math.clamp(item.size or 1, 0.8, 1.3)
			local GH, GR = 7, 2.6
			local st = { fill = 0, tilt = 0, shake = 0 }
			local P, side, Gb
			local puffs, drops = {}, {}
			local glass, water
			S.seq({
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 55)
					P = e and S.ground(G.pos(e)) or S.ground(spot or S.front(u, 14))
					local d = G.flatDir(G.pos(u), P)
					if d.Magnitude < 0.1 then
						d = dir
					end
					side = Vector3.new(-d.Z, 0, d.X)
					Gb = P + side * (R + 0.5)
					for i = 1, 3 do
						puffs[i] = S.part({ shape = "Ball", size = Vector3.new(6, 4, 6), color = CLOUD, life = 4.2,
							cf = CFrame.new(P + UP * 14 + side * ((i - 2) * 3.5)) })
					end
					for i = 1, 6 do
						drops[i] = S.part({ size = Vector3.new(0.15, 2, 0.15), color = c, neon = true, transp = 0.3, life = 4 })
					end
					glass = S.part({ shape = "Cylinder", size = Vector3.new(GH, GR * 2, GR * 2), color = GLASS, mat = "Glass", transp = 0.6, life = 4 })
					water = S.part({ shape = "Cylinder", size = Vector3.new(0.1, GR * 2 - 0.3, GR * 2 - 0.3), color = c, mat = "Glass", transp = 0.15, life = 4 })
					S.warn(P, R, 0.8, c)
					S.show("meter", Gb + UP * (GH + 2), { tx = "PIOGGIA", c = c, dur = 1.6 })
					-- pioggia, livello dell'acqua e (alla fine) il pluviometro che si rovescia
					S.loop(function(dt, t)
						if not (glass.Parent and S.alive(rec)) then
							return false
						end
						for i = 1, 6 do
							local f = (t * 1.6 + i / 6) % 1
							local a = i * 2.4
							drops[i].CFrame = CFrame.new(P + Vector3.new(math.cos(a), 0, math.sin(a)) * (R * 0.7) + UP * (12 * (1 - f)))
						end
						local h = CFrame.lookAt(Gb, Gb - side) * CFrame.Angles(st.tilt + math.sin(t * 40) * 0.05 * st.shake, 0, 0)
						glass.CFrame = h * CFrame.new(0, GH / 2, 0) * CFrame.Angles(0, 0, math.pi / 2)
						local wh = math.max(0.1, (GH - 0.4) * st.fill)
						water.Size = Vector3.new(wh, GR * 2 - 0.3, GR * 2 - 0.3)
						water.CFrame = h * CFrame.new(0, 0.2 + wh / 2, 0) * CFrame.Angles(0, 0, math.pi / 2)
						return true
					end, 4)
					S.anim(1.6, function(a)
						st.fill = a
					end)
					for n = 1, 3 do
						G.after((n - 1) * 0.6 + 0.3, function()
							if S.alive(rec) then
								S.say(Gb + UP * (GH + 1), MARKS[n], c, 0.5)
							end
						end, "monsone")
					end
				end },
				{ 1.0, function()
					if S.alive(rec) and u.alive and P then
						S.show("ring", P + UP * 0.2, { c = c, r = R, dur = 0.4 })
						S.hit(u, P, R, 3 * k, { knock = 0, slow = 1.2, fx = item.fx, bag = rec })
					end
				end },
				{ 1.7, function()
					if not (S.alive(rec) and P) then
						return
					end
					st.shake = 1
					S.say(Gb + UP * (GH + 2), "TRABOCCA!", c, 0.7)
					S.warn(P, R + 0.5, 0.75, c)
				end },
				-- si rovescia: l'onda travolge il nemico
				{ 2.1, function()
					if not (S.alive(rec) and P) then
						return
					end
					st.shake = 0
					S.anim(0.35, function(a)
						st.tilt = -math.pi / 2 * a * a
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "SPLAAASH!", c = c, size = 1.3 })
						S.fx("geyser", { c = c, pos = P, r = R })
						S.fx("cone", { c = c, dir = -side, from = Gb + UP, range = R * 2.5 })
						S.hit(u, P, R + 0.5, 8 * k, { knock = 30, slow = 1.5, fx = item.fx, bag = rec })
						S.fade(water, 0.3)
					end)
				end },
				{ 3.4, function()
					S.fade(glass, 0.4)
					for i = 1, #puffs do
						S.fade(puffs[i], 0.6)
					end
					for i = 1, #drops do
						S.remove(drops[i])
					end
				end },
			})
		end,
	}
end
