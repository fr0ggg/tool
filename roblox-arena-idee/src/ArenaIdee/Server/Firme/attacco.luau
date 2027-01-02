-- ATTACCO (stella G, mischia): i tre affondi normali restano. Al primo colpo e poi ogni quattro sopra di te
-- spunta una LAVAGNA DELL'ALLENATORE: il gesso disegna lo schema, un cerchio per te, una X sul nemico e
-- una freccia bianca per terra che vi unisce (l'avviso). "SCHEMA PRONTO!": scatti lungo la freccia e una
-- lancia di gesso corre davanti a te infilzando chi c'e' sopra. Sulla X compare "PRESO!" in una nuvola di gesso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BOARD = Color3.fromRGB(35, 80, 55)
	local CHALK = Color3.fromRGB(245, 245, 235)
	local WOOD = Color3.fromRGB(140, 95, 55)

	local function play(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(220, 40, 40))
		local from = S.ground(G.pos(u))
		local e = G.nearestEnemy(u.team, S.aim(u, ps.aim, 40), 14) or S.enemy(u, 30)
		local d = e and G.flatDir(from, G.pos(e)) or S.dir(u, ps.aim)
		local gap = e and Vector3.new(G.pos(e).X - from.X, 0, G.pos(e).Z - from.Z).Magnitude or 14
		local L = math.clamp(gap + 2, 8, 22) * math.clamp(item.size or 1, 0.9, 1.2)
		local X = from + d * L
		item.ready = math.max(item.ready or 0, G.now() + 1.6)
		-- la lavagna sopra di te, con lo schema disegnato
		local bc = S.face(from + UP * 8 - d * 1, -d)
		local board = S.part({ size = Vector3.new(5, 3, 0.2), cf = bc, color = BOARD, life = 2.2 })
		local frame = S.part({ size = Vector3.new(5.4, 3.4, 0.15), cf = bc * CFrame.new(0, 0, 0.1), color = WOOD, life = 2.2 })
		local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.05, 0.8, 0.8), cf = bc * CFrame.new(-1.6, -0.6, -0.12) * CFrame.Angles(0, math.pi / 2, 0), color = CHALK, life = 2.2 })
		local stroke = S.part({ size = Vector3.new(0.1, 0.1, 0.05), color = CHALK, life = 2.2 })
		S.anim(0.4, function(a)
			if stroke.Parent then
				stroke.Size = Vector3.new(3 * a, 0.12, 0.05)
				stroke.CFrame = bc * CFrame.new(-1.2 + 1.5 * a, -0.6 + 1.1 * a, -0.12) * CFrame.Angles(0, 0, math.rad(20))
			end
		end)
		S.say(board, "SCHEMA: ATTACCO!", CHALK, 0.8)
		-- a terra: la freccia di gesso che cresce e la X sul nemico
		local arrow = S.part({ size = Vector3.new(1.2, 0.06, 0.1), color = CHALK, neon = true, transp = 0.2, life = 1.4 })
		local head = S.part({ shape = "Wedge", size = Vector3.new(0.06, 1.4, 2.4), color = CHALK, life = 1.4 })
		S.anim(0.45, function(a)
			local len = math.max(0.1, (L - 2) * S.ease.out(a))
			if arrow.Parent then
				arrow.Size = Vector3.new(1.2, 0.06, len)
				arrow.CFrame = S.face(from + d * (1 + len / 2) + UP * 0.08, d)
				head.CFrame = S.face(from + d * (1 + len) + UP * 0.1, d) * CFrame.Angles(0, 0, math.pi / 2) * CFrame.Angles(0, math.pi, 0)
			end
		end)
		local xa = S.part({ size = Vector3.new(0.4, 0.06, 3), cf = S.face(X + UP * 0.1, d) * CFrame.Angles(0, math.rad(45), 0), color = c, neon = true, life = 1.6 })
		local xb = S.part({ size = Vector3.new(0.4, 0.06, 3), cf = S.face(X + UP * 0.1, d) * CFrame.Angles(0, math.rad(-45), 0), color = c, neon = true, life = 1.6 })
		S.warn(X, 3, 0.7, CHALK)
		G.after(0.7, function()
			if not (u.alive and w.item == item) then
				return
			end
			S.show("label", from + UP * 5, { tx = "SCHEMA PRONTO!", c = CHALK, size = 0.9 })
			G.motion(u, "dash", d * 40, 0.25)
			local lance = S.part({ shape = "Cylinder", size = Vector3.new(4, 0.4, 0.4), color = CHALK, mat = "Sand", life = 0.8 })
			local seen, last = {}, from + d * 1.5 + UP * 2
			S.anim(0.3, function(a)
				local p = from + d * (1.5 + (L - 0.5) * a) + UP * 2
				if lance.Parent then
					lance.CFrame = CFrame.lookAt(p, p + d) * CFrame.Angles(0, math.pi / 2, 0)
				end
				local hits = S.sweep(u, last, p, 2.2, 13 * k, { knock = 40, up = 10, fx = item.fx, bag = w }, seen)
				for j = 1, #hits do
					S.show("label", G.pos(hits[j]) + UP * 4, { tx = "PRESO!", c = c, size = 0.9 })
				end
				last = p
			end, function()
				S.show("smoke", X + UP, { c = CHALK, n = 8 })
				S.fade(lance, 0.2)
				S.fade(xa, 0.3)
				S.fade(xb, 0.3)
				S.fade(arrow, 0.3)
				S.fade(head, 0.3)
				S.fade(board, 0.4)
				S.fade(frame, 0.4)
				S.fade(ring, 0.4)
				S.fade(stroke, 0.4)
			end)
		end, "attacco")
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return false
			end
			return play(ps, item, w)
		end,
	}
end
