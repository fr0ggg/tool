-- ZERO ASSOLUTO (stella G, potere): il gelo normale attorno a te resta. In piu' accanto a te spunta un
-- termometro gigante: la colonnina rossa scende a vista, "-100°... -200°... -273°!", mentre a terra si
-- allarga il cerchio azzurro (l'avviso) e cadono fiocchi di neve. A zero assoluto tutto si ferma: i fiocchi
-- restano appesi nell'aria e chi e' nel cerchio si congela. Poi "CRACK!": il termometro scoppia e i fiocchi
-- precipitano come schegge di vetro.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ICE = Color3.fromRGB(170, 225, 255)
	local MERC = Color3.fromRGB(230, 40, 40)
	local NF = 8
	local STEPS = { "-100°", "-200°", "-273°!" }

	local function chill(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local ice = item.colors[1] or ICE
		local c = G.fxColor(item.fx, ice)
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local R = ((item.p and item.p.radius) or 14) * sz + 1
		local center = S.ground(G.pos(u))
		local side = u.root.CFrame.RightVector
		local tp = center + side * 3.5
		-- termometro: tubo di vetro, bulbo e colonnina che scende
		local tube = S.part({ shape = "Cylinder", size = Vector3.new(6, 1.1, 1.1), cf = CFrame.new(tp + UP * 4.5) * CFrame.Angles(0, 0, math.pi / 2), color = Color3.fromRGB(240, 250, 255), mat = "Glass", transp = 0.55, life = 2.6 })
		local bulb = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), cf = CFrame.new(tp + UP * 1.2), color = MERC, neon = true, life = 2.6 })
		local merc = S.part({ size = Vector3.new(0.5, 5, 0.5), color = MERC, neon = true, life = 2.6 })
		local level = 1
		S.loop(function(dt, t)
			if not merc.Parent then
				return false
			end
			local hgt = 0.2 + 4.8 * level
			merc.Size = Vector3.new(0.5, hgt, 0.5)
			merc.CFrame = CFrame.new(tp + UP * (1.8 + hgt / 2))
			merc.Color = MERC:Lerp(ice, 1 - level)
			return t < 2.5
		end, 2.6)
		S.anim(1.1, function(a)
			level = 1 - a
		end)
		S.warn(center, R, 1.2, c)
		S.say(tube, "BRRR...", ice, 0.8)
		for i = 1, #STEPS do
			G.after(0.3 + (i - 1) * 0.35, function()
				if tube.Parent then
					S.show("label", tp + UP * (8 + i * 0.4), { tx = STEPS[i], c = ice, size = 0.7 + i * 0.2 })
				end
			end, "zero")
		end
		-- fiocchi che cadono piano... e poi si fermano
		local flakes, frozen = {}, false
		for i = 1, NF do
			local ang = i / NF * math.pi * 2
			local r = R * (0.3 + (i % 3) * 0.25)
			local p0 = center + Vector3.new(math.cos(ang) * r, 9 + (i % 2) * 2, math.sin(ang) * r)
			flakes[i] = { part = S.part({ size = Vector3.new(0.9, 0.9, 0.15), cf = CFrame.new(p0), color = Color3.new(1, 1, 1), neon = true, life = 2.8 }) }
		end
		S.loop(function(dt, t)
			if frozen or not flakes[1].part.Parent then
				return false
			end
			for i = 1, NF do
				local f = flakes[i].part
				f.CFrame = CFrame.new(f.Position - UP * dt * 3) * CFrame.Angles(0, t * 3 + i, t * 2)
			end
			return t < 1.5
		end, 1.6)
		G.after(1.2, function()
			frozen = true
			if not u.alive then
				return
			end
			S.show("label", center + UP * 7, { tx = "ZERO!", c = ice, size = 1.4 })
			S.show("ring", center, { c = ice, r = R })
			S.hit(u, center, R, 5 * k, { knock = 0, freeze = 1, fx = item.fx, bag = bag })
			S.warn(center, R, 0.7, c)
		end, "zero")
		G.after(1.9, function()
			if not u.alive then
				return
			end
			S.show("label", tp + UP * 8, { tx = "CRACK!", c = c, size = 1.3 })
			S.show("props", tp + UP * 4, { c = ice, n = 8, mode = "wedge" })
			S.remove(tube)
			S.remove(merc)
			S.fade(bulb, 0.3)
			for i = 1, NF do
				local f = flakes[i].part
				if f.Parent then
					S.fly(f, f.Position, S.ground(f.Position) + UP * 0.3, 0.2, 0, function()
						S.fade(f, 0.3)
					end)
				end
			end
			G.after(0.2, function()
				if u.alive then
					S.fx("nova", { c = c, pos = center, r = R })
					S.hit(u, center, R, 9 * k, { knock = 25, fx = item.fx, bag = bag })
				end
			end, "zero")
		end, "zero")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			chill(ps, item)
		end,
	}
end
