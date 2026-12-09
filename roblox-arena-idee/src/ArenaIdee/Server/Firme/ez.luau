-- EZ (stella E, potere): incassi meta' dei colpi e scivoli via come sempre. In piu' fai un grosso
-- sbadiglio e sopra la testa ti compaiono due lettere verdi giganti, "E" e "Z", fatte di blocchi.
-- Ogni colpo che prendi fa solo "DING" e stacca una lettera, che vola in testa a chi ti ha colpito
-- (cerchio d'avviso). Le lettere rimaste, dopo poco, si lanciano da sole sul nemico piu' vicino.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(80, 230, 110)
	-- blocchi delle lettere (x, y, larghezza, altezza) su una griglia di 3x5
	local SHAPES = {
		{ { 0, 2, 0.6, 5 }, { 1, 4, 2, 0.6 }, { 0.8, 2, 1.6, 0.6 }, { 1, 0, 2, 0.6 } },
		{ { 1, 4, 2.4, 0.6 }, { 1, 2, 0.6, 4.2, -0.62 }, { 1, 0, 2.4, 0.6 } },
	}

	local function easy(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or GREEN)
		S.say(u.model, "UAAAH... EZ", c, 1.2)
		S.show("glyphs", u, { tx = "z", c = c, n = 3, mode = "rise" })
		local letters = {}
		for i = 1, 2 do
			local L = { parts = {}, shape = SHAPES[i], x = (i - 1.5) * 3.2, free = false }
			for j = 1, #L.shape do
				local b = L.shape[j]
				L.parts[j] = S.part({ size = Vector3.new(b[3], b[4], 0.5) * 0.6, color = c, neon = true, life = 4.5 })
			end
			letters[i] = L
		end
		local function place(L, cf)
			for j = 1, #L.parts do
				local b = L.shape[j]
				if L.parts[j].Parent then
					L.parts[j].CFrame = cf * CFrame.new((b[1] - 1) * 0.6, (b[2] - 2) * 0.6, 0) * CFrame.Angles(0, 0, b[5] or 0)
				end
			end
		end
		-- una lettera si stacca e vola su qualcuno (avviso 0,6 s, poi cade)
		local function launch(L, t)
			if L.free then
				return
			end
			L.free = true
			local land = t and t.alive and S.ground(G.pos(t)) or S.front(u, 12)
			S.warn(land, 3, 0.6, c)
			local from = S.cf(L.parts[1]).Position
			S.anim(0.6, function(a)
				local p = from:Lerp(land + UP * 3, a) + UP * math.sin(a * math.pi) * 5
				place(L, CFrame.new(p) * CFrame.Angles(0, a * 8, 0))
			end, function()
				if not u.alive then
					return
				end
				S.fx("pop", { pos = land + UP, r = 3, c = c })
				S.show("label", land + UP * 4, { tx = "EZ!", c = c, size = 0.9 })
				S.hit(u, land, 3, 7 * k, { knock = 35, stun = 0.4, fx = item.fx, bag = bag })
				for j = 1, #L.parts do
					S.fade(L.parts[j], 0.4)
				end
			end)
		end
		local seen = u.lastHit or 0
		local nextL = 2
		S.loop(function(dt, t)
			if not (u.alive and u.root) or t > 1.4 then
				local e = u.alive and S.enemy(u, 45) or nil
				for i = 1, 2 do
					if u.alive then
						launch(letters[i], e)
					else
						for j = 1, #letters[i].parts do
							S.remove(letters[i].parts[j])
						end
					end
				end
				return false
			end
			for i = 1, 2 do
				local L = letters[i]
				if not L.free then
					local bob = math.sin(t * 4 + i) * 0.3
					place(L, u.root.CFrame * CFrame.new(L.x, 6 + bob, 0))
				end
			end
			-- colpo incassato: "DING" e una lettera vola sull'aggressore
			if (u.lastHit or 0) > seen and nextL >= 1 then
				seen = u.lastHit
				S.show("label", u, { tx = "DING", c = c, size = 0.7 })
				local who = u.lastAttacker
				launch(letters[nextL], (who and who ~= u) and who or S.enemy(u, 45))
				nextL = nextL - 1
			end
			return true
		end, 3)
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			easy(ps, item)
		end,
	}
end
