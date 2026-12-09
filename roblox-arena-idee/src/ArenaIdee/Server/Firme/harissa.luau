-- HARISSA (stella T, beam): il getto di pasta piccante resta. Al primo colpo e poi ogni quattro dal getto salta
-- fuori una PALLINA di harissa con la faccina rossa e due gocce di sudore: "CHE PICCANTE!". Non riesce a
-- stare ferma e saltella attorno al nemico come se il piccante le pizzicasse i piedi: "HOT!", "HOT!", "HOT!" (ogni salto ha
-- il suo cerchio), diventando sempre piu' rossa. All'ultimo salto gli piomba proprio davanti a piedi uniti,
-- "HOT HOT HOT!", e l'onda lo spinge via. Lei si sventola: "PICCANTINO, EH?". Niente fuoco: solo faccine.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(205, 45, 35)
	local DEEP = Color3.fromRGB(150, 15, 20)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local BLACK = Color3.fromRGB(25, 20, 20)
	local SWEAT = Color3.fromRGB(150, 210, 255)

	local function dance(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local fx = {}
		for name, v in pairs(item.fx or {}) do
			if name ~= "fire" and name ~= "burn" then
				fx[name] = v
			end
		end
		local cR = item.colors[1] or RED
		local c = G.fxColor(fx, Color3.fromRGB(255, 120, 60))
		local L = 3.4
		local body = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.4, 2.6), color = cR, life = L })
		local eyes, pups, drops = {}, {}, {}
		for i = 1, 2 do
			eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.75, 0.75, 0.75), color = WHITE, life = L })
			pups[i] = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = BLACK, life = L })
			drops[i] = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.5, 0.35), color = SWEAT, life = L })
		end
		local mouth = S.part({ size = Vector3.new(0.9, 0.5, 0.2), color = DEEP, life = L })
		-- pos = punto a terra sotto la nocciolina, sq = schiacciata all'atterraggio, heat = quanto e' rossa
		local st = { pos = G.pos(u) + UP, sq = 0, heat = 0 }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local sq = st.sq
			local ctr = st.pos + UP * (1.2 - sq * 0.4)
			local look = G.flatDir(ctr, G.pos(u))
			if look.Magnitude < 0.1 then
				look = Vector3.new(0, 0, -1)
			end
			local cf = CFrame.lookAt(ctr, ctr + look)
			body.Size = Vector3.new(2.6 + sq, 2.4 - sq * 0.9, 2.6 + sq)
			body.CFrame = cf
			body.Color = cR:Lerp(DEEP, st.heat)
			for i = 1, 2 do
				local sx = (i == 1) and -0.5 or 0.5
				eyes[i].CFrame = cf * CFrame.new(sx, 0.35, -1.05)
				pups[i].CFrame = cf * CFrame.new(sx, 0.35 + math.sin(t * 20) * 0.05, -1.35)
				drops[i].CFrame = cf * CFrame.new(sx * 3, 0.9 + math.abs(math.sin(t * 6 + i)) * 0.6, -0.2)
			end
			mouth.CFrame = cf * CFrame.new(0, -0.45, -1.15)
			return u.alive
		end, L)
		S.say(body, "CHE PICCANTE!", cR, 0.6)
		local offs = { 2, 2, 2, 0 }
		local function hop(i, t0, dur)
			G.after(t0, function()
				if not (u.alive and w.item == item) then
					return
				end
				local ep = S.ground((e.alive and G.pos(e)) or st.pos)
				local an = i * 2.1
				local to = ep + Vector3.new(math.cos(an), 0, math.sin(an)) * offs[i]
				local last = (i == #offs)
				local r = last and 4.5 or 3
				S.warn(to, r, dur, c)
				local from = st.pos
				st.sq = 0
				S.anim(dur, function(a)
					st.pos = from:Lerp(to, a) + UP * ((last and 7 or 4) * 4 * a * (1 - a))
				end, function()
					if not (u.alive and w.item == item) then
						return
					end
					st.heat = i / #offs
					S.anim(0.2, function(a)
						st.sq = 1.2 * math.sin(a * math.pi)
					end)
					if last then
						S.show("label", to + UP * 7, { tx = "HOT HOT HOT!", c = cR, size = 1.4 })
						S.show("ring", to + UP * 0.5, { c = cR, r = r, n = 2 })
						S.shake(to, 0.4)
						S.hit(u, to, r, 8 * k, { knock = 26, up = 12, fx = fx, bag = w })
					else
						S.show("label", to + UP * 5, { tx = "HOT!", c = cR, size = 0.9 })
						S.fx("pop", { c = cR, pos = to + UP, r = 2 })
						S.hit(u, to, r, 3 * k, { knock = 8, fx = fx, bag = w })
					end
				end)
			end, "harissa salto")
		end
		hop(1, 0.15, 0.6)
		hop(2, 0.8, 0.55)
		hop(3, 1.4, 0.55)
		hop(4, 2.0, 0.65)
		S.seq({
			{ 2.85, function()
				S.say(body, "PICCANTINO, EH?", cR, 0.6)
				S.show("glyphs", body, { tx = "~", c = SWEAT, n = 4, mode = "rise" })
			end },
			{ 3.1, function()
				S.fade(body, 0.25)
				S.fade(mouth, 0.25)
				for i = 1, 2 do
					S.fade(eyes[i], 0.25)
					S.fade(pups[i], 0.25)
					S.fade(drops[i], 0.25)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			dance(ps, item, w)
		end,
	}
end
