-- SCAPPARE (stella F, movimento): te la dai a gambe come sempre, ma dove eri resta il tuo nuvolone di
-- polvere ("ME LA FILO!"). Il nuvolone non si arrende: rotola verso il nemico piu' vicino, si ferma su di
-- lui e si gonfia (cerchio d'avviso)... poi lo inghiotte in una ZUFFA da cartone animato: dalla nuvola
-- spuntano pugni, scarpe e stelline tra "SBEM!", "POW!" e "TUNF!". Alla fine la nuvola lo sputa fuori
-- in alto, tutto confuso, e si dissolve.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DUST = Color3.fromRGB(225, 220, 205)
	local WORDS = { "SBEM!", "POW!", "TUNF!" }

	local function flee(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or DUST)
		local grey = item.colors[2] or Color3.fromRGB(170, 170, 175)
		local R = 6 * math.clamp(item.size or 1, 0.8, 1.4)
		local at = S.ground(G.pos(u)) + UP * 2
		-- il nuvolone: cinque palle che si gonfiano e sgonfiano
		local puffs = {}
		for i = 1, 5 do
			puffs[i] = S.part({ shape = "Ball", size = Vector3.new(3, 3, 3), color = (i % 2 == 0) and grey or c, transp = 0.15, life = 4 })
		end
		local swell, t = 1, 0
		local mode = "wait" -- wait / roll / stop / brawl / gone
		local target, stopAt = nil, nil
		local land
		S.loop(function(dt)
			t = t + dt
			if mode == "gone" or not puffs[1].Parent then
				return false
			end
			if mode == "roll" then
				local tp = (target and target.alive) and G.pos(target) or at
				local d = Vector3.new(tp.X - at.X, 0, tp.Z - at.Z)
				if d.Magnitude < 2 or t > 1.5 then
					land()
				else
					at = at + d.Unit * math.min(d.Magnitude, dt * 70)
				end
			end
			local wob = (mode == "brawl") and 0.6 or 0.25
			for i = 1, 5 do
				local ang = i * 1.26 + t * (mode == "brawl" and 9 or 3)
				local off = Vector3.new(math.cos(ang) * 1.6, math.sin(t * 7 + i) * wob, math.sin(ang) * 1.6) * swell
				if puffs[i].Parent then
					local s = (2.6 + math.sin(t * 10 + i) * wob) * swell
					puffs[i].Size = Vector3.new(s, s, s)
					puffs[i].CFrame = CFrame.new(at + off + UP * (swell - 1))
				end
			end
			return true
		end, 4.5)
		S.say(u.model, "ME LA FILO!", c, 0.9)

		-- si ferma: si gonfia sul posto (avviso), poi la zuffa e alla fine sputa fuori tutti
		land = function()
			mode = "stop"
			stopAt = S.ground(at)
			at = stopAt + UP * 2
			S.warn(stopAt, R, 0.7, c)
			S.anim(0.7, function(a)
				swell = 1 + a * 0.8
			end)
			S.seq({
				{ 0.7, function()
					if not u.alive then
						return
					end
					mode = "brawl"
					S.show("glyphs", stopAt + UP * 4, { tx = "*", c = Color3.fromRGB(255, 230, 80), n = 8, mode = "spin", dur = 1.1 })
				end },
				{ 0.7, function()
					for i = 1, 3 do
						G.after((i - 1) * 0.35, function()
							if not u.alive then
								return
							end
							local p = stopAt + UP * 3 + Vector3.new(math.random(-2, 2), math.random(0, 2), math.random(-2, 2))
							S.show("label", p, { tx = WORDS[i], c = Color3.fromRGB(255, 220, 60), size = 0.9 })
							S.show("props", p, { mode = (i == 2) and "cube" or "ball", c = Color3.fromRGB(240, 200, 170), c2 = grey, n = 4, r = 3, size = 0.8 })
							S.hit(u, stopAt, R, 3 * k, { knock = 0, fx = item.fx, bag = bag })
						end, "zuffa " .. i)
					end
				end },
				{ 1.8, function()
					mode = "gone"
					for i = 1, 5 do
						S.fade(puffs[i], 0.4)
					end
					if not u.alive then
						return
					end
					S.fx("poof", { pos = stopAt + UP * 2, r = R, c = c })
					local _, list = S.hit(u, stopAt, R, 4 * k, { knock = 40, up = 30, fx = item.fx, bag = bag })
					for i = 1, #(list or {}) do
						S.status(list[i].u, "confuse", 1.3, 1, u)
					end
				end },
			})
		end

		G.after(0.3, function()
			if not (u.alive and mode == "wait") then
				return
			end
			target = G.nearestEnemy(u.team, at, 50) or S.enemy(u, 50)
			if target then
				mode = "roll"
				S.say(puffs[1], "ASPETTA!", grey, 0.6)
			else
				land()
			end
		end, "scappare nuvola")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			flee(ps, item)
		end,
	}
end
