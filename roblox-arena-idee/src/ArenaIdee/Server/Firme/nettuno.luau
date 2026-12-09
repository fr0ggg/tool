-- NETTUNO (stella G, forza): il vortice gelato normale resta. Al primo colpo e poi uno si' e uno no, un
-- Nettuno in miniatura scende sopra il nemico. Sulla sua faccia blu c'e' la GRANDE MACCHIA SCURA: si apre
-- come un occhio e lo guarda (cerchio d'avviso). Poi dalla macchia scende una colonna di vento gelido che
-- gira velocissima, "VENTO A 2000 ALL'ORA!": solleva chi c'e' sotto, lo fa girare e lo lascia mezzo surgelato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(50, 110, 230)
	local DARK = Color3.fromRGB(15, 25, 70)
	local WIND = Color3.fromRGB(190, 230, 255)

	local function storm(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local foe = G.nearestEnemy(u.team, S.aim(u, ps.aim, 50), 14) or S.enemy(u, 45)
		if not foe then
			return false
		end
		local k = S.mul(item)
		local cb = item.colors[1] or BLUE
		local cw = G.fxColor(item.fx, WIND)
		local R = 4.5 * math.clamp(item.size or 1, 0.8, 1.4)
		local P = S.ground(G.pos(foe))
		local H = 13
		item.ready = math.max(item.ready or 0, G.now() + 2)
		local planet = S.part({ shape = "Ball", size = Vector3.new(5, 5, 5), color = cb, mat = "Glass", life = 3 })
		local band = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 8, 8), color = item.colors[2] or WIND, transp = 0.5, life = 3 })
		local spot = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = DARK, life = 3 })
		local col = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 2 * R, 2 * R), color = cw, transp = 0.55, mat = "Glass", life = 3 })
		col.Transparency = 1
		local h, eye, spin, colOn = H + 12, 0, 0, false
		S.loop(function(dt, t)
			if not planet.Parent then
				return false
			end
			spin = spin + dt * (colOn and 14 or 1.5)
			local top = P + UP * h
			planet.CFrame = CFrame.new(top) * CFrame.Angles(0, spin * 0.3, 0)
			band.CFrame = CFrame.new(top) * CFrame.Angles(0.25, spin * 0.3, math.pi / 2)
			local s = 0.4 + eye * 2.2
			spot.Size = Vector3.new(s, s * 0.7, s)
			spot.CFrame = CFrame.new(top - UP * 2.2)
			if colOn then
				col.CFrame = CFrame.new(P + UP * (h / 2)) * CFrame.Angles(0, spin, math.pi / 2)
				col.Size = Vector3.new(h, 2 * R * (0.8 + 0.2 * math.sin(t * 20)), 2 * R * (0.8 + 0.2 * math.sin(t * 20)))
			end
			return t < 2.9
		end, 3.2)
		S.say(u.model, "ARRIVA IL PIANETA BLU!", cb, 0.8)
		S.anim(0.45, function(a)
			h = H + 12 * (1 - S.ease.out(a))
		end)
		S.warn(P, R, 1.0, cw)
		S.seq({
			{ 0.35, function()
				S.anim(0.4, function(a)
					eye = S.ease.back(a)
				end)
				S.say(spot, "TI VEDO...", WIND, 0.7)
			end },
			{ 1.0, function()
				if not u.alive then
					return
				end
				colOn = true
				col.Transparency = 0.55
				S.show("label", P + UP * 6, { tx = "VENTO A 2000 ALL'ORA!", c = cw, size = 0.9 })
				S.show("ring", P + UP * 1, { c = cw, r = R })
				S.fx("vortex", { c = cw, pos = P, r = R, time = 0.8 })
				local _, list = S.hit(u, P, R, 11 * k, { knock = 0, up = 45, slow = 2, fx = item.fx, bag = w })
				for j = 1, #(list or {}) do
					S.status(list[j].u, "stun", 0.6, 1, u)
					S.show("glyphs", list[j].u, { tx = "*", c = WIND, n = 6, mode = "spin" })
				end
			end },
			{ 1.7, function()
				colOn = false
				S.fade(col, 0.3)
				S.show("smoke", P + UP, { c = WIND, n = 6 })
				S.say(P + UP * 3, "BRRR!", WIND, 0.6)
				S.anim(0.6, function(a)
					h = H + 14 * a
					eye = 1 - a
				end, function()
					S.fade(planet, 0.3)
					S.fade(band, 0.3)
					S.fade(spot, 0.3)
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
			return storm(ps, item, w)
		end,
	}
end
