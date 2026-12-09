-- UOVO DI DINOSAURO (stella E): l'uovo rotola davanti al nemico e trema: "crac", "CRAC", "CRAAAC!", con
-- crepe sempre piu' grandi. Esce un dinosauro neonato che strilla ("SKRII!"), trotterella verso la caviglia
-- piu' vicina e la morde (cerchietto d'avviso). Poi si infila mezzo guscio in testa come un elmetto
-- ("ELMETTO!"), si mette in posizione e carica in linea retta su chi ha davanti (striscia d'avviso).
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SHELL = Color3.fromRGB(215, 230, 170)
	local SPOT = Color3.fromRGB(150, 110, 70)
	local DINO = Color3.fromRGB(110, 190, 90)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 6
			rec.expires = G.now() + 6
			local k = S.mul(item)
			local cs = item.colors[1] or SHELL
			local cd = item.colors[3] or SPOT
			local ce = G.fxColor(item.fx, DINO)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 40)
				local A = S.ground(G.pos(u))
				local E = e and S.ground(G.pos(e)) or S.ground(spot)
				local f = G.flatDir(A, E)
				local P = S.ground(E - f * 4)
				local egg = S.part({ shape = "Ball", size = Vector3.new(2, 2.6, 2), color = cs, life = 3 })
				egg.CFrame = CFrame.new(P + UP * 1.3)
				S.fx("drop", { pos = P, c = cs })
				local words = { "crac", "CRAC", "CRAAAC!" }
				for i = 1, 3 do
					G.after(0.15 + (i - 1) * 0.3, function()
						if not (S.alive(rec) and egg.Parent) then
							return
						end
						S.say(P + UP * (3 + i * 0.4), words[i], cd, 0.35)
						local m = P + UP * (1.3 + (i - 2) * 0.5)
						S.part({ size = Vector3.new(0.12, 0.6 + i * 0.3, 0.12), cf = CFrame.lookAt(m, m - f) * CFrame.new(0, 0, -1) * CFrame.Angles(0, 0, i), color = cd, life = 1.1 - i * 0.2 })
						S.anim(0.25, function(a)
							if egg.Parent then
								egg.CFrame = CFrame.new(P + UP * 1.3) * CFrame.Angles(0, 0, math.sin(a * math.pi * 6) * 0.12 * i)
							end
						end)
					end, "firma")
				end
				G.after(1.1, function()
					S.remove(egg)
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.fx("poof", { pos = P + UP, r = 2, c = cs })
					local halves = {}
					for j = 1, 2 do
						halves[j] = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.2, 1.8), color = cs, life = 4 })
						local side = Vector3.new(-f.Z, 0, f.X) * (j == 1 and 2 or -2)
						S.fly(halves[j], P + UP, S.ground(P + side) + UP * 0.4, 0.3, 2, nil, 1)
					end
					local baby = S.prop("dino", "raptor", { item.colors[2] or DINO, cs }, 2)
					S.remove(baby, 4)
					local pos = P
					local function put(dirv, bob)
						if baby.Parent then
							S.place(baby, S.face(pos + UP * bob, dirv))
						end
					end
					put(f, 0)
					S.say(baby, "SKRII!", ce, 0.6)
					S.pose(baby, "Jaw", CFrame.Angles(0.5, 0, 0), 0.15)
					-- morso alla caviglia: avviso fermo 0,5 s
					local tgt = S.enemy(u, 40)
					local B = tgt and S.ground(G.pos(tgt)) or S.ground(P + f * 3)
					S.warn(B, 2.5, 0.6, ce)
					local from = pos
					S.anim(0.5, function(a)
						pos = from:Lerp(B - G.flatDir(from, B) * 1.2, a)
						put(G.flatDir(from, B), math.abs(math.sin(a * math.pi * 4)) * 0.6)
					end)
					G.after(0.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.fx("bite", { model = baby, pos = B + UP })
						S.show("label", B + UP * 3, { tx = "GNAM!", c = ce })
						local _, list = S.hit(u, B, 2.5, 7 * k, { knock = 4, fx = item.fx, bag = rec })
						for i = 1, #(list or {}) do
							S.status(list[i].u, "slow", 1.5, 0.5, u)
						end
						-- l'elmetto: un mezzo guscio vola in testa
						local helmet = halves[1]
						local fd = G.flatDir(A, B)
						if helmet.Parent then
							S.fly(helmet, helmet.Position, pos + UP * 2.6, 0.3, 2)
						end
						S.say(baby, "ELMETTO!", cs, 0.7)
						G.after(0.35, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							-- carica: striscia d'avviso ferma 0,6 s
							local C0 = pos
							local C1 = S.ground(pos + fd * 12)
							for s = 1, 4 do
								S.warn(C0:Lerp(C1, s / 4), 2, 0.6, ce)
							end
							S.anim(0.6, function(a)
								put(fd, math.sin(a * math.pi * 6) * 0.15)
								if helmet.Parent then
									helmet.CFrame = CFrame.new(pos + UP * 2.6)
								end
							end)
							local seen = {}
							G.after(0.6, function()
								if not (S.alive(rec) and u.alive) then
									return
								end
								S.say(baby, "CARICAAA!", ce, 0.6)
								local last = pos
								S.anim(0.45, function(a)
									pos = C0:Lerp(C1, a)
									put(fd, math.abs(math.sin(a * math.pi * 5)) * 0.4)
									if helmet.Parent then
										helmet.CFrame = CFrame.new(pos + UP * 2.6)
									end
									S.sweep(u, last + UP, pos + UP, 1.8, 8 * k, { knock = 50, up = 25, fx = item.fx, bag = rec }, seen)
									last = pos
								end, function()
									S.fx("poof", { pos = pos, r = 2, c = cs })
									if baby.Parent then
										S.fade(baby, 0.4)
									end
									if helmet.Parent then
										S.fade(helmet, 0.4)
									end
								end)
							end, "firma")
						end, "firma")
					end, "firma")
				end, "firma")
			end, "firma")
		end,
	}
end
