-- GALASSIA (stella F, forza): il vortice normale resta. Al primo colpo e poi un colpo si' e uno no, attorno
-- al nemico si accendono cinque stelle una dopo l'altra e fili di luce le uniscono: gli disegni addosso una
-- COSTELLAZIONE col suo nome buffo ("LA COSTELLAZIONE DEL CALZINO!"). Poi le stelle crollano tutte
-- insieme sul centro: "PUFF COSMICO!", il nemico viene sbalzato in su e resta rallentato e stordito.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STAR = Color3.fromRGB(255, 245, 190)
	local VIOLET = Color3.fromRGB(150, 80, 255)
	local NAMES = { "DEL CALZINO", "DEL MESTOLO", "DELLA CIABATTA", "DELLO SPAZZOLINO", "DEL PANINO", "DELLA PAPERELLA" }

	local function constellation(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local foe = G.nearestEnemy(u.team, S.aim(u, ps.aim, 50), 14) or S.enemy(u, 45)
		if not foe then
			return false
		end
		local k = S.mul(item)
		local cs = item.colors[1] or STAR
		local cl = G.fxColor(item.fx, item.colors[2] or VIOLET)
		local R = 5 * math.clamp(item.size or 1, 0.8, 1.4)
		local P = S.ground(G.pos(foe))
		item.ready = math.max(item.ready or 0, G.now() + 2)
		S.say(u.model, "GUARDA LE STELLE!", cl, 0.8)
		S.show("beamto", u, { from = G.pos(u) + UP * 2, c = cl })
		S.warn(P, R, 1.0, cl)
		-- cinque stelle attorno al nemico, a forma irregolare
		local pts, stars, lines = {}, {}, {}
		local a0 = math.random() * math.pi * 2
		for i = 1, 5 do
			local a = a0 + (i - 1) * (math.pi * 2 / 5) + (math.random() - 0.5) * 0.6
			pts[i] = P + Vector3.new(math.cos(a), 0, math.sin(a)) * R * (0.75 + math.random() * 0.3) + UP * (2.5 + math.random() * 2.5)
		end
		for i = 1, 5 do
			S.seq({ { (i - 1) * 0.12, function()
				stars[i] = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), cf = CFrame.new(pts[i]), color = cs, neon = true, life = 1.8 })
				S.show("sparkle", pts[i], { c = cs, n = 4 })
			end } })
		end
		-- i fili di luce che uniscono le stelle (crescono uno dopo l'altro)
		for i = 1, 5 do
			S.seq({ { 0.3 + (i - 1) * 0.1, function()
				local a, b = pts[i], pts[(i % 5) + 1]
				local ln = S.part({ size = Vector3.new(0.12, 0.12, 0.1), color = cl, neon = true, life = 1.4 })
				lines[i] = ln
				S.anim(0.12, function(f)
					if ln.Parent then
						local e = a:Lerp(b, f)
						ln.Size = Vector3.new(0.12, 0.12, math.max(0.1, (e - a).Magnitude))
						ln.CFrame = CFrame.lookAt((a + e) / 2, b)
					end
				end)
			end } })
		end
		S.seq({
			{ 0.65, function()
				S.show("label", P + UP * 7, { tx = "LA COSTELLAZIONE " .. NAMES[math.random(1, #NAMES)] .. "!", c = cs, size = 0.8 })
			end },
			{ 0.8, function()
				-- crollo: stelle verso il centro, fili che si accorciano
				local center = P + UP * 2
				S.anim(0.2, function(f)
					for i = 1, 5 do
						local st = stars[i]
						if st and st.Parent then
							st.CFrame = CFrame.new(pts[i]:Lerp(center, f * f))
						end
						if lines[i] and lines[i].Parent then
							lines[i].Transparency = f
						end
					end
				end)
			end },
			{ 1.0, function()
				for i = 1, 5 do
					S.remove(stars[i])
					S.remove(lines[i])
				end
				if not u.alive then
					return
				end
				S.flash(P + UP * 2, cs, R + 2)
				S.show("label", P + UP * 4, { tx = "PUFF COSMICO!", c = cl, size = 1.1 })
				S.show("glyphs", P + UP * 2, { tx = "*+*", c = cs, n = 10, mode = "burst", dur = 0.6 })
				local _, list = S.hit(u, P, R, 11 * k, { knock = 8, up = 30, slow = 2, fx = item.fx, bag = w })
				for j = 1, #(list or {}) do
					S.status(list[j].u, "stun", 0.6, 1, u)
				end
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
			return constellation(ps, item, w)
		end,
	}
end
