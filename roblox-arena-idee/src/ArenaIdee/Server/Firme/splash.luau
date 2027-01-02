-- SPLASH (stella F, colpo): sopra il nemico compare una GOCCIA gigante che trema e cade piano piano
-- (il cerchio a terra e' l'avviso). "SPLASH!": esplode in una corona d'acqua che fa saltare chi c'e'
-- sotto. Poi le punte della corona si staccano e ricadono tutte attorno come schizzi: chi e' scappato
-- appena fuori (cerchietti azzurri) si prende lo schizzo in faccia ("CIAF!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(70, 170, 255)
	local N = 8

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4
			rec.expires = G.now() + 4
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or WATER)
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			local R = 6 * sz
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local at = S.ground(e and G.pos(e) or (spot or S.front(u, 15)))
				local drop = S.part({ shape = "Ball", size = Vector3.new(4, 5, 4) * sz, cf = CFrame.new(at + UP * 22), color = c, mat = "Glass", transp = 0.25, life = 1.3 })
				S.warn(at, R, 0.95, c)
				S.say(at + UP * 4, "plic...", c, 0.6)
				S.anim(0.95, function(a)
					if drop.Parent then
						local w = 1 + math.sin(a * 30) * 0.08
						drop.Size = Vector3.new(4 * w, 5 / w, 4 * w) * sz
						drop.CFrame = CFrame.new(at + UP * (22 - 20 * a * a))
					end
				end, function()
					S.remove(drop)
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", at + UP * 6, { tx = "SPLASH!", c = Color3.new(1, 1, 1) })
					S.fx("geyser", { pos = at, r = R, c = c })
					S.show("ring", at, { c = c, r = R + 2, n = 2 })
					S.hit(u, at, R, 11 * k, { knock = 35, up = 50, fx = item.fx, bag = rec })
					-- la corona: punte d'acqua in cerchio che si alzano
					local spikes = {}
					for i = 1, N do
						local ang = i * math.pi * 2 / N
						local p = at + Vector3.new(math.cos(ang), 0, math.sin(ang)) * R * 0.8
						spikes[i] = { ang = ang, base = p, part = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = c, mat = "Glass", transp = 0.2, life = 2.2 }) }
					end
					S.anim(0.35, function(a)
						for i = 1, N do
							local sp = spikes[i]
							if sp.part.Parent then
								local hgt = 0.5 + 4 * S.ease.out(a)
								sp.part.Size = Vector3.new(1, hgt, 1)
								sp.part.CFrame = CFrame.new(sp.base + UP * (hgt / 2)) * CFrame.Angles(math.cos(sp.ang) * 0.3, 0, -math.sin(sp.ang) * 0.3)
							end
						end
					end)
					-- gli schizzi: dove cadranno si accendono i cerchietti (avviso), poi ricadono fuori
					local outR = R + 4
					for i = 1, N do
						local sp = spikes[i]
						sp.to = S.ground(at + Vector3.new(math.cos(sp.ang), 0, math.sin(sp.ang)) * outR)
						S.warn(sp.to, 2.4, 0.9, c)
					end
					local seen = {}
					G.after(0.4, function()
						for i = 1, N do
							local sp = spikes[i]
							if sp.part.Parent then
								sp.part.Size = Vector3.new(0.9, 0.9, 0.9)
								S.fly(sp.part, sp.part.Position + UP * 2, sp.to, 0.5, 5, function()
									S.remove(sp.part)
									if not (S.alive(rec) and u.alive) then
										return
									end
									S.fx("pop", { pos = sp.to, r = 2, c = c })
									local list = S.targets(u.team, sp.to, 2.4)
									for j = 1, #list do
										local o = list[j].u
										if not seen[o] then
											seen[o] = true
											S.show("label", G.pos(o) + UP * 4, { tx = "CIAF!", c = c, size = 0.7 })
											S.hitOne(u, o, 4 * k, { knock = 25, slow = 1, fx = item.fx, bag = rec })
										end
									end
								end)
							end
						end
					end, "splash")
				end)
			end, "splash")
		end,
	}
end
