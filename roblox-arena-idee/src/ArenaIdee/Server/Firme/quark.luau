-- QUARK (stella L, summon): le tre particelle colorate volano e sparano scintille come sempre. Ogni tanto
-- gridano "NON CI SEPARA NESSUNO!": tre palline rossa, verde e blu volano attorno al nemico legate da
-- molle di luce (i gluoni) e cercano di scappare ognuna per conto suo. Piu' si allontanano piu' le molle
-- tirano, "PIU' TIRI, PIU' TIRA!" (il cerchio e' l'avviso), finche' "SPROING!": tornano di colpo nel mezzo
-- e si scontrano in un lampo bianco, "BIANCO!", che spinge via chi c'e' in mezzo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RGB = { Color3.fromRGB(255, 60, 60), Color3.fromRGB(70, 230, 90), Color3.fromRGB(70, 120, 255) }
	local GLUE = Color3.fromRGB(255, 240, 150)
	local BEADS = 4

	local function confine(me, t, rec)
		if rec.qBusy or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		rec.qBusy = true
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, GLUE)
		local P = S.ground(G.pos(t))
		local crew = {}
		for _, h in ipairs(rec.units or {}) do
			if h.alive and h.model and h.model.Parent then
				crew[#crew + 1] = h
				S.hold(h, 2.4)
			end
		end
		local balls, springs = {}, {}
		local froms = {}
		for i = 1, 3 do
			local src = crew[((i - 1) % math.max(1, #crew)) + 1] or me
			froms[i] = G.pos(src) + UP
			balls[i] = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = item.colors[i] or RGB[i], neon = true, life = 3, cf = CFrame.new(froms[i]) })
			springs[i] = {}
			for j = 1, BEADS do
				springs[i][j] = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = c, neon = true, transp = 1, life = 3 })
			end
		end
		local st = { r = 3, fly = 0, spin = 0, glue = 0, on = true }
		local a0 = math.random() * math.pi * 2
		local function spot(i)
			local a = a0 + st.spin + (i - 1) * math.pi * 2 / 3
			return P + UP * 3 + Vector3.new(math.cos(a), 0, math.sin(a)) * st.r
		end
		S.loop(function(dt, tt)
			if not (st.on and balls[1].Parent) then
				return false
			end
			st.spin = st.spin + dt * (1.5 + st.glue * 2)
			local pts = {}
			for i = 1, 3 do
				local jit = Vector3.new(math.sin(tt * 47 + i), math.cos(tt * 53 + i), 0) * 0.2 * st.glue
				pts[i] = froms[i]:Lerp(spot(i), st.fly) + jit
				balls[i].CFrame = CFrame.new(pts[i])
			end
			-- le molle a zig zag tra una pallina e la successiva
			for i = 1, 3 do
				local a, b = pts[i], pts[(i % 3) + 1]
				local dd = b - a
				local perp = dd.Magnitude > 0.1 and dd.Unit:Cross(UP) or Vector3.new(1, 0, 0)
				for j = 1, BEADS do
					local f = j / (BEADS + 1)
					local wig = ((j % 2 == 0) and 1 or -1) * (0.6 - 0.4 * st.glue) + math.sin(tt * 20 + j) * 0.15
					local bead = springs[i][j]
					bead.CFrame = CFrame.new(a + dd * f + perp * wig)
					bead.Transparency = 1 - 0.9 * math.min(1, st.fly * 1.5)
				end
			end
			return tt < 3
		end, 3)
		S.say(me.model, "NON CI SEPARA NESSUNO!", c, 0.9)
		S.anim(0.45, function(a)
			st.fly = S.ease.out(a)
		end)
		S.seq({
			{ 0.45, function()
				if not S.alive(rec) then
					return
				end
				S.warn(P, 5, 1.25, c)
				S.say(balls[1], "PIU' TIRI, PIU' TIRA!", c, 0.9)
				S.anim(0.8, function(a)
					st.r = 3 + 6 * S.ease.out(a)
					st.glue = a
				end)
			end },
			{ 1.55, function()
				S.anim(0.15, function(a)
					st.r = 9 - 8.5 * a * a
				end)
			end },
			{ 1.7, function()
				if not S.alive(rec) then
					return
				end
				S.show("label", P + UP * 8, { tx = "SPROING! BIANCO!", c = Color3.new(1, 1, 1), size = 1.3 })
				S.show("flash", P, { c = Color3.new(1, 1, 1), r = 14 })
				S.fx("nova", { c = Color3.new(1, 1, 1), pos = P + UP * 3, r = 5 })
				S.hit(me, P, 5, 12 * k, { knock = 24, up = 8, stun = 0.6, fx = item.fx, bag = rec })
				for i = 1, 3 do
					balls[i].Color = Color3.new(1, 1, 1)
				end
			end },
			{ 1.85, function()
				st.glue = 0
				S.anim(0.4, function(a)
					st.r = 0.5 + 3 * S.ease.out(a)
				end)
			end },
			{ 2.3, function()
				for i = 1, 3 do
					balls[i].Color = item.colors[i] or RGB[i]
					S.fade(balls[i], 0.4)
					for j = 1, BEADS do
						S.fade(springs[i][j], 0.3)
					end
				end
			end },
			{ 2.75, function()
				st.on = false
				rec.qBusy = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			rec.qN = (rec.qN or 0) + 1
			if rec.qN ~= 1 then
				return
			end
			u.special = {
				every = 8,
				range = 35,
				pause = 2.4,
				next = G.now() + 0.6,
				fn = function(me, t)
					return confine(me, t, rec)
				end,
			}
		end,
	}
end
