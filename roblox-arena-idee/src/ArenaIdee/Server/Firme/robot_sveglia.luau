-- ROBOT SVEGLIA (stella N, buff): "DRIIIN! TUTTI IN PIEDI!": la squadra si sveglia e perde sonno e
-- stordimenti, come sempre. Poi il robottino-sveglia guarda il nemico: "E TU? ANCORA A LETTO?". Davanti a
-- lui scendono due TENDE chiuse (il cerchio e' l'avviso), il robot tira il cordino e "SOLE IN FACCIA!":
-- le tende si spalancano e una colonna di sole lo abbaglia. Ma ha tirato troppo forte: il bastone delle
-- tende traballa e gli cade in testa, "BONK!". "BUONGIORNO!"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SUN = Color3.fromRGB(255, 230, 120)
	local CLOTH = Color3.fromRGB(90, 120, 200)

	local function wake(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or Color3.fromRGB(220, 50, 50)
		local cS = item.colors[2] or Color3.fromRGB(200, 205, 215)
		local c = G.fxColor(item.fx, SUN)
		local O = S.ground(G.pos(u))
		local e = S.enemy(u, 45)
		local P = e and S.ground(G.pos(e)) or nil
		local d = P and G.flatDir(O, P) or S.dir(u)
		if d.Magnitude < 0.1 then
			d = S.dir(u)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local R = O + side * 3 + d * 1
		local L = 3.6
		local face = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 2.6, 2.6), color = cR, life = L })
		local dial = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 2.1, 2.1), color = Color3.new(1, 1, 1), life = L })
		local bells, hands, feet = {}, {}, {}
		for i = 1, 2 do
			bells[i] = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = cS, mat = "Metal", life = L })
			hands[i] = S.part({ size = Vector3.new(0.12, (i == 1) and 0.9 or 0.6, 0.1), color = Color3.fromRGB(30, 30, 30), life = L })
			feet[i] = S.part({ size = Vector3.new(0.6, 0.3, 0.9), color = cS, mat = "Metal", life = L })
		end
		local st = { ring = 1, spin = 0, look = -d }
		S.loop(function(dt, t)
			if not (face.Parent and u.alive) then
				return false
			end
			st.spin = st.spin + dt * (1 + st.ring * 12)
			local f = S.face(R, st.look)
			local jig = math.sin(t * 60) * 0.08 * st.ring
			face.CFrame = f * CFrame.new(jig, 2.1, 0) * CFrame.Angles(0, math.pi / 2, 0)
			dial.CFrame = face.CFrame * CFrame.new(0.35, 0, 0)
			for i = 1, 2 do
				local s = (i == 1) and -1 or 1
				bells[i].CFrame = f * CFrame.new(s * 0.8 + jig * s, 3.5 + math.abs(jig) * 3, 0)
				hands[i].CFrame = f * CFrame.new(0, 2.1, -0.5) * CFrame.Angles(0, 0, st.spin * ((i == 1) and 1 or 0.1)) * CFrame.new(0, hands[i].Size.Y / 2, 0)
				feet[i].CFrame = f * CFrame.new(s * 0.6, 0.15 + math.max(0, math.sin(t * 20 + i * 3)) * 0.3 * st.ring, 0)
			end
			return true
		end, L)
		S.say(face, "DRIIIN! TUTTI IN PIEDI!", cR, 0.8)
		S.show("ring", O, { c = cR, n = 3, r = 10 })
		G.after(0.5, function()
			st.ring = 0.2
			if P then
				st.look = d
			end
		end, "sveglia guarda")
		local L2 = 3
		if not P then
			G.after(1.4, function()
				S.say(face, "BUONGIORNO!", cR, 0.6)
			end, "sveglia ciao")
			return
		end
		local rodCF = S.face(P + UP * 7.5 - d * 2.5, d)
		local rod = S.part({ shape = "Cylinder", size = Vector3.new(9, 0.4, 0.4), color = Color3.fromRGB(150, 100, 60), life = L2 + 0.3, cf = rodCF })
		local cl = item.colors[3] or CLOTH
		local curt = {}
		for i = 1, 2 do
			curt[i] = S.part({ size = Vector3.new(4.3, 7, 0.25), color = cl, mat = "Fabric", life = L2 + 0.3 })
		end
		local cs = { open = 0, rod = rodCF }
		S.loop(function()
			if not (curt[1].Parent and rod.Parent) then
				return false
			end
			for i = 1, 2 do
				local s = (i == 1) and -1 or 1
				curt[i].CFrame = cs.rod * CFrame.new(s * (2.15 + cs.open * 3.5), -3.6, 0) * CFrame.Angles(0, 0, s * cs.open * 0.15)
			end
			rod.CFrame = cs.rod
			return true
		end, L2 + 0.3)
		S.say(face, "E TU? ANCORA A LETTO?", cR, 0.8)
		S.warn(P, 4, 1.1, c)
		S.seq({
			{ 1.0, function()
				S.say(face, "TENDE... VIA!", cR, 0.5)
				S.anim(0.25, function(a)
					cs.open = S.ease.out(a)
				end)
			end },
			{ 1.15, function()
				if not u.alive then
					return
				end
				S.part({ shape = "Cylinder", size = Vector3.new(26, 5, 5), color = c, neon = true, transp = 0.45, life = 0.6, cf = CFrame.new(P + UP * 13) * CFrame.Angles(0, 0, math.pi / 2) })
				S.show("flash", P, { c = c, r = 12 })
				S.show("label", P + UP * 6, { tx = "SOLE IN FACCIA!", c = c, size = 1.1 })
				S.hit(u, P, 4, 7 * k, { knock = 4, stun = 1, fx = item.fx, bag = bag })
			end },
			{ 1.5, function()
				S.warn(P, 3, 0.7, cR)
				local base = cs.rod
				S.anim(0.6, function(a)
					cs.rod = base * CFrame.Angles(0, 0, math.sin(a * 25) * 0.12 * a)
				end)
			end },
			{ 2.2, function()
				local base = cs.rod
				S.anim(0.2, function(a)
					cs.rod = base - base.Position + base.Position:Lerp(P + UP * 2 - d * 0.5, a * a)
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 5, { tx = "BONK!", c = cR, size = 1.2 })
					S.hit(u, P, 3, 5 * k, { knock = 6, up = 8, fx = item.fx, bag = bag })
					S.fade(rod, 0.5)
					S.fade(curt[1], 0.5)
					S.fade(curt[2], 0.5)
				end)
			end },
			{ 2.7, function()
				S.say(face, "BUONGIORNO!", cR, 0.6)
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
				wake(ps, item)
			end, "robot sveglia")
		end,
	}
end
