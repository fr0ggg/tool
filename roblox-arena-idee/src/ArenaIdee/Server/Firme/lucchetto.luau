-- LUCCHETTO (stella F, lancio): lanci un lucchettone ad arco verso il nemico; a terra il cerchio avvisa.
-- Atterrando sgancia una catena che gli gira attorno e si chiude con un "CLICK!": resta bloccato sul posto
-- mentre sopra la sua testa girano le rotelline della combinazione. Poi da te parte una chiavona d'oro,
-- si infila nel lucchetto, gira... "CLACK!": la catena salta via a pezzi e lo sbalza lontano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(175, 180, 190)
	local GOLD = Color3.fromRGB(240, 195, 60)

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
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			local c1 = item.colors[1] or STEEL
			local c2 = item.colors[2] or GOLD
			local cfx = G.fxColor(item.fx, c2)
			local R = 4 * sz
			local lock = S.model(item, { height = 1.8 * sz })
			S.remove(lock, 4.5)
			local from = G.pos(u) + UP * 3
			S.place(lock, CFrame.new(from))
			S.say(u.model, "CHIUDO!", c2, 0.6)
			local at, victim = nil, nil
			local links = {}
			local ring, ringOn = 0, false
			S.seq({
				-- 1) il lancio ad arco (mira bloccata a 0,2 s)
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local t = S.enemy(u, 50)
					at = S.ground(t and G.pos(t) or (spot or S.front(u, 16)))
					S.warn(at, R, 0.8, cfx)
					S.fly(lock, G.pos(u) + UP * 3, at + UP * 5, 0.8, 6, nil, 2)
				end },
				-- 2) CLICK: la catena si chiude
				{ 1.0, function()
					if not (S.alive(rec) and u.alive and at) then
						return
					end
					S.show("label", at + UP * 6, { tx = "CLICK!", c = c2 })
					S.fx("pop", { pos = at + UP * 2, r = 2, c = c1 })
					local _, list = S.hit(u, at, R, 6 * k, { knock = 0, stun = 1.6, fx = item.fx, bag = rec })
					victim = list and list[1] and list[1].u
					for i = 1, 8 do
						links[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 0.9, 0.9), color = c1, mat = "Metal", life = 3 })
					end
					ringOn = true
					S.show("glyphs", at + UP * 6, { tx = "0123456789", c = c2, n = 6, mode = "spin", dur = 1.3 })
				end },
				-- 3) la chiavona parte (avviso fermo dove sta la catena)
				{ 1.6, function()
					if not (S.alive(rec) and u.alive and at) then
						return
					end
					if victim and victim.alive then
						at = S.ground(G.pos(victim))
					end
					S.warn(at, R + 1, 0.8, cfx)
					local key = S.prop("key", "key", { c2, c2 }, 2.4 * sz)
					S.remove(key, 1.6)
					local k0 = G.pos(u) + UP * 4
					local goal = at + UP * 5
					local d = G.flatDir(k0, goal)
					S.anim(0.5, function(a)
						if key.Parent then
							S.place(key, S.face(k0:Lerp(goal - d * 1.5, S.ease.inOut(a)), d) * CFrame.Angles(0, 0, a * 6))
						end
					end, function()
						if key.Parent then
							S.say(key, "GIRA...", c2, 0.4)
							S.anim(0.25, function(a)
								if key.Parent then
									S.place(key, S.face(goal - d * 1.5, d) * CFrame.Angles(0, 0, math.pi / 2 * a))
								end
							end)
						end
					end)
				end },
				-- 4) CLACK: la catena salta
				{ 2.4, function()
					ringOn = false
					if lock.Parent then
						S.fade(lock, 0.4)
					end
					if not (S.alive(rec) and u.alive and at) then
						return
					end
					S.show("label", at + UP * 6, { tx = "CLACK!", c = c2, size = 1.3 })
					S.flash(at + UP * 2, c2, R)
					S.hit(u, at, R + 1, 9 * k, { knock = 70, up = 30, fx = item.fx, bag = rec })
					for i = 1, #links do
						local l = links[i]
						if l.Parent then
							local p0 = l.Position
							local ang = (i / #links) * math.pi * 2
							S.fly(l, p0, S.ground(p0 + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 8), 0.5, 3, function()
								S.remove(l)
							end, 2)
						end
					end
				end },
			})
			-- la catena gira attorno al bersaglio e si stringe
			S.loop(function(dt, t)
				if not S.alive(rec) or t > 4 then
					return false
				end
				if ringOn and at then
					ring = math.min(1, ring + dt * 4)
					local c = at
					if victim and victim.alive then
						c = G.pos(victim) - UP * 1.5
					end
					local r = 2.2 * sz + (1 - ring) * 3
					for i = 1, #links do
						local a = (i / #links) * math.pi * 2 + t * 4
						if links[i].Parent then
							links[i].CFrame = CFrame.new(c + Vector3.new(math.cos(a) * r, 1.5 + (i % 2) * 0.4, math.sin(a) * r)) * CFrame.Angles(0, -a, 0)
						end
					end
					if lock.Parent then
						S.place(lock, CFrame.new(c + UP * 4.5) * CFrame.Angles(0, t * 2, 0))
					end
				end
				return true
			end, 4.2)
		end,
	}
end
