-- ALVEARE (stella H, bomb): lanci l'alveare, che atterra davanti a te e trema tutto ("BZZZ..."). Sul tetto
-- esce l'ape esploratrice e fa la DANZA DELL'ADDOME: un otto a zig-zag che indica il nemico, e a terra si
-- accende la corsia dorata fin da lui. "DI LA'!": lo sciame parte in fila come un fiume giallo lungo la
-- corsia, lo punge, poi gli gira attorno pungendo ancora, e l'alveare scoppia in uno schizzo di miele.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 190, 40)
	local BLACK = Color3.fromRGB(30, 25, 20)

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
			local c = G.fxColor(item.fx, item.colors[2] or GOLD)
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			local H = S.ground(typeof(spot) == "Vector3" and spot or S.front(u, 7))
			local hive = S.model(item, { height = 2.6 * sz })
			S.remove(hive, 4.3)
			local top = H + UP * 2.9 * sz
			S.fly(hive, G.pos(u) + UP * 2, H, 0.45, 5, function()
				if hive.Parent then
					S.fx("thud", { pos = H, r = 2 })
					S.say(hive, "BZZZ...", c, 0.7)
				end
			end, 1)
			local scout = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.5, 0.8), color = c, neon = true, life = 1.6 })
			scout.CFrame = CFrame.new(top)
			local bees = {}
			for i = 1, 7 do
				bees[i] = S.part({ shape = "Ball", size = Vector3.new(0.55, 0.55, 0.55), color = (i % 2 == 0) and BLACK or c, life = 3.8, transp = 1 })
			end
			local P, d
			S.seq({
				-- danza dell'addome: un otto che punta il nemico
				{ 0.5, function()
					if not (S.alive(rec) and u.alive and hive.Parent) then
						return
					end
					local e = S.enemy(u, 45)
					P = S.ground(e and G.pos(e) or (H + S.dir(u, rec.ps.aim) * 12))
					d = G.flatDir(H, P)
					if d.Magnitude < 0.1 then
						d = S.dir(u, rec.ps.aim)
					end
					local side = Vector3.new(-d.Z, 0, d.X)
					S.fx("line", { c = c, from = H + UP * 0.2, to = P + UP * 0.2, w = 1.6 })
					S.warn(P, 3, 0.85, c)
					S.anim(0.8, function(a)
						local ang = a * math.pi * 4
						local wag = math.sin(a * 60) * 0.25
						scout.CFrame = CFrame.new(top + d * math.sin(ang) * 1.2 + side * (math.sin(ang * 0.5) * 0.9 + wag))
					end)
					S.say(top + UP * 1.5, "DI LA'! DI LA'!", c, 0.8)
				end },
				-- il fiume giallo lungo la corsia
				{ 1.35, function()
					if not (P and S.alive(rec) and u.alive) then
						return
					end
					S.remove(scout)
					S.show("label", H + UP * 5, { tx = "SCIAME!", c = c, size = 1.1 })
					local seen = {}
					local a0 = H + UP * 1.5
					local b0 = P + UP * 1.5
					local side = Vector3.new(-d.Z, 0, d.X)
					local last = a0
					S.anim(0.5, function(a)
						for i = 1, #bees do
							local b = bees[i]
							local f = math.clamp(a * 1.4 - i * 0.05, 0, 1)
							b.Transparency = 0
							b.CFrame = CFrame.new(a0:Lerp(b0, f) + side * math.sin(f * 12 + i) * 0.6)
						end
						local p = a0:Lerp(b0, math.min(1, a * 1.1))
						S.sweep(u, last, p, 1.6, 6 * k, { knock = 6, fx = item.fx, bag = rec }, seen)
						last = p
					end)
				end },
				-- girotondo pungente attorno al nemico
				{ 1.9, function()
					if not (P and S.alive(rec)) then
						return
					end
					S.warn(P, 2.6, 0.5, c)
					S.anim(1, function(a)
						for i = 1, #bees do
							local ang = a * math.pi * 5 + i * math.pi * 2 / #bees
							bees[i].CFrame = CFrame.new(P + UP * (1.5 + math.sin(a * 9 + i) * 0.5) + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 2.2)
						end
					end)
					for j = 1, 2 do
						G.after(0.5 * j, function()
							if S.alive(rec) and u.alive then
								S.show("label", P + UP * 4, { tx = "PIC!", c = c, size = 0.7 })
								S.hit(u, P, 2.6, 2 * k, { knock = 0, fx = item.fx, bag = rec })
							end
						end, "punture")
					end
				end },
				-- l'alveare scoppia in miele
				{ 3.0, function()
					if hive.Parent then
						S.show("props", H + UP * 2, { mode = "ball", c = GOLD, n = 10, size = 0.5 })
						S.fx("pop", { c = GOLD, pos = H + UP, r = 3 })
						S.fade(hive, 0.3)
					end
					for i = 1, #bees do
						if bees[i].Parent then
							S.fade(bees[i], 0.5)
						end
					end
				end },
			})
		end,
	}
end
