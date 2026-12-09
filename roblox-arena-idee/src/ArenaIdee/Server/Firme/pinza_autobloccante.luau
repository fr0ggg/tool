-- PINZA AUTOBLOCCANTE (stella Q, summon): la pinza corre da sola e si aggancia come sempre. Ogni tanto
-- pero' davanti a lei compare un BARATTOLONE di marmellata col coperchio a quadretti che non si apre mai.
-- La pinza ci si blocca sopra e gira: "CRIC... CRIC... NON SI APRE!" (sotto il nemico si accende il cerchio).
-- All'ultimo scatto, "STAP!", il coperchio salta via e vola girando come un disco dritto sul nemico, "TONK!";
-- poi il barattolo si rovescia e gli spedisce addosso una cucchiaiata di marmellata appiccicosa: "SPLOT!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(40, 90, 200)
	local JAM = Color3.fromRGB(190, 40, 70)
	local GLASS = Color3.fromRGB(220, 235, 245)
	local LID = Color3.fromRGB(230, 60, 60)
	local ROT = CFrame.Angles(0, 0, math.pi / 2)

	local function jar(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cB = item.colors[1] or BLUE
		local c = G.fxColor(item.fx, cB)
		S.hold(me, 2.4)
		local M = G.pos(me)
		local d = G.flatDir(M, G.pos(t))
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local J = S.ground(M + d * 3)
		local L = 3.2
		local glass = S.part({ shape = "Cylinder", size = Vector3.new(3.2, 2.6, 2.6), color = GLASS, mat = "Glass", transp = 0.45, life = L })
		local jam = S.part({ shape = "Cylinder", size = Vector3.new(2.4, 2.3, 2.3), color = JAM, life = L })
		local lid = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 2.9, 2.9), color = LID, life = L })
		local band = S.part({ shape = "Cylinder", size = Vector3.new(0.65, 1.6, 1.6), color = Color3.new(1, 1, 1), life = L })
		-- st.tw = giro del coperchio, st.tip = barattolo rovesciato, st.lp = coperchio in volo
		local st = { tw = 0, tip = 0, lp = nil, spin = 0, y = -3.4 }
		S.loop(function(dt)
			if not glass.Parent then
				return false
			end
			local base = S.face(J + UP * st.y, d) * CFrame.new(0, 0, 0) * CFrame.Angles(-st.tip, 0, 0)
			glass.CFrame = base * CFrame.new(0, 1.6, 0) * ROT
			jam.CFrame = base * CFrame.new(0, 1.3, 0) * ROT
			local lcf
			if st.lp then
				st.spin = st.spin + dt * 25
				lcf = CFrame.new(st.lp) * CFrame.Angles(0, st.spin, 0) * ROT
			else
				lcf = base * CFrame.new(0, 3.4, 0) * CFrame.Angles(0, st.tw, 0) * ROT
			end
			lid.CFrame = lcf
			band.CFrame = lcf
			return true
		end, L)
		S.anim(0.3, function(a)
			st.y = -3.4 * (1 - S.ease.back(a))
		end)
		S.say(J + UP * 5, "MARMELLATA!", JAM, 0.5)
		local clicks = { { 0.35, "CRIC..." }, { 0.65, "CRIC..." }, { 0.95, "NON SI APRE!" } }
		for i = 1, 3 do
			S.seq({ { clicks[i][1], function()
				local t0 = st.tw
				S.anim(0.15, function(a)
					st.tw = t0 + 0.5 * a
				end)
				S.show("label", J + UP * (5 + i * 0.4), { tx = clicks[i][2], c = cB, size = 0.6 + i * 0.12 })
			end } })
		end
		local P
		S.seq({
			{ 0.85, function()
				if not (t.alive and S.alive(rec)) then
					return
				end
				P = S.ground(G.pos(t))
				S.warn(P, 3, 0.75, c)
			end },
			{ 1.3, function()
				if not (P and S.alive(rec)) then
					return
				end
				S.say(model, "STAP!", cB, 0.4)
				local from = J + UP * 3.4
				st.lp = from
				S.anim(0.3, function(a)
					st.lp = from:Lerp(P + UP * 1.6, a) + UP * 1.5 * math.sin(a * math.pi)
				end)
			end },
			{ 1.6, function()
				if not (P and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 5, { tx = "TONK!", c = LID, size = 1.1 })
				S.hit(me, P, 3, 6 * k, { knock = 14, stun = 0.4, fx = item.fx, bag = rec })
				local l0 = st.lp
				S.anim(0.5, function(a)
					st.lp = l0 + d * 6 * a + UP * 4 * math.sin(a * math.pi)
				end, function()
					S.fade(lid, 0.2)
					S.fade(band, 0.2)
				end)
				S.warn(P, 3.5, 0.65, JAM)
				S.anim(0.3, function(a)
					st.tip = 1.1 * S.ease.out(a)
				end)
			end },
			{ 1.85, function()
				if not (P and S.alive(rec)) then
					return
				end
				local blob = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), color = JAM, life = 0.6 })
				S.fly(blob, J + UP * 3, P + UP * 1, 0.4, 5, function()
					S.remove(blob)
				end)
			end },
			{ 2.25, function()
				if not (P and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 6, { tx = "SPLOT!", c = JAM, size = 1.3 })
				local puddle = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 5, 5), cf = CFrame.new(P + UP * 0.08) * ROT, color = JAM, transp = 0.2, life = 1.8 })
				S.fade(puddle, 1.8)
				local _, list = S.hit(me, P, 3.5, 5 * k, { knock = 4, slow = 2, fx = item.fx, bag = rec })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "glue", 1.2)
				end
			end },
			{ 2.7, function()
				S.fade(glass, 0.4)
				S.fade(jam, 0.4)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 26,
				pause = 2.4,
				fn = function(me, t)
					return jar(me, t, rec)
				end,
			}
		end,
	}
end
