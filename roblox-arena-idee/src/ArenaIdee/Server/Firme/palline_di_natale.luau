-- PALLINA DI NATALE (stella G, bomba): sopra il nemico si srotola un FESTONE luccicante appeso a due
-- ganci nel vuoto, con cinque palline che dondolano. Sotto ogni pallina si accende un cerchietto (l'avviso)
-- e i fili si spezzano uno dopo l'altro, "TIC!": le palline cadono e si frantumano in schegge colorate
-- che fanno girare la testa. Alla fine cade anche il festone e avvolge chi c'e' sotto: "IMPACCHETTATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(220, 30, 40)
	local GOLD = Color3.fromRGB(255, 200, 60)
	local SILVER = Color3.fromRGB(210, 215, 225)
	local N = 5

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 6
			rec.expires = G.now() + 6
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local cols = { item.colors[1] or RED, item.colors[2] or GOLD, item.colors[3] or SILVER }
			local fxc = G.fxColor(item.fx, cols[2])
			local sz = math.clamp(item.size or 1, 0.8, 1.6)
			S.say(u.model, "ADDOBBIAMO!", cols[2], 0.8)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = e and S.ground(G.pos(e)) or S.ground(spot)
				local side = G.flatDir(G.pos(u), P)
				side = Vector3.new(-side.Z, 0, side.X)
				local H = 9
				local W = 8 * sz
				local a0 = P - side * W / 2 + UP * H
				local b0 = P + side * W / 2 + UP * H
				local garland = S.part({ size = Vector3.new(0.5, 0.5, 0.1), color = cols[2], neon = true, life = 3.6 })
				local hooks = {
					S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = SILVER, mat = "Metal", pos = a0, life = 3.6 }),
					S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = SILVER, mat = "Metal", pos = b0, life = 3.6 }),
				}
				local unroll, sag = 0, 0
				local balls, threads, spots, cut = {}, {}, {}, {}
				for i = 1, N do
					local f = (i - 0.5) / N
					spots[i] = S.ground(P + side * (f - 0.5) * W + Vector3.new(0, 0, (i % 2 == 0) and 1.2 or -1.2))
					balls[i] = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3) * sz, color = cols[(i - 1) % 3 + 1], mat = "Glass", transp = 1, life = 3.6 })
					threads[i] = S.part({ size = Vector3.new(0.08, 2, 0.08), color = cols[2], transp = 1, life = 3.6 })
				end
				-- il festone si srotola, poi dondola con le palline
				S.anim(0.4, function(a)
					unroll = a
				end)
				S.loop(function(dt, t)
					if not garland.Parent then
						return false
					end
					local len = W * unroll
					local mid = a0 + side * len / 2 - UP * sag
					garland.Size = Vector3.new(0.5, 0.5, math.max(0.1, len))
					garland.CFrame = CFrame.lookAt(mid, mid + side)
					for i = 1, N do
						local f = (i - 0.5) / N
						if not cut[i] and f <= unroll and balls[i].Parent then
							local hang = a0 + side * f * W - UP * sag
							local sw = math.sin(t * 4 + i) * 0.4
							local bp = hang - UP * 2.4 + Vector3.new(sw, 0, 0)
							balls[i].Transparency = 0.1
							threads[i].Transparency = 0
							balls[i].CFrame = CFrame.new(bp)
							threads[i].CFrame = CFrame.lookAt((hang + bp) / 2, bp) * CFrame.Angles(math.pi / 2, 0, 0)
						end
					end
					return t < 3.5
				end, 3.6)
				S.say(P + UP * (H + 2), "DIN DON!", cols[1], 0.7)
				for i = 1, N do
					local t0 = 0.5 + (i - 1) * 0.22
					G.after(t0, function()
						S.warn(spots[i], 2.4 * sz, 0.6, fxc)
					end, "palline")
					G.after(t0 + 0.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						cut[i] = true
						S.remove(threads[i])
						local b = balls[i]
						S.show("label", b.Position + UP, { tx = "TIC!", c = SILVER, size = 0.5 })
						S.fly(b, b.Position, spots[i] + UP * 0.6, 0.2, 0, function()
							S.remove(b)
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("props", spots[i] + UP, { mode = "wedge", c = b.Color, n = 7, size = 0.35 })
							S.show("sparkle", spots[i] + UP, { c = cols[2], n = 6 })
							local _, list = S.hit(u, spots[i], 2.4 * sz, 3.5 * k, { knock = 15, fx = item.fx, bag = rec })
							for j = 1, #list do
								S.status(list[j].u, "confuse", 1.2, 1, u)
							end
						end)
					end, "palline")
				end
				-- finale: cade il festone
				local tEnd = 0.5 + N * 0.22 + 0.7
				G.after(tEnd, function()
					S.warn(P, W / 2, 0.6, cols[1])
				end, "palline")
				G.after(tEnd + 0.6, function()
					S.remove(hooks[1])
					S.remove(hooks[2])
					S.anim(0.25, function(a)
						sag = H * a
					end, function()
						S.fade(garland, 0.6)
					end)
					if not (S.alive(rec) and u.alive) then
						return
					end
					G.after(0.25, function()
						S.show("label", P + UP * 4, { tx = "IMPACCHETTATO!", c = cols[2], size = 1.1 })
						S.show("confetti", P + UP * 2, { c = cols[1], c2 = cols[2], n = 14 })
						S.hit(u, P, W / 2, 6 * k, { knock = 0, slow = 2, fx = item.fx, bag = rec })
					end, "palline")
				end, "palline")
			end, "palline")
		end,
	}
end
