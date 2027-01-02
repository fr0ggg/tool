-- PEZZO MANCANTE (stella N, buff): manca proprio quel pezzo... e tu sparisci, come sempre. In piu' accanto
-- al nemico atterra una SEDIA GIGANTE con tre gambe sole che traballa: "PEZZI: 42 / 43". Cerca, cerca...
-- "ECCOLO!": il pezzo che manca e' lui! La sedia si appoggia con l'angolo zoppo sulla sua testa (cerchio
-- d'avviso), "PERFETTO!", e lo usa come quarta gamba. Poi da sotto il sedile salta via una vite, "PING!",
-- "...E QUESTA DOVE VA?": la sedia si sbilancia e cade di lato travolgendolo, "SBONK!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BEIGE = Color3.fromRGB(225, 200, 150)
	local GREY = Color3.fromRGB(150, 150, 160)
	local AX = Vector3.new(1, 0, 1).Unit

	local function chair(ps, item)
		local u = ps.unit
		if not (u and u.alive) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or BEIGE
		local cG = item.colors[2] or GREY
		local c = G.fxColor(item.fx, cW)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local right = Vector3.new(-d.Z, 0, d.X)
		local SH = 6.4
		-- l'angolo zoppo (in locale x+, z-) sta proprio sopra il nemico
		local Cc = P - right * 2.2 - d * 2.2 + UP * SH
		local L = 3.6
		local seat = S.part({ size = Vector3.new(5, 0.6, 5), color = cW, mat = "Wood", life = L })
		local back = S.part({ size = Vector3.new(5, 5, 0.5), color = cW, mat = "Wood", life = L })
		local legs = {}
		local corners = { { -2.2, -2.2 }, { 2.2, 2.2 }, { -2.2, 2.2 } }
		for i = 1, 3 do
			legs[i] = S.part({ size = Vector3.new(0.6, SH, 0.6), color = cW:Lerp(cG, 0.3), mat = "Wood", life = L })
		end
		local st = { pos = Cc + UP * 12, tilt = 0, wob = 0 }
		S.loop(function(dt, t)
			if not seat.Parent then
				return false
			end
			local F = CFrame.lookAt(st.pos, st.pos + d) * CFrame.fromAxisAngle(AX, st.tilt + math.sin(t * 9) * st.wob)
			seat.CFrame = F
			back.CFrame = F * CFrame.new(0, 2.8, 2.25)
			for i = 1, 3 do
				legs[i].CFrame = F * CFrame.new(corners[i][1], -SH / 2, corners[i][2])
			end
			return true
		end, L)
		local p0 = st.pos
		S.anim(0.35, function(a)
			st.pos = p0:Lerp(Cc, a * a)
		end, function()
			st.wob = 0.12
			S.fx("thud", { pos = P - right * 2.2 - d * 2.2, r = 3 })
		end)
		S.show("label", Cc + UP * 6, { tx = "PEZZI: 42 / 43", c = cG, size = 0.7 })
		S.say(Cc + UP * 4, "MANCA UN PEZZO...", cW, 0.6)
		S.seq({
			{ 0.6, function()
				S.show("label", P + UP * 7, { tx = "ECCOLO!", c = cW, size = 1 })
				S.warn(P, 3, 0.8, c)
			end },
			{ 1.4, function()
				if not (u.alive and seat.Parent) then
					return
				end
				st.wob = 0
				S.anim(0.12, function(a)
					st.tilt = -0.5 * a
				end)
				S.show("label", P + UP * 5, { tx = "PERFETTO!", c = cW, size = 1.1 })
				S.hit(u, P, 3, 8 * k, { knock = 0, stun = 1.1, fx = item.fx, bag = bag })
			end },
			{ 1.9, function()
				if not seat.Parent then
					return
				end
				local sp = Cc - UP * 0.6
				local screw = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 0.4, 0.4), color = cG, mat = "Metal", life = 1.2, cf = CFrame.new(sp) })
				S.fly(screw, sp, S.ground(sp - right * 6) + UP * 0.3, 0.6, 4)
				S.show("label", sp, { tx = "PING!", c = cG, size = 0.8 })
				S.say(Cc + UP * 4, "...E QUESTA DOVE VA?", cW, 0.7)
				st.wob = 0.2
				S.warn(P, 3.8, 0.7, c)
			end },
			{ 2.6, function()
				if not (u.alive and seat.Parent) then
					return
				end
				st.wob = 0
				local a0 = st.pos
				S.anim(0.25, function(a)
					st.tilt = -0.5 - 1.1 * a
					st.pos = a0 - UP * 2.5 * a * a
				end)
				S.show("label", P + UP * 6, { tx = "SBONK!", c = cW, size = 1.3 })
				S.hit(u, P, 3.8, 7 * k, { knock = 20, up = 12, fx = item.fx, bag = bag })
				S.show("props", P + UP, { c = cW, n = 5, mode = "cyl" })
			end },
			{ 3.0, function()
				S.fade(seat, 0.4)
				S.fade(back, 0.4)
				for i = 1, 3 do
					S.fade(legs[i], 0.4)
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
			G.after(0.15, function()
				chair(ps, item)
			end, "pezzo mancante")
		end,
	}
end
