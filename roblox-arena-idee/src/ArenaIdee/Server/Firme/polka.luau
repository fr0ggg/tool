-- POLKA (stella I, move): il saltello che atterra con un tonfo resta. In piu' dal punto da cui salti si
-- staccano tre grossi POIS a pallini, rossi e bianchi, che ballano la polka anche loro: saltellano in fila
-- verso il nemico, "HOP! HOP! HOP!", ognuno piu' grande di quello prima, e ogni atterraggio e' segnato
-- per terra un attimo prima. L'ultimo, il pois gigante, gli atterra addosso di piatto: "HOPLA'!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(220, 40, 50)
	local WHITE = Color3.fromRGB(250, 250, 250)

	local function dots(ps, item)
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
		local cols = { item.colors[1] or RED, item.colors[2] or WHITE }
		local c = G.fxColor(item.fx, cols[1])
		local start = S.ground(u.root.Position)
		local P = S.ground(G.pos(e))
		local span = P - start
		local sz = math.clamp(item.size or 1, 0.9, 1.4)
		S.say(u.model, "UN-DUE, HOP!", cols[1], 0.8)
		for i = 1, 3 do
			local r = (1.4 + i * 0.9) * sz
			-- ogni pois ha un pallino bianco al centro: due dischi
			local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.5, r * 2, r * 2), color = cols[1], life = 3.4,
				cf = CFrame.new(start + UP * 0.3) * CFrame.Angles(0, 0, math.pi / 2) })
			local dot = S.part({ shape = "Cylinder", size = Vector3.new(0.55, r * 0.8, r * 0.8), color = cols[2], life = 3.4,
				cf = CFrame.new(start + UP * 0.3) * CFrame.Angles(0, 0, math.pi / 2) })
			-- i salti: ogni pois fa tre saltelli, l'ultimo e' sempre il piu' lontano
			local stops = { 0.3 + i * 0.15, 0.55 + i * 0.12, (i == 3) and 1 or (0.65 + i * 0.1) }
			local prev = start
			for h = 1, 3 do
				local to = S.ground(start + span * stops[h])
				local tw = 0.2 + (h - 1) * 0.55 + (i - 1) * 0.12
				local from = prev
				local last = (h == 3)
				S.seq({
					{ tw, function()
						if not (u.alive and disc.Parent) then
							return
						end
						S.warn(to, r, 0.55, cols[1])
						S.anim(0.55, function(a)
							local p = from:Lerp(to, a) + UP * (0.3 + 6 * 4 * a * (1 - a))
							local cf = CFrame.new(p) * CFrame.Angles(0, 0, math.pi / 2) * CFrame.Angles(a * math.pi * 2, 0, 0)
							if disc.Parent then
								disc.CFrame = cf
								dot.CFrame = cf * CFrame.new(0.05, 0, 0)
							end
						end, function()
							if not u.alive then
								return
							end
							S.fx("thud", { pos = to, r = r })
							if last and i == 3 then
								S.show("label", to + UP * 7, { tx = "HOPLA'!", c = c, size = 1.4 })
								S.shake(to, 0.8)
								S.show("confetti", to + UP * 2, { c = cols[1], c2 = cols[2], n = 14 })
								S.hit(u, to, r, 9 * k, { knock = 20, up = 16, fx = item.fx, bag = bag })
							else
								S.show("label", to + UP * 4, { tx = "HOP!", c = cols[1], size = 0.8 })
								S.hit(u, to, r, 3 * k, { knock = 6, up = 8, fx = item.fx, bag = bag })
							end
						end)
					end },
				})
				prev = to
			end
			S.seq({
				{ 2.9, function()
					S.fade(disc, 0.4)
					S.fade(dot, 0.4)
				end },
			})
		end
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			dots(ps, item)
		end,
	}
end
