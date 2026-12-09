-- PATTINI (stella E, potere): corri veloce come sempre, e in piu' ai piedi ti spuntano due pattini a
-- rotelle con le ruote che girano. A terra si disegna una curva larga tratteggiata che passa sul nemico
-- (l'avviso): "VIAAA!" e ci sfrecci sopra senza poterti fermare, chi tagli gira su se stesso confuso
-- ("ZIUUM!"). In fondo inchiodi "SKRRR!": restano due scie di scintille e uno spruzzo di scintille
-- parte in avanti verso il nemico piu' vicino.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 120, 190)
	local SPARK = Color3.fromRGB(255, 190, 60)

	local function bez(a, p0, p1, p2)
		local b = 1 - a
		return p0 * (b * b) + p1 * (2 * a * b) + p2 * (a * a)
	end

	local function skate(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local bag = { item = item }
		local k = S.mul(item)
		local c = item.colors[1] or PINK
		local cW = item.colors[3] or SPARK
		-- i due pattini ai piedi (scarpa + ruote) per 3 s
		local boots, wheels = {}, {}
		for i = 1, 2 do
			boots[i] = S.part({ size = Vector3.new(0.9, 0.7, 1.5), color = c, life = 3.2 })
			wheels[i] = S.part({ size = Vector3.new(0.8, 0.35, 1.4), color = cW, neon = true, life = 3.2 })
		end
		S.loop(function(dt, t)
			if not (u.alive and u.root and boots[1].Parent) then
				return false
			end
			for i = 1, 2 do
				local s = (i == 1) and 0.6 or -0.6
				local cf = u.root.CFrame * CFrame.new(s, -2.6, 0)
				boots[i].CFrame = cf
				wheels[i].CFrame = cf * CFrame.new(0, -0.45, 0) * CFrame.Angles(t * 20, 0, 0)
			end
			return true
		end, 3.2)
		G.after(0.2, function()
			if not (u.alive and u.root) then
				return
			end
			local p0 = S.ground(G.pos(u))
			local dir = S.dir(u, ps.aim)
			local e = G.nearestEnemy(u.team, p0, 32)
			local at = e and S.ground(G.pos(e)) or S.ground(p0 + dir * 14)
			dir = G.flatDir(p0, at)
			local side = Vector3.new(-dir.Z, 0, dir.X)
			local p2 = S.ground(at + dir * 6 + side * 6)
			local p1 = at * 2 - (p0 + p2) * 0.5
			for i = 1, 9 do
				local q = S.ground(bez(i / 10, p0, p1, p2)) + UP * 0.1
				local q2 = bez(i / 10 + 0.02, p0, p1, p2)
				S.part({ size = Vector3.new(0.5, 0.1, 1.1), cf = S.face(q, q2 - q), color = c, neon = true, life = 1.6 })
			end
			S.warn(at, 3, 0.6, c)
			S.say(u.model, "VIAAA!", c, 0.6)
			local cart = S.part({ size = Vector3.new(2, 0.2, 2), cf = CFrame.new(p0 + UP * 0.1), transp = 1, life = 2.2 })
			G.after(0.6, function()
				if not (u.alive and cart.Parent) then
					return
				end
				S.ride(u, cart, 1.3)
				local seen, last = {}, p0
				S.anim(1.2, function(a)
					if not cart.Parent then
						return
					end
					local p = S.ground(bez(a, p0, p1, p2)) + UP * 0.1
					cart.CFrame = CFrame.new(p)
					local hits = S.sweep(u, last + UP * 2, p + UP * 2, 2, 5 * k, { knock = 14, fx = item.fx, bag = bag }, seen)
					for i = 1, #hits do
						S.status(hits[i], "confuse", 1.2, 1, u)
						S.show("glyphs", hits[i], { tx = "@", c = c, n = 4, mode = "orbit", dur = 1.2 })
						S.show("label", G.pos(hits[i]) + UP * 4, { tx = "ZIUUM!", c = c })
					end
					last = p
				end, function()
					S.unride(u)
					S.remove(cart)
					if not (u.alive and u.root) then
						return
					end
					-- la frenata: due scie di scintille e lo spruzzo in avanti
					local fw = G.flatDir(p1, p2)
					local sd = Vector3.new(-fw.Z, 0, fw.X)
					for i = 1, 2 do
						local s = (i == 1) and 0.6 or -0.6
						S.part({ size = Vector3.new(0.25, 0.1, 4), cf = S.face(p2 - fw * 2 + sd * s + UP * 0.1, fw), color = SPARK, neon = true, life = 1.2 })
					end
					S.show("sparkle", p2 + UP, { c = SPARK, n = 14 })
					S.say(p2 + UP * 4, "SKRRR!", SPARK, 0.7)
					local here = G.pos(u)
					local t = G.nearestEnemy(u.team, here, 16)
					local aimDir = t and G.flatDir(here, G.pos(t)) or fw
					S.warn(S.ground(here + aimDir * 7), 6, 0.5, SPARK)
					G.after(0.5, function()
						if not u.alive then
							return
						end
						for j = -1, 1 do
							local d = (CFrame.Angles(0, j * 0.3, 0) * CFrame.new(aimDir)).Position
							S.fx("line", { from = here, to = here + d * 13, c = SPARK, w = 0.2 })
						end
						S.cone(u, here, aimDir, 14, 55, 5 * k, { knock = 20, fx = item.fx, bag = bag })
					end, "pattini scintille")
				end)
			end, "pattini curva")
		end, "pattini")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			skate(ps, item)
		end,
	}
end
