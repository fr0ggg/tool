-- DARDI MAGICI (stella H, sparo): i tre dardi partono come sempre. Al primo colpo e poi ogni quattro, tre
-- dardi in piu' salgono a spirale sopra la tua testa e si fondono in un unico DARDONE luminoso: "TUTTI
-- INSIEME!". Il dardone si gira verso il nemico e prende la mira (sotto di lui il mirino a terra), trema
-- un attimo caricandosi... e piomba giu' in picchiata: "ZING!", esplode in stelline che spingono via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MAGIC = Color3.fromRGB(190, 90, 255)
	local PINK = Color3.fromRGB(255, 120, 220)
	local WHITE = Color3.fromRGB(255, 255, 255)

	local function merge(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or MAGIC)
		local cols = { c, PINK, WHITE }
		local darts = {}
		for i = 1, 3 do
			darts[i] = S.part({ size = Vector3.new(0.35, 0.35, 1.4), color = cols[i], neon = true, life = 0.7 })
		end
		local top = u.root.Position + UP * 7
		S.say(u.model, "TUTTI INSIEME!", c, 0.7)
		-- spirale verso l'alto
		S.anim(0.5, function(a)
			local base = u.alive and u.root.Position or top
			for i = 1, 3 do
				local dp = darts[i]
				if dp.Parent then
					local ang = a * 9 + i * 2.1
					local r = 2.2 * (1 - a)
					local p = base + UP * (1 + 6 * a) + Vector3.new(math.cos(ang), 0, math.sin(ang)) * r
					dp.CFrame = CFrame.lookAt(p, p + Vector3.new(-math.sin(ang), 0.8, math.cos(ang)))
				end
			end
			top = base + UP * 7
		end, function()
			for i = 1, 3 do
				S.remove(darts[i])
			end
			if not (u.alive and e.alive) then
				return
			end
			-- il dardone prende la mira
			local P = S.ground(G.pos(e))
			S.fx("pop", { c = WHITE, pos = top, r = 2 })
			S.warn(P, 3.5, 0.7, c)
			S.show("ring", P, { c = c, r = 3.5 })
			local big = S.part({ size = Vector3.new(0.9, 0.9, 4), color = c, neon = true, life = 1.4 })
			local tip = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = WHITE, neon = true, life = 1.4 })
			local look = CFrame.lookAt(top, P + UP)
			S.anim(0.7, function(a)
				local cf = look * CFrame.new(math.sin(a * 60) * 0.12 * a, math.cos(a * 50) * 0.12 * a, 0)
				if big.Parent then
					big.CFrame = cf
					tip.CFrame = cf * CFrame.new(0, 0, -2.2)
					tip.Size = Vector3.new(1, 1, 1) * (1.3 + a * 0.6)
				end
			end, function()
				local from = top
				local to = P + UP
				S.anim(0.15, function(a)
					local p = from:Lerp(to, a * a)
					if big.Parent then
						big.CFrame = CFrame.lookAt(p, to + (to - from).Unit)
						tip.CFrame = big.CFrame * CFrame.new(0, 0, -2.2)
					end
				end, function()
					S.remove(big)
					S.remove(tip)
					if not u.alive then
						return
					end
					S.show("label", P + UP * 5, { tx = "ZING!", c = PINK, size = 1.2 })
					S.show("sparkle", P + UP * 2, { c = c, n = 16 })
					S.fx("blast", { c = c, pos = P, r = 4 })
					S.hit(u, P, 3.5, 9 * k, { knock = 25, up = 6, fx = item.fx, bag = w })
				end)
			end)
		end)
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			merge(ps, item, w)
		end,
	}
end
