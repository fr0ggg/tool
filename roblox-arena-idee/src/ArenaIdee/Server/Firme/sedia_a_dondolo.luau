-- SEDIA A DONDOLO (stella H, aura): attorno a te tutto rallenta come sempre. In piu' una sedia a dondolo
-- vuota compare vicino al nemico e comincia a dondolare "CRIC... CROC...": a ogni dondolata striscia un
-- po' piu' verso di lui, come fanno le sedie vere, e salgono le Z del sonno. All'ultima spinta si
-- ribalta in avanti e gli piomba addosso ("TOC!"), poi torna dritta e si ferma: "AAH, CHE PACE."
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(110, 70, 40)
	local PLUM = Color3.fromRGB(130, 30, 50)

	local function rock(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local cW = item.colors[1] or WOOD
		local c = G.fxColor(item.fx, item.colors[2] or PLUM)
		local e = S.enemy(u, 50)
		local P = e and S.ground(G.pos(e)) or S.front(u, 14, ps.aim)
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.5 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local H = 5.5 * sz
		local chair = S.prop("chair", "", { cW, c }, H)
		S.remove(chair, 3.4)
		-- i pattini curvi sotto le gambe
		local runners = {}
		for i = 1, 2 do
			runners[i] = S.part({ size = Vector3.new(0.35, 0.35, 3.6 * sz), color = cW, mat = "Wood", life = 3.4 })
		end
		local st = { pos = P - d * (H + 2.5), tilt = 0 }
		local function put()
			if not chair.Parent then
				return
			end
			local cf = S.face(st.pos, d) * CFrame.Angles(-st.tilt, 0, 0)
			S.place(chair, cf)
			for i = 1, 2 do
				runners[i].CFrame = cf * CFrame.new((i == 1 and -1 or 1) * 1.1 * sz, 0.2, 0) * CFrame.Angles(0.15, 0, 0)
			end
		end
		put()
		S.fx("poof", { pos = st.pos + UP, r = 2.5, c = c })
		S.seq({
			-- tre dondolate, ognuna striscia avanti di un passo
			{ 0, function()
				for n = 1, 3 do
					G.after((n - 1) * 0.45, function()
						if not chair.Parent then
							return
						end
						S.say(chair, (n % 2 == 1) and "CRIC..." or "CROC...", Color3.fromRGB(240, 220, 190), 0.4)
						local from = st.pos
						S.anim(0.45, function(a)
							st.tilt = math.sin(a * math.pi * 2) * 0.35
							st.pos = from + d * 0.8 * a
							put()
						end)
					end, "dondolo")
				end
				S.show("glyphs", P + UP * 4, { tx = "ZZZ", c = Color3.fromRGB(180, 200, 255), n = 6 })
			end },
			{ 0.55, function()
				S.warn(P, 3.8, 1, c)
				local strip = S.part({ size = Vector3.new(2.5 * sz, 0.1, H + 2), cf = S.face(st.pos:Lerp(P, 0.5) + UP * 0.08, d), color = c, neon = true, transp = 0.6, life = 1 })
				S.remove(strip, 1)
			end },
			-- si ribalta in avanti sul nemico
			{ 1.35, function()
				S.say(chair, "OPLA'!", c, 0.5)
				S.anim(0.2, function(a)
					st.tilt = -0.35 - (math.pi / 2 - 0.4) * a * a
					put()
				end)
			end },
			{ 1.55, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "TOC!", c = c, size = 1.3 })
				S.fx("thud", { pos = P, r = 4 })
				S.show("shake", P, { r = 18, size = 0.5 })
				S.hit(u, P, 3.8, 10 * k, { knock = 20, stun = 0.6, fx = item.fx, bag = bag })
			end },
			{ 2, function()
				local t0 = st.tilt
				S.anim(0.4, function(a)
					st.tilt = t0 * (1 - S.ease.back(a))
					put()
				end)
			end },
			{ 2.5, function()
				S.say(chair, "AAH, CHE PACE.", Color3.fromRGB(240, 220, 190), 0.8)
			end },
			{ 3, function()
				S.fade(chair, 0.3)
				for i = 1, 2 do
					S.fade(runners[i], 0.3)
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
			G.after(0.2, function()
				rock(ps, item)
			end, "sedia a dondolo")
		end,
	}
end
