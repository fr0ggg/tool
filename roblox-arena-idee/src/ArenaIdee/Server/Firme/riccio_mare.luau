-- RICCIO DI MARE (stella H, trap): le spine velenose sparse per terra restano. In piu' tre ricci giganti
-- saltano attorno al nemico e si mettono a triangolo; da ognuno parte una riga viola che passa sopra di
-- lui (l'avviso). "PSST! PSST! PSST!": uno dopo l'altro sparano un aculeo lunghissimo lungo la riga. Poi
-- i tre ricci rotolano al centro e si scontrano in un "PIC!" che punge e sbalza chi e' rimasto in mezzo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local INDIGO = Color3.fromRGB(70, 50, 140)
	local VIOLET = Color3.fromRGB(190, 90, 255)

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
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local c1 = item.colors[1] or INDIGO
			local c = G.fxColor(item.fx, VIOLET)
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			local urch = {}
			local C, V = nil, {}
			local spin = 0
			local function put(i, pos)
				local b = urch[i]
				if not (b and b.ball.Parent) then
					return
				end
				b.ball.CFrame = CFrame.new(pos)
				for j = 1, 3 do
					b.sp[j].CFrame = CFrame.new(pos) * CFrame.Angles(spin + j, j * 1.1, spin * 0.7)
				end
			end
			S.seq({
				-- tre ricci saltano attorno al nemico
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 45)
					C = S.ground(e and G.pos(e) or S.ground(spot))
					local a0 = math.random() * math.pi * 2
					for i = 1, 3 do
						local a = a0 + i * math.pi * 2 / 3
						V[i] = S.ground(C + Vector3.new(math.cos(a), 0, math.sin(a)) * 6.5) + UP * 0.9 * sz
						local b = { sp = {} }
						b.ball = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8) * sz, color = c1, mat = "Slate", life = 3.3 })
						for j = 1, 3 do
							b.sp[j] = S.part({ size = Vector3.new(0.2, 0.2, 3.4) * sz, color = item.colors[2] or c, life = 3.3 })
						end
						urch[i] = b
						local from = G.pos(u) + UP * 2
						S.anim(0.5, function(t)
							put(i, from:Lerp(V[i], t) + UP * (6 * 4 * t * (1 - t)))
						end)
					end
					S.say(C + UP * 4, "PUNTA... PUNTA...", c, 0.8)
				end },
				-- righe d'avviso dal riccio al lato opposto, passando sul nemico
				{ 0.75, function()
					if not (C and S.alive(rec)) then
						return
					end
					S.warn(C, 2.5, 0.9, c)
					for i = 1, 3 do
						S.fx("line", { c = c, from = V[i] - UP * 0.7, to = C + (C - V[i]) * 0.5, w = 0.4 })
					end
					S.loop(function(dt, t)
						if not urch[1].ball.Parent or t > 2.2 then
							return false
						end
						spin = spin + dt * 3
						for i = 1, 3 do
							put(i, V[i] + UP * math.abs(math.sin(t * 6 + i)) * 0.3)
						end
						return t < 1.5
					end, 2.3)
				end },
				-- PSST! tre aculei in fila
				{ 1.65, function()
					if not (C and S.alive(rec)) then
						return
					end
					for i = 1, 3 do
						G.after((i - 1) * 0.15, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							local a = V[i]
							local b = C + (C - V[i]) * 0.5 + UP * 0.9
							local f = G.flatDir(a, b)
							local needle = S.part({ shape = "Wedge", size = Vector3.new(0.3, 0.3, 2.6), color = c, neon = true, life = 0.5 })
							local seen, last = {}, a
							S.show("label", a + UP * 2.5, { tx = "PSST!", c = c, size = 0.7 })
							S.anim(0.22, function(t)
								local p = a:Lerp(b, t)
								needle.CFrame = CFrame.lookAt(p, p + f)
								S.sweep(u, last, p, 1.4, 4 * k, { knock = 8, fx = item.fx, bag = rec }, seen)
								last = p
							end, function()
								S.remove(needle)
							end)
						end, "aculeo")
					end
				end },
				-- i ricci rotolano al centro: PIC!
				{ 2.3, function()
					if not (C and S.alive(rec)) then
						return
					end
					S.warn(C, 3, 0.6, c)
					for i = 1, 3 do
						local from = V[i]
						S.anim(0.6, function(t)
							spin = spin + 0.2
							put(i, from:Lerp(C + UP * 0.9 * sz, t * t))
						end)
					end
				end },
				{ 2.9, function()
					if not (C and S.alive(rec)) then
						return
					end
					S.show("label", C + UP * 5, { tx = "PIC!", c = c, size = 1.2 })
					S.show("props", C + UP, { mode = "wedge", c = c, n = 10, size = 0.35 })
					S.hit(u, C, 3, 5 * k, { knock = 25, up = 12, fx = item.fx, bag = rec })
					for i = 1, 3 do
						local b = urch[i]
						if b and b.ball.Parent then
							S.fade(b.ball, 0.4)
							for j = 1, 3 do
								S.fade(b.sp[j], 0.4)
							end
						end
					end
				end },
			})
		end,
	}
end
