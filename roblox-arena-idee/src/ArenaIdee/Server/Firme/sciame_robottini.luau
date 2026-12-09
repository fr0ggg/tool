-- SCIAME DI ROBOTTINI (stella N, summon): i robottini grandi come un pollice pizzicano tutti insieme come
-- sempre. Ogni tanto uno grida "MONTAGGIO!" e sei cubetti saltano accanto al nemico per comporre un
-- robottone: "CLIC CLIC CLIC"... ma lo montano a testa in giu'! "ERRORE: TESTA GIU'!". Il robottone
-- capovolto non si scoraggia: gira sulla testa come un ballerino di breakdance, le gambe in aria fanno
-- da elica e lui avanza sul nemico (il cerchio e' l'avviso) a calci rotanti. Poi si smonta: "...RIAVVIO".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(175, 180, 190)
	local GREEN = Color3.fromRGB(80, 255, 120)
	-- posti nel robottone capovolto: testa giu', busto, due braccia, due gambe in aria
	local SLOT = {
		Vector3.new(0, 0.7, 0),
		Vector3.new(0, 2, 0),
		Vector3.new(1.3, 2, 0),
		Vector3.new(-1.3, 2, 0),
		Vector3.new(0.5, 3.3, 0),
		Vector3.new(-0.5, 3.3, 0),
	}

	local function combo(me, t, rec)
		local model = me.model
		if rec.comboBusy or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cS = item.colors[1] or STEEL
		local cG = item.colors[2] or GREEN
		local c = G.fxColor(item.fx, cG)
		rec.comboBusy = true
		S.hold(me, 2.8)
		local T = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, T)
		local A0 = S.ground(T - d * 4)
		local L = 2.9
		local bots, from = {}, {}
		for i = 1, 6 do
			local un = rec.units[i]
			from[i] = (un and un.alive and un.pos) or me.pos
			bots[i] = {
				S.part({ size = Vector3.new(1.2, 1.2, 1.2), color = cS, mat = "Metal", life = L }),
				S.part({ size = Vector3.new(0.9, 0.25, 0.1), color = cG, neon = true, life = L }),
			}
		end
		local st = { asm = 0, spin = 0, open = 0, A = A0, fall = 0 }
		S.loop(function(dt, tt)
			if not bots[1][1].Parent then
				return false
			end
			local base = CFrame.lookAt(st.A, st.A + d) * CFrame.Angles(0, st.spin, 0)
			for i = 1, 6 do
				local off = SLOT[i]
				if i >= 5 then
					off = off + Vector3.new((i == 5 and 1 or -1) * 1.6 * st.open, -0.9 * st.open, 0)
				end
				local goal = base * CFrame.new(off)
				local a = st.asm
				local p = from[i]:Lerp(goal.Position, a) + UP * math.sin(a * math.pi) * 4
				local cf = (a >= 1) and goal or CFrame.new(p)
				if st.fall > 0 then
					cf = cf + Vector3.new(math.cos(i * 1.05), 0, math.sin(i * 1.05)) * st.fall * 4 - UP * math.min(off.Y, st.fall * off.Y)
				end
				bots[i][1].CFrame = cf
				bots[i][2].CFrame = cf * CFrame.new(0, (i == 1) and -0.2 or 0.2, -0.62)
			end
			return true
		end, L)
		S.say(model, "MONTAGGIO!", cG, 0.7)
		S.anim(0.55, function(a)
			st.asm = a
		end)
		S.seq({
			{ 0.55, function()
				S.show("label", A0 + UP * 5, { tx = "CLIC CLIC CLIC", c = cG, size = 0.9 })
			end },
			{ 0.8, function()
				S.say(A0 + UP * 4, "ERRORE: TESTA GIU'!", cG, 0.8)
				S.warn(T, 4.5, 0.75, c)
				S.anim(1.6, function(a)
					st.spin = a * a * 30
					st.open = math.min(1, a * 3)
					st.A = A0:Lerp(T, math.min(1, a * 1.6))
				end)
			end },
			{ 1.55, function()
				if me.alive and S.alive(rec) then
					S.show("label", T + UP * 6, { tx = "GIRA DI TESTA!", c = cG, size = 1.1 })
					S.hit(me, T, 4.5, 3 * k, { knock = 4, fx = item.fx, bag = rec })
				end
			end },
			{ 1.9, function()
				if me.alive and S.alive(rec) then
					S.hit(me, T, 4.5, 3 * k, { knock = 4, fx = item.fx, bag = rec })
				end
			end },
			{ 2.25, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", T + UP * 7, { tx = "SBANG!", c = cS, size = 1.3 })
				S.show("props", T + UP * 2, { mode = "cube", c = cS, c2 = cG, n = 8, size = 0.4 })
				S.hit(me, T, 4.5, 4 * k, { knock = 16, up = 8, fx = item.fx, bag = rec })
			end },
			{ 2.4, function()
				S.anim(0.4, function(a)
					st.fall = a
				end)
				S.say(T + UP * 3, "...RIAVVIO", cG, 0.6)
				for i = 1, 6 do
					S.fade(bots[i][1], 0.45)
					S.fade(bots[i][2], 0.45)
				end
			end },
			{ 2.8, function()
				rec.comboBusy = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 8, range = 24, pause = 2.6, next = G.now() + 0.6, fn = function(me, t)
				return combo(me, t, rec)
			end }
		end,
	}
end
