-- AUTORITRATTO (stella K, summon): il tuo ritratto esce dalla cornice e carica i nemici come sempre.
-- Ogni tanto si ferma, tira fuori la TAVOLOZZA del pittore con le sue macchie di colore e dice
-- "UN TOCCO DI COLORE!": per terra si accende la corsia. Poi la lancia come un boomerang, "ZUUM!":
-- la tavolozza va dritta sul nemico schizzando colori e torna indietro girando, colpendo di nuovo.
-- Il ritratto la riprende al volo: "PRESA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(200, 155, 100)
	local DABS = { Color3.fromRGB(230, 50, 50), Color3.fromRGB(50, 120, 230), Color3.fromRGB(250, 210, 40), Color3.fromRGB(60, 190, 80) }

	local function palette(me, t, rec)
		if me.pBusy or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or DABS[2])
		me.pBusy = true
		S.hold(me, 2.4)
		local O = G.pos(me)
		local T = S.ground(G.pos(t))
		local d = G.flatDir(O, T)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local far = T + d * 3 + UP * 2
		local start = S.ground(O) + d * 2 + UP * 3
		local len = (far - start).Magnitude
		local L = 2.3
		local board = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 3.4, 3.4), color = WOOD, mat = "Wood", life = L })
		local dabs = {}
		for i = 1, 4 do
			dabs[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 0.8, 0.8), color = DABS[i], life = L })
		end
		local lane = S.part({ size = Vector3.new(3, 0.06, len), color = c, neon = true, transp = 0.6, life = 0.75, cf = S.face(S.ground((start + far) / 2) + UP * 0.08, d) })
		local st = { pos = start, spin = 0 }
		S.loop(function(dt)
			if not board.Parent then
				return false
			end
			st.spin = st.spin + dt * 14
			local cf = CFrame.new(st.pos) * CFrame.Angles(0, st.spin, 0)
			board.CFrame = cf * CFrame.Angles(0, 0, math.pi / 2)
			for i = 1, 4 do
				if dabs[i].Parent then
					local a = i * math.pi / 2
					dabs[i].CFrame = cf * CFrame.new(math.cos(a) * 1.1, 0.2, math.sin(a) * 1.1) * CFrame.Angles(0, 0, math.pi / 2)
				end
			end
			return S.alive(rec)
		end, L)
		S.say(me.model, "UN TOCCO DI COLORE!", c, 0.9)
		S.warn(T, 3, 0.7, c)
		local seen1, seen2 = {}, {}
		S.seq({
			{ 0.7, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", start + UP * 3, { tx = "ZUUM!", c = c, size = 1 })
				local last = start
				S.anim(0.35, function(a)
					st.pos = start:Lerp(far, a)
					if not me.alive then
						return
					end
					S.sweep(me, last, st.pos, 2.5, 7 * k, { knock = 14, fx = item.fx, bag = rec }, seen1)
					last = st.pos
				end, function()
					S.show("props", far, { c = DABS[1], c2 = DABS[3], n = 8, mode = "ball" })
					S.show("label", far + UP * 4, { tx = "SPLAF!", c = DABS[1], size = 0.9 })
				end)
			end },
			{ 1.1, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				-- il ritorno fa una curva di lato, come un boomerang
				local back = S.ground(G.pos(me)) + UP * 3
				local last = far
				S.anim(0.5, function(a)
					st.pos = far:Lerp(back, a) + side * math.sin(a * math.pi) * 3.5
					if not me.alive then
						return
					end
					S.sweep(me, last, st.pos, 2.5, 4 * k, { knock = 10, stun = 0.4, fx = item.fx, bag = rec }, seen2)
					last = st.pos
				end, function()
					if me.model and me.model.Parent then
						S.say(me.model, "PRESA!", c, 0.6)
					end
					S.fade(board, 0.3)
					for i = 1, 4 do
						S.fade(dabs[i], 0.3)
					end
				end)
			end },
			{ 2.3, function()
				me.pBusy = false
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 28,
				pause = 2.2,
				next = G.now() + 0.6,
				fn = function(me, t)
					return palette(me, t, rec)
				end,
			}
		end,
	}
end
