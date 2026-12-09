-- VOLO IN RITARDO (stella P, aura): attorno a te tutti si muovono lenti e annoiati, come sempre. In piu'
-- sotto il nemico scivola una FILA DI SEDIE della sala d'attesa, "SI ACCOMODI...", e sopra di lui un
-- orologione con il cartello rosso "RITARDO" fa girare le lancette: "+1 ORA... +3 ORE... +6 ORE!". Le sedie
-- sbuffano "UFFA!" e gli danno una spintarella. Poi il cartello lampeggia, "VOLO CANCELLATO!" (il cerchio
-- avvisa), e i sedili a molla scattano su tutti insieme: "SBENG!", e lui vola via dalla noia.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SEAT = Color3.fromRGB(70, 110, 170)
	local STEEL = Color3.fromRGB(170, 175, 185)
	local RED = Color3.fromRGB(230, 40, 40)
	local WHITE = Color3.fromRGB(245, 245, 245)

	local function attesa(ps, item)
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
		local cW = item.colors[1] or WHITE
		local cR = item.colors[2] or RED
		local c = G.fxColor(item.fx, cR)
		local L = 3.6
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		local side = Vector3.new(-d.Z, 0, d.X)
		local st = { slide = 14, flip = 0, hand = 0 }
		local beam = S.part({ size = Vector3.new(9, 0.4, 0.5), color = STEEL, mat = "Metal", life = L })
		local seats, backs = {}, {}
		for i = 1, 4 do
			seats[i] = S.part({ size = Vector3.new(1.9, 0.35, 1.9), color = SEAT, life = L })
			backs[i] = S.part({ size = Vector3.new(1.9, 2, 0.3), color = SEAT, life = L })
		end
		local face = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 4, 4), color = cW, life = L })
		local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 4.5, 4.5), color = cR, life = L })
		local hLong = S.part({ size = Vector3.new(0.25, 1.7, 0.1), color = Color3.fromRGB(20, 20, 20), life = L })
		local hShort = S.part({ size = Vector3.new(0.3, 1.1, 0.1), color = Color3.fromRGB(20, 20, 20), life = L })
		S.loop(function(dt, t)
			if not beam.Parent then
				return false
			end
			-- la fila di sedie (girata verso di te), arriva scivolando di lato
			local base = S.face(P + side * st.slide + UP * 1.4, -d)
			beam.CFrame = base
			for i = 1, 4 do
				local x = -3.3 + (i - 1) * 2.2
				local hinge = base * CFrame.new(x, 0.4, 0.95) * CFrame.Angles(st.flip * 1.4, 0, 0)
				seats[i].CFrame = hinge * CFrame.new(0, 0, -0.95)
				backs[i].CFrame = base * CFrame.new(x, 1.6, 1)
			end
			-- l'orologione sopra
			local cc = S.face(P + UP * 10, -d)
			face.CFrame = cc * CFrame.Angles(0, math.pi / 2, 0)
			rim.CFrame = cc * CFrame.new(0, 0, 0.1) * CFrame.Angles(0, math.pi / 2, 0)
			hLong.CFrame = cc * CFrame.new(0, 0, -0.25) * CFrame.Angles(0, 0, -st.hand * 12) * CFrame.new(0, 0.8, 0)
			hShort.CFrame = cc * CFrame.new(0, 0, -0.3) * CFrame.Angles(0, 0, -st.hand) * CFrame.new(0, 0.5, 0)
			return true
		end, L)
		S.anim(0.4, function(a)
			st.slide = 14 * (1 - S.ease.out(a))
		end)
		S.say(P + UP * 5, "SI ACCOMODI...", SEAT, 0.7)
		S.say(P + UP * 13, "RITARDO", cR, 2)
		S.warn(P, 4, 0.65, c)
		S.anim(1.6, function(a)
			st.hand = a * a * math.pi * 2
		end)
		local hours = { { 0.4, "+1 ORA..." }, { 0.8, "+3 ORE..." }, { 1.15, "+6 ORE!" } }
		for i = 1, #hours do
			G.after(hours[i][1], function()
				if beam.Parent then
					S.show("label", P + UP * (14 + i * 0.5), { tx = hours[i][2], c = cW, size = 0.7 + i * 0.1 })
				end
			end, "ritardo ore")
		end
		G.after(0.7, function()
			if not u.alive then
				return
			end
			S.say(seats[2], "UFFA!", SEAT, 0.5)
			S.show("smoke", P + UP * 2, { c = Color3.fromRGB(200, 200, 210), n = 4 })
			S.hit(u, P, 4, 3 * k, { knock = 6, slow = 1.5, fx = item.fx, bag = bag })
		end, "ritardo uffa")
		G.after(1.15, function()
			if not u.alive then
				return
			end
			S.say(P + UP * 13, "VOLO CANCELLATO!", cR, 0.9)
			S.warn(P, 4.5, 0.8, Color3.fromRGB(255, 60, 50))
			S.show("glyphs", P + UP * 10, { tx = "!", c = cR, mode = "burst", n = 4 })
		end, "ritardo cancellato")
		G.after(1.95, function()
			if not u.alive then
				return
			end
			S.anim(0.1, function(a)
				st.flip = a
			end)
			S.show("label", P + UP * 6, { tx = "SBENG!", c = c, size = 1.3 })
			S.fx("jump", { c = SEAT, pos = P })
			S.hit(u, P, 4.5, 10 * k, { knock = 10, up = 28, stun = 0.5, fx = item.fx, bag = bag })
		end, "ritardo molla")
		G.after(2.6, function()
			for _, p in ipairs({ beam, face, rim, hLong, hShort }) do
				S.fade(p, 0.4)
			end
			for i = 1, 4 do
				S.fade(seats[i], 0.4)
				S.fade(backs[i], 0.4)
			end
		end, "ritardo via")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				attesa(ps, item)
			end, "volo_in_ritardo")
		end,
	}
end
