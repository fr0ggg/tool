-- PENNELLO (stella F, arma): le pennellate normali restano, e ognuna lascia per terra una striscia di
-- vernice colorata davanti a te. Alla quarta pennellata: "CAPOLAVORO!". Dietro al nemico piu' vicino
-- spunta un cavalletto con una tela gigante, e attorno a lui si disegna una cornice dorata (l'avviso).
-- Poi la tela gli si ribalta addosso, "SPLAT!": resta appiccicato, dipinto come un quadro ("OPERA D'ARTE").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(240, 195, 60)
	local CANVAS = Color3.fromRGB(245, 240, 225)
	local WOOD = Color3.fromRGB(150, 100, 55)

	local function stroke(u, item, n, aim)
		local cols = item.colors or {}
		local c = cols[((n - 1) % 3) + 1] or Color3.fromRGB(230, 60, 60)
		local dir = S.dir(u, aim)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local p = S.ground(G.pos(u) + dir * 4 + side * ((n % 3) - 1) * 1.2)
		local s = S.part({ size = Vector3.new(0.9, 0.08, 4), cf = S.face(p + UP * 0.06, dir) * CFrame.Angles(0, (n % 2 == 0) and 0.4 or -0.4, 0), color = c, transp = 0.1, life = 4 })
		S.fade(s, 4)
	end

	local function masterpiece(ps, item, w)
		local u = ps.unit
		local k = S.mul(item)
		local paint = item.colors[2] or Color3.fromRGB(230, 60, 60)
		local e = S.enemy(u, 26)
		local at = e and S.ground(G.pos(e)) or S.front(u, 10, ps.aim)
		local dir = G.flatDir(G.pos(u), at)
		if dir.Magnitude < 0.01 then
			dir = S.dir(u, ps.aim)
		end
		local H = 7
		S.show("label", G.pos(u) + UP * 4, { tx = "CAPOLAVORO!", c = GOLD, size = 1.1 })
		-- cornice dorata a terra (quattro listelli) = l'avviso
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local frame = {}
		for i = 1, 4 do
			local d = (i <= 2) and dir or side
			local s = (i % 2 == 0) and 1 or -1
			local along = (i <= 2) and side or dir
			frame[i] = S.part({ size = Vector3.new(0.4, 0.2, 6.4), cf = S.face(at + d * s * 3 + UP * 0.1, along), color = GOLD, neon = true, life = 1.8 })
		end
		S.warn(at, 3.4, 0.8, GOLD)
		-- cavalletto + tela dietro il nemico, che poi cade in avanti verso di te
		local hinge = at + dir * 3.2
		local leg = S.part({ size = Vector3.new(0.4, H, 0.4), cf = S.face(hinge + UP * H / 2 + dir * 1.2, -dir) * CFrame.Angles(math.rad(-15), 0, 0), color = WOOD, mat = "Wood", life = 2.4 })
		local canvas = S.part({ size = Vector3.new(6, H, 0.3), color = CANVAS, mat = "Fabric", life = 2.4 })
		local blot = S.part({ shape = "Ball", size = Vector3.new(3, 3, 0.4), color = paint, life = 2.4 })
		local tilt = 0
		S.loop(function()
			if not canvas.Parent then
				return false
			end
			local base = S.face(hinge, -dir) * CFrame.Angles(math.rad(-8 - 82 * tilt), 0, 0)
			canvas.CFrame = base * CFrame.new(0, H / 2, 0)
			blot.CFrame = base * CFrame.new(0, H / 2, -0.3)
			return true
		end, 2.5)
		S.say(hinge + UP * (H + 1), "UN MOMENTO, POSA!", GOLD, 0.8)
		G.after(0.8, function()
			if not u.alive then
				return
			end
			S.anim(0.2, function(a)
				tilt = a * a
			end, function()
				S.show("label", at + UP * 3, { tx = "SPLAT!", c = paint, size = 1.2 })
				S.show("confetti", at + UP, { c = paint, c2 = GOLD, n = 18 })
				local _, list = S.hit(u, at, 3.4, 9 * k, { knock = 8, fx = item.fx, bag = w })
				for i = 1, #(list or {}) do
					local t = list[i].u
					S.status(t, "glue", 1.2, 1, u)
					S.show("tint", t, { c = paint, dur = 1.2 })
					S.say(G.pos(t) + UP * 4, "OPERA D'ARTE", GOLD, 1.2)
				end
				S.fade(canvas, 0.8)
				S.fade(blot, 0.8)
				S.fade(leg, 0.8)
			end)
		end, "pennello tela")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			local u = ps.unit
			if not (w and u and u.alive and u.root) then
				return
			end
			local n = ((w.n or 1) - 1) % 4 + 1
			if n < 4 then
				stroke(u, item, n, ps.aim)
				return
			end
			masterpiece(ps, item, w)
		end,
	}
end
