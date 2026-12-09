-- STIVALI LUNARI (stella L, buff): la gravita' lunare ti fa saltare lungo e scendere piano, come sempre. In
-- piu' sotto il nemico il prato diventa un pezzetto di Luna grigia con i crateri, e dai tuoi piedi parte
-- una fila di impronte di scarponi che cammina da sola fino a lui: "PASSO... PASSO...". All'ultima impronta
-- dal cielo scende piano piano, come sulla Luna, uno scarpone gigante: "PESTATA LUNARE!". Chi e' sotto
-- rimbalza in alto e fluttua lento, e per terra resta un'impronta enorme.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MOON = Color3.fromRGB(175, 175, 180)
	local DARK = Color3.fromRGB(95, 95, 105)
	local BOOT = Color3.fromRGB(235, 235, 240)

	local function flat(pos, w, l, look, c, transp, life)
		return S.part({ size = Vector3.new(w, 0.1, l), cf = CFrame.lookAt(pos + UP * 0.07, pos + UP * 0.07 + look), color = c, transp = transp, life = life })
	end

	local function steps(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cM = item.colors[2] or MOON
		local cB = item.colors[1] or BOOT
		local c = G.fxColor(item.fx, cB)
		local e = S.enemy(u, 60)
		local O = S.ground(G.pos(u))
		local P = S.ground(e and G.pos(e) or (O + S.dir(u, ps.aim) * 16))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local R = 4.5
		-- il pezzetto di Luna con tre crateri
		S.part({ shape = "Cylinder", size = Vector3.new(0.12, R * 2 + 1, R * 2 + 1), cf = CFrame.new(P + UP * 0.05) * CFrame.Angles(0, 0, math.pi / 2), color = cM, mat = "Slate", life = 3 })
		for i = 1, 3 do
			local a = i * 2.1
			local q = P + Vector3.new(math.cos(a), 0, math.sin(a)) * (R * 0.6)
			S.part({ shape = "Cylinder", size = Vector3.new(0.16, 1.4, 1.4), cf = CFrame.new(q + UP * 0.07) * CFrame.Angles(0, 0, math.pi / 2), color = DARK, life = 3 })
		end
		S.warn(P, R, 1.6, c)
		S.say(u.model, "PASSO... PASSO...", cB, 0.9)
		-- le impronte che camminano da sole
		local dist = (P - O).Magnitude
		local n = math.clamp(math.floor(dist / 3), 3, 10)
		for i = 1, n do
			G.after(0.1 + i * (1.0 / n), function()
				if not u.alive then
					return
				end
				local s = (i % 2 == 0) and 1 or -1
				local q = O:Lerp(P - d * R, i / n) + side * (0.7 * s)
				flat(q, 0.9, 1.7, d, DARK, 0.15, 2.4)
				if i % 3 == 0 then
					S.fx("poof", { c = cM, pos = q, r = 1 })
				end
			end, "stivali lunari passo")
		end
		-- lo scarpone gigante scende lento
		local sole = S.part({ size = Vector3.new(3.6, 1, 6), color = DARK, life = 3 })
		local shaft = S.part({ size = Vector3.new(3.2, 4.5, 3.2), color = cB, life = 3 })
		local band = S.part({ size = Vector3.new(3.4, 0.6, 3.4), color = c, neon = true, life = 3 })
		local st = { y = 40 }
		S.loop(function(dt, t)
			if not sole.Parent then
				return false
			end
			local cf = S.face(P + UP * (st.y + 0.5), d) * CFrame.Angles(math.sin(t * 2) * 0.08, 0, 0)
			sole.CFrame = cf * CFrame.new(0, 0, -0.8)
			shaft.CFrame = cf * CFrame.new(0, 2.7, 0.6)
			band.CFrame = cf * CFrame.new(0, 3.8, 0.6)
			return true
		end, 3)
		S.seq({
			{ 0.8, function()
				S.anim(1.0, function(a)
					st.y = 40 * (1 - S.ease.inOut(a))
				end)
			end },
			{ 1.8, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "PESTATA LUNARE!", c = c, size = 1.4 })
				S.fx("quake", { pos = P, r = R + 3 })
				S.show("smoke", P + UP, { c = cM, n = 8, r = R })
				local _, list = S.hit(u, P, R, 10 * k, { knock = 12, up = 14, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "lift", 1.2)
				end
				flat(P, 3.8, 6.2, d, DARK, 0, 1.6)
			end },
			{ 2.3, function()
				S.anim(0.5, function(a)
					st.y = 30 * a * a
				end)
				S.fade(sole, 0.5)
				S.fade(shaft, 0.5)
				S.fade(band, 0.5)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.1, function()
				steps(ps, item)
			end, "stivali lunari")
		end,
	}
end
