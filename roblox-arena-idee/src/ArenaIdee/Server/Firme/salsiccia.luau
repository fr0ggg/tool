-- SALSICCIA (stella F, arma): la catena di salsicce frusta come sempre. Ogni terzo colpo la lanci come un
-- lazo verso il nemico piu' vicino (sotto di lui si accende un cerchio rosa): le salsicce gli si
-- avvolgono attorno in spirale e lo stringono, "LEGATO COME UN SALAME!", e resta incollato li'. Poi la
-- carne sfrigola e le salsicce scoppiano una dopo l'altra come petardi: "POP! POP! POP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MEAT = Color3.fromRGB(205, 110, 90)
	local PINK = Color3.fromRGB(255, 160, 170)
	local N = 6

	local function lasso(ps, item, w)
		local u = ps.unit
		local k = S.mul(item)
		local c1 = item.colors[1] or MEAT
		local c2 = item.colors[2] or PINK
		local e = S.enemy(u, 24)
		if not e then
			return
		end
		local at = S.ground(G.pos(e))
		S.warn(at, 4.5, 0.6, c2)
		S.say(u.model, "OPLA'!", c2, 0.7)
		local links = {}
		local from = G.pos(u) + UP
		for i = 1, N do
			local p = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 0.7, 0.7), color = (i % 2 == 0) and c2 or c1, life = 3.2, cf = CFrame.new(from) })
			links[i] = p
		end
		local wrap = 0 -- 0 = in volo, poi si stringe
		local center = at
		local caught = false
		local t0 = G.now()
		S.loop(function()
			local t = G.now() - t0
			if t > 3 or not links[1].Parent then
				return false
			end
			if caught and e.alive and t > 0.6 then
				center = S.ground(G.pos(e))
			end
			for i = 1, N do
				local p = links[i]
				if p.Parent then
					local fly = math.clamp(t / 0.6 - (i - 1) * 0.05, 0, 1)
					local ang = i * (math.pi * 2 / N) + t * 6
					local r = 3.2 - wrap * 1.6
					local ring = center + UP * (0.6 + i * 0.45) + Vector3.new(math.cos(ang), 0, math.sin(ang)) * r
					local pos = from:Lerp(ring, fly) + UP * (math.sin(fly * math.pi) * 4)
					p.CFrame = CFrame.lookAt(pos, pos + Vector3.new(-math.sin(ang), 0, math.cos(ang))) * CFrame.Angles(0, math.pi / 2, 0)
				end
			end
			return true
		end, 3.2)
		S.seq({
			{ 0.6, function()
				if not u.alive then
					return
				end
				S.anim(0.25, function(a)
					wrap = a
				end)
				local _, list = S.hit(u, at, 4.5, 4 * k, { knock = 0, fx = item.fx, bag = w })
				for i = 1, #(list or {}) do
					local t = list[i].u
					if t == e then
						caught = true
					end
					S.status(t, "glue", 1.6, 1, u)
					S.show("label", G.pos(t) + UP * 4, { tx = "LEGATO COME UN SALAME!", c = c2, size = 0.9 })
				end
				S.show("smoke", at + UP * 2, { c = Color3.fromRGB(230, 230, 230), n = 4 })
			end },
		})
		for i = 1, N do
			G.after(1.3 + i * 0.22, function()
				local p = links[i]
				if not (p and p.Parent and u.alive) then
					return
				end
				local pp = p.Position
				S.show("label", pp + UP * 1.5, { tx = "POP!", c = c1, size = 0.6 })
				S.fx("pop", { pos = pp, r = 1.6, c = c1 })
				if caught and e.alive and (G.pos(e) - pp).Magnitude < 6 then
					S.hitOne(u, e, 1.2 * k, { knock = (i == N) and 30 or 4, up = (i == N) and 20 or nil, bag = w })
				end
				S.remove(p)
			end, "salsiccia pop")
		end
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			local u = ps.unit
			if not (w and u and u.alive and u.root) then
				return
			end
			if (w.n or 1) % 3 == 0 then
				lasso(ps, item, w)
			end
		end,
	}
end
