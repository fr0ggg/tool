-- FUCILE AL PLASMA (stella H, shoot): le palle di plasma esplosive partono come sempre, ma ogni colpo
-- scalda la canna. Al primo colpo e poi ogni quattro il fucile va in SURRISCALDAMENTO: le alette ai lati
-- si aprono sbuffando vapore ("TROPPO CALDO!") e il fucile sputa fuori la cartuccia di plasma rovente,
-- che atterra ai piedi del nemico e ronza tremando dentro il suo cerchio viola ("FSSS..."). Poi
-- "FWOOM!": la cartuccia si apre e ne esce una colonna di plasma che lancia in aria chi ci sta sopra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEAM = Color3.fromRGB(235, 235, 245)
	local METAL = Color3.fromRGB(120, 125, 135)
	local HOT = Color3.fromRGB(255, 90, 40)

	local function vent(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(190, 80, 255))
		local d = S.dir(u, ps.aim)
		local side = Vector3.new(-d.Z, 0, d.X)
		local function hand()
			if u.alive and u.root then
				return u.root.Position + UP * 0.6 + d * 2
			end
			return nil
		end
		-- le alette di raffreddamento si aprono ai lati della mano
		local fins = {}
		for i = 1, 2 do
			fins[i] = S.part({ size = Vector3.new(0.15, 0.9, 1.2), color = METAL, mat = "Metal", life = 1.3 })
		end
		S.anim(1.2, function(a)
			local h = hand()
			if not h then
				return
			end
			local open = math.min(1, a * 4) * (1 - math.max(0, a - 0.8) * 5)
			for i = 1, 2 do
				local s = (i == 1) and 1 or -1
				local p = h + side * s * 0.55
				if fins[i].Parent then
					fins[i].CFrame = CFrame.lookAt(p, p + d) * CFrame.Angles(0, 0, s * open * 1.1)
					fins[i].Color = METAL:Lerp(HOT, open)
				end
			end
		end)
		S.show("smoke", hand(), { c = STEAM, n = 5, r = 1 })
		S.show("meter", u, { tx = "CALORE", c = c, c2 = HOT, dur = 0.6 })
		S.say(u.model, "TROPPO CALDO!", HOT, 0.8)
		-- la cartuccia rovente vola ad arco ai piedi del nemico (punto bloccato qui)
		local P = S.ground(G.pos(e))
		local R = 5.5 * math.clamp(item.size or 1, 0.8, 1.5)
		local can = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 0.8, 0.8), color = c, neon = true, life = 1.6 })
		S.fly(can, hand(), P + UP * 0.4, 0.35, 3, nil, 2)
		S.warn(P, R, 0.95, c)
		G.after(0.35, function()
			if not can.Parent then
				return
			end
			S.show("ring", P + UP, { c = c, r = R, n = 2 })
			S.say(P + UP * 2, "FSSS...", c, 0.5)
			S.anim(0.6, function(a)
				if can.Parent then
					can.CFrame = CFrame.new(P + UP * 0.4 + side * math.sin(a * 60) * 0.15) * CFrame.Angles(0, a * 12, 0)
					can.Size = Vector3.new(1.4, 0.8, 0.8) * (1 + a * 0.6)
				end
			end)
		end, "plasma")
		G.after(0.95, function()
			S.remove(can)
			if not u.alive then
				return
			end
			S.show("label", P + UP * 9, { tx = "FWOOM!", c = c, size = 1.3 })
			local col = S.part({ shape = "Cylinder", size = Vector3.new(16, R * 1.3, R * 1.3), color = c, neon = true, transp = 0.3, life = 0.9,
				cf = CFrame.new(P + UP * 8) * CFrame.Angles(0, 0, math.pi / 2) })
			S.fade(col, 0.7)
			S.flash(P, c, R * 1.5)
			S.show("sparkle", P + UP * 4, { c = c, n = 10 })
			S.hit(u, P, R, 9 * k, { knock = 10, up = 30, fx = item.fx, bag = w })
			S.say(u.model, "AAH, FRESCO.", STEAM, 0.7)
		end, "plasma")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			vent(ps, item, w)
		end,
	}
end
