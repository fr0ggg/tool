-- OP (stella E, potere): diventi enorme come sempre. In piu' sopra di te si riempie la barra "POTENZA"
-- mentre lampeggi d'oro; a "SGRAVATO!" pesti tre volte i piedi e ogni pestone lancia un'onda gialla
-- che corre a terra come un anello (cerchio d'avviso prima di ognuna, la terza e' la piu' larga).
-- Poi la barra comincia a svuotarsi a vista... e quando e' vuota compare "NERFATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 205, 40)
	local VIOLET = Color3.fromRGB(170, 70, 255)

	-- onda ad anello: colpisce chi l'anello attraversa (una volta sola per onda)
	local function wave(u, item, bag, center, R, dmg, c)
		local seen = {}
		local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 2, 2), color = c, neon = true, transp = 0.3, life = 0.8 })
		S.anim(0.5, function(a)
			if not u.alive then
				return
			end
			local r = 1 + (R - 1) * a
			if ring.Parent then
				ring.Size = Vector3.new(0.3, r * 2, r * 2)
				ring.CFrame = CFrame.new(center + UP * 0.2) * CFrame.Angles(0, 0, math.pi / 2)
				ring.Transparency = 0.3 + a * 0.6
			end
			local list = S.targets(u.team, center, r)
			for i = 1, #list do
				local o = list[i].u
				if not seen[o] then
					seen[o] = true
					S.hitOne(u, o, dmg, { knock = 45, up = 15, fx = item.fx, bag = bag })
				end
			end
		end, function()
			S.remove(ring)
		end)
	end

	local function overpower(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[2] or GOLD)
		S.show("meter", u, { tx = "POTENZA", c = c, dur = 1 })
		S.show("tint", u, { c = c, dur = 1.2 })
		S.show("sparkle", u, { c = item.colors[1] or VIOLET, n = 10 })
		local stomps = { { 1.0, 10 }, { 1.7, 12 }, { 2.4, 16 } }
		for i = 1, #stomps do
			local at, R = stomps[i][1], stomps[i][2]
			S.seq({
				{ at - 0.6, function()
					if u.alive and u.root then
						S.warn(S.ground(G.pos(u)), R, 0.6, c)
						if i == 1 then
							S.say(u.model, "SGRAVATO!", c, 1)
						end
					end
				end },
				{ at, function()
					if not (u.alive and u.root) then
						return
					end
					local p = S.ground(G.pos(u))
					S.shake(p, 0.6 + i * 0.4)
					S.show("label", p + UP * 6, { tx = i == 3 and "TROPPO OP!" or "BUM!", c = c, size = 0.8 + i * 0.2 })
					wave(u, item, bag, p, R, (3 + i) * k, c)
				end },
			})
		end
		-- la barra che si svuota a vista sopra la testa
		local back = S.part({ size = Vector3.new(4.2, 0.6, 0.3), color = Color3.fromRGB(30, 25, 40), life = 6.5 })
		local fill = S.part({ size = Vector3.new(4, 0.45, 0.35), color = c, neon = true, life = 6.5 })
		S.loop(function(dt, t)
			if not (u.alive and u.root) or t > 6 then
				S.remove(back)
				S.remove(fill)
				if u.alive and t > 6 then
					S.show("label", u, { tx = "NERFATO!", c = Color3.fromRGB(160, 160, 170) })
				end
				return false
			end
			local f = t < 1 and t or math.max(0.02, 1 - (t - 2.6) / 3.4)
			f = math.min(1, f)
			local head = u.root.CFrame * CFrame.new(0, 8, 0)
			back.CFrame = head
			fill.Size = Vector3.new(4 * f, 0.45, 0.35)
			fill.CFrame = head * CFrame.new(-2 + 2 * f, 0, -0.05)
			fill.Color = (t > 2.6 and t % 0.4 < 0.2) and Color3.fromRGB(255, 80, 60) or c
			return true
		end, 6.5)
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			overpower(ps, item)
		end,
	}
end
