-- ARRAMPICARSI (stella R, move): ti aggrappi e ti tiri su in un attimo, come sempre. In piu' accanto al
-- nemico spunta da terra un ALBERO DELLA CUCCAGNA, un palo liscio a strisce con la campanella in cima, e un
-- omino tondo ci si arrampica abbracciato: "SU... SU...", scivola giu' un pezzo ("UNTO!") e riparte. In cima
-- suona "DIN DIN! IN CIMA!", ma il palo comincia a ondeggiare (i cerchi in fila sono l'avviso) e
-- "ATTENZIONEEE!": cade lungo disteso sul nemico, "TUNF!". L'omino rotola giu': "CE L'HO FATTA... QUASI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(170, 120, 75)
	local BAND = Color3.fromRGB(220, 60, 60)
	local GOLD = Color3.fromRGB(245, 200, 60)
	local GUY = Color3.fromRGB(255, 160, 60)
	local PL = 12

	local function climb(ps, item)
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
		local cP = item.colors[1] or WOOD
		local cG = item.colors[2] or Color3.fromRGB(150, 150, 160)
		local c = G.fxColor(item.fx, BAND)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local fd = Vector3.new(-d.Z, 0, d.X)
		local Q = S.ground(P - fd * 6)
		local axis = UP:Cross(fd).Unit
		local L = 3.3
		local pole = S.part({ shape = "Cylinder", size = Vector3.new(PL, 0.9, 0.9), color = cP, mat = "Glass", life = L })
		local bands = {}
		for i = 1, 3 do
			bands[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 1.05, 1.05), color = BAND, life = L })
		end
		local bell = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = GOLD, mat = "Metal", life = L })
		local flag = S.part({ size = Vector3.new(0.1, 0.9, 1.4), color = cG, life = L })
		local body = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), color = GUY, life = L })
		local limbs = {}
		for i = 1, 4 do
			limbs[i] = S.part({ size = Vector3.new(0.35, 0.35, 1.3), color = GUY, life = L })
		end
		-- y: salita del palo; tilt: inclinazione verso il nemico; h: altezza dell'omino; free: omino staccato
		local st = { y = -PL, tilt = 0, h = 1.2, shim = 0, free = nil }
		S.loop(function(dt, t)
			if not pole.Parent then
				return false
			end
			local R = CFrame.fromAxisAngle(axis, st.tilt)
			local pc = CFrame.new(Q + UP * st.y) * R
			pole.CFrame = pc * CFrame.new(0, PL / 2, 0) * CFrame.Angles(0, 0, math.pi / 2)
			for i = 1, 3 do
				bands[i].CFrame = pc * CFrame.new(0, PL * i / 4, 0) * CFrame.Angles(0, 0, math.pi / 2)
			end
			bell.CFrame = pc * CFrame.new(0, PL + 0.6, 0)
			flag.CFrame = pc * CFrame.new(0, PL + 1.8, 0) * CFrame.new(-d * 0.7)
			local upv = R * UP
			local sv = R * fd
			local cp = st.free or ((pc * CFrame.new(0, st.h, 0)).Position + R * (-d * 1.1))
			body.CFrame = CFrame.new(cp)
			local w = math.sin(st.shim) * 0.4
			if not st.free then
				for i = 1, 4 do
					local s = (i % 2 == 0) and 1 or -1
					local up = (i <= 2) and (1 + w * s) or (-1 + w * s)
					local p = cp + upv * up + sv * (0.6 * s) + R * (d * 0.5)
					limbs[i].CFrame = CFrame.lookAt(p, p + upv)
				end
			end
			return u.alive
		end, L)
		S.fx("uproot", { pos = Q, r = 2 })
		S.loop(function(dt, t) print("DBG", G.now(), G.pos(u), e and G.pos(e), Q, fd) return t < 2.2 end, 3)
		S.anim(0.3, function(a)
			st.y = -PL * (1 - S.ease.out(a))
		end)
		local function goUp(h0, h1, t)
			S.anim(t, function(a)
				st.h = h0 + (h1 - h0) * a
				st.shim = a * 12
			end)
		end
		S.seq({
			{ 0.3, function()
				S.say(body, "SU... SU...", GUY, 0.6)
				goUp(1.2, 6.5, 0.4)
			end },
			{ 0.7, function()
				S.show("label", body.Position + UP * 2, { tx = "UNTO!", c = cP, size = 0.8 })
				S.anim(0.15, function(a)
					st.h = 6.5 - 2.5 * a
				end)
			end },
			{ 0.9, function()
				goUp(4, PL - 1, 0.35)
			end },
			{ 1.25, function()
				if not u.alive then
					return
				end
				S.show("label", bell.Position + UP * 2, { tx = "DIN DIN!", c = GOLD, size = 1 })
				S.say(body, "IN CIMA!", GUY, 0.6)
				-- il palo si piega verso dove il nemico e' adesso: da qui la mira resta ferma
				if e.alive then
					local np = S.ground(G.pos(e)) - Q
					np = Vector3.new(np.X, 0, np.Z)
					if np.Magnitude > 0.5 then
						fd = np.Unit
						axis = UP:Cross(fd).Unit
					end
				end
				for i = 1, 3 do
					S.warn(Q + fd * (i * 3.5 - 0.5), 3, 0.75, c)
				end
				S.anim(0.4, function(a)
					st.tilt = math.sin(a * math.pi * 3) * 0.12 * (1 + a)
				end)
			end },
			{ 1.65, function()
				S.show("label", Q + fd * 6 + UP * 8, { tx = "ATTENZIONEEE!", c = c, size = 1 })
				local t0 = st.tilt
				S.anim(0.35, function(a)
					st.tilt = t0 + (math.pi / 2 - 0.05 - t0) * a * a
				end)
			end },
			{ 2.0, function()
				if not u.alive then
					return
				end
				local M = Q + fd * 6
				S.show("label", M + UP * 5, { tx = "TUNF!", c = cP, size = 1.4 })
				S.fx("thud", { pos = M, r = 5 })
				S.shake(M, 0.8)
				print("DBG HIT", #S.sweep(u, Q + UP, Q + fd * PL + UP, 2.3, 0, { bag = bag }, {}))
				S.sweep(u, Q + UP, Q + fd * PL + UP, 2.3, 12 * k, { knock = 10, stun = 1, fx = item.fx, bag = bag }, {})
				local from = body.Position
				local to = S.ground(Q + fd * (PL + 2.5)) + UP * 0.9
				for i = 1, 4 do
					S.fade(limbs[i], 0.2)
				end
				S.anim(0.5, function(a)
					st.free = from:Lerp(to, a) + UP * (2 * 4 * a * (1 - a))
				end)
			end },
			{ 2.4, function()
				S.say(body, "CE L'HO FATTA... QUASI!", GUY, 0.8)
				S.show("glyphs", body.Position + UP * 1.5, { tx = "*", c = GOLD, mode = "spin", n = 4 })
			end },
			{ 2.8, function()
				S.fade(pole, 0.4)
				S.fade(bell, 0.4)
				S.fade(flag, 0.4)
				S.fade(body, 0.4)
				for i = 1, 3 do
					S.fade(bands[i], 0.4)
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
			-- dopo lo slancio della corda (0,45 s): il palo si pianta accanto al nemico da dove sei arrivato
			G.after(0.5, function()
				climb(ps, item)
			end, "arrampicarsi")
		end,
	}
end
