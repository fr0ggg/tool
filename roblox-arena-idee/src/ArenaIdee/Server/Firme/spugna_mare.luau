-- SPUGNA DI MARE (stella P, aura): l'ondata salata che cura resta. In piu' una spugna di mare gialla,
-- tutta buchi, rotola fino ai piedi del nemico e si pianta li': i suoi pori RESPIRANO, "SLUUURP...",
-- e risucchiano l'acqua tutt'intorno (chi c'e' resta lento). Poi dal camino in cima parte una FONTANA a
-- pressione, "SPRUUUZ!" (il cerchio e' l'avviso), che lo spara in aria; la spugna torna rotolando da te
-- e si strizza sulla tua testa: "CURA SALATA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SPONGE = Color3.fromRGB(235, 200, 80)
	local HOLE = Color3.fromRGB(150, 110, 40)
	local WATER = Color3.fromRGB(90, 190, 240)

	local function fountain(ps, item)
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
		local cS = item.colors[1] or SPONGE
		local c = G.fxColor(item.fx, WATER)
		local P = S.ground(G.pos(e))
		local L = 3.2
		local body = S.part({ shape = "Ball", size = Vector3.new(3, 3.4, 3), color = cS, mat = "Sand", life = L })
		local mouth = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 1.4, 1.4), color = HOLE, mat = "Sand", life = L })
		local pores = {}
		for i = 1, 6 do
			pores[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = HOLE, mat = "Sand", life = L })
		end
		local jet = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 1.6, 1.6), color = c, transp = 0.3, neon = true, life = L })
		local st = { pos = G.pos(u) + UP * 3, breathe = 0, jet = 0, squeeze = 0 }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local b = math.sin(t * 9) * 0.25 * st.breathe
			local sq = st.squeeze
			body.Size = Vector3.new(3 + b + sq, 3.4 - b - 1.6 * sq, 3 + b + sq)
			body.CFrame = CFrame.new(st.pos)
			local top = st.pos + UP * (1.7 - b * 0.5 - 0.8 * sq)
			mouth.CFrame = CFrame.new(top) * CFrame.Angles(0, 0, math.pi / 2)
			for i = 1, 6 do
				local a = i * math.pi / 3 + t * 0.3
				local r = 1.45 + b * 0.5
				pores[i].Size = Vector3.new(0.6, 0.6, 0.6) * (1 + st.breathe * 0.5 * (1 + math.sin(t * 9)))
				pores[i].CFrame = CFrame.new(st.pos + Vector3.new(math.cos(a) * r, (i % 2 == 0) and 0.5 or -0.3, math.sin(a) * r))
			end
			jet.Size = Vector3.new(math.max(0.1, st.jet), 1.6, 1.6)
			jet.CFrame = CFrame.new(top + UP * (st.jet / 2)) * CFrame.Angles(0, 0, math.pi / 2)
			jet.Transparency = (st.jet > 0.2) and 0.3 or 1
			return true
		end, L)
		S.say(body, "BLUB?", cS, 0.5)
		local from = st.pos
		S.anim(0.5, function(a)
			st.pos = from:Lerp(P + UP * 1.7, a) + UP * math.sin(a * math.pi) * 5
		end)
		S.seq({
			{ 0.5, function()
				if not u.alive then
					return
				end
				st.breathe = 1
				S.warn(P, 4.5, 1, c)
				S.show("label", P + UP * 5, { tx = "SLUUURP...", c = c, size = 0.9 })
				S.show("ring", P + UP * 0.5, { c = c, r = 7, dur = 0.8 })
				local list = S.targets(u.team, P, 7)
				for i = 1, #list do
					S.status(list[i].u, "slow", 1.2)
				end
			end },
			{ 1.5, function()
				if not u.alive then
					return
				end
				st.breathe = 0
				S.anim(0.2, function(a)
					st.jet = 13 * S.ease.out(a)
				end)
				S.fx("geyser", { c = c, pos = P, r = 4 })
				S.show("label", P + UP * 9, { tx = "SPRUUUZ!", c = c, size = 1.3 })
				S.hit(u, P, 4.5, 9 * k, { knock = 6, up = 55, fx = item.fx, bag = bag })
			end },
			{ 2.1, function()
				S.anim(0.2, function(a)
					st.jet = 13 * (1 - a)
				end)
				local a0 = st.pos
				S.anim(0.5, function(a)
					if u.alive and u.root then
						st.pos = a0:Lerp(G.pos(u) + UP * 6, a) + UP * math.sin(a * math.pi) * 3
					end
				end)
			end },
			{ 2.65, function()
				if not u.alive then
					return
				end
				S.anim(0.25, function(a)
					st.squeeze = math.sin(a * math.pi)
				end)
				S.show("props", G.pos(u) + UP * 5, { mode = "ball", c = WATER, n = 8, size = 0.3 })
				S.say(G.pos(u) + UP * 8, "CURA SALATA!", WATER, 0.8)
				local amt = 6 * math.min(k, 1.5)
				G.heal(u, amt, u)
				S.fx("heal", { amt = amt, pos = G.pos(u) })
			end },
			{ 2.95, function()
				S.fade(body, 0.25)
				S.fade(mouth, 0.25)
				for i = 1, 6 do
					S.fade(pores[i], 0.25)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.1, function()
				fountain(ps, item)
			end, "spugna_mare")
		end,
	}
end
