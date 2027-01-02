-- INSETTO PATTINATORE (stella N, buff): corri e salti veloce come sempre. In piu' sotto il nemico si apre
-- uno STAGNO tondo e un gerride gigante ci pattina sopra a cerchio: ogni zampata fa "PLIC!" e allarga
-- un'onda (il cerchio blu e' l'avviso). Poi prende la rincorsa: "TRIPLO SALTO!", fa tre giri in aria e
-- atterra al centro, "SPLASH!": l'onda lancia via chi c'e' sopra e la giuria alza i voti "10! 10! 10!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local POND = Color3.fromRGB(70, 150, 215)
	local BODY = Color3.fromRGB(70, 62, 55)
	local VERT = CFrame.Angles(0, 0, math.pi / 2)
	-- anca e piede di ogni zampa (x di lato, z avanti/indietro; il davanti e' -z)
	local HIP = { { 0.35, -0.8 }, { 0.4, 0 }, { 0.35, 0.8 } }
	local FOOT = { { 1.5, -2.1 }, { 2.7, 0.2 }, { 2.3, 2.5 } }

	local function stick(p, a, b)
		local d = (b - a).Magnitude
		if d > 0.05 then
			p.Size = Vector3.new(0.14, 0.14, d)
			p.CFrame = CFrame.lookAt((a + b) / 2, b)
		end
	end

	local function skate(ps, item)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 55)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or BODY
		local c = G.fxColor(item.fx, item.colors[2] or POND)
		local P = S.ground(G.pos(e))
		local R = 6
		local L = 3
		local pond = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1, 1), color = c, mat = "Glass", transp = 0.35, life = L, cf = CFrame.new(P + UP * 0.08) * VERT })
		local body = S.part({ shape = "Cylinder", size = Vector3.new(3, 0.7, 0.7), color = cB, life = L })
		local head = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = cB, life = L })
		local legs, dimples = {}, {}
		for i = 1, 6 do
			legs[i] = S.part({ size = Vector3.new(0.14, 0.14, 1), color = cB, life = L })
			dimples[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 1, 1), color = Color3.new(1, 1, 1), transp = 0.5, life = L })
		end
		local st = { ang = 0, rad = 4, y = 1.2, spin = 0 }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local o = Vector3.new(math.cos(st.ang), 0, math.sin(st.ang))
			local fwd = Vector3.new(-o.Z, 0, o.X)
			local cf = CFrame.lookAt(P + o * st.rad + UP * st.y, P + o * st.rad + UP * st.y + fwd) * CFrame.Angles(0, st.spin, 0)
			body.CFrame = cf * CFrame.Angles(0, math.pi / 2, 0)
			head.CFrame = cf * CFrame.new(0, 0.1, -1.8)
			for i = 1, 6 do
				local j = math.floor((i + 1) / 2)
				local s = (i % 2 == 0) and 1 or -1
				local row = (j == 2) and math.sin(t * 14) * 0.7 * s or 0
				local foot = cf * Vector3.new(FOOT[j][1] * s, -1.1, FOOT[j][2] + row)
				stick(legs[i], cf * Vector3.new(HIP[j][1] * s, 0, HIP[j][2]), foot)
				dimples[i].CFrame = CFrame.new(Vector3.new(foot.X, P.Y + 0.12, foot.Z)) * VERT
				dimples[i].Transparency = (st.y > 1.6) and 1 or 0.5
			end
			return true
		end, L)
		S.anim(0.3, function(a)
			local d = 2 * R * S.ease.back(a) + 0.2
			pond.Size = Vector3.new(0.2, d, d)
		end)
		S.warn(P, R, 0.9, c)
		S.say(u.model, "SI PATTINA!", c, 0.7)
		S.anim(1.2, function(a)
			st.ang = a * math.pi * 2.4
		end)
		for i = 1, 3 do
			G.after(0.25 + i * 0.25, function()
				if body.Parent then
					local foot = dimples[(i * 2) % 6 + 1].Position
					S.show("ring", foot, { c = c, r = 2.5, n = 1 })
					S.show("label", foot + UP * 2, { tx = "PLIC!", c = Color3.new(1, 1, 1), size = 0.6 })
				end
			end, "gerride plic")
		end
		G.after(0.9, function()
			if u.alive then
				S.show("ring", P, { c = c, r = R, n = 2 })
				S.hit(u, P, R, 2 * k, { knock = 6, slow = 1, fx = item.fx, bag = bag })
			end
		end, "gerride onda")
		G.after(1.2, function()
			if not (u.alive and body.Parent) then
				return
			end
			S.say(P + UP * 9, "TRIPLO SALTO!", cB, 0.8)
			S.warn(P, R, 0.8, c)
			local a0, r0 = st.ang, st.rad
			S.anim(0.8, function(a)
				st.ang = a0 + a * 1.5
				st.rad = r0 * (1 - a)
				st.y = 1.2 + 9 * 4 * a * (1 - a)
				st.spin = a * math.pi * 6
			end, function()
				st.y = 1.2
				if not u.alive then
					return
				end
				S.fx("geyser", { c = c, pos = P, r = 3 })
				S.show("label", P + UP * 6, { tx = "SPLASH!", c = c, size = 1.3 })
				S.show("ring", P, { c = c, r = R + 2, n = 3 })
				S.hit(u, P, R, 8 * k, { knock = 24, up = 18, fx = item.fx, bag = bag })
				G.after(0.3, function()
					S.show("label", P + UP * 10, { tx = "10! 10! 10!", c = Color3.fromRGB(255, 230, 90), size = 1 })
					S.show("confetti", P + UP * 4, { c = c, c2 = cB, n = 12 })
				end, "gerride voti")
			end)
		end, "gerride salto")
		G.after(2.6, function()
			S.fade(pond, 0.3)
			S.fade(body, 0.3)
			S.fade(head, 0.3)
			for i = 1, 6 do
				S.fade(legs[i], 0.3)
				S.fade(dimples[i], 0.3)
			end
		end, "gerride fine")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				skate(ps, item)
			end, "insetto_pattinatore")
		end,
	}
end
