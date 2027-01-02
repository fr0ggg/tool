-- SPAZZOLA PER CAPELLI (stella S, melee): le spazzolate che lasciano i capelli dritti restano. Al primo colpo e
-- poi ogni quattro la spazzola ti salta giu' di mano, le spuntano due occhietti e un nasino a bottone: "SONO UN
-- RICCIO!". Si appallottola in una palla di setole morbide e parte a rimbalzi verso il nemico, "TOING!"
-- "TOING!" (ogni atterraggio ha il suo cerchio), e all'ultimo fa il salto piu' alto di tutti: "BOING!", che
-- lo sbalza via. Poi torna rotolando da te, si srotola e ridiventa spazzola: "TUTTO IN ORDINE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(240, 130, 180)
	local DARK = Color3.fromRGB(40, 35, 45)

	local function hedgehog(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cP = item.colors[1] or PINK
		local cB = item.colors[2] or DARK
		local c = G.fxColor(item.fx, cP)
		local L = 3.3
		local d0 = S.dir(u)
		local O = S.ground(G.pos(u) + d0 * 2.5)
		local ball = S.part({ shape = "Ball", size = Vector3.new(2.2, 2.2, 2.2), color = cP, life = L })
		local tufts = {}
		for i = 1, 6 do
			tufts[i] = S.part({ shape = "Wedge", size = Vector3.new(0.5, 0.9, 0.6), color = cB, mat = "Fabric", life = L })
		end
		local eyes = {}
		for i = 1, 2 do
			eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = Color3.new(0, 0, 0), life = L })
		end
		local nose = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = cB, life = L })
		local handle = S.part({ size = Vector3.new(0.5, 0.35, 2.4), color = cP, life = L })
		-- pos = centro della palla, face = verso, roll = rotolamento, curl = 0 spazzola aperta .. 1 palla, hand = manico fuori
		local st = { pos = O + UP * 1.1, face = d0, roll = 0, curl = 0, hand = 1 }
		S.loop(function(dt, t)
			if not ball.Parent then
				return false
			end
			local cf = S.face(st.pos, st.face)
			local spin = cf * CFrame.Angles(-st.roll, 0, 0)
			ball.CFrame = spin
			ball.Size = Vector3.new(2.2, 2.2 - (1 - st.curl) * 1.4, 2.2)
			for i = 1, 6 do
				local an = (i - 1) * math.pi / 3
				local open = CFrame.new(math.cos(an) * 0.6, 0.55, math.sin(an) * 0.6)
				local shut = CFrame.Angles(an, 0, 0) * CFrame.new(0, 1.15, 0)
				tufts[i].CFrame = spin * open:Lerp(shut, st.curl)
			end
			local look = 1 - st.curl
			for i = 1, 2 do
				eyes[i].Transparency = st.curl
				eyes[i].CFrame = cf * CFrame.new((i == 1) and 0.35 or -0.35, 0.35 * look, -1.05)
			end
			nose.Transparency = st.curl
			nose.CFrame = cf * CFrame.new(0, 0.1, -1.2)
			handle.Transparency = 1 - st.hand
			handle.CFrame = cf * CFrame.new(0, -0.1, 1.1 + 1.2 * st.hand)
			return true
		end, L)
		S.say(ball, "SONO UN RICCIO!", cP, 0.7)
		S.anim(0.35, function(a)
			st.hand = 1 - a
			st.curl = S.ease.out(a)
		end)
		local last = st.pos
		local function bounce(t0, i, big)
			local P
			G.after(t0, function()
				if not (u.alive and e.alive) then
					return
				end
				P = S.ground(G.pos(e))
				S.warn(P, big and 4.5 or 3, 0.55, c)
				local from = last
				local to = P + UP * 1.1
				local fd = G.flatDir(from, to)
				if fd.Magnitude > 0.1 then
					st.face = fd
				end
				local r0 = st.roll
				S.anim(0.55, function(a)
					st.pos = from:Lerp(to, a) + UP * ((big and 9 or 5) * 4 * a * (1 - a))
					st.roll = r0 + a * math.pi * 2
				end)
				last = to
			end, "riccio salta")
			G.after(t0 + 0.55, function()
				if not (u.alive and P) then
					return
				end
				S.fx("thud", { pos = P, r = 2 })
				if big then
					S.show("label", P + UP * 7, { tx = "BOING!", c = c, size = 1.4 })
					S.show("ring", P + UP, { c = cP, r = 5 })
					S.show("props", P + UP, { c = cB, c2 = cP, n = 10, mode = "wedge" })
					S.hit(u, P, 4.5, 6 * k, { knock = 30, up = 20, stun = 0.5, fx = item.fx, bag = bag })
				else
					S.show("label", P + UP * (4 + i), { tx = "TOING!", c = cP, size = 0.7 + i * 0.1 })
					S.hit(u, P, 3, 3 * k, { knock = 10, up = 8, fx = item.fx, bag = bag })
				end
			end, "riccio atterra")
		end
		bounce(0.4, 1, false)
		bounce(0.95, 2, false)
		bounce(1.5, 3, true)
		G.after(2.15, function()
			local from = last
			S.anim(0.55, function(a)
				if not u.alive then
					return
				end
				local to = S.ground(G.pos(u) + S.dir(u) * 2.5) + UP * 1.1
				local fd = G.flatDir(from, to)
				if fd.Magnitude > 0.1 then
					st.face = fd
				end
				st.pos = from:Lerp(to, a)
				st.roll = st.roll + 0.35
			end, function()
				S.anim(0.25, function(a)
					st.curl = 1 - a
					st.hand = a
				end, function()
					if ball.Parent then
						S.say(ball, "TUTTO IN ORDINE!", cP, 0.6)
					end
				end)
			end)
		end, "riccio torna")
		G.after(3.05, function()
			S.fade(ball, 0.2)
			S.fade(nose, 0.2)
			S.fade(handle, 0.2)
			for i = 1, 6 do
				S.fade(tufts[i], 0.2)
			end
			for i = 1, 2 do
				S.fade(eyes[i], 0.2)
			end
		end, "riccio fine")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			G.after(0.1, function()
				hedgehog(ps, item)
			end, "spazzola_capelli")
		end,
	}
end
