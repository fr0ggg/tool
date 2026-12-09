-- POLLINE (stella J, aura): la nube che fa starnutire resta. In piu' una scia di polline dorato vola
-- dritta sotto il naso del nemico e gli fa il solletico: "AH..." "AAH..." "AAAH..." con il conto alla
-- rovescia sopra la testa (e il cerchio a terra). Lo starnuto e' cosi' forte che lo spara all'indietro
-- come un razzo: "ETCIUUU!" vola via stordito tra i granelli gialli, e tu gli auguri "SALUTE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 215, 60)
	local PALE = Color3.fromRGB(255, 245, 170)

	local function tickle(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[2] or GOLD)
		local c2 = item.colors[1] or PALE
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local nose = P + UP * 4.2 - d * 0.8
		-- la scia di granelli che vola fino al naso
		for i = 1, 6 do
			local g = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = (i % 2 == 0) and c or c2, neon = true, life = 2 })
			S.fly(g, G.pos(u) + UP * 2, nose + Vector3.new(math.cos(i), 0.3 * (i % 3), math.sin(i)) * 0.6, 0.4 + i * 0.06, 2)
			G.after(1.7, function()
				S.fade(g, 0.2)
			end, "polline")
		end
		-- un fiorellino che fa il solletico sotto il naso
		local flower = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = c, neon = true, life = 1.9, cf = CFrame.new(nose) })
		S.anim(1.4, function(a)
			if flower.Parent then
				flower.CFrame = CFrame.new(nose + Vector3.new(-d.Z, 0, d.X) * math.sin(a * 40) * 0.4)
			end
		end)
		S.say(u.model, "UN BEL FIORE PER TE!", c, 0.8)
		S.warn(P, 3.5, 1.5, c)
		S.show("count", P + UP * 6, { n = 3, tx = "ETCIUUU!", c = c, dur = 1.5 })
		local AH = { "AH...", "AAH...", "AAAH..." }
		for i = 1, 3 do
			G.after(0.3 + (i - 1) * 0.4, function()
				if u.alive and e.alive then
					S.say(e.model or G.pos(e), AH[i], c2, 0.4)
				end
			end, "polline ah")
		end
		G.after(1.55, function()
			S.remove(flower)
			if not u.alive then
				return
			end
			-- lo starnuto: spruzzo verso di te, e lui vola all'indietro
			S.fx("cone", { c = c, dir = -d, from = nose, range = 7 })
			S.show("props", nose, { c = c, c2 = c2, n = 14, mode = "ball", size = 0.3 })
			S.show("label", P + UP * 7, { tx = "ETCIUUU!", c = c, size = 1.4 })
			S.shake(P, 0.6)
			local _, list = S.hit(u, P - d * 1.5, 5, 7 * k, { knock = 55, up = 14, stun = 0.7, fx = item.fx, bag = bag })
			for i = 1, #list do
				if list[i].u.model then
					S.fx("dash", { c = c, model = list[i].u.model })
				end
			end
			G.after(0.4, function()
				if u.alive then
					S.say(u.model, "SALUTE!", c2, 0.8)
				end
			end, "polline")
		end, "polline")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				tickle(ps, item)
			end, "polline")
		end,
	}
end
