-- MAGGIORDOMO (stella J, shield): il vassoio d'argento che para resta. In piu' il maggiordomo ti libera
-- dagli ospiti indesiderati: "DLIN!", suona il campanello e dietro al nemico sale da terra una porta
-- elegante che si spalanca, con la luce che entra. Una mano col guanto bianco gli indica l'uscita
-- ("IL SIGNORE STAVA USCENDO"), a terra si accende il cerchio, poi lo spinge fuori con garbo verso la
-- porta... che gli sbatte dietro: "SBAM!". "Buona giornata."
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(95, 45, 30)
	local SILVER = Color3.fromRGB(215, 220, 230)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local LIGHT = Color3.fromRGB(255, 240, 170)

	local function showOut(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or SILVER
		local cD = item.colors[2] or WOOD
		local c = G.fxColor(item.fx, cS)
		local e = S.enemy(u, 45)
		local P = S.ground(e and G.pos(e) or S.front(u, 14))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local D = P + d * 7
		local L = 3.2
		local postL = S.part({ size = Vector3.new(0.5, 7, 0.5), color = cD, mat = "Wood", life = L })
		local postR = S.part({ size = Vector3.new(0.5, 7, 0.5), color = cD, mat = "Wood", life = L })
		local top = S.part({ size = Vector3.new(5.4, 0.6, 0.6), color = cD, mat = "Wood", life = L })
		local glow = S.part({ size = Vector3.new(4, 6.5, 0.1), color = LIGHT, neon = true, transp = 0.3, life = L })
		local door = S.part({ size = Vector3.new(4, 6.5, 0.3), color = cD, mat = "Wood", life = L })
		local knob = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = cS, mat = "Metal", life = L })
		local cuff = S.part({ size = Vector3.new(1.4, 1.4, 0.5), color = Color3.fromRGB(30, 30, 35), life = L })
		local palm = S.part({ size = Vector3.new(1.3, 1.2, 1.1), color = WHITE, life = L })
		local finger = S.part({ size = Vector3.new(0.35, 0.35, 1.4), color = WHITE, life = L })
		local st = { y = -7.2, ang = 0, hand = P - d * 3 + UP * 3, bow = 0 }
		S.loop(function()
			if not door.Parent then
				return false
			end
			local base = S.face(D + UP * st.y, d)
			postL.CFrame = base * CFrame.new(-2.3, 3.5, 0)
			postR.CFrame = base * CFrame.new(2.3, 3.5, 0)
			top.CFrame = base * CFrame.new(0, 7, 0)
			glow.CFrame = base * CFrame.new(0, 3.3, 0.1)
			local dc = base * CFrame.new(-2, 3.3, 0) * CFrame.Angles(0, math.rad(st.ang), 0) * CFrame.new(2, 0, 0)
			door.CFrame = dc
			knob.CFrame = dc * CFrame.new(1.5, 0, -0.3)
			local hc = S.face(st.hand, d) * CFrame.Angles(st.bow, 0, 0)
			cuff.CFrame = hc * CFrame.new(0, 0, 1)
			palm.CFrame = hc
			finger.CFrame = hc * CFrame.new(0, 0.2, -1.1)
			return true
		end, L)
		S.show("label", G.pos(u) + UP * 5, { tx = "DLIN!", c = cS, size = 0.8 })
		S.anim(0.35, function(a)
			st.y = -7.2 * (1 - S.ease.out(a))
		end)
		S.seq({
			{ 0.4, function()
				S.anim(0.4, function(a)
					st.ang = -100 * S.ease.back(a)
				end)
				S.warn(P, 4, 1.0, c)
				S.say(palm, "IL SIGNORE STAVA USCENDO", cS, 1.0)
			end },
			-- la spinta gentile verso la porta
			{ 1.4, function()
				if not u.alive then
					return
				end
				local h0 = st.hand
				S.anim(0.15, function(a)
					st.hand = h0:Lerp(P + d * 1.5 + UP * 3, a)
				end)
				S.show("label", P + UP * 5, { tx = "PREGO!", c = WHITE, size = 1 })
				S.line(u, P - d * 3, P + d * 3, 3.5, 8 * k, { knock = 60, up = 8, fx = item.fx, bag = bag })
				S.warn(D, 3.5, 0.55, cS)
			end },
			-- la porta sbatte
			{ 1.95, function()
				S.anim(0.1, function(a)
					st.ang = -100 * (1 - a)
				end)
				if u.alive then
					S.show("label", D + UP * 8, { tx = "SBAM!", c = cD, size = 1.3 })
					S.shake(D, 0.4)
					S.hit(u, D, 3.5, 5 * k, { knock = 12, stun = 1, fx = item.fx, bag = bag })
				end
			end },
			{ 2.2, function()
				S.anim(0.4, function(a)
					st.bow = 0.8 * math.sin(a * math.pi)
				end)
				S.say(palm, "Buona giornata.", cS, 0.6)
			end },
			{ 2.7, function()
				S.anim(0.4, function(a)
					st.y = -7.2 * a * a
				end)
				S.fade(palm, 0.3)
				S.fade(finger, 0.3)
				S.fade(cuff, 0.3)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			showOut(ps, item)
		end,
	}
end
