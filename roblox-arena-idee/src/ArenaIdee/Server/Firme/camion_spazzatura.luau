-- CAMION DELLA SPAZZATURA (stella E, forza): il camion arriva in RETROMARCIA verso il nemico ("BIP! BIP!
-- BIP!") e si ferma col retro davanti a lui. Il portellone si alza e per terra si accende la bocca del
-- compattatore: chi c'e' vicino viene risucchiato dentro tra cartacce e lattine. Il camion trema
-- ("CRUNCH! CLANK!") e lo risputa fuori PRESSATO: per un secondo e' chiuso in un cubo di rifiuti, lento.
-- Poi il camion riparte e se ne va suonando.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TRASH = Color3.fromRGB(110, 120, 80)
	local BAG = Color3.fromRGB(35, 35, 40)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 5.5
			rec.expires = G.now() + 5.5
			if not (u and u.alive) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(60, 160, 70))
			local truck = S.model(item, { height = 6 * math.max(1, math.sqrt(item.size or 1)) })
			S.remove(truck, 5.3)
			local h = S.height(truck)
			local half = h * 0.95 -- meta' lunghezza (circa)
			local back = dir
			local p0 = S.ground(G.pos(u) + dir * 3 - dir:Cross(UP) * 7)
			S.place(truck, S.face(p0, -back))
			local door = S.lid(truck, { size = Vector3.new(h * 0.8, h * 0.7, 0.3), pos = Vector3.new(0, h * 0.62, half), hinge = Vector3.new(0, h * 0.35, 0), color = item.colors[2] or Color3.fromRGB(230, 230, 230) })
			local mouth, eaten = nil, {}
			S.say(truck, "BIP! BIP! BIP!", Color3.fromRGB(255, 200, 40), 1.2)
			S.seq({
				-- retromarcia verso il nemico (bersaglio scelto dopo un attimo)
				{ 0.2, function()
					if not (S.alive(rec) and u.alive and truck.Parent) then
						return
					end
					local e = S.enemy(u, 55)
					local tp = e and S.ground(G.pos(e)) or S.ground(G.pos(u) + dir * 20)
					local from = S.ground(S.cf(truck).Position)
					back = G.flatDir(from, tp)
					local stop = S.ground(tp - back * (half + 3))
					mouth = S.ground(stop + back * (half + 2.5))
					S.warn(mouth, 5, 1.3, c)
					S.anim(0.7, function(a)
						if truck.Parent then
							S.place(truck, S.face(S.ground(from:Lerp(stop, S.ease.out(a))), -back) * CFrame.Angles(0, 0, math.sin(a * 25) * 0.02))
						end
					end)
					S.show("label", stop + UP * (h + 2), { tx = "BIP BIP", c = Color3.fromRGB(255, 200, 40), size = 0.7 })
				end },
				-- il portellone si alza e risucchia
				{ 0.9, function()
					if not (mouth and S.alive(rec) and truck.Parent) then
						return
					end
					door:open(0.3, -105)
					S.fx("vortex", { pos = mouth, r = 6, c = TRASH, time = 0.8 })
					S.show("props", mouth + UP * 2, { mode = "cyl", c = Color3.fromRGB(200, 200, 210), c2 = TRASH, n = 8, size = 0.4 })
					local inlet = mouth - back * 2.5 + UP * 2
					S.anim(0.6, function(a, dt)
						if not u.alive then
							return
						end
						local list = S.targets(u.team, mouth, 9)
						for i = 1, #list do
							local o = list[i].u
							local d = Vector3.new(inlet.X - G.pos(o).X, 0, inlet.Z - G.pos(o).Z)
							if d.Magnitude > 0.6 then
								G.pull(o, d.Unit * math.min(d.Magnitude, 16 * (dt or 0.03)))
							end
						end
					end)
				end },
				-- dentro! il compattatore pressa
				{ 1.5, function()
					if not (mouth and S.alive(rec) and u.alive and truck.Parent) then
						return
					end
					local n, list = S.hit(u, mouth, 5, 6 * k, { knock = 1, stun = 1, fx = item.fx, bag = rec })
					for i = 1, #list do
						eaten[#eaten + 1] = list[i].u
					end
					door:close(0.2)
					S.say(truck, "CRUNCH! CLANK!", c, 1)
					S.show("glyphs", truck, { tx = "#", c = TRASH, n = 6, mode = "burst" })
					local base = S.cf(truck)
					S.anim(0.8, function(a)
						if truck.Parent then
							S.place(truck, base * CFrame.new(math.sin(a * 60) * 0.25, math.abs(math.sin(a * 30)) * 0.3, 0))
						end
					end)
				end },
				-- risputato fuori a forma di cubo
				{ 2.4, function()
					if not (mouth and S.alive(rec) and u.alive and truck.Parent) then
						return
					end
					door:open(0.2, -80)
					S.warn(mouth, 4, 0.5, c)
					for i = 1, #eaten do
						local o = eaten[i]
						if o.alive then
							local cube = S.part({ size = Vector3.new(4.5, 4.5, 4.5), color = TRASH, mat = "CorrodedMetal", transp = 0.25, life = 1.4 })
							local stripe = S.part({ size = Vector3.new(4.6, 0.6, 4.6), color = BAG, life = 1.4 })
							S.anim(1.2, function()
								if o.alive and cube.Parent then
									local p = G.pos(o)
									cube.CFrame = CFrame.new(p) * CFrame.Angles(0, G.now() * 2, 0)
									stripe.CFrame = cube.CFrame
								end
							end, function()
								S.remove(cube)
								S.remove(stripe)
								S.fx("poof", { pos = G.pos(o), r = 3, c = TRASH })
							end)
							S.status(o, "slow", 1.5, 0.5, u)
							S.say(G.pos(o) + UP * 4, "PRESSATO!", c, 1)
						end
					end
				end },
				{ 2.9, function()
					if mouth and S.alive(rec) and u.alive then
						S.hit(u, mouth, 4, 8 * k, { knock = 45, up = 15, fx = item.fx, bag = rec })
						S.show("props", mouth + UP, { mode = "cube", c = TRASH, c2 = BAG, n = 10, size = 0.6 })
					end
				end },
				-- se ne va
				{ 3.5, function()
					if not truck.Parent then
						return
					end
					door:close(0.3)
					local from = S.cf(truck)
					S.anim(1.2, function(a)
						if truck.Parent then
							S.place(truck, from * CFrame.new(0, 0, -a * a * 30))
						end
					end, function()
						S.fade(truck, 0.4)
					end)
					S.say(truck, "PEEP PEEP!", c, 0.8)
				end },
			})
		end,
	}
end
