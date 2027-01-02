-- BARBARO (stella F, arma): i turbini d'ascia normali restano. Al primo colpo e poi ogni 4 il barbaro si
-- batte il petto ("UH! UH!") e attorno al nemico spuntano otto pali di legno appuntiti: un recinto da
-- duello, e chi prova a uscire rimbalza dentro. Tu salti altissimo con l'ascia sopra la testa (cerchio
-- rosso dove atterri) e la pianti al centro: "SPACCO!". La terra si apre a croce, le crepe scoppiano
-- un attimo dopo e i pali volano via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(120, 80, 45)
	local RED = Color3.fromRGB(220, 60, 40)
	local CRACK = Color3.fromRGB(50, 35, 25)
	local N = 8
	local R = 6

	local function duel(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, RED)
		local e = S.enemy(u, 26)
		local center = e and S.ground(G.pos(e)) or S.front(u, 10, ps.aim)
		local d = G.flatDir(G.pos(u), center)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		item.ready = math.max(item.ready or 0, G.now() + 1.6)
		S.say(u.model, "UH! UH!", c, 0.8)
		-- i pali del recinto spuntano da terra
		local stakes = {}
		for i = 1, N do
			local a = i / N * math.pi * 2
			local p = S.ground(center + Vector3.new(math.cos(a), 0, math.sin(a)) * R)
			local s = S.part({ shape = "Cylinder", size = Vector3.new(3.4, 0.7, 0.7), color = item.colors[2] or WOOD, mat = "Wood", life = 3 })
			stakes[i] = { p = p, part = s }
			S.anim(0.3, function(t)
				s.CFrame = CFrame.new(p + UP * (-1.7 + 3.4 * S.ease.back(t))) * CFrame.Angles(0, 0, math.pi / 2)
			end)
		end
		-- chi tocca i pali rimbalza dentro
		S.loop(function(dt, t)
			if t > 1.3 or not u.alive then
				return false
			end
			local list = S.targets(u.team, center, R + 3)
			for i = 1, #list do
				local o = list[i].u
				local op = G.pos(o)
				local flat = Vector3.new(op.X - center.X, 0, op.Z - center.Z)
				if flat.Magnitude > R - 1 then
					G.pull(o, -flat.Unit * 0.6)
				end
			end
			return true
		end, 1.4)
		-- il salto con l'ascia sopra la testa
		S.warn(center, 4, 0.9, c)
		G.after(0.3, function()
			if not (u.alive and u.root) then
				return
			end
			local from = G.pos(u)
			local flat = Vector3.new(center.X - from.X, 0, center.Z - from.Z)
			G.motion(u, "dash", flat / 0.6 + UP * 20, 0.6)
			S.fx("jump", { c = c, pos = S.ground(from) })
		end, "barbaro salto")
		G.after(0.9, function()
			if not u.alive then
				return
			end
			S.show("label", center + UP * 5, { tx = "SPACCO!", c = c, size = 1.4 })
			S.fx("quake", { big = true, pos = center, r = 7 })
			S.hit(u, center, 4, 10 * k, { knock = 40, up = 25, fx = item.fx, bag = w })
			-- la croce di crepe: si vede subito, scoppia dopo mezzo secondo
			local lines = { d, side }
			for i = 1, 2 do
				local v = lines[i]
				S.part({ size = Vector3.new(0.6, 0.08, R * 2), cf = CFrame.lookAt(center + UP * 0.06, center + UP * 0.06 + v), color = CRACK, mat = "Slate", life = 1.4 })
			end
			S.warn(center + d * 3, 1.5, 0.55, c)
			S.warn(center - d * 3, 1.5, 0.55, c)
			G.after(0.55, function()
				if not u.alive then
					return
				end
				for i = 1, 2 do
					local v = lines[i]
					S.line(u, center - v * R + UP, center + v * R + UP, 1.5, 4 * k, { knock = 30, up = 15, fx = item.fx, bag = w })
					S.show("props", center + v * 3, { c = CRACK, n = 4, mode = "cube", size = 0.5 })
					S.show("props", center - v * 3, { c = CRACK, n = 4, mode = "cube", size = 0.5 })
				end
			end, "barbaro croce")
			-- i pali volano via
			for i = 1, N do
				local st = stakes[i]
				if st.part.Parent then
					local out = G.flatDir(center, st.p)
					S.fly(st.part, st.part.Position, S.ground(st.p + out * 6), 0.6, 4, function()
						S.fade(st.part, 0.4)
					end, 1)
				end
			end
		end, "barbaro spacco")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			duel(ps, item, w)
		end,
	}
end
