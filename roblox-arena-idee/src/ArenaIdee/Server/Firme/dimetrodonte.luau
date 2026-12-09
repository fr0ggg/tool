-- DIMETRODONTE (stella I, aura): l'aria calda attorno a te resta. In piu' ti si alza sulla schiena la
-- VELA a ventaglio e dal cielo scende un raggio di sole: "PRENDO IL SOLE...". La vela si carica, da rossa
-- diventa bianca e lucente, poi si gira come uno specchio verso il nemico (cerchio a terra) e gli rimanda
-- addosso tutto il sole in un raggio: "SFRIGOLA!". Il punto resta rovente per un attimo, poi la vela si spegne.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SUN = Color3.fromRGB(255, 240, 150)
	local HOT = Color3.fromRGB(255, 255, 230)

	local function sail(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or Color3.fromRGB(200, 60, 40)
		local c2 = item.colors[2] or Color3.fromRGB(240, 140, 50)
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 130, 40))
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local N = 7
		local spines, skin = {}, {}
		for i = 1, N do
			local f = (i - 1) / (N - 1)
			local h = (1.2 + 2.6 * math.sin(f * math.pi)) * sz
			spines[i] = { h = h, x = (f - 0.5) * 2.6 * sz, p = S.part({ size = Vector3.new(0.18, h, 0.18), color = c2, life = 3.8 }) }
			skin[i] = S.part({ size = Vector3.new(0.4 * sz, h * 0.9, 0.08), color = c1, mat = "Fabric", life = 3.8 })
		end
		local st = { rise = 0, heat = 0, tilt = 0, aim = nil }
		S.anim(0.5, function(a)
			st.rise = S.ease.back(a)
		end)
		S.loop(function(dt, t)
			if not (spines[1].p.Parent and u.alive and u.root) then
				return false
			end
			local base = u.root.CFrame * CFrame.new(0, 0.6, 0.9)
			if st.aim then
				-- la vela si gira come uno specchio verso il nemico
				local look = G.flatDir(u.root.Position, st.aim)
				base = CFrame.lookAt(base.Position, base.Position + look) * CFrame.Angles(0, math.rad(90) * st.tilt, 0)
			end
			local col = c1:Lerp(HOT, st.heat)
			for i = 1, N do
				local s = spines[i]
				local h = s.h * st.rise
				s.p.Size = Vector3.new(0.18, math.max(h, 0.05), 0.18)
				s.p.CFrame = base * CFrame.new(0, 0, s.x * 0.15) * CFrame.new(s.x, h / 2, 0)
				skin[i].Size = Vector3.new(0.4 * sz, math.max(h * 0.9, 0.05), 0.08)
				skin[i].CFrame = base * CFrame.new(s.x + 0.2 * sz, h * 0.45, 0)
				skin[i].Color = col
				skin[i].Material = st.heat > 0.6 and Enum.Material.Neon or Enum.Material.Fabric
			end
			return t < 3.7
		end, 3.8)
		S.say(u.model, "PRENDO IL SOLE...", SUN, 1)
		S.show("spot", u.model, { c = SUN, dur = 1.2 })
		S.show("meter", u.model, { tx = "SOLE", c = SUN, dur = 1.1 })
		S.anim(1.2, function(a)
			st.heat = a
		end)
		local P
		S.seq({
			-- la vela-specchio punta il nemico
			{ 1.2, function()
				local e = u.alive and S.enemy(u, 45)
				if not e then
					return
				end
				P = S.ground(G.pos(e))
				st.aim = P
				S.anim(0.3, function(a)
					st.tilt = a
				end)
				S.warn(P, 4.5, 0.8, c)
				S.say(u.model, "PIENO DI SOLE!", HOT, 0.7)
			end },
			-- il raggio di sole rimandato
			{ 2.0, function()
				if not (P and u.alive and u.root) then
					return
				end
				S.fx("line", { big = true, c = SUN, from = u.root.Position + UP * 3, to = P + UP * 0.5, w = 1.2 })
				S.show("label", P + UP * 6, { tx = "SFRIGOLA!", c = c, size = 1.2 })
				S.show("smoke", P, { c = Color3.fromRGB(90, 80, 70), n = 4 })
				S.hit(u, P, 4.5, 7 * k, { knock = 15, burn = 2, fx = item.fx, bag = bag })
				local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 9, 9), color = c, neon = true, transp = 0.4, life = 1.4,
					cf = CFrame.new(P + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2) })
				S.fade(disc, 1.3)
			end },
			-- il punto resta rovente: chi resta li' scotta ancora
			{ 2.5, function()
				if P and u.alive then
					S.hit(u, P, 4.5, 2 * k, { knock = 10, fx = item.fx, bag = bag })
				end
			end },
			{ 3.0, function()
				if P and u.alive then
					S.hit(u, P, 4.5, 2 * k, { knock = 10, fx = item.fx, bag = bag })
				end
				S.anim(0.5, function(a)
					st.heat = 1 - a
					st.rise = 1 - a
				end)
				if u.model then
					S.say(u.model, "...CHE TINTARELLA", c2, 0.7)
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
			sail(ps, item)
		end,
	}
end
