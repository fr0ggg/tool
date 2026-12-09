-- SOFFIATORE (stella H, forza): la folata che spinge via resta. In piu' il soffiatore raccoglie le foglie
-- da terra in una pallina che rotola verso il nemico, spinta dall'aria: "VRRRRR!". Rotolando si ingrossa
-- sempre di piu' (la corsia di cerchi e' l'avviso) e travolge chi incontra. Arrivata dal nemico e' una
-- palla gigante di foglie che scoppia: "FRUSH!", e lui finisce sepolto e intontito sotto il mucchio.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LEAVES = { Color3.fromRGB(230, 130, 40), Color3.fromRGB(190, 80, 30), Color3.fromRGB(230, 190, 60) }

	local function roll(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local c1 = item.colors[1] or Color3.fromRGB(255, 140, 30)
		local fxc = G.fxColor(item.fx, c1)
		local e = S.enemy(u, 45)
		local from = S.ground(S.front(u, 3, ps.aim))
		local P = e and S.ground(G.pos(e)) or S.ground(S.front(u, 16, ps.aim))
		local d = G.flatDir(from, P)
		if d.Magnitude < 0.5 then
			d = S.dir(u, ps.aim)
		end
		local L = math.max(6, (P - from).Magnitude)
		-- la corsia d'avviso: tre cerchi piccoli e quello grande in fondo
		for i = 1, 3 do
			S.warn(from + d * (L * i / 4), 1.6 + i * 0.4, 0.6 + i * 0.25, fxc)
		end
		S.warn(P, 4.5, 1.6, fxc)
		S.say(u.model, "VRRRRR!", c1, 0.7)
		S.show("smoke", from, { c = LEAVES[3], n = 5, r = 2 })
		local ball = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = LEAVES[1], mat = "Grass", life = 2.6, cf = CFrame.new(from + UP * 0.5) })
		local bits = {}
		for i = 1, 4 do
			bits[i] = S.part({ size = Vector3.new(0.7, 0.1, 0.5), color = LEAVES[(i % 3) + 1], life = 2.6 })
		end
		local seen = {}
		local last = from + UP * 0.5
		G.after(0.6, function()
			if not (u.alive and w.item == item and ball.Parent) then
				return
			end
			S.anim(1, function(a, dt)
				if not ball.Parent then
					return
				end
				local s = 1 + 6 * a
				local p = from + d * (L * a) + UP * (s / 2)
				ball.Size = Vector3.new(s, s, s)
				ball.CFrame = CFrame.lookAt(p, p + d) * CFrame.Angles(-a * 14, 0, 0)
				for i = 1, #bits do
					local ang = a * 14 + i * 1.6
					local off = (UP * math.cos(ang) + d * math.sin(ang)) * (s / 2) + Vector3.new(-d.Z, 0, d.X) * ((i - 2.5) * s * 0.18)
					if bits[i].Parent then
						bits[i].CFrame = CFrame.lookAt(p + off, p + off * 2)
					end
				end
				if a > 0.15 then
					S.sweep(u, last, p, s / 2 + 0.5, 3 * k, { knock = 15, fx = item.fx, bag = w }, seen)
				end
				last = p
			end, function()
				S.remove(ball)
				for i = 1, #bits do
					S.remove(bits[i])
				end
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "FRUSH!", c = c1, size = 1.4 })
				S.show("props", P + UP * 3, { mode = "wedge", c = LEAVES[1], c2 = LEAVES[2], n = 18, size = 0.6 })
				S.fx("poof", { pos = P + UP * 2, r = 4.5, c = LEAVES[3] })
				S.hit(u, P, 4.5, 7 * k, { knock = 45, up = 12, stun = 0.8, fx = item.fx, bag = w })
				S.say(P + UP * 3, "SEPOLTO DALLE FOGLIE!", LEAVES[2], 0.9)
			end)
		end, "soffiatore")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w then
				return
			end
			roll(ps, item, w)
		end,
	}
end
