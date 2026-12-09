-- FORCHETTA (stella D, mischia): le infilzate normali restano. Al primo colpo e poi ogni 5 pianti la
-- forchetta per terra ("TOC!"): sotto il nemico si accendono quattro cerchietti in fila e dal
-- terreno spuntano quattro rebbi d'argento giganti che lo sparano in aria. Poi i rebbi girano come
-- quando si arrotolano gli spaghetti ("GIRA GIRA!"), con un filo giallo che gli si avvolge attorno,
-- e alla fine lo lanciano via con un colpo di polso: "VIA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(205, 210, 220)
	local PASTA = Color3.fromRGB(245, 215, 110)

	local function twirl(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local aim = S.aim(u, ps.aim, 18)
		local t = G.nearestEnemy(u.team, aim, 8)
		if not t or (G.pos(t) - G.pos(u)).Magnitude > 18 then
			return false
		end
		local k = S.mul(item)
		local c = item.colors[1] or SILVER
		local ctr = S.ground(G.pos(t)) -- mira bloccata
		local d = G.flatDir(G.pos(u), ctr)
		local side = Vector3.new(-d.Z, 0, d.X)
		S.show("label", u.root.Position + UP * 4, { tx = "TOC!", c = c })
		S.fx("thud", { pos = S.front(u, 2), r = 2 })
		for i = 1, 4 do
			S.warn(ctr + side * (i - 2.5) * 1.1, 1.1, 0.6, c)
		end
		S.warn(ctr, 3, 0.6, G.fxColor(item.fx, PASTA))
		local tines = {}
		local up, spin = 0, 0
		for i = 1, 4 do
			tines[i] = S.part({ size = Vector3.new(0.6, 8, 0.6), color = c, mat = "Metal", life = 3.4 })
		end
		local tip = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 5, 5), color = G.fxColor(item.fx, PASTA), transp = 1, life = 3.4 })
		S.loop(function(dt, tt)
			if not tines[1].Parent then
				return false
			end
			for i = 1, 4 do
				local off = (i - 2.5) * 1.1
				local rot = CFrame.Angles(0, spin, 0)
				local p = ctr + (rot * CFrame.new(side * off)).Position + UP * (up * 8 - 4)
				tines[i].CFrame = CFrame.new(p) * rot
			end
			tip.CFrame = CFrame.new(ctr + UP * (up * 6)) * CFrame.Angles(0, spin * 2, math.pi / 2)
			return true
		end, 3.5)
		S.seq({
			{ 0.6, function()
				S.anim(0.18, function(a)
					up = S.ease.back(a)
				end)
				if u.alive then
					local _, list = S.hit(u, ctr, 3, 5 * k, { knock = 0, up = 55, fx = item.fx, bag = w })
					for j = 1, #list do
						S.status(list[j].u, "lift", 1.2, 1, u)
					end
				end
				S.fx("spikes", { pos = ctr, r = 3, c = c })
			end },
			{ 0.8, function()
				tip.Transparency = 0.2
				S.show("label", ctr + UP * 7, { tx = "GIRA GIRA!", c = PASTA })
				S.anim(1.1, function(a, dt)
					spin = spin + dt * (4 + a * 10)
					tip.Size = Vector3.new(0.4, 5 - a * 2.5, 5 - a * 2.5)
					if t.alive then
						local tp = G.pos(t)
						G.pull(t, Vector3.new(ctr.X - tp.X, 0, ctr.Z - tp.Z) * 0.3)
					end
				end)
			end },
			{ 1.9, function()
				if u.alive and t.alive and Vector3.new(G.pos(t).X - ctr.X, 0, G.pos(t).Z - ctr.Z).Magnitude < 4 then
					G.knock(t, d * 65 + UP * 40)
					S.hitOne(u, t, 6 * k, { knock = 0, fx = item.fx, bag = w })
					S.show("label", G.pos(t) + UP * 3, { tx = "VIA!", c = c, size = 1.3 })
				end
				S.anim(0.4, function(a)
					up = 1 - a
				end, function()
					for i = 1, 4 do
						S.remove(tines[i])
					end
					S.remove(tip)
				end)
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 then
				return false
			end
			return twirl(ps, item, w)
		end,
	}
end
