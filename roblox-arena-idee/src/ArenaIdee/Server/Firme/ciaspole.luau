-- CIASPOLE (stella K, buff): non affondi mai, passi lunghi e leggeri come sempre. In piu' sotto i piedi del
-- nemico spunta una CIASPOLA gigante, col telaio rosso e le corde intrecciate (e' il cerchio d'avviso). Sulla
-- neve non si affonda... si RIMBALZA: "BOING!", "BOOOING!", due molleggiate sempre piu' alte. Poi la
-- ciaspola si alza di punta come una catapulta e lo spara via con una nuvola di neve fresca: "E VIA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(210, 40, 40)
	local CORD = Color3.fromRGB(30, 30, 35)
	local SNOW = Color3.fromRGB(240, 248, 255)
	local N = 10

	local function shoe(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 55)
		if not e then
			S.say(u.model, "CRIC... CROC...", SNOW, 0.7)
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or RED
		local cC = item.colors[2] or CORD
		local c = G.fxColor(item.fx, Color3.fromRGB(120, 200, 255))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local life = 3
		local A, B = 2.6, 4.4 -- semiassi dell'ovale (largo, lungo)
		local frame, cords = {}, {}
		for i = 1, N do
			frame[i] = S.part({ size = Vector3.new(0.35, 0.35, 1.6), color = cR, life = life })
		end
		for i = 1, 4 do
			cords[i] = S.part({ size = Vector3.new((i <= 2) and A * 1.8 or 0.12, 0.1, (i <= 2) and 0.12 or B * 1.7), color = cC, life = life })
		end
		local strap = S.part({ size = Vector3.new(1.4, 0.4, 1.1), color = cC, life = life })
		local st = { g = 0.1, dip = 0, tilt = 0 }
		-- la ciaspola ruota attorno alla coda (dietro rispetto al nemico, verso di te)
		local tail = P - d * B
		S.loop(function(dt, t)
			if not strap.Parent then
				return false
			end
			local base = S.face(tail + UP * 0.25, d) * CFrame.Angles(st.tilt, 0, 0) * CFrame.new(0, 0, -B * st.g)
			for i = 1, N do
				local a0 = (i / N) * math.pi * 2
				local a1 = ((i + 1) / N) * math.pi * 2
				local p0 = Vector3.new(math.cos(a0) * A, 0, math.sin(a0) * B) * st.g
				local p1 = Vector3.new(math.cos(a1) * A, 0, math.sin(a1) * B) * st.g
				local m = (p0 + p1) / 2
				frame[i].Size = Vector3.new(0.35, 0.35, math.max(0.2, (p1 - p0).Magnitude + 0.2))
				frame[i].CFrame = base * CFrame.lookAt(m, p1)
			end
			for i = 1, 4 do
				local off = (i <= 2) and CFrame.new(0, -st.dip, (i == 1 and -1.2 or 1.2) * st.g) or CFrame.new((i == 3 and -0.8 or 0.8) * st.g, -st.dip, 0)
				cords[i].CFrame = base * off
			end
			strap.CFrame = base * CFrame.new(0, 0.2 - st.dip, 0)
			return t < life
		end, life)
		S.anim(0.3, function(a)
			st.g = 0.1 + 0.9 * S.ease.back(a)
		end)
		S.say(u.model, "SULLA NEVE NON SI AFFONDA...", SNOW, 0.8)
		S.warn(P, 3.6, 0.85, c)
		local function boing(h, dmg, tx)
			S.anim(0.25, function(a)
				st.dip = math.sin(a * math.pi) * 0.8
			end)
			G.after(0.12, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = tx, c = cR, size = 1 })
				S.show("ring", P + UP * 0.3, { c = SNOW, r = 3.6, dur = 0.3 })
				S.hit(u, P, 3.6, dmg * k, { knock = 0, up = h, fx = item.fx, bag = bag })
			end, "ciaspole boing")
		end
		S.seq({
			{ 0.75, function()
				boing(22, 2, "BOING!")
				S.warn(P, 3.6, 0.6, c)
			end },
			{ 1.35, function()
				boing(30, 3, "BOOOING!")
				S.say(strap, "...SI RIMBALZA!", cR, 0.5)
				S.warn(P, 4, 0.65, c)
			end },
			-- la catapulta: la punta si alza di colpo
			{ 2.0, function()
				S.anim(0.18, function(a)
					st.tilt = 0.9 * S.ease.out(a)
				end)
			end },
			{ 2.1, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "E VIA!", c = cR, size = 1.4 })
				S.show("smoke", P + UP, { c = SNOW, n = 8, r = 4 })
				S.show("props", P + UP * 2, { c = SNOW, c2 = SNOW, n = 10, mode = "ball" })
				S.hit(u, P, 4, 7 * k, { knock = 40, up = 18, slow = 1.5, fx = item.fx, bag = bag })
			end },
			{ 2.4, function()
				S.anim(0.25, function(a)
					st.tilt = 0.9 * (1 - a)
				end, function()
					for i = 1, N do
						S.fade(frame[i], 0.3)
					end
					for i = 1, 4 do
						S.fade(cords[i], 0.3)
					end
					S.fade(strap, 0.3)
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
			shoe(ps, item)
		end,
	}
end
