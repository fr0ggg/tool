-- RASTRELLO (stella H, trappola): i rastrelli nascosti si piazzano come sempre. In piu' attorno al nemico
-- piu' vicino compare un cerchio di sei rastrelli sdraiati sotto un mucchio di foglie, con i manici
-- verso di lui (cerchio d'avviso): "OCCHIO A DOVE METTI I PIEDI...". Una foglia ci cade sopra e tutti i
-- manici scattano insieme: "TOC!" e si chiudono a capanna sulla sua testa. Stelline e foglie ovunque.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LEAF1 = Color3.fromRGB(220, 120, 40)
	local LEAF2 = Color3.fromRGB(170, 70, 30)
	local N = 6
	local L = 6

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
			local wood = item.colors[1] or Color3.fromRGB(150, 100, 55)
			local steel = item.colors[2] or Color3.fromRGB(170, 175, 185)
			local fxc = G.fxColor(item.fx, LEAF1)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local RING = 4.5
				local top = math.acos(RING / L)
				local st = { th = 0 }
				local rakes = {}
				for i = 1, N do
					local a = (i - 1) / N * math.pi * 2
					local r = Vector3.new(math.cos(a), 0, math.sin(a))
					local head = P + r * RING + UP * 0.2
					rakes[i] = {
						r = r,
						at = head,
						handle = S.part({ size = Vector3.new(0.3, 0.3, L), color = wood, mat = "Wood", life = 3.2 }),
						head = S.part({ size = Vector3.new(2.6, 0.3, 0.5), color = steel, mat = "Metal", life = 3.2, cf = CFrame.lookAt(head, head + r) }),
					}
				end
				S.loop(function()
					if not rakes[1].handle.Parent then
						return false
					end
					for i = 1, N do
						local rk = rakes[i]
						local dv = -rk.r * math.cos(st.th) + UP * math.sin(st.th)
						local c = rk.at + dv * (L / 2)
						if rk.handle.Parent then
							rk.handle.CFrame = CFrame.lookAt(c, c + dv)
						end
					end
					return S.alive(rec)
				end, 3.2)
				S.show("props", P + UP * 0.5, { mode = "wedge", c = LEAF1, c2 = LEAF2, n = 10, size = 0.5 })
				S.warn(P, RING, 1.05, fxc)
				S.show("bubble", P + UP * 8, { tx = "OCCHIO A DOVE METTI I PIEDI...", c = wood })
				local leaf = S.part({ size = Vector3.new(0.8, 0.1, 0.6), color = LEAF1, life = 1.2, cf = CFrame.new(P + UP * 9) })
				S.anim(1, function(a)
					if leaf.Parent then
						leaf.CFrame = CFrame.new(P + UP * (9 - 8.5 * a) + Vector3.new(math.sin(a * 12) * 1.2, 0, 0)) * CFrame.Angles(0, 0, math.sin(a * 12) * 0.6)
					end
				end)
				G.after(1.05, function()
					S.remove(leaf)
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.anim(0.12, function(a)
						st.th = top * a
					end)
					S.show("label", P + UP * 6, { tx = "TOC!", c = wood, size = 1.4 })
					S.show("glyphs", P + UP * 4.5, { tx = "*", c = Color3.fromRGB(255, 240, 120), n = 6, mode = "orbit", dur = 1 })
					S.show("props", P + UP * 1, { mode = "wedge", c = LEAF1, c2 = LEAF2, n = 14, size = 0.6 })
					S.shake(P, 0.8)
					S.hit(u, P, RING, 11 * k, { knock = 10, up = 8, stun = 1.1, fx = item.fx, bag = rec })
					S.say(P + UP * 3, "MAZZO DI RASTRELLI!", fxc, 1)
				end, "rastrello toc")
				G.after(2.3, function()
					S.anim(0.4, function(a)
						st.th = top * (1 - a)
					end)
					for i = 1, N do
						S.fade(rakes[i].handle, 0.6)
						S.fade(rakes[i].head, 0.6)
					end
				end, "rastrello fine")
			end, "rastrello")
		end,
	}
end
