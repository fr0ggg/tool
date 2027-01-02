-- PALLINA DI NATALE (stella G, bomba): sopra il nemico si srotola un FESTONE luccicante appeso a due ganci
-- nel vuoto, con le palline che dondolano... e sopra ci cammina in equilibrio un GATTINO curioso. Arriva a
-- ogni pallina, la guarda, e "TIC!": una zampata e giu' (sotto ogni pallina prima si accende il cerchietto).
-- Le palline si frantumano in schegge colorate che fanno girare la testa. All'ultima, la piu' grossa, il
-- gattino non resiste: "MIAO!", ci salta sopra e piombano giu' tutti e due sul nemico.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(220, 30, 40)
	local GOLD = Color3.fromRGB(255, 200, 60)
	local SILVER = Color3.fromRGB(210, 215, 225)
	local CAT = Color3.fromRGB(240, 150, 60)
	local N = 4

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 5
			rec.expires = G.now() + 5
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local cols = { item.colors[1] or RED, item.colors[2] or GOLD, item.colors[3] or SILVER }
			local fxc = G.fxColor(item.fx, cols[2])
			local sz = math.clamp(item.size or 1, 0.8, 1.6)
			S.say(u.model, "ADDOBBIAMO!", cols[2], 0.8)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = e and S.ground(G.pos(e)) or S.ground(spot)
				local side = G.flatDir(G.pos(u), P)
				side = Vector3.new(-side.Z, 0, side.X)
				local H = 9
				local W = 9 * sz
				local L = 3.8
				local a0 = P - side * W / 2 + UP * H
				local garland = S.part({ size = Vector3.new(0.5, 0.5, W), color = cols[2], neon = true, cf = CFrame.lookAt(P + UP * H, P + UP * H + side), life = L })
				local hooks = {
					S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = SILVER, mat = "Metal", pos = a0, life = L }),
					S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = SILVER, mat = "Metal", pos = a0 + side * W, life = L }),
				}
				-- 4 palline piccole e la grossa al centro (5 in tutto)
				local F = { 0.12, 0.3, 0.7, 0.88, 0.5 }
				local balls, threads, spots, cut = {}, {}, {}, {}
				for i = 1, N + 1 do
					local big = (i == N + 1)
					spots[i] = big and P or S.ground(P + side * (F[i] - 0.5) * W * 0.8)
					balls[i] = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3) * sz * (big and 1.8 or 1), color = cols[(i - 1) % 3 + 1], mat = "Glass", transp = 0.1, life = L })
					threads[i] = S.part({ size = Vector3.new(0.08, 2, 0.08), color = cols[2], life = L })
				end
				local cat = S.prop("quad", "cat", { CAT, Color3.fromRGB(255, 245, 235) }, 1.6)
				S.remove(cat, L)
				local cs = { f = 0, ride = nil }
				S.loop(function(dt, t)
					if not garland.Parent then
						return false
					end
					for i = 1, N + 1 do
						if not cut[i] and balls[i].Parent then
							local hang = a0 + side * F[i] * W
							local bp = hang - UP * ((i == N + 1) and 3 or 2.4) + Vector3.new(math.sin(t * 4 + i) * 0.4, 0, 0)
							balls[i].CFrame = CFrame.new(bp)
							threads[i].CFrame = CFrame.lookAt((hang + bp) / 2, bp) * CFrame.Angles(math.pi / 2, 0, 0)
						end
					end
					if cat.Parent and not cs.ride then
						S.place(cat, CFrame.lookAt(a0 + side * cs.f * W + UP * 0.3, a0 + side * (cs.f + 1) * W + UP * 0.3) * CFrame.Angles(0, 0, math.sin(t * 8) * 0.12))
					end
					return t < 3.7
				end, L)
				local function walkTo(f, dur)
					local f0 = cs.f
					S.anim(dur, function(a)
						cs.f = f0 + (f - f0) * a
					end)
				end
				S.say(cat, "MIAO?", CAT, 0.6)
				local function swat(i, t0)
					G.after(t0 - 0.3, function()
						walkTo(F[i], 0.3)
					end, "palline gatto")
					G.after(t0, function()
						S.warn(spots[i], 2.4 * sz, 0.6, fxc)
						S.say(cat, "...", CAT, 0.4)
					end, "palline avviso")
					G.after(t0 + 0.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						cut[i] = true
						S.remove(threads[i])
						local b = balls[i]
						S.show("label", b.Position + UP * 1.5, { tx = "TIC!", c = CAT, size = 0.6 })
						S.fly(b, b.Position, spots[i] + UP * 0.6, 0.2, 0, function()
							S.remove(b)
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("props", spots[i] + UP, { mode = "wedge", c = b.Color, n = 7, size = 0.35 })
							S.show("sparkle", spots[i] + UP, { c = cols[2], n = 6 })
							local _, list = S.hit(u, spots[i], 2.4 * sz, 3.5 * k, { knock = 12, fx = item.fx, bag = rec })
							for j = 1, #list do
								S.status(list[j].u, "confuse", 1.2, 1, u)
							end
						end)
					end, "palline zampata")
				end
				for i = 1, N do
					swat(i, 0.55 + (i - 1) * 0.45)
				end
				-- finale: il gattino salta sulla pallina grossa
				local tEnd = 0.55 + N * 0.45
				G.after(tEnd - 0.2, function()
					walkTo(0.5, 0.2)
				end, "palline gatto")
				G.after(tEnd, function()
					S.warn(P, 3.6 * sz, 0.65, cols[1])
					S.say(cat, "MIAO!", CAT, 0.6)
				end, "palline avviso grande")
				G.after(tEnd + 0.65, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local b = balls[N + 1]
					cut[N + 1] = true
					cs.ride = true
					S.remove(threads[N + 1])
					S.remove(hooks[1])
					S.remove(hooks[2])
					S.fade(garland, 0.4)
					local top = b.Position
					S.anim(0.25, function(a)
						local p = top:Lerp(P + UP * 1.2, a * a)
						if b.Parent then
							b.CFrame = CFrame.new(p)
						end
						if cat.Parent then
							S.place(cat, CFrame.new(p + UP * 1.4))
						end
					end, function()
						S.remove(b)
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 5, { tx = "PATATRAC!", c = cols[2], size = 1.1 })
						S.show("confetti", P + UP * 2, { c = cols[1], c2 = cols[2], n = 14 })
						local _, list = S.hit(u, P, 3.6 * sz, 6 * k, { knock = 16, up = 6, fx = item.fx, bag = rec })
						for j = 1, #(list or {}) do
							S.status(list[j].u, "confuse", 1.4, 1, u)
						end
						if cat.Parent then
							S.fly(cat, P + UP * 1.4, P + side * 6, 0.5, 4, function()
								S.fade(cat, 0.3)
							end)
						end
					end)
				end, "palline finale")
			end, "palline")
		end,
	}
end
