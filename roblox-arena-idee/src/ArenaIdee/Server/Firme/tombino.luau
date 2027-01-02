-- TOMBINO (stella E, trappola): "CLANG!" sollevi il tombino di ghisa davanti a te e lo lanci come un disco
-- che gira piatto verso il nemico (cerchi d'avviso sulla sua strada); poi torna indietro come un boomerang.
-- Il buco nero resta aperto: chi ci cade dentro fa "GLU GLU", l'acqua ribolle (avviso) e un getto lo
-- rispara in alto: "SPLASH!". Alla fine il tombino si richiude da solo sul buco: "CLONK!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local IRON = Color3.fromRGB(85, 88, 95)
	local WATER = Color3.fromRGB(90, 170, 230)
	local FLAT = CFrame.Angles(0, 0, math.pi / 2)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 7
			rec.expires = G.now() + 7
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c = item.colors[1] or IRON
			local wc = G.fxColor(item.fx, WATER)
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			dir = dir or S.dir(u)
			local holeAt = S.ground(G.pos(u) + dir * 4)
			local R = 1.8 * sz
			S.part({ shape = "Cylinder", size = Vector3.new(0.1, R * 2 + 0.6, R * 2 + 0.6), color = c, mat = "Metal", cf = CFrame.new(holeAt + UP * 0.04) * FLAT, life = 7 })
			local hole = S.part({ shape = "Cylinder", size = Vector3.new(0.12, R * 2, R * 2), color = Color3.fromRGB(12, 12, 18), cf = CFrame.new(holeAt + UP * 0.08) * FLAT, life = 7 })
			local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.35, R * 2, R * 2), color = c, mat = "Metal", cf = CFrame.new(holeAt + UP * 0.3) * FLAT, life = 7 })
			S.say(disc, "CLANG!", c, 0.8)
			S.fx("uproot", { pos = holeAt, r = R + 1 })
			local hand = G.pos(u) + UP * 1 + dir * 1.5
			S.anim(0.5, function(a)
				if disc.Parent then
					disc.CFrame = CFrame.new(holeAt:Lerp(hand, S.ease.out(a))) * CFrame.Angles(a * 1.2, 0, 0) * FLAT
				end
			end)
			local aimP
			S.seq({
				{ 0.25, function()
					local e = S.enemy(u, 45)
					aimP = e and S.ground(G.pos(e)) or S.ground(G.pos(u) + dir * 20)
					for i = 1, 3 do
						S.warn(hand:Lerp(aimP, i / 3) * Vector3.new(1, 0, 1) + Vector3.new(0, aimP.Y, 0), i == 3 and 3.2 or 2, 0.75, c)
					end
				end },
				{ 1.0, function()
					if not (S.alive(rec) and u.alive and disc.Parent) then
						return
					end
					-- il disco: andata e ritorno, gira piatto
					local from = disc.Position
					local far = aimP + UP * 2.2 + G.flatDir(from, aimP) * 4
					local back = holeAt + G.flatDir(holeAt, from) * (R * 2 + 1) + UP * R
					local seen, seen2, last = {}, {}, from
					S.anim(1.1, function(a)
						if not disc.Parent then
							return
						end
						local p
						if a < 0.5 then
							p = from:Lerp(far, S.ease.out(a * 2))
						else
							p = far:Lerp(back, S.ease.inOut((a - 0.5) * 2)) + UP * math.sin((a - 0.5) * 2 * math.pi) * 2
						end
						disc.CFrame = CFrame.new(p) * CFrame.Angles(0, a * 40, 0) * FLAT
						if u.alive then
							if a < 0.5 then
								S.sweep(u, last, p, 2.2, 7 * k, { knock = 40, stun = 0.4, fx = item.fx, bag = rec }, seen)
							else
								S.sweep(u, last, p, 2, 3 * k, { knock = 25, fx = item.fx, bag = rec }, seen2)
							end
						end
						last = p
					end, function()
						if disc.Parent then
							disc.CFrame = CFrame.new(back) -- in piedi sul bordo
						end
					end)
				end },
			})
			-- il buco: chi ci cade viene risparato in alto dall'acqua
			local caught = {}
			S.loop(function(dt, t)
				if not (S.alive(rec) and hole.Parent and u.alive) or t > 5.6 then
					return false
				end
				if t < 0.6 then
					return true
				end
				local list = S.targets(u.team, holeAt, R)
				for i = 1, #list do
					local e = list[i].u
					if not caught[e] then
						caught[e] = true
						S.status(e, "stun", 1.2, 1, u)
						S.hitOne(u, e, 3 * k, { knock = 0, bag = rec })
						G.pull(e, (holeAt - G.pos(e)) * Vector3.new(1, 0, 1))
						S.show("label", holeAt + UP * 3, { tx = "GLU GLU", c = wc, size = 0.8 })
						S.warn(holeAt, R + 1.2, 0.7, wc)
						S.show("props", holeAt, { mode = "ball", c = wc, n = 6, size = 0.4 })
						G.after(0.7, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.fx("geyser", { c = wc, pos = holeAt, r = R + 1.2 })
							S.show("label", holeAt + UP * 6, { tx = "SPLASH!", c = wc })
							S.hit(u, holeAt, R + 1.2, 7 * k, { knock = 10, up = 90, fx = item.fx, bag = rec })
						end, "tombino")
					end
				end
				return true
			end, 6)
			-- finale: il tombino si richiude
			S.seq({
				{ 5.7, function()
					if not disc.Parent then
						return
					end
					local p0 = disc.Position
					S.anim(0.35, function(a)
						if disc.Parent then
							disc.CFrame = CFrame.new(p0:Lerp(holeAt + UP * 0.2, a)) * CFrame.Angles(0, 0, math.pi / 2 * a)
						end
					end, function()
						S.say(holeAt + UP * 1, "CLONK!", c, 0.7)
						S.remove(hole)
						if disc.Parent then
							S.fade(disc, 0.6)
						end
					end)
				end },
			})
		end,
	}
end
