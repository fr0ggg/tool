-- MOLLETTA (stella H, lancio): lanci la molletta come sempre. In piu' sopra il nemico scende una
-- molletta da bucato GIGANTE che apre le ganasce (cerchio d'avviso): "CHE BEL NASINO...". CLAC! Lo
-- pizzica e lo tiene fermo, mentre accanto si tende un filo con due calzini che sventolano: "AL SOLE!".
-- Poi la molla scatta "TOING!": le due ganasce schizzano via e il nemico vola in aria come un panno.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)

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
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local wood = item.colors[1] or Color3.fromRGB(220, 190, 140)
			local steel = item.colors[2] or Color3.fromRGB(180, 185, 195)
			local fxc = G.fxColor(item.fx, wood)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.5 then
					d = dir or Vector3.new(0, 0, -1)
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local st = { ang = 0.05, y = 12, open = true }
				local halves = {}
				for i = 1, 2 do
					halves[i] = S.part({ size = Vector3.new(0.8, 6, 1), color = wood, mat = "Wood", life = 3.6 })
				end
				local spring = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 1, 1), color = steel, mat = "Metal", life = 3.6 })
				S.loop(function()
					if st.open == nil or not spring.Parent then
						return false
					end
					local Q = P + UP * st.y
					local cf0 = CFrame.lookAt(Q, Q + d)
					spring.CFrame = cf0 * CFrame.Angles(0, math.pi / 2, 0)
					for i = 1, 2 do
						local s = (i == 1) and 1 or -1
						if halves[i].Parent then
							halves[i].CFrame = cf0 * CFrame.Angles(0, 0, s * st.ang) * CFrame.new(s * 0.45, -3, 0)
						end
					end
					return S.alive(rec)
				end, 3.6)
				-- scende e spalanca le ganasce
				S.anim(0.5, function(a)
					st.y = 12 - 4 * S.ease.out(a)
					st.ang = 0.05 + 0.45 * a
				end)
				S.warn(P, 3.5, 0.9, fxc)
				S.say(P + UP * 10, "CHE BEL NASINO...", wood, 0.8)
				local rope, socks = nil, {}
				G.after(0.9, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.anim(0.1, function(a)
						st.ang = 0.5 - 0.47 * a
						st.y = 8 - 2 * a
					end)
					S.show("label", P + UP * 7, { tx = "CLAC!", c = wood, size = 1.2 })
					S.shake(P, 0.6)
					local _, list = S.hit(u, P, 3.5, 7 * k, { knock = 0, stun = 1, fx = item.fx, bag = rec })
					for i = 1, #(list or {}) do
						S.status(list[i].u, "glue", 1.3)
					end
					-- il filo del bucato con due calzini che sventolano
					local mid = P + UP * 6.5
					rope = S.part({ size = Vector3.new(0.12, 0.12, 12), color = Color3.fromRGB(240, 240, 240), life = 2, cf = CFrame.lookAt(mid, mid + side) })
					for i = 1, 2 do
						socks[i] = S.part({ size = Vector3.new(0.9, 1.8, 0.3), color = (i == 1) and fxc or steel, mat = "Fabric", life = 2 })
					end
					S.loop(function(dt, t)
						if not rope.Parent then
							return false
						end
						for i = 1, 2 do
							local s = (i == 1) and 1 or -1
							local at = mid + side * (3.5 * s) - UP * 0.9
							if socks[i].Parent then
								socks[i].CFrame = CFrame.lookAt(at, at + d) * CFrame.Angles(math.sin(t * 9 + i) * 0.5, 0, 0)
							end
						end
						return S.alive(rec)
					end, 2)
					S.show("bubble", P + UP * 9, { tx = "AL SOLE AD ASCIUGARE!", c = steel })
					S.warn(P, 3.5, 0.75, fxc)
				end, "molletta clac")
				G.after(1.65, function()
					st.open = nil
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 7, { tx = "TOING!", c = steel, size = 1.3 })
					S.fx("pop", { pos = P + UP * 6, r = 3, c = steel })
					for i = 1, 2 do
						local s, h = (i == 1) and 1 or -1, halves[i]
						S.fly(h, h.Position, S.ground(P + side * (7 * s) + d * 2) + UP * 0.5, 0.6, 5, nil, 2 * s)
						S.remove(h, 0.9)
					end
					S.fly(spring, spring.Position, P + UP * 16, 0.5, 0)
					S.remove(spring, 0.5)
					S.hit(u, P, 3.5, 6 * k, { knock = 20, up = 40, fx = item.fx, bag = rec })
					S.remove(rope, 0.3)
					for i = 1, #socks do
						S.fade(socks[i], 0.5)
					end
				end, "molletta toing")
			end, "molletta")
		end,
	}
end
