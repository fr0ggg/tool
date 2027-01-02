-- TARALLI (stella K, throw): il tarallo boomerang che torna a casa resta. In piu' partono DUE taralli giganti
-- che girano attorno al nemico in versi opposti, come due boomerang impazziti ("VAI E TORNA!"), lungo il
-- cerchio d'avviso. Giro dopo giro la spirale si stringe, chi ci passa in mezzo prende una botta, e al centro
-- si scontrano proprio su di lui: "CROC!". Si spezzano e le briciole coi semini schizzano tutto attorno.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DOUGH = Color3.fromRGB(225, 185, 120)
	local GOLD = Color3.fromRGB(200, 140, 50)
	local SEED = Color3.fromRGB(110, 120, 60)
	local N = 8

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.4
			rec.expires = G.now() + 3.4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local s = math.clamp(item.size or 1, 0.8, 1.5)
			local c1 = item.colors[1] or DOUGH
			local c2 = item.colors[2] or GOLD
			local c = G.fxColor(item.fx, c2)
			local fwd = dir or S.dir(u, rec.ps.aim)
			local A = G.pos(u) + fwd * 2 + UP * 2
			local rings = {}
			for j = 1, 2 do
				local r = { beads = {}, pos = A, spin = 0 }
				for i = 1, N do
					r.beads[i] = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1) * s, color = (i % 2 == 0) and c2 or c1, mat = "Sand", life = 3.2 })
				end
				rings[j] = r
			end
			local RR = 1.5 * s
			local broken = false
			S.loop(function(dt, t)
				if not S.alive(rec) or broken then
					return false
				end
				for j = 1, 2 do
					local r = rings[j]
					r.spin = r.spin + dt * 12 * (j == 1 and 1 or -1)
					for i = 1, N do
						local a = r.spin + i * math.pi * 2 / N
						local b = r.beads[i]
						if b.Parent then
							b.CFrame = CFrame.new(r.pos + Vector3.new(math.cos(a), 0, math.sin(a)) * RR + UP * math.sin(a * 2 + t * 10) * 0.15)
						end
					end
				end
				return true
			end, 3.2)
			S.say(A + UP * 2, "VAI E TORNA!", c1, 0.8)
			local P
			S.seq({
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 55)
					P = S.ground(e and G.pos(e) or (A + fwd * 18))
					S.warn(P, 7.5, 1.45, c)
					local seen = { {}, {} }
					local last = { rings[1].pos, rings[2].pos }
					S.anim(1.45, function(a)
						for j = 1, 2 do
							local sgn = (j == 1) and 1 or -1
							local ang = sgn * a * math.pi * 4 + (j - 1) * math.pi
							local rad = 7 * (1 - S.ease.inOut(a))
							local orbit = P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * rad + UP * 2.5
							local p = (a < 0.25) and A:Lerp(orbit, a / 0.25) or orbit
							rings[j].pos = p
							if a > 0.3 and u.alive then
								S.sweep(u, last[j], p, 1.2 * s, 3 * k, { knock = 6, fx = item.fx, bag = rec }, seen[j])
							end
							last[j] = p
						end
					end)
				end },
				{ 1.65, function()
					if not (S.alive(rec) and P) then
						return
					end
					S.show("label", P + UP * 7, { tx = "CROC!", c = c2, size = 1.4 })
					S.shake(P, 0.7)
					S.fx("pop", { c = c1, pos = P + UP * 2.5, r = 3 })
					if u.alive then
						S.hit(u, P, 3.5, 9 * k, { knock = 8, stun = 0.7, fx = item.fx, bag = rec })
					end
					S.warn(P, 6, 0.6, c)
				end },
				{ 2.25, function()
					if not (S.alive(rec) and P) then
						return
					end
					S.show("label", P + UP * 6, { tx = "BRICIOLE!", c = c1, size = 1 })
					S.show("props", P + UP * 2, { c = SEED, n = 12, mode = "cube", dur = 0.6 })
					broken = true
					for j = 1, 2 do
						for i = 1, N do
							local b = rings[j].beads[i]
							if b.Parent then
								local a = i * math.pi * 2 / N + j
								local to = S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * (4 + j * 1.5))
								S.fly(b, b.Position, to + UP * 0.5, 0.35, 3, function()
									S.fade(b, 0.3)
								end)
							end
						end
					end
					if u.alive then
						S.hit(u, P, 6, 4 * k, { knock = 18, up = 8, fx = item.fx, bag = rec })
					end
				end },
			})
		end,
	}
end
