-- CYBORG (stella D, potere): diventi mezzo robot come sempre. In piu' meta' del corpo si copre di
-- piastre di metallo e ti si accende un occhio rosso: un raggio sottile cerca il nemico piu' vicino e
-- gli lascia un mirino per terra (l'avviso). Il braccio si apre e diventa un cannone che spara una
-- raffica di 5 colpi sul punto puntato; poi il cannone si richiude "CLICK!". Succede due volte.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(150, 160, 175)
	local RED = Color3.fromRGB(255, 40, 40)

	local function burst(ps, item, bag, eye, gun, ext)
		local u = ps.unit
		if not (u and u.alive and u.root and gun.Parent) then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[3] or RED)
		local t = S.enemy(u, 40)
		local spot = S.ground(t and G.pos(t) or S.front(u, 16, ps.aim))
		S.say(u.model, "BERSAGLIO TROVATO", c, 0.9)
		S.warn(spot, 3.5, 0.8, c)
		local laser = S.part({ size = Vector3.new(0.12, 0.12, 1), color = c, neon = true, life = 0.8 })
		S.anim(0.8, function(a)
			if laser.Parent and eye.Parent then
				local e = eye.Position
				laser.Size = Vector3.new(0.12, 0.12, (spot - e).Magnitude)
				laser.CFrame = CFrame.lookAt((e + spot) / 2, spot)
			end
			ext.v = a
		end)
		for i = 1, 5 do
			S.seq({
				{ 0.8 + (i - 1) * 0.12, function()
					if not (u.alive and gun.Parent) then
						return
					end
					local m = gun.Position + u.root.CFrame.LookVector * (gun.Size.X / 2 + 0.3)
					local p = spot + Vector3.new(math.random(-10, 10) / 10, 1.5, math.random(-10, 10) / 10)
					S.fx("muzzle", { pos = m, c = c })
					local tr = S.part({ size = Vector3.new(0.25, 0.25, (p - m).Magnitude), cf = CFrame.lookAt((m + p) / 2, p), color = c, neon = true, life = 0.12 })
					S.remove(tr, 0.1)
					S.fx("beamhit", { pos = p, c = c })
					S.hit(u, spot, 3.5, 3 * k, { knock = 12, fx = item.fx, bag = bag })
				end },
			})
		end
		S.seq({
			{ 1.6, function()
				S.anim(0.3, function(a)
					ext.v = 1 - a
				end)
				S.show("label", G.pos(u) + UP * 4, { tx = "CLICK!", c = STEEL, size = 0.6 })
			end },
		})
	end

	local function cyborg(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local bag = { item = item }
		local cs = item.colors[1] or STEEL
		local c = G.fxColor(item.fx, item.colors[3] or RED)
		local plate = S.part({ size = Vector3.new(1.1, 2.2, 1.3), color = cs, mat = "DiamondPlate", life = 9 })
		local eye = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = c, neon = true, life = 9 })
		local gun = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 0.9, 0.9), color = cs, mat = "Metal", life = 9 })
		local ext = { v = 0 } -- 0 = braccio normale, 1 = cannone aperto
		S.show("glitch", u, { c = cs, dur = 0.6 })
		S.loop(function()
			if not (u.alive and u.root and plate.Parent) then
				S.remove(plate)
				S.remove(eye)
				S.remove(gun)
				return false
			end
			local cf = u.root.CFrame
			plate.CFrame = cf * CFrame.new(-0.55, 0.2, 0)
			eye.CFrame = cf * CFrame.new(-0.25, 1.65, -0.55)
			local L = 0.3 + ext.v * 2.2
			gun.Size = Vector3.new(L, 0.9, 0.9)
			gun.CFrame = cf * CFrame.new(1.4, 0.3, -0.3 - L / 2) * CFrame.Angles(0, math.pi / 2, 0)
			return true
		end, 9)
		S.seq({
			{ 1.0, function()
				burst(ps, item, bag, eye, gun, ext)
			end },
			{ 5.5, function()
				burst(ps, item, bag, eye, gun, ext)
			end },
			{ 8.3, function()
				if plate.Parent then
					S.fade(plate, 0.4)
					S.fade(eye, 0.4)
					S.fade(gun, 0.4)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			cyborg(ps, item)
		end,
	}
end
