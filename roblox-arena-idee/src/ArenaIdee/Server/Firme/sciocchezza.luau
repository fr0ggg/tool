-- SCIOCCHEZZA (stella O, shoot): le tre sciocchezze a ventaglio restano. Al primo colpo e poi ogni sei
-- ne spari una grossissima: un MAIALINO CON LE ALUCCE! "OINK! IO VOLO!". Svolazza fino sopra il nemico
-- e fa pure il giro della morte ("GUARDA CHE BRAVO!"), ma le ali sono troppo piccole: "UFF... ALUCCE
-- STANCHE..." (il cerchio avvisa). "PLOF!": gli cade in testa, rimbalza come un pallone e se ne va
-- svolazzando tutto storto, mentre il nemico resta li' confuso a chiedersi cosa e' successo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PIG = Color3.fromRGB(255, 170, 190)
	local SNOUT = Color3.fromRGB(240, 130, 160)
	local WING = Color3.fromRGB(250, 250, 255)

	local function piggy(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local cP = item.colors[1] or PIG
		local cS = item.colors[2] or SNOUT
		local c = G.fxColor(item.fx, cP)
		local L = 3.2
		local body = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.3, 3), color = cP, life = L })
		local snout = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 1, 1), color = cS, life = L })
		local ears = { S.part({ shape = "Wedge", size = Vector3.new(0.2, 0.7, 0.6), color = cS, life = L }), S.part({ shape = "Wedge", size = Vector3.new(0.2, 0.7, 0.6), color = cS, life = L }) }
		local wings = { S.part({ size = Vector3.new(1.8, 0.15, 1), color = WING, mat = "Fabric", life = L }), S.part({ size = Vector3.new(1.8, 0.15, 1), color = WING, mat = "Fabric", life = L }) }
		local eyes = { S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = Color3.new(0, 0, 0), life = L }), S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = Color3.new(0, 0, 0), life = L }) }
		local tail = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = cS, life = L })
		local st = { pos = G.pos(u) + UP * 4, face = G.flatDir(G.pos(u), G.pos(e)), flap = 18, roll = 0, pitch = 0 }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local f = st.face.Magnitude > 0.1 and st.face or Vector3.new(0, 0, -1)
			local cf = CFrame.lookAt(st.pos, st.pos + f) * CFrame.Angles(st.pitch, 0, st.roll)
			local fl = math.sin(t * st.flap) * 0.7
			body.CFrame = cf
			snout.CFrame = cf * CFrame.new(0, 0, -1.55) * CFrame.Angles(0, math.pi / 2, 0)
			ears[1].CFrame = cf * CFrame.new(-0.6, 1.1, -0.7)
			ears[2].CFrame = cf * CFrame.new(0.6, 1.1, -0.7)
			wings[1].CFrame = cf * CFrame.new(-1.2, 0.6, 0) * CFrame.Angles(0, 0, fl) * CFrame.new(-0.9, 0, 0)
			wings[2].CFrame = cf * CFrame.new(1.2, 0.6, 0) * CFrame.Angles(0, 0, -fl) * CFrame.new(0.9, 0, 0)
			eyes[1].CFrame = cf * CFrame.new(-0.45, 0.45, -1.25)
			eyes[2].CFrame = cf * CFrame.new(0.45, 0.45, -1.25)
			tail.CFrame = cf * CFrame.new(math.sin(t * 12) * 0.15, 0.3, 1.5)
			return true
		end, L)
		S.say(body, "OINK! IO VOLO!", cP, 0.6)
		local P = S.ground(G.pos(e))
		local from = st.pos
		S.anim(0.6, function(a)
			st.pos = from:Lerp(P + UP * 9, a) + UP * (3 * 4 * a * (1 - a))
		end)
		-- il giro della morte sopra il nemico
		G.after(0.6, function()
			if not body.Parent then
				return
			end
			S.say(body, "GUARDA CHE BRAVO!", cP, 0.5)
			local c0 = P + UP * 9
			local f0 = st.face
			S.anim(0.55, function(a)
				local ang = a * math.pi * 2
				st.pos = c0 + f0 * math.sin(ang) * 2.5 + UP * (1 - math.cos(ang)) * 2.5
				st.pitch = ang
			end, function()
				st.pitch = 0
			end)
		end, "maialino giro")
		local T
		G.after(1.2, function()
			if not (u.alive and w.item == item and body.Parent) then
				return
			end
			st.flap = 5
			S.say(body, "UFF... ALUCCE STANCHE...", cS, 0.6)
			T = S.ground(e.alive and G.pos(e) or P)
			S.warn(T, 3.5, 0.7, c)
			local p0 = st.pos
			S.anim(0.6, function(a)
				st.pos = p0:Lerp(T + UP * 8, a) + UP * math.sin(a * 20) * 0.3
				st.roll = math.sin(a * 12) * 0.4
			end)
		end, "maialino stanco")
		G.after(1.9, function()
			if not (u.alive and w.item == item and body.Parent and T) then
				return
			end
			local p0 = st.pos
			S.anim(0.15, function(a)
				st.pos = p0:Lerp(T + UP * 3.5, a * a)
			end, function()
				S.show("label", T + UP * 6, { tx = "PLOF!", c = cP, size = 1.2 })
				S.fx("poof", { c = cP, pos = T + UP * 2, r = 3 })
				S.show("glyphs", T + UP * 5, { tx = "?", c = c, n = 6, mode = "spin" })
				local _, got = S.hit(u, T, 3.5, 7 * k, { knock = 10, up = 10, fx = item.fx, bag = w })
				for i = 1, #got do
					S.status(got[i].u, "confuse", 1.3, 1, u)
				end
				-- rimbalza e se ne va svolazzando storto
				st.flap = 22
				local q = st.pos
				local away = q + G.flatDir(G.pos(u), T) * 8 + UP * 10
				S.anim(0.9, function(a)
					st.pos = q:Lerp(away, a) + UP * (5 * 4 * a * (1 - a))
					st.roll = a * 6
				end)
				S.say(T + UP * 9, "BOING! OINK!", cS, 0.5)
				G.after(0.7, function()
					for _, p in ipairs({ body, snout, ears[1], ears[2], wings[1], wings[2], eyes[1], eyes[2], tail }) do
						S.fade(p, 0.3)
					end
				end, "maialino via")
			end)
		end, "maialino plof")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 6 ~= 1 then
				return
			end
			piggy(ps, item, w)
		end,
	}
end
