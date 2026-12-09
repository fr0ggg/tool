-- TURISTA PERSO (stella R, summon): il turista sperduto che ferma tutti per chiedere la strada resta.
-- Ogni tanto si gratta la testa, "SCUSI... PER DI QUA?", e accanto al nemico spunta da terra un PALO DELLE
-- INDICAZIONI con tre frecce colorate. Le frecce girano come una girandola impazzita, "DI QUA? DI LA'? DI SU?"
-- (il cerchio e' l'avviso), poi si fermano e la freccia piu' lunga gli arriva addosso come una sbarra che
-- gira: "DI QUA!". Lui resta tutto confuso, e il turista saluta contento: "GRAZIE MILLE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local POLE = Color3.fromRGB(160, 160, 170)
	local ARR = { Color3.fromRGB(70, 170, 90), Color3.fromRGB(70, 130, 220), Color3.fromRGB(240, 180, 50) }
	local WORDS = { "DI QUA?", "DI LA'?", "DI SU?" }
	local LEN = { 3.2, 3.6, 5.6 }
	local HGT = { 6.2, 5.1, 3.6 }

	local function signs(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 220, 80))
		local L = 3.2
		S.hold(me, 2.4)
		S.say(model, "SCUSI... PER DI QUA?", item.colors[1] or ARR[2], 0.9)
		S.pose(model, "ArmR", CFrame.Angles(-2.4, 0, 0), 0.3)
		-- mira bloccata subito: palo di lato al nemico, la freccia lunga passa sopra di lui
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos or G.pos(me), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, 1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local Q = P + side * 4
		local v = P - Q
		local aim = math.atan2(-v.Z, v.X)
		local pole = S.part({ shape = "Cylinder", size = Vector3.new(7.4, 0.5, 0.5), color = POLE, mat = "Metal", life = L })
		local boards, tips = {}, {}
		for i = 1, 3 do
			boards[i] = S.part({ size = Vector3.new(LEN[i], 0.8, 0.18), color = ARR[i], life = L })
			tips[i] = S.part({ size = Vector3.new(0.75, 0.75, 0.18), color = ARR[i], life = L })
		end
		-- y: salita da terra; ang: angolo di ogni freccia; spd: velocita' della girandola
		local st = { y = -7.5, ang = { 0, 2.1, 4.2 }, spd = 0 }
		S.loop(function(dt)
			if not pole.Parent then
				return false
			end
			local base = Q + UP * st.y
			pole.CFrame = CFrame.new(base + UP * 3.7) * CFrame.Angles(0, 0, math.pi / 2)
			for i = 1, 3 do
				st.ang[i] = st.ang[i] + st.spd * dt * (i == 2 and -1.3 or 1)
				local cf = CFrame.new(base + UP * HGT[i]) * CFrame.Angles(0, st.ang[i], 0)
				boards[i].CFrame = cf * CFrame.new(LEN[i] / 2 + 0.25, 0, 0)
				tips[i].CFrame = cf * CFrame.new(LEN[i] + 0.25, 0, 0) * CFrame.Angles(0, 0, math.pi / 4)
			end
			return true
		end, L)
		S.anim(0.4, function(a)
			st.y = -7.5 * (1 - S.ease.back(a))
		end)
		S.fx("uproot", { pos = Q, r = 2 })
		S.seq({
			{ 0.4, function()
				S.warn(P, 3.6, 1.15, c)
				S.anim(0.9, function(a)
					st.spd = 2 + a * 14
				end)
			end },
			{ 0.5, function()
				S.say(boards[1], WORDS[1], ARR[1], 0.4)
			end },
			{ 0.8, function()
				S.say(boards[2], WORDS[2], ARR[2], 0.4)
			end },
			{ 1.1, function()
				S.say(boards[3], WORDS[3], ARR[3], 0.4)
			end },
			{ 1.35, function()
				-- si ferma: la freccia lunga e' pronta a girare dritta sul nemico
				st.spd = 0
				st.ang[3] = aim - 2.3
				S.show("label", Q + UP * 8.5, { tx = "...", c = POLE, size = 0.8 })
			end },
			{ 1.42, function()
				S.anim(0.16, function(a)
					st.ang[3] = aim - 2.3 + 2.7 * S.ease.out(a)
				end)
			end },
			{ 1.55, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 6, { tx = "DI QUA!", c = c, size = 1.3 })
				S.fx("pop", { c = ARR[3], pos = P + UP * 3, r = 2 })
				S.shake(P, 0.4)
				local _, list = S.hit(me, P, 3.6, 9 * k, { knock = 26, up = 4, fx = item.fx, bag = rec })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "confuse", 1.6, 1, me)
				end
				S.show("glyphs", P + UP * 4, { tx = "?!", c = ARR[3], mode = "spin" })
			end },
			{ 1.95, function()
				if model.Parent then
					S.pose(model, "ArmR", CFrame.Angles(-2.9, 0, 0.4), 0.2)
					S.say(model, "GRAZIE MILLE!", item.colors[1] or ARR[2], 0.8)
				end
			end },
			{ 2.5, function()
				if model.Parent then
					S.pose(model, "ArmR", CFrame.new(), 0.3)
				end
				S.anim(0.5, function(a)
					st.y = -7.5 * a * a
				end)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 30,
				pause = 2.4,
				fn = function(me, t)
					return signs(me, t, rec)
				end,
			}
		end,
	}
end
