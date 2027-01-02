-- ALI (stella B, potere): dalla schiena ti spuntano due ali enormi di piume in uno sbuffo bianco.
-- Battendole forte voli dritto in verticale ("IN ALTO!"); lassu' ti fermi un attimo e a terra compare
-- il cerchio sul nemico piu' vicino. Chiudi le ali a punta e ricadi in picchiata come un proiettile con
-- una scia bianca: impatto che lancia in aria chi e' sotto. Quando riapri le ali parte una pioggia di
-- piume luminose che scende ondeggiando su tre cerchi attorno all'impatto. Poi plani giu' e le ali spariscono.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 255)
	local GLOW = Color3.fromRGB(255, 240, 180)

	local function okU(u)
		return u and u.alive and u.root and u.model and u.model.Parent
	end

	local function wings(ps, item)
		local u = ps.unit
		if not okU(u) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or WHITE
		local c2 = item.colors[2] or WHITE
		local sz = math.clamp(item.size or 1, 0.7, 2)
		local c = G.fxColor(item.fx, GLOW)

		-- quattro pale di piume (due per ala): spalla e punta
		local W = {}
		for i = 1, 4 do
			W[i] = S.part({ size = Vector3.new(0.2, 1.4, 1), color = (i > 2) and c2 or c1, mat = "Fabric", life = 6 })
		end
		local st = { open = 0, fold = 0, flap = 0, speed = 0 }
		S.loop(function(dt, t)
			if not (okU(u) and W[1].Parent) or t > 5.8 then
				for i = 1, 4 do
					S.remove(W[i])
				end
				return false
			end
			st.flap = st.flap + dt * st.speed
			local span = 3.2 * sz * st.open
			local beat = math.sin(st.flap) * 0.6
			local back = u.root.CFrame * CFrame.new(0, 0.8, 0.6)
			for s = -1, 1, 2 do
				-- s = -1 sinistra, 1 destra
				local root = back * CFrame.new(0.3 * s, 0, 0) * CFrame.Angles(0, s * (0.25 + st.fold * 1.1), s * (-beat - st.fold * 0.2))
				local inner = root * CFrame.new(s * span * 0.25, 0, 0)
				local tip = root * CFrame.new(s * span * 0.5, 0, 0) * CFrame.Angles(0, 0, s * (-beat * 0.6 + 0.2)) * CFrame.new(s * span * 0.3, 0, 0)
				local a = (s < 0) and W[1] or W[2]
				local b = (s < 0) and W[3] or W[4]
				a.Size = Vector3.new(math.max(0.2, span * 0.5), 1.6 * sz, 0.2)
				b.Size = Vector3.new(math.max(0.2, span * 0.6), 1.1 * sz, 0.2)
				a.CFrame = inner
				b.CFrame = tip * CFrame.new(0, -0.2, 0)
			end
			return true
		end, 6)

		-- 1) le ali spuntano
		S.fx("poof", { pos = G.pos(u) + UP, r = 4, c = WHITE })
		S.say(u.model, "SHHHK!", WHITE, 0.6)
		S.anim(0.4, function(a)
			st.open = S.ease.back(a)
		end)
		local spot, foe
		S.seq({
			-- 2) decollo in verticale
			{ 0.35, function()
				if not okU(u) then
					return
				end
				st.speed = 26
				G.motion(u, "dash", UP * 60, 0.6)
				S.say(u.model, "IN ALTO!", c1, 0.8)
				S.show("ring", S.ground(G.pos(u)), { c = WHITE, r = 5, n = 2 })
			end },
			-- 3) lassu': sospeso, cerchio sul nemico
			{ 0.95, function()
				if not okU(u) then
					return
				end
				st.speed = 8
				G.motion(u, "dash", UP * 1, 0.5)
				foe = S.enemy(u, 45)
				spot = foe and S.ground(G.pos(foe)) or S.ground(G.pos(u) + S.dir(u, ps.aim) * 14)
				S.warn(spot, 6, 0.85, c)
				S.say(spot + UP * 4, "!", c, 0.8)
			end },
			{ 1.3, function()
				if okU(u) then
					S.say(u.model, "PICCHIATA!", c1, 0.6)
					S.anim(0.2, function(a)
						st.fold = a
					end)
				end
			end },
			-- 4) picchiata come un proiettile
			{ 1.45, function()
				if not (okU(u) and spot) then
					return
				end
				st.speed = 0
				local from = G.pos(u)
				G.motion(u, "dash", (spot + UP * 3 - from) / 0.35, 0.35)
				local streakAt = 0
				S.anim(0.35, function(a)
					if a >= streakAt and okU(u) then
						streakAt = a + 0.25
						local p = from:Lerp(spot, a)
						local s = S.part({ size = Vector3.new(0.2, 0.2, 5), cf = CFrame.lookAt(p, spot), color = WHITE, neon = true, transp = 0.3, life = 0.6 })
						S.fade(s, 0.5)
					end
				end)
			end },
			{ 1.8, function()
				if not spot then
					return
				end
				S.fx("crater", { pos = spot, r = 5 })
				S.fx("nova", { pos = spot + UP, r = 7, c = WHITE })
				S.shake(spot, 2)
				S.show("label", spot + UP * 5, { tx = "SBAAAM!", c = c1 })
				S.hit(u, spot, 6, 12 * k, { knock = 30, up = 60, fx = item.fx, bag = bag })
				-- 5) riapre le ali: pioggia di piume
				st.fold = 0
				st.speed = 14
				S.show("glyphs", spot + UP * 2, { tx = "*", c = c, mode = "burst", n = 8 })
			end },
			{ 2.0, function()
				if not spot then
					return
				end
				for i = 1, 3 do
					local a = i * math.pi * 2 / 3 + math.random()
					local land = S.ground(spot + Vector3.new(math.cos(a), 0, math.sin(a)) * 6)
					if i == 1 and foe and foe.alive then
						land = S.ground(G.pos(foe))
					end
					S.warn(land, 3.5, 0.8, c)
					for j = 1, 3 do
						local f = S.part({ size = Vector3.new(0.25, 0.08, 1.2), color = (j == 2) and c or WHITE, neon = j == 2, life = 1.2 })
						local p0 = land + UP * 9 + Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * 3
						local sw = math.random() * 6
						S.anim(0.8, function(b)
							if f.Parent then
								local p = p0:Lerp(land + UP * 0.3, b) + Vector3.new(math.sin(b * 9 + sw), 0, math.cos(b * 7 + sw)) * 0.8
								f.CFrame = CFrame.new(p) * CFrame.Angles(math.sin(b * 8) * 0.6, b * 5, 0)
							end
						end, function()
							S.remove(f)
						end)
					end
					S.seq({
						{ 0.8, function()
							S.fx("poof", { pos = land, r = 3, c = c })
							S.hit(u, land, 3.5, 4 * k, { knock = 10, slow = 1.5, fx = item.fx, bag = bag })
						end },
					})
				end
			end },
			-- plani giu' e le ali spariscono
			{ 2.6, function()
				if okU(u) then
					G.motion(u, "glide", 2)
					S.say(u.model, "CHE VOLO!", c1, 1)
				end
			end },
			{ 4.8, function()
				S.anim(0.6, function(a)
					st.open = 1 - a
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			wings(ps, item)
		end,
	}
end
