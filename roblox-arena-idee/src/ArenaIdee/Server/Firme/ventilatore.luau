-- VENTILATORE (stella D, arma di forza): al primo uso e poi ogni 2, il VENTILATORE IMPAZZITO: davanti a
-- te compare la testa del ventilatore (griglia e tre pale) e il cono d'aria si disegna per terra. Le pale
-- girano sempre piu' veloci (barra "VELOCITA'"): a ogni scatto i nemici nel cono vengono spinti
-- indietro con le guance che sbattono ("AAAAH"). Al massimo la griglia si stacca ("SDENG!"), si accende
-- la sua corsia e parte rotolando come un disco che travolge chi e' in fila.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local AIR = Color3.fromRGB(220, 240, 255)

	local function crazyFan(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c1 = item.colors[1] or Color3.fromRGB(245, 245, 245)
		local c2 = item.colors[2] or Color3.fromRGB(120, 200, 255)
		local dir = S.dir(u, ps.aim)
		local R = 3 * math.clamp(item.size or 1, 0.8, 1.5)
		local head = G.pos(u) + dir * 3 + UP * 1.5
		local hub = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = c1, life = 3 })
		local grille = S.part({ shape = "Cylinder", size = Vector3.new(0.3, R * 2, R * 2), color = c2, mat = "ForceField", transp = 0.2, life = 4 })
		local blades = {}
		for i = 1, 3 do
			blades[i] = S.part({ size = Vector3.new(0.15, R * 0.85, 0.9), color = c2, life = 3 })
		end
		local face = S.face(head, dir)
		hub.CFrame = face
		grille.CFrame = face * CFrame.new(0, 0, -0.4) * CFrame.Angles(0, math.pi / 2, 0)
		S.fx("cone", { c = AIR, dir = dir, from = head, range = 16 })
		S.show("meter", hub, { tx = "VELOCITA'", c = c2, dur = 1.8 })
		local spin, rate = 0, 2
		S.anim(1.9, function(a, dt)
			rate = 2 + a * 40
			spin = spin + dt * rate
			for i = 1, 3 do
				if blades[i].Parent then
					local ang = spin + i * math.pi * 2 / 3
					blades[i].CFrame = face * CFrame.Angles(0, 0, ang) * CFrame.new(0, R * 0.45, 0) * CFrame.Angles(0, math.rad(25), 0)
				end
			end
		end, function()
			for i = 1, 3 do
				S.fade(blades[i], 0.3)
			end
			S.fade(hub, 0.3)
		end)
		-- tre scatti di vento, sempre piu' forti (il primo dopo 0,6 s di cono disegnato)
		for n = 1, 3 do
			G.after(0.6 + (n - 1) * 0.45, function()
				if not u.alive then
					return
				end
				S.fx("cone", { c = AIR, dir = dir, from = head, range = 16 })
				S.cone(u, head, dir, 16, 50, 2 * k, { fx = item.fx, knock = 25 + n * 15, bag = w })
				local e = S.enemy(u, 16)
				if e then
					S.show("label", e, { tx = (n == 3) and "AAAAAAH!" or "AAAH", c = AIR })
				end
			end, "ventilatore")
		end
		-- la griglia si stacca e rotola
		local lane = S.ground(head) + dir * 20
		S.seq({
			{ 1.4, function()
				if not u.alive then
					return
				end
				S.fx("line", { c = c2, from = S.ground(head) + UP * 0.2, to = lane + UP * 0.2, w = R })
				S.say(grille, "SDENG!", c2, 0.7)
				S.warn(S.ground(head) + dir * 6, R + 1, 0.6, c2)
				S.warn(S.ground(head) + dir * 15, R + 1, 0.6, c2)
			end },
			{ 2.0, function()
				if not (u.alive and grille.Parent) then
					S.remove(grille)
					return
				end
				local from = S.ground(head) + UP * R
				local last = from
				local seen = {}
				S.anim(0.7, function(a)
					if not grille.Parent then
						return
					end
					local p = from + dir * 20 * a
					grille.CFrame = S.face(p, dir) * CFrame.Angles(-a * math.pi * 6, 0, 0)
					S.sweep(u, last, p, R, 7 * k, { fx = item.fx, knock = 50, bag = w }, seen)
					last = p
				end, function()
					S.fade(grille, 0.4)
				end)
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 2 ~= 1 then
				return false
			end
			return crazyFan(ps, item, w)
		end,
	}
end
