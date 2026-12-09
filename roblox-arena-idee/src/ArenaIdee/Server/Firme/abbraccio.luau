-- ABBRACCIO (stella C, arma): gli abbracci normali restano. Al primo colpo e poi ogni 3, l'ABBRACCIONE
-- DA ORSO: due braccia lunghe e morbide si allungano da te fino al nemico (cerchio rosa sotto di lui) e
-- gli si chiudono attorno ("VIENI QUA!"). Tre strizzate: "STRIZZ!" a ogni stretta gli anelli si
-- stringono, schizzano cuoricini e la barra delle COCCOLE si riempie (e tu ti ricarichi un po'). Poi
-- "VOLA!": lo lanci via in alto e le braccia tornano a posto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 150, 190)
	local SOFT = Color3.fromRGB(255, 205, 225)

	local function stretch(part, a, b, w)
		local len = math.max(0.1, (b - a).Magnitude)
		part.Size = Vector3.new(w, w, len)
		part.CFrame = CFrame.lookAt((a + b) / 2, b)
	end

	local function flatDist(a, b)
		return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
	end

	local function bearHug(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local dir = S.dir(u, ps.aim)
		local t = G.nearestEnemy(u.team, G.pos(u) + dir * 7, 9)
		if not t or (G.pos(t) - G.pos(u)).Magnitude > 17 then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or PINK)
		local arms = {}
		for i = 1, 2 do
			arms[i] = S.part({ size = Vector3.new(0.8, 0.8, 1), color = SOFT, mat = "Fabric", life = 2.4 })
		end
		local rings = {}
		local reach = 0
		local squeeze = 0
		local function draw()
			if not (u.alive and u.root and t.alive) then
				return
			end
			local me = u.root.Position + UP * 0.8
			local tp = G.pos(t) + UP * 0.6
			local f = G.flatDir(me, tp)
			local side = Vector3.new(-f.Z, 0, f.X)
			for i = 1, 2 do
				local s = i == 1 and 1 or -1
				local from = me + side * s * 0.9
				local to = from:Lerp(tp + side * s * (1.4 - squeeze * 0.5), reach)
				if arms[i].Parent then
					stretch(arms[i], from, to, 0.8)
				end
			end
			for i = 1, #rings do
				if rings[i].Parent then
					local d = 3.4 - squeeze * 0.9
					rings[i].Size = Vector3.new(0.6, d, d)
					rings[i].CFrame = CFrame.new(tp + UP * ((i - 1.5) * 0.9)) * CFrame.Angles(0, 0, math.pi / 2)
				end
			end
		end
		S.say(u.model, "VIENI QUA!", c, 0.7)
		local at = S.ground(G.pos(t))
		S.warn(at, 3, 0.6, c)
		S.anim(0.6, function(a)
			reach = S.ease.out(a)
			draw()
		end)
		S.seq({
			{ 0.6, function()
				if not (u.alive and t.alive) or flatDist(G.pos(t), at) > 4 then
					for i = 1, 2 do
						S.remove(arms[i])
					end
					return
				end
				S.status(t, "grab", 1.4, 1, u)
				for i = 1, 2 do
					rings[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 3.4, 3.4), color = SOFT, mat = "Fabric", transp = 0.1, life = 1.6 })
				end
				S.show("meter", t, { tx = "COCCOLE", c = c, dur = 1 })
				S.anim(1.5, function(a)
					squeeze = math.max(0, math.sin(a * math.pi * 3))
					draw()
				end)
				for n = 1, 3 do
					S.seq({
						{ (n - 0.5) * 0.5, function()
							if u.alive and t.alive then
								S.show("label", t, { tx = "STRIZZ!", c = c, dur = 0.5 })
								S.show("confetti", G.pos(t) + UP * 2, { c = c, c2 = SOFT, n = 8 })
								S.hitOne(u, t, 3 * k, { knock = 0, fx = item.fx, bag = w })
								G.heal(u, 3, u)
							end
						end },
					})
				end
			end },
			{ 2.1, function()
				for i = 1, #rings do
					S.remove(rings[i])
				end
				for i = 1, 2 do
					S.remove(arms[i])
				end
				if u.alive and t.alive and flatDist(G.pos(t), at) < 5 then
					S.say(G.pos(t) + UP * 3, "VOLA!", c, 0.7)
					G.knock(t, G.flatDir(G.pos(u), G.pos(t)) * 55 + UP * 60)
					S.hitOne(u, t, 5 * k, { knock = 0, bag = w })
					S.show("glyphs", G.pos(t), { tx = "<3", c = c, n = 6, mode = "burst" })
				end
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
			return bearHug(ps, item, w)
		end,
	}
end
