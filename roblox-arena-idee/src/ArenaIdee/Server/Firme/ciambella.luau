-- CIAMBELLA (stella C): una ciambella glassata gigante si mette in piedi davanti a te e sgomma sul
-- posto ("PRONTA... VIA!") mentre a terra si accende la sua corsia. Poi parte come una ruota e travolge
-- chi trova, lasciando dietro di se' una scia di glassa rosa appiccicosa. Sulla scia gli zuccherini
-- scoppiettano uno dopo l'altro ("CRIC! CRAC!") sotto i piedi dei nemici. In fondo la ciambella fa un
-- salto e ricade piatta sul nemico come un anello al tiro a segno: "CENTRO!", e resta incollato dentro.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DOUGH = Color3.fromRGB(215, 160, 90)
	local GLAZE = Color3.fromRGB(255, 130, 190)
	local SPRINKLES = {
		Color3.fromRGB(255, 230, 60), Color3.fromRGB(90, 200, 255), Color3.fromRGB(120, 230, 120), Color3.fromRGB(190, 110, 255),
	}
	local N = 8

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 8
			rec.expires = G.now() + 8
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local glaze = G.fxColor(item.fx, item.colors[1] or GLAZE)
			local dough = item.colors[2] or DOUGH
			dir = dir or S.dir(u)
			local e = S.enemy(u, 30)
			if e then
				local d = G.flatDir(G.pos(u), G.pos(e))
				if d.Magnitude > 0.01 then
					dir = d
				end
			end
			local side = Vector3.new(-dir.Z, 0, dir.X)
			local R = 1.3 * math.clamp(item.size or 1, 0.8, 2)
			local start = S.ground(G.pos(u) + dir * 4)
			local len = 26

			-- la ciambella fatta a mano: un anello di palline di pasta con sopra la glassa
			local balls, tops = {}, {}
			for i = 1, N do
				balls[i] = S.part({ shape = "Ball", size = Vector3.new(R * 0.85, R * 0.85, R * 0.85), color = dough, life = 8 })
				tops[i] = S.part({ shape = "Ball", size = Vector3.new(R * 0.75, R * 0.75, R * 0.75), color = glaze, life = 8 })
			end
			-- axis = asse del buco; a, b = i due versi dell'anello; roll = rotazione
			local function place(center, axis, a, b, roll)
				for i = 1, N do
					local ang = roll + i * math.pi * 2 / N
					local p = center + (a * math.cos(ang) + b * math.sin(ang)) * R
					balls[i].CFrame = CFrame.new(p)
					tops[i].CFrame = CFrame.new(p + axis * R * 0.22)
				end
			end
			local function remove()
				for i = 1, N do
					S.fade(balls[i], 0.4)
					S.fade(tops[i], 0.4)
				end
			end

			-- 1) in piedi, sgomma sul posto
			local roll = 0
			local center = start + UP * R * 1.4
			S.say(center + UP * 2, "PRONTA...", glaze, 0.9)
			for i = 1, 4 do
				S.warn(S.ground(start + dir * (i * 6.5)), 3, 0.9, glaze)
			end
			S.anim(0.9, function(a, dt)
				roll = roll + dt * (6 + a * 20)
				place(center, side, UP, dir, roll)
			end)
			S.show("smoke", start, { c = Color3.fromRGB(240, 240, 240), n = 6, r = 1.5 })

			-- 2) corre come una ruota, lascia la glassa
			local trail = {}
			local seen = {}
			local last = center
			local dropped = 0
			G.after(0.9, function()
				if not S.alive(rec) then
					return
				end
				S.say(center + UP * 2, "VIA!", glaze, 0.6)
				S.anim(1.1, function(a, dt)
					local p = start + dir * (len * a) + UP * R * 1.4
					roll = roll + dt * 18
					place(p, side, UP, dir, roll)
					if u.alive then
						S.sweep(u, last, p, R * 1.2, 6 * k, { knock = 25, fx = item.fx, bag = rec }, seen)
					end
					last = p
					-- una macchia di glassa ogni 4 passi
					if len * a >= dropped * 4 + 2 and dropped < 6 then
						dropped = dropped + 1
						local g = S.ground(p)
						trail[dropped] = g
						S.part({ shape = "Cylinder", size = Vector3.new(0.12, 3.4, 3.4), color = glaze, mat = "Glass", transp = 0.15,
							cf = CFrame.new(g + UP * 0.07) * CFrame.Angles(0, 0, math.pi / 2), life = 4.2 })
					end
				end, function()
					-- 3) salto e anello al tiro a segno
					local endp = start + dir * len
					local t2 = S.enemy(u, 40)
					local land = endp + dir * 4
					if t2 and (G.pos(t2) - endp).Magnitude < 22 then
						land = G.pos(t2)
					end
					land = S.ground(land)
					S.warn(land, R * 1.6, 0.8, glaze)
					S.say(endp + UP * 3, "OPLA'!", glaze, 0.8)
					local from = endp + UP * R * 1.4
					S.anim(0.8, function(a)
						local p = from:Lerp(land + UP * 0.6, a) + UP * (9 * 4 * a * (1 - a))
						-- si gira da ruota a piatta mentre vola
						local f = math.min(1, a * 1.4)
						local ax = side:Lerp(UP, f).Unit
						local up2 = UP:Lerp(side, f).Unit
						place(p, ax, up2, dir, roll + a * 8)
					end, function()
						S.show("label", land + UP * 3, { tx = "CENTRO!", c = glaze, size = 1.2 })
						S.show("confetti", land, { c = glaze, c2 = SPRINKLES[1], n = 18 })
						if u.alive then
							local _, list = S.hit(u, land + UP * 1.5, R * 1.6, 8 * k, { knock = 6, fx = item.fx, bag = rec })
							for j = 1, #(list or {}) do
								S.status(list[j].u, "glue", 1.6, 1, u)
							end
						end
						G.after(1.6, remove, "ciambella")
					end)
				end)
			end, "ciambella")

			-- 4) la scia e' appiccicosa, poi gli zuccherini scoppiano uno dopo l'altro
			G.after(2.4, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				for i = 1, #trail do
					S.warn(trail[i], 2.2, 0.6 + i * 0.15, SPRINKLES[(i % 4) + 1])
					local enemyNear = G.targets(u.team, trail[i] + UP * 1.5, 2.5)
					for j = 1, #enemyNear do
						S.status(enemyNear[j].u, "sticky", 1, 1, u)
					end
				end
				for i = 1, #trail do
					G.after(0.6 + i * 0.15, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local c = SPRINKLES[(i % 4) + 1]
						S.show("props", trail[i], { mode = "cyl", c = c, c2 = SPRINKLES[((i + 1) % 4) + 1], n = 6, r = 3, size = 0.3 })
						if i % 2 == 1 then
							S.say(trail[i] + UP * 2, (i % 4 == 1) and "CRIC!" or "CRAC!", c, 0.5)
						end
						S.hit(u, trail[i] + UP * 1.5, 2.2, 2.5 * k, { knock = 10, up = 20, fx = item.fx, bag = rec })
					end, "ciambella")
				end
			end, "ciambella")
		end,
	}
end
