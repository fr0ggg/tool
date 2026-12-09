-- AMORE (stella D, potere): l'aura normale di cuoricini resta. In piu' sopra di te appare un cuore
-- gigante che batte "TU-TUM": prima di ogni battito un cerchio rosa per terra (0,5 s), poi il cuore si
-- gonfia, un'onda rosa ti cura un poco e spinge via i nemici. Al quinto battito il cuore scoppia in
-- una pioggia di cuoricini (cerchio piu' largo, 0,6 s): chi ci sta sotto inciampa "OPS!" e rallenta.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 110, 170)

	local function heartbeat(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or PINK)
		local r = ((item.p and item.p.radius) or 12) * 1.25 * math.max(1, math.sqrt(item.size or 1))
		local heart = S.model(item, { height = 3 })
		S.remove(heart, 5.6)
		S.loop(function(dt, t)
			if not (u.alive and u.root and heart.Parent) then
				S.remove(heart)
				return false
			end
			S.place(heart, CFrame.new(G.pos(u) + UP * (6 + math.sin(t * 2) * 0.3)) * CFrame.Angles(0, t * 0.8, 0))
			return true
		end, 6)
		S.say(u.model, "TU-TUM...", c, 1)
		for beat = 1, 4 do
			local tb = 0.4 + beat * 0.9
			G.after(tb - 0.5, function()
				if u.alive and heart.Parent then
					S.warn(S.ground(G.pos(u)), r, 0.5, c)
				end
			end, "avviso battito")
			G.after(tb, function()
				if not (u.alive and heart.Parent) then
					return
				end
				local pos = S.ground(G.pos(u))
				S.grow(heart, 1.45, 1, 0.35)
				S.show("label", G.pos(u) + UP * 9, { tx = "TU-TUM", c = c, size = 0.7 })
				S.show("ring", pos, { c = c, r = r })
				G.heal(u, 4, u)
				S.hit(u, pos, r, 2 * k, { knock = 55, fx = item.fx, bag = bag })
			end, "battito")
		end
		-- quinto battito: il cuore scoppia
		G.after(4.3, function()
			if u.alive and heart.Parent then
				S.warn(S.ground(G.pos(u)), r * 1.2, 0.6, c)
				S.say(heart, "TU-TUM... TU-TUM!", c, 0.6)
			end
		end, "avviso scoppio")
		G.after(4.9, function()
			if not (u.alive and heart.Parent) then
				return
			end
			local top = S.cf(heart).Position
			local pos = S.ground(G.pos(u))
			S.remove(heart)
			S.fx("pop", { pos = top, r = 4, c = c })
			S.show("glyphs", top, { tx = "<3", c = c, mode = "rain", n = 18 })
			S.show("confetti", top, { c = c, c2 = Color3.new(1, 1, 1), n = 24 })
			local n, list = S.hit(u, pos, r * 1.2, 8 * k, { knock = 15, slow = 2, fx = item.fx, bag = bag })
			for i = 1, #list do
				local o = list[i].u
				S.status(o, "stun", 0.6, 1, u)
				S.say(G.pos(o) + UP * 3, "OPS!", c, 0.8)
			end
		end, "scoppio")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			heartbeat(ps, item)
		end,
	}
end
