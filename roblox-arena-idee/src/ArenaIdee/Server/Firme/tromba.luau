-- TROMBA (stella D): suona e spinge via come sempre, ma al primo squillo e poi ogni tre parte la FANFARA: le guance
-- si gonfiano come due palloncini ("TA-TA-TAAA!"), e dalla campana escono tre note d'ottone che
-- rimbalzano a terra lungo la riga segnata, colpendo a ogni rimbalzo ("PAM! PAM! PAM!"). L'ultima nota
-- esce stonata ("PRRRT!"): cerchio d'avviso in fondo, e chi c'e' resta stordito dal fischio.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BRASS = Color3.fromRGB(240, 190, 60)
	local CHEEK = Color3.fromRGB(255, 150, 140)
	local SOUR = Color3.fromRGB(160, 220, 80)

	local function fanfare(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		w.busy = true
		local k = S.mul(item)
		local brass = G.fxColor(item.fx, item.colors[1] or BRASS)
		local d = S.dir(u, ps.aim)
		local from = G.pos(u)
		-- le note rimbalzano verso il nemico (o 14 passi avanti), l'ultima stonata un po' oltre
		local e = S.enemy(u, 26)
		local D = e and math.clamp((G.pos(e) - from).Magnitude, 8, 24) or 14
		local pts = {}
		for i = 1, 3 do
			pts[i] = S.ground(from + d * (D * (0.45 + i * 0.25)))
			S.warn(pts[i], 3, 0.6 + i * 0.25, brass)
		end
		-- le guance che si gonfiano
		local cheeks = {}
		for i = 1, 2 do
			cheeks[i] = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = CHEEK, mat = "SmoothPlastic", life = 2.2 })
		end
		S.anim(1.6, function(a)
			if not (u.alive and u.root) then
				return
			end
			local puff = math.min(1, a * 3) * (1 - math.max(0, a - 0.8) * 5)
			local s = 0.4 + 1.3 * puff
			for i = 1, 2 do
				local c = cheeks[i]
				if c.Parent then
					c.Size = Vector3.new(s, s, s)
					c.CFrame = u.root.CFrame * CFrame.new((i == 1 and -1 or 1) * (0.5 + s * 0.3), 1.4, -0.5)
				end
			end
		end, function()
			for i = 1, 2 do
				S.remove(cheeks[i])
			end
		end)
		S.say(u.model, "TA-TA-TAAA!", brass, 1.2)
		S.show("glyphs", u, { tx = "♪♫", c = brass, n = 6, mode = "burst", dur = 1 })
		-- tre note d'ottone che rimbalzano
		local note = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = brass, mat = "Metal", life = 2.4 })
		local words = { "PAM!", "PAM!", "PAM!" }
		local function bounce(i, a)
			if not (u.alive and note.Parent) then
				S.remove(note)
				return
			end
			if i > 3 then
				S.remove(note)
				return
			end
			S.fly(note, a, pts[i] + UP * 0.7, 0.25, 3, function()
				if not u.alive then
					return
				end
				S.hit(u, pts[i], 3, 3 * k, { knock = 18, fx = item.fx, bag = w })
				S.show("label", pts[i] + UP * 3, { tx = words[i], c = brass })
				S.show("ring", pts[i], { c = brass, n = 1, r = 3 })
				bounce(i + 1, pts[i] + UP * 0.7)
			end)
		end
		G.after(0.6, function()
			bounce(1, from + d * 2 + UP)
		end, "firma")
		-- la nota stonata
		S.seq({
			{ 1.5, function()
				if not (u.alive and u.root) then
					return
				end
				local far = S.ground(from + d * D)
				S.warn(far, 5, 0.7, SOUR)
				G.after(0.7, function()
					w.busy = false
					if not u.alive then
						return
					end
					S.say(u.model, "PRRRT!", SOUR, 0.8)
					S.show("glyphs", far + UP * 2, { tx = "♭?", c = SOUR, n = 6, mode = "swirl", dur = 1 })
					S.fx("line", { c = SOUR, from = from + UP, to = far + UP, w = 0.4 })
					S.hit(u, far, 5, 4 * k, { knock = 10, stun = 0.8, fx = item.fx, bag = w })
				end, "firma")
			end },
		})
	end

	return {
		onUse = function(ps, item, w)
			if not (w and ps and ps.unit) then
				return
			end
			if (w.n or 0) % 3 == 1 and not w.busy then
				fanfare(ps, item, w)
			end
		end,
	}
end
