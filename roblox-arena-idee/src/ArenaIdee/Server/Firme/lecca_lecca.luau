-- LECCA LECCA (stella C, arma corpo a corpo): i colpi normali restano. Al primo colpo e poi ogni terzo
-- "GUARDA LA SPIRALE...": davanti a te si apre un disco a spicchi rosa e bianchi che gira sempre piu'
-- veloce (a terra si vede il ventaglio). Chi lo guarda resta ipnotizzato e gira su se stesso ("@_@").
-- Poi il lecca lecca diventa gigante sopra la tua testa e cala come una mazza sul punto davanti a te
-- (cerchio d'avviso): "CRUNCH!", schegge di zucchero che saltano dappertutto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 120, 190)
	local WHITE = Color3.fromRGB(255, 250, 250)

	local function hypno(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c1 = G.fxColor(item.fx, item.colors[1] or PINK)
		local c2 = item.colors[2] or WHITE
		local dir = S.dir(u, ps.aim)
		item.ready = math.max(item.ready or 0, G.now() + 1.9)

		-- il disco della spirale: un fondo e sei spicchi che girano
		local disc = S.part({ size = Vector3.new(0.2, 5, 5), shape = "Cylinder", color = c2, life = 1.4 })
		local slices = {}
		for i = 1, 6 do
			slices[i] = S.part({ size = Vector3.new(0.25, 2.3, 0.7), color = (i % 2 == 0) and c2 or c1, neon = i % 2 == 1, life = 1.4 })
		end
		local spin = 0
		S.anim(1.0, function(a, dt)
			if not (u.alive and u.root and disc.Parent) then
				return
			end
			spin = spin + dt * (4 + a * 18)
			local center = u.root.Position + dir * 3.2 + UP * 2.5
			local base = CFrame.lookAt(center, center + dir)
			local grow = S.ease.back(math.min(1, a * 3))
			disc.CFrame = base * CFrame.Angles(0, math.pi / 2, 0)
			disc.Size = Vector3.new(0.2, 5 * grow + 0.05, 5 * grow + 0.05)
			for i = 1, 6 do
				local ang = spin + i * math.pi / 3
				-- ogni spicchio e' storto: insieme fanno la spirale
				slices[i].CFrame = base * CFrame.Angles(0, 0, ang) * CFrame.new(0, 1.15 * grow, -0.15) * CFrame.Angles(0, 0, 0.5)
			end
		end, function()
			S.fade(disc, 0.3)
			for i = 1, 6 do
				S.fade(slices[i], 0.3)
			end
		end)
		S.say(u.model, "GUARDA LA SPIRALE...", c1, 1)
		S.fx("cone", { c = c1, dir = dir, from = G.pos(u), range = 14 })
		for i = 1, 3 do
			S.warn(S.ground(G.pos(u) + dir * (i * 4.5)), 1.5 + i, 0.7, c1)
		end

		S.seq({
			{ 0.7, function()
				if not (u.alive and u.root) then
					return
				end
				-- ipnosi: chi sta nel ventaglio gira su se stesso
				local from = G.pos(u)
				local list = G.targets(u.team, from, 15)
				for i = 1, #list do
					local t = list[i].u
					local d = G.flatDir(from, G.pos(t))
					if d:Dot(dir) > 0.6 or list[i].d < 3 then
						S.hitOne(u, t, 3 * k, { knock = 4, fx = item.fx, bag = w })
						S.status(t, "confuse", 1.6, 1, u)
						S.show("glyphs", t, { tx = "@", c = c1, n = 6 })
						S.say(G.pos(t) + UP * 3, "@_@", c1, 1.2)
					end
				end
			end },
			{ 0.8, function()
				if not (u.alive and u.root) then
					return
				end
				-- il lecca lecca gigante: su sopra la testa, poi giu' come una mazza
				local slam = S.ground(G.pos(u) + dir * 6.5)
				S.warn(slam, 5, 0.75, c1)
				local big = S.model(item, { height = 7 })
				S.anim(0.75, function(a)
					if not (big.Parent and u.root) then
						return
					end
					local hand = u.root.Position + UP * 1.5 + dir * 0.8
					local tilt
					if a < 0.6 then
						tilt = math.rad(-25) * (a / 0.6) -- carica all'indietro
					else
						local b = (a - 0.6) / 0.4
						tilt = math.rad(-25) + math.rad(115) * b * b -- giu' di colpo
					end
					S.place(big, S.face(hand, dir) * CFrame.Angles(-tilt, 0, 0))
				end, function()
					if u.alive then
						S.hit(u, slam, 5, 10 * k, { knock = 45, stun = 0.5, fx = item.fx, bag = w })
					end
					S.show("label", slam + UP * 3, { tx = "CRUNCH!", c = c1 })
					S.show("props", slam, { mode = "wedge", c = c1, c2 = c2, n = 12, r = 7, size = 0.5 })
					S.show("sparkle", slam, { c = c2, c2 = c1, n = 14 })
					S.shake(slam, 1.2)
					G.after(0.35, function()
						if big.Parent then
							S.fade(big, 0.4)
						end
					end, "lecca lecca")
				end)
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return false
			end
			return hypno(ps, item, w)
		end,
	}
end
