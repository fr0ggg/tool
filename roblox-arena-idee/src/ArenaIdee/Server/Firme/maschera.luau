-- MASCHERA (stella G, aura): la confusione normale resta. In piu' la tua maschera si moltiplica: tre
-- maschere (oro, viola e la tua) volano a fare il girotondo attorno alla testa del nemico ridendo
-- "CHI SONO?". Poi si fermano e lo fissano (cerchio a terra) e una dopo l'altra gli piombano addosso,
-- "TOC! TOC! TOC!": alla terza il nemico non sa piu' chi e' e va dalla parte sbagliata.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(240, 195, 60)
	local VIOLET = Color3.fromRGB(140, 60, 200)
	local WHITE = Color3.fromRGB(250, 250, 250)

	local function ball(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cols = { item.colors[1] or GOLD, item.colors[2] or VIOLET, WHITE }
		local fxc = G.fxColor(item.fx, cols[2])
		local e = S.enemy(u, 40)
		if not e then
			S.say(u.model, "NESSUNO?", cols[1], 0.7)
			return
		end
		local masks = {}
		for i = 1, 3 do
			masks[i] = S.prop("clothes", "mask", { cols[i], cols[(i % 3) + 1] }, 1.6)
			S.remove(masks[i], 3.6)
		end
		local mode, P, t0 = "orbit", nil, G.now()
		local lastC = G.pos(e)
		local where = {}
		S.say(u.model, "BALLO IN MASCHERA!", cols[1], 0.8)
		S.loop(function()
			local t = G.now() - t0
			if mode ~= "orbit" or t > 3.5 then
				return false
			end
			if e.alive then
				lastC = G.pos(e)
			end
			-- partono da te e salgono in cerchio attorno alla sua testa
			local grow = math.min(1, t / 0.4)
			for i = 1, 3 do
				local m = masks[i]
				if m.Parent then
					local a = t * 4 + (i - 1) * math.pi * 2 / 3
					local ring = lastC + UP * (2.5 + math.sin(t * 6 + i) * 0.4) + Vector3.new(math.cos(a), 0, math.sin(a)) * 5
					local pos = G.pos(u):Lerp(ring, grow)
					where[i] = pos
					S.place(m, CFrame.lookAt(pos, lastC + UP * 2.5))
				end
			end
			return true
		end, 3.6)
		S.seq({
			{ 0.5, function()
				S.say(masks[1], "CHI SONO?", cols[1], 0.6)
				S.show("glyphs", e, { tx = "?", c = cols[2], n = 4, mode = "spin", dur = 0.8 })
			end },
			{ 1.0, function()
				if not u.alive then
					return
				end
				mode = "stare"
				P = S.ground(lastC)
				S.warn(P, 4, 0.65, fxc)
				S.say(masks[2], "INDOVINA!", cols[2], 0.6)
			end },
		})
		for i = 1, 3 do
			G.after(1.65 + (i - 1) * 0.25, function()
				local m = masks[i]
				if not (u.alive and P and m.Parent and where[i]) then
					return
				end
				local from = where[i]
				S.fly(m, from, P + UP * 2.5, 0.12, 0, function()
					S.fx("pop", { c = cols[i], pos = P + UP * 2.5, r = 2 })
					S.remove(m, 0.05)
				end)
				G.after(0.12, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * (4 + i * 0.6), { tx = "TOC!", c = cols[i], size = 0.7 + i * 0.2 })
					local n, list = S.hit(u, P, 4, (i == 3 and 7 or 4) * k, { knock = 14, fx = item.fx, bag = bag })
					if i == 3 and n > 0 then
						for j = 1, #list do
							S.status(list[j].u, "confuse", 2, 1, u)
							S.say(list[j].u.model, "CHI SONO IO?", WHITE, 0.9)
						end
						S.show("confetti", P + UP * 3, { c = cols[1], c2 = cols[2], n = 14 })
					end
				end, "maschera toc")
			end, "maschera picchiata")
		end
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			ball(ps, item)
		end,
	}
end
