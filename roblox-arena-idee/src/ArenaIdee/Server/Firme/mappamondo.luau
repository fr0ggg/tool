-- MAPPAMONDO (stella G, lancio): davanti a te spunta il mappamondo e gira all'impazzata ("DOVE SI VA?").
-- Si ferma di colpo e una puntina rossa gigante vola a piantarsi sul nemico: "QUI!". Per terra si disegna
-- la ROTTA tratteggiata, un trattino alla volta, dal mappamondo fino alla puntina (l'avviso). Poi il globo
-- salta giu' e rotola lungo la rotta saltellando, cancellando i trattini: in fondo "GIRO DEL MONDO!", un
-- rimbalzo che travolge e fa girare la testa a chi c'e'.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SEA = Color3.fromRGB(60, 140, 220)
	local PIN = Color3.fromRGB(230, 40, 40)
	local ND = 9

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
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or SEA)
			local R = 5 * math.clamp(item.size or 1, 0.8, 1.5)
			local face = dir or S.dir(u)
			local start = S.ground(G.pos(u) + face * 4)
			local globe = S.model(item, { height = 3.2 })
			S.remove(globe, 3.8)
			local gpos = start + UP * 1.6
			local spinning, roll, rdir = true, 0, face
			S.fx("spawn", { c = c, pos = start, r = 2 })
			S.say(globe, "DOVE SI VA?", c, 0.8)
			S.loop(function(dt, t)
				if not globe.Parent then
					return false
				end
				if spinning then
					roll = roll + dt * (14 - t * 10)
					S.place(globe, CFrame.lookAt(gpos, gpos + face) * CFrame.Angles(0, roll, 0))
				else
					S.place(globe, CFrame.lookAt(gpos, gpos + rdir) * CFrame.Angles(-roll, 0, 0))
				end
				return true
			end, 3.8)
			local P, dashes = nil, {}
			S.seq({
				{ 0.35, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 50)
					P = S.ground(e and G.pos(e) or (spot or S.front(u, 16)))
					rdir = G.flatDir(start, P)
					-- la puntina gigante vola dal globo e si pianta
					local head = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = PIN, life = 2.6 })
					local needle = S.part({ size = Vector3.new(0.2, 2.4, 0.2), color = Color3.fromRGB(200, 200, 210), mat = "Metal", life = 2.6 })
					S.anim(0.35, function(a)
						local p = gpos:Lerp(P + UP * 2.4, a) + UP * (5 * 4 * a * (1 - a))
						head.CFrame = CFrame.new(p + UP * 1.2)
						needle.CFrame = CFrame.new(p)
					end, function()
						S.show("label", P + UP * 6, { tx = "QUI!", c = PIN, size = 1 })
						S.fx("thud", { pos = P, r = 2 })
					end)
					S.warn(P, R, 1.6, c)
					-- la rotta tratteggiata, un trattino alla volta
					local len = (P - start).Magnitude
					for i = 1, ND do
						G.after(0.05 * i, function()
							if not S.alive(rec) then
								return
							end
							local p = start:Lerp(P, i / (ND + 1)) + UP * 0.08
							dashes[i] = S.part({ size = Vector3.new(0.7, 0.12, math.max(0.6, len / (ND * 2.2))), cf = CFrame.lookAt(p, p + rdir), color = c, neon = true, life = 2 })
						end, "mappamondo rotta")
					end
				end },
				{ 1.0, function()
					if not (P and S.alive(rec) and u.alive) then
						return
					end
					spinning = false
					S.say(globe, "SI PARTE!", c, 0.6)
					local seen, prev = {}, gpos
					local from = gpos
					S.anim(0.9, function(a)
						local hop = math.abs(math.sin(a * math.pi * 3)) * 3
						gpos = from:Lerp(P + UP * 1.6, a) + UP * hop
						roll = roll + 0.35
						local idx = math.floor(a * (ND + 1))
						if dashes[idx] and dashes[idx].Parent then
							S.remove(dashes[idx])
						end
						if u.alive then
							S.sweep(u, prev, gpos, 2, 4 * k, { knock = 12, fx = item.fx, bag = rec }, seen)
						end
						prev = gpos
					end, function()
						if not (u.alive and S.alive(rec)) then
							return
						end
						S.show("label", P + UP * 6, { tx = "GIRO DEL MONDO!", c = c, size = 1.2 })
						S.fx("quake", { pos = P, r = R })
						S.show("glyphs", P + UP * 3, { tx = "?@!", c = c, n = 6, mode = "orbit", dur = 1 })
						local _, list = S.hit(u, P, R, 12 * k, { knock = 30, up = 12, fx = item.fx, bag = rec })
						for j = 1, #(list or {}) do
							S.status(list[j].u, "confuse", 2, 1, u)
						end
						S.fade(globe, 0.5)
					end)
				end },
			})
		end,
	}
end
