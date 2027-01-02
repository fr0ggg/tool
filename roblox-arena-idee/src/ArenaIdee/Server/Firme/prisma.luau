-- PRISMA (stella I, sparo): i sette raggi colorati partono come sempre. Al primo colpo e poi ogni quattro,
-- attorno al nemico spuntano da terra sette piccoli prismi di vetro. Un raggio bianco salta da un prisma
-- all'altro e li accende uno per uno, rosso, arancio, giallo, verde, azzurro, blu, viola (cerchio =
-- avviso). Poi tutti e sette sparano insieme verso il centro: "ARCOBALENO!", e lui resta frastornato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(255, 255, 255)
	local GLASS = Color3.fromRGB(220, 240, 255)
	local RAIN = {
		Color3.fromRGB(255, 60, 60), Color3.fromRGB(255, 150, 40), Color3.fromRGB(255, 230, 60), Color3.fromRGB(80, 220, 90),
		Color3.fromRGB(70, 210, 255), Color3.fromRGB(60, 90, 255), Color3.fromRGB(170, 80, 255),
	}
	local N = 7

	local function rainbow(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		local R = 5
		local spots, prisms = {}, {}
		for i = 1, N do
			local v = CFrame.Angles(0, math.pi + (i - 1) / N * math.pi * 2, 0):VectorToWorldSpace(d)
			spots[i] = S.ground(P + v * R)
			prisms[i] = S.part({ shape = "Wedge", size = Vector3.new(0.9, 0.1, 1.2), color = GLASS, mat = "Glass", transp = 0.35, life = 2.6,
				cf = S.face(spots[i], -v) })
		end
		-- i prismi spuntano da terra
		S.anim(0.3, function(a)
			for i = 1, N do
				local p = prisms[i]
				if p.Parent then
					local hgt = 0.1 + 1.9 * S.ease.back(a)
					local cf = p.CFrame - p.CFrame.Position
					p.Size = Vector3.new(0.9, hgt, 1.2)
					p.CFrame = cf + spots[i] + UP * (hgt / 2)
				end
			end
		end)
		S.warn(P, 3.3, 1.2, RAIN[1])
		S.show("ring", P + UP * 0.3, { c = WHITE, r = R, dur = 1.1 })
		-- il raggio bianco salta da un prisma all'altro e li accende
		local from = G.pos(u) + UP * 2
		for i = 1, N do
			G.after(0.3 + (i - 1) * 0.12, function()
				if not u.alive then
					return
				end
				local p = prisms[i]
				local to = spots[i] + UP * 1.2
				S.fx("line", { c = WHITE, from = from, to = to, w = 0.25 })
				if p.Parent then
					p.Color = RAIN[i]
					p.Material = Enum.Material.Neon
					p.Transparency = 0.15
				end
				S.show("sparkle", to, { c = RAIN[i], n = 2 })
				from = to
			end, "prisma accende")
		end
		-- tutti insieme verso il centro
		G.after(1.5, function()
			if not u.alive then
				return
			end
			for i = 1, N do
				S.fx("line", { big = true, c = RAIN[i], from = spots[i] + UP * 1.2, to = P + UP * 1.5, w = 0.5 })
			end
			S.show("rainbow", P, { c = RAIN[3] })
			S.show("label", P + UP * 6, { tx = "ARCOBALENO!", c = RAIN[5], size = 1.2 })
			S.flash(P, WHITE, 4)
			local _, list = S.hit(u, P, 3.3, 9 * k, { knock = 20, fx = item.fx, bag = w })
			for i = 1, #list do
				S.status(list[i].u, "confuse", 1.5, 1, u)
			end
			for i = 1, N do
				if prisms[i].Parent then
					S.fade(prisms[i], 0.6)
				end
			end
		end, "prisma arcobaleno")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			rainbow(ps, item, w)
		end,
	}
end
