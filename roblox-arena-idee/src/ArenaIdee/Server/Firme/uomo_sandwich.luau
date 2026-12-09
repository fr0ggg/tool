-- UOMO SANDWICH (stella Q, shield): i due cartelloni addosso ti riparano davanti come sempre. In piu' accanto
-- al nemico spunta un simpatico uomo cartellone che saltella: sul cartello c'e' scritto "OGGI: BUONUMORE!".
-- Fa roteare la sua freccia di cartone come un majorette (il cerchio e' l'avviso) e "DI QUA!", gliela passa
-- addosso di piatto. Poi la lancia altissima girando: "E ADESSO... QUI!", e la freccia ricade puntata
-- proprio su di lui: "TOC!". Inchino finale: "GRAZIE DELLA VISITA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BOARD = Color3.fromRGB(250, 245, 225)
	local RED = Color3.fromRGB(225, 55, 50)
	local SKIN = Color3.fromRGB(225, 180, 140)
	local PANTS = Color3.fromRGB(60, 70, 110)

	local function spinner(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or BOARD
		local cR = item.colors[2] or RED
		local c = G.fxColor(item.fx, cR)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local W = P - side * 4.2
		local L = 3.6
		local front = S.part({ size = Vector3.new(2.2, 2.8, 0.2), color = cB, life = L })
		local back = S.part({ size = Vector3.new(2.2, 2.8, 0.2), color = cB, life = L })
		local head = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = SKIN, life = L })
		local cap = S.part({ size = Vector3.new(1.3, 0.4, 1.5), color = cR, life = L })
		local legL = S.part({ size = Vector3.new(0.45, 1.3, 0.45), color = PANTS, life = L })
		local legR = S.part({ size = Vector3.new(0.45, 1.3, 0.45), color = PANTS, life = L })
		local shaft = S.part({ size = Vector3.new(0.3, 1, 5), color = cR, mat = "Cardboard", life = L })
		local tip = S.part({ size = Vector3.new(0.3, 1.6, 1.6), color = cR, mat = "Cardboard", life = L })
		local st = { h = -4, bow = 0, mode = "twirl", th = 0, cpos = W, v = side }
		S.loop(function(dt, t)
			if not front.Parent then
				return false
			end
			local hop = math.abs(math.sin(t * 7)) * 0.35
			local F = S.face(W + UP * (st.h + 1.3 + hop), side) * CFrame.Angles(-st.bow, 0, 0)
			legL.CFrame = S.face(W + UP * (st.h + 0.65) - d * 0.35, side) * CFrame.Angles(math.sin(t * 7) * 0.4, 0, 0)
			legR.CFrame = S.face(W + UP * (st.h + 0.65) + d * 0.35, side) * CFrame.Angles(-math.sin(t * 7) * 0.4, 0, 0)
			front.CFrame = F * CFrame.new(0, 1.4, -0.6)
			back.CFrame = F * CFrame.new(0, 1.4, 0.6)
			head.CFrame = F * CFrame.new(0, 3.4, 0)
			cap.CFrame = F * CFrame.new(0, 4, -0.15)
			local hand = (F * CFrame.new(0, 2.4, -1.2)).Position
			if st.mode == "twirl" then
				st.th = st.th + dt * 12
				st.v = UP * math.cos(st.th) + side * math.sin(st.th)
				st.cpos = hand
			elseif st.mode == "sweep" then
				st.cpos = W + UP * 1.6 + st.v * 3
			end
			local cf = CFrame.lookAt(st.cpos, st.cpos + st.v)
			shaft.CFrame = cf
			tip.CFrame = cf * CFrame.new(0, 0, -2.5) * CFrame.Angles(math.pi / 4, 0, 0)
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.h = -4 + 4 * S.ease.back(a)
		end)
		S.say(front, "OGGI: BUONUMORE!", cR, 1)
		S.warn(P, 3.6, 1.1, c)
		local function rot(deg)
			local r = math.rad(deg)
			return (side * math.cos(r) + d * math.sin(r)).Unit
		end
		S.seq({
			{ 0.95, function()
				st.mode = "sweep"
				S.anim(0.3, function(a)
					st.v = rot(-80 + 160 * a)
				end)
			end },
			{ 1.1, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5.5, { tx = "DI QUA!", c = cR, size = 1.1 })
				S.hit(u, P, 3.6, 5 * k, { knock = 12, fx = item.fx, bag = bag })
				S.say(front, "QUI SI SORRIDE!", cR, 0.8)
			end },
			{ 1.5, function()
				st.mode = "toss"
				local from = st.cpos
				local top = P + UP * 13
				S.say(head, "E ADESSO... QUI!", cB, 0.8)
				S.warn(P, 3.6, 1.05, c)
				S.anim(0.6, function(a)
					st.cpos = from:Lerp(top, S.ease.out(a))
					local th = a * math.pi * 6
					st.v = UP * math.cos(th) + side * math.sin(th)
				end, function()
					S.anim(0.35, function(a)
						st.cpos = top:Lerp(P + UP * 2.6, a * a)
						st.v = (-UP + side * (1 - a) * 0.3).Unit
					end)
				end)
			end },
			{ 2.5, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "TOC!", c = cR, size = 1.4 })
				S.show("ring", P + UP * 0.4, { c = c, r = 5 })
				S.shake(P, 0.3)
				S.hit(u, P, 3.6, 8 * k, { knock = 8, up = 6, stun = 0.7, fx = item.fx, bag = bag })
			end },
			{ 2.65, function()
				S.say(front, "GRAZIE DELLA VISITA!", cR, 0.8)
				S.anim(0.25, function(a)
					st.bow = 0.6 * a
				end)
			end },
			{ 3.2, function()
				for _, p in ipairs({ front, back, head, cap, legL, legR, shaft, tip }) do
					S.fade(p, 0.3)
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
				spinner(ps, item)
			end, "uomo_sandwich")
		end,
	}
end
