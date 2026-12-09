-- PAGELLA (stella E, potere): oltre all'aura normale, la pagella ti si apre sopra la testa come un libro
-- e attorno a te girano i voti scritti in rosso; a terra si disegna il cerchio ("SCRUTINIO!"). Poi i voti
-- piovono: chi e' nel cerchio si becca un "4" stampato in testa e si siede sconsolato per un secondo
-- ("UFFA..."). A te invece arriva un bel "10" che diventa un piccolo scudo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(245, 240, 225)
	local BLUE = Color3.fromRGB(50, 80, 170)
	local RED = Color3.fromRGB(220, 30, 30)
	local GOLD = Color3.fromRGB(255, 200, 60)

	local function grades(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cp = item.colors[1] or PAPER
		local cb = item.colors[2] or BLUE
		local cr = G.fxColor(item.fx, RED)
		local R = (item.x and item.x.radius or 14) * math.clamp(item.size or 1, 0.8, 1.5)
		-- la pagella: due pagine che si aprono sopra la testa
		local pages = {
			S.part({ size = Vector3.new(1.6, 0.08, 2.2), color = cp, life = 2.4 }),
			S.part({ size = Vector3.new(1.6, 0.08, 2.2), color = cb, life = 2.4 }),
		}
		local C = S.ground(G.pos(u))
		S.say(u.model, "SCRUTINIO!", cb, 0.9)
		S.show("glyphs", C + UP * 2, { tx = "345674", c = cr, n = 12, r = 5, mode = "orbit", dur = 1.2 })
		S.anim(2.2, function(a)
			local top = G.pos(u) + UP * 4.5
			local look = S.dir(u)
			local open = math.min(1, a * 4) * 1.3
			for s = 1, 2 do
				local sg = (s == 1) and -1 or 1
				if pages[s].Parent then
					pages[s].CFrame = CFrame.lookAt(top, top + look) * CFrame.Angles(0, 0, sg * (math.pi / 2 - open)) * CFrame.new(sg * 0.8, 0, 0)
				end
			end
		end, function()
			for s = 1, 2 do
				if pages[s].Parent then
					S.fade(pages[s], 0.3)
				end
			end
		end)
		G.after(0.3, function()
			if not u.alive then
				return
			end
			-- avviso fermo 0,8 s; il centro resta dove si e' aperto
			C = S.ground(G.pos(u))
			S.warn(C, R, 0.8, cr)
			S.say(C + UP * 6, "ARRIVANO I VOTI...", cr, 0.8)
			local targets = S.targets(u.team, C, R + 2)
			local fall = {}
			for i = 1, math.min(#targets, 4) do
				local v = targets[i].u
				local card = S.part({ size = Vector3.new(1.2, 1.5, 0.1), color = cp, life = 1.2 })
				fall[i] = { v = v, card = card }
			end
			S.anim(0.8, function(a)
				for i = 1, #fall do
					local fc = fall[i]
					if fc.card.Parent and fc.v.alive then
						fc.card.CFrame = CFrame.new(G.pos(fc.v) + UP * (12 - 7 * a)) * CFrame.Angles(0, a * 8, 0)
					end
				end
			end, function()
				for i = 1, #fall do
					S.remove(fall[i].card)
				end
				if not u.alive then
					return
				end
				local _, list = S.hit(u, C, R, 6 * k, { knock = 4, fx = item.fx, bag = bag })
				for i = 1, #(list or {}) do
					local v = list[i].u
					S.show("label", v, { tx = "4", c = cr, size = 1.4 })
					S.say(v.model, "UFFA...", cb, 1)
					S.status(v, "stun", 1, 1, u)
					S.status(v, "slow", 2, 0.6, u)
				end
				-- e per te un 10: scudo piccolo
				S.show("label", u, { tx = "10!", c = GOLD, size = 1.4 })
				S.show("sparkle", u, { c = GOLD, n = 10 })
				local sh = u.shield
				if not (sh and sh.t and sh.t > G.now() and (sh.hp or 0) > 0) then
					u.shield = { t = G.now() + 4, hp = 12 * math.min(k, 1.5) }
				end
				S.fx("buff", { c = GOLD, model = u.model, stat = "shield", time = 4 })
			end)
		end, "firma")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			grades(ps, item)
		end,
	}
end
