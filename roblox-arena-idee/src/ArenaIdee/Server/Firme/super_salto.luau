-- SUPER SALTO (stella D, potere): il salto normale parte, e sotto i tuoi piedi restano due molle
-- giganti che si allungano e vibrano "BOING!". In cima, tra le nuvole, uno sbuffo bianco; intanto a
-- terra, sotto il nemico, si disegna una grande stella luminosa (l'avviso). Ti butti giu' a picco come
-- un sasso: "BOOM!", chi e' sulla stella vola via e a terra resta un cratere a forma di stella.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SPRING = Color3.fromRGB(190, 195, 205)
	local STAR = Color3.fromRGB(255, 220, 70)
	local DIRT = Color3.fromRGB(95, 75, 55)

	local function star(center, R, color, neon, life, dy)
		local rays = {}
		for i = 1, 5 do
			local ang = i * math.pi * 2 / 5
			local d = Vector3.new(math.cos(ang), 0, math.sin(ang))
			rays[i] = S.part({ size = Vector3.new(R * 0.32, 0.12, R), cf = CFrame.lookAt(center + d * (R * 0.5) + UP * dy, center + d * R + UP * dy), color = color, neon = neon, mat = neon and nil or "Ground", transp = neon and 0.35 or 0, life = life })
		end
		return rays
	end

	local function jump(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[2] or STAR)
		local feet = S.ground(G.pos(u))
		-- le molle: anelli che si allungano dal suolo verso l'alto
		local coils = {}
		for i = 1, 8 do
			coils[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 1.1, 1.1), color = SPRING, mat = "Metal", life = 1.2 })
		end
		S.show("label", feet + UP * 4, { tx = "BOING!", c = SPRING })
		S.anim(0.9, function(a)
			local stretch = 0.3 + 2.4 * S.ease.elastic(math.min(1, a * 1.6))
			for i = 1, 8 do
				local leg = (i <= 4) and -0.8 or 0.8
				local j = (i - 1) % 4
				coils[i].CFrame = CFrame.new(feet + Vector3.new(leg, 0.2 + j * stretch, 0)) * CFrame.Angles(0, 0, math.pi / 2)
				coils[i].Transparency = a > 0.6 and (a - 0.6) * 2.5 or 0
			end
		end)
		local land, R = nil, 7 * math.clamp(item.size or 1, 0.8, 1.5)
		S.seq({
			-- la stella sotto il nemico
			{ 0.3, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 45)
				land = e and S.ground(G.pos(e)) or S.front(u, 14)
				star(land, R, c, true, 1.45, 0.08)
				S.warn(land, R, 1.4, c)
			end },
			{ 0.85, function()
				if u.alive and u.root then
					S.show("smoke", u.root.Position, { c = Color3.new(1, 1, 1), n = 6, r = 4 })
					S.say(u.model, "GIU'!", c, 0.8)
				end
			end },
			-- tuffo a picco
			{ 1.0, function()
				if not (u.alive and u.root and land) then
					return
				end
				local p = u.root.Position
				local v = (land - p) / 0.55
				G.motion(u, "impulse", Vector3.new(v.X, math.min(v.Y, -60), v.Z))
				S.fx("dash", { c = c, model = u.model })
			end },
			{ 1.7, function()
				if not (u.alive and land) then
					return
				end
				S.show("label", land + UP * 6, { tx = "BOOM!", c = c, size = 1.3 })
				S.fx("crater", { pos = land, r = R })
				S.shake(land, 2)
				S.hit(u, land, R, 16 * k, { knock = 60, stun = 0.5, fx = item.fx, bag = bag })
				local scar = star(land, R * 0.9, DIRT, false, 3, 0.05)
				G.after(2, function()
					for i = 1, #scar do
						if scar[i].Parent then
							S.fade(scar[i], 0.8)
						end
					end
				end, "firma super_salto")
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			jump(ps, item)
		end,
	}
end
