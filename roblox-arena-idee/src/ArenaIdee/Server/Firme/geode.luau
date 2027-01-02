-- GEODE (stella H, bomb): un sasso grigio e bruttino rotola ad arco ai piedi del nemico ("TUNK!").
-- Una crepa viola si accende, il sasso si apre in due come un libro e dentro brillano i cristalli:
-- "OOOH, BRILLA!". A terra si disegna una stella di strisce e le schegge di cristallo partono tutte
-- insieme lungo le punte ("TING TING TING!"); poi le due meta' si richiudono di scatto: "CLAC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STONE = Color3.fromRGB(130, 125, 120)
	local LILAC = Color3.fromRGB(190, 120, 255)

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
			local c = G.fxColor(item.fx, item.colors[1] or LILAC)
			local shell = item.colors[2] or STONE
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			local N = math.clamp(4 + (item.count or 1) * 2, 6, 8)
			local P, d
			local halves, gems = {}, {}
			local st = { open = 0 }
			local function put()
				if not P then
					return
				end
				local base = S.face(P, d)
				for i = 1, 2 do
					local s = (i == 1) and 1 or -1
					local hinge = base * CFrame.new(s * 0.1, 0, 0)
					local cf = hinge * CFrame.Angles(0, 0, s * math.rad(-80) * st.open) * CFrame.new(s * 1.2 * sz, 1.2 * sz, 0)
					if halves[i] and halves[i].Parent then
						halves[i].CFrame = cf
					end
				end
			end
			S.seq({
				-- il sasso vola ai piedi del nemico
				{ 0.2, function()
					local e = S.enemy(u, 55)
					P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 16))
					d = G.flatDir(G.pos(u), P)
					S.warn(P, 3, 0.6, c)
					local rock = S.model(item, { height = 2.6 * sz })
					S.remove(rock, 1)
					S.fly(rock, G.pos(u) + UP * 2, P + UP * 1.2, 0.6, 7, function()
						S.remove(rock)
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 5, { tx = "TUNK!", c = shell, size = 0.8 })
						S.fx("thud", { pos = P, r = 2 })
						S.hit(u, P, 3, 5 * k, { knock = 10, fx = item.fx, bag = rec })
						for i = 1, 2 do
							halves[i] = S.part({ size = Vector3.new(2.4, 2.4, 2.4) * sz, color = shell, mat = "Slate", life = 3.4 })
						end
						for i = 1, N do
							gems[i] = S.part({ shape = "Wedge", size = Vector3.new(0.5, 1.4, 0.5) * sz, color = c, neon = true, life = 3.4,
								cf = CFrame.new(P + UP * 0.5) })
						end
						put()
						local crack = S.part({ size = Vector3.new(0.15, 2.5 * sz, 2.5 * sz), color = c, neon = true, life = 0.6,
							cf = S.face(P + UP * 1.2 * sz, d) })
						S.say(P + UP * 5, "CRIC...", c, 0.5)
						S.remove(crack, 0.6)
					end)
				end },
				-- si apre: i cristalli brillano, stella d'avviso
				{ 1.0, function()
					if not (S.alive(rec) and P and halves[1]) then
						return
					end
					S.anim(0.35, function(a)
						st.open = S.ease.back(a)
						put()
					end)
					S.say(P + UP * 6, "OOOH, BRILLA!", c, 0.9)
					S.show("sparkle", P + UP * 1.5, { c = c, n = 10 })
					for i = 1, N do
						local ang = i * math.pi * 2 / N
						local v = Vector3.new(math.cos(ang), 0, math.sin(ang))
						S.part({ size = Vector3.new(1.4, 0.1, 10), color = c, neon = true, transp = 0.55, life = 0.75,
							cf = CFrame.lookAt(P + v * 5 + UP * 0.08, P + v * 10 + UP * 0.08) })
						local g = gems[i]
						S.anim(0.4, function(a)
							if g.Parent then
								g.CFrame = CFrame.lookAt(P + UP * (0.5 + 1.2 * a), P + UP * (0.5 + 1.2 * a) + v) * CFrame.Angles(-math.rad(60) * a, 0, 0)
							end
						end)
					end
				end },
				-- schegge lungo le punte
				{ 1.75, function()
					if not (S.alive(rec) and u.alive and P and gems[1]) then
						return
					end
					S.show("label", P + UP * 6, { tx = "TING TING TING!", c = c, size = 1.1 })
					local seen = {}
					for i = 1, N do
						local ang = i * math.pi * 2 / N
						local v = Vector3.new(math.cos(ang), 0, math.sin(ang))
						local g = gems[i]
						local prev = P + UP * 1.5
						S.anim(0.35, function(a)
							local p = P + UP * 1.5 + v * 10 * a
							if g.Parent then
								g.CFrame = CFrame.lookAt(p, p + v) * CFrame.Angles(-math.pi / 2, 0, 0)
							end
							S.sweep(u, prev, p, 1.3, 7 * k, { knock = 30, fx = item.fx, bag = rec }, seen)
							prev = p
						end, function()
							S.fade(g, 0.3)
						end)
					end
					S.warn(P, 3.2, 0.6, shell)
				end },
				-- CLAC: le meta' si richiudono
				{ 2.4, function()
					if not (S.alive(rec) and u.alive and P and halves[1]) then
						return
					end
					S.anim(0.12, function(a)
						st.open = 1 - a
						put()
					end, function()
						S.show("label", P + UP * 5, { tx = "CLAC!", c = shell, size = 1.2 })
						S.shake(P, 0.8)
						S.hit(u, P, 3.2, 6 * k, { knock = 35, up = 12, stun = 1, fx = item.fx, bag = rec })
						for i = 1, 2 do
							S.fade(halves[i], 0.6)
						end
					end)
				end },
			})
		end,
	}
end
