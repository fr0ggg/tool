-- CAPRIOLA (stella F, movimento): rotoli via come sempre, ma la capriola e' contagiosa! Sotto il nemico
-- piu' vicino si accende un cerchio a spicchi gialli, rossi e blu che gira come un pallone da spiaggia.
-- Un attimo dopo lui e chi gli sta accanto fanno per forza una capriola in aria ("OPLA'!"), con un
-- pallone che gli rotola sopra la testa, e atterrano tutti confusi.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DEF = { Color3.fromRGB(255, 220, 40), Color3.fromRGB(230, 50, 50), Color3.fromRGB(50, 110, 230) }

	local function contagion(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cols = { item.colors[1] or DEF[1], item.colors[2] or DEF[2], item.colors[3] or DEF[3] }
		local ce = G.fxColor(item.fx, cols[1])
		local R = 4.5 * math.clamp(item.size or 1, 0.8, 1.5)
		G.after(0.3, function()
			if not u.alive then
				return
			end
			local e = S.enemy(u, 40)
			if not e then
				return
			end
			local P = S.ground(G.pos(e))
			S.warn(P, R, 0.7, ce)
			S.say(u.model, "TOCCA A TE!", cols[1], 0.8)
			-- spicchi del pallone che girano attorno al punto
			local slices = {}
			for i = 1, 6 do
				slices[i] = S.part({ size = Vector3.new(2.4, 0.2, R * 0.8), color = cols[(i - 1) % 3 + 1], neon = true, transp = 0.3, life = 1.2 })
			end
			S.anim(1.1, function(a)
				for i = 1, 6 do
					if slices[i].Parent then
						local ang = i * math.pi / 3 + a * 8
						local d = Vector3.new(math.cos(ang), 0, math.sin(ang))
						slices[i].CFrame = S.face(P + d * R * 0.55 + UP * 0.15, d)
						slices[i].Transparency = 0.3 + math.max(0, a - 0.7) * 2.3
					end
				end
			end)
			G.after(0.7, function()
				if not u.alive then
					return
				end
				local _, list = S.hit(u, P, R, 8 * k, { knock = 10, up = 50, fx = item.fx, bag = bag })
				for i = 1, #list do
					local v = list[i].u
					S.status(v, "confuse", 1.5, 1, u)
					S.show("label", v, { tx = "OPLA'!", c = cols[2] })
					-- il pallone che gli fa la capriola sopra
					local vp = G.pos(v)
					local side = G.flatDir(G.pos(u), vp)
					local ball = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), color = cols[(i % 3) + 1], life = 1 })
					S.fly(ball, vp - side * 3 + UP * 2, vp + side * 3 + UP * 2, 0.8, 6, function()
						S.remove(ball)
					end, 2)
				end
				if #list > 0 then
					S.show("confetti", P + UP * 3, { c = cols[1], c2 = cols[3], n = 16 })
				end
			end, "capriola")
		end, "contagio")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			contagion(ps, item)
		end,
	}
end
