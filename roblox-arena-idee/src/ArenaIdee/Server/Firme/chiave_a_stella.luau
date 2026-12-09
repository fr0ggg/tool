-- CHIAVE A STELLA (stella Q, throw): i lanci a boomerang restano. Al primo lancio e poi ogni quarto la
-- chiave vola alta sopra il nemico e lo infila con il suo ANELLO come al tiro degli anelli: "CENTRO!".
-- Poi l'anello gli gira attorno ai fianchi come un cerchio da ginnastica, "VRRRR!", e lo fa girare la
-- testa (il cerchio a terra e' l'avviso), finche' "TLING!" schizza via verso l'alto e torna in mano a te.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(200, 205, 215)
	local DARK = Color3.fromRGB(60, 62, 70)
	local NSEG = 8
	local R = 2.6

	local function hoop(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not (e and u.root) then
			return
		end
		w.anelloT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or SILVER
		local cD = item.colors[2] or DARK
		local c = G.fxColor(item.fx, cS)
		local life = 2.9
		local segs = {}
		for i = 1, NSEG do
			segs[i] = S.part({ size = Vector3.new(0.45, 0.45, 2.15), color = cS, mat = "Metal", life = life })
		end
		local shaft = S.part({ size = Vector3.new(4, 0.35, 0.8), color = cS, mat = "Metal", life = life })
		local small = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 1.6, 1.6), color = cD, mat = "Metal", life = life })
		-- at = centro dell'anello, tilt = inclinazione, spin = rotazione, ride = chi ha infilato
		local st = { at = G.pos(u) + UP * 2, tilt = 1.2, spin = 0, wob = 0, ride = nil, rate = 9 }
		S.loop(function(dt, t)
			if not segs[1].Parent then
				return false
			end
			if st.ride and st.ride.alive then
				local tp = G.pos(st.ride)
				st.at = Vector3.new(tp.X, st.at.Y, tp.Z) + Vector3.new(math.cos(t * 14), 0, math.sin(t * 14)) * st.wob
			end
			st.spin = st.spin + dt * st.rate
			local cf = CFrame.new(st.at) * CFrame.Angles(0, st.spin, 0) * CFrame.Angles(st.tilt, 0, 0)
			for i = 1, NSEG do
				segs[i].CFrame = cf * CFrame.Angles(0, (i - 1) / NSEG * math.pi * 2, 0) * CFrame.new(R, 0, 0)
			end
			shaft.CFrame = cf * CFrame.new(R + 2.1, 0, 0)
			small.CFrame = cf * CFrame.new(R + 4.4, 0, 0) * CFrame.Angles(0, 0, math.pi / 2)
			return true
		end, life)
		local P = S.ground(G.pos(e))
		S.say(u.model, "TIRO ALL'ANELLO!", cS, 0.7)
		S.warn(P, 3, 0.6, c)
		local from = st.at
		S.anim(0.45, function(a)
			st.at = from:Lerp(P + UP * 7, a) + UP * 4 * math.sin(a * math.pi)
			st.tilt = 1.2 * (1 - a)
		end)
		S.seq({
			{ 0.6, function()
				if not (u.alive and segs[1].Parent) then
					return
				end
				local p0 = st.at
				S.anim(0.12, function(a)
					st.at = p0:Lerp(P + UP * 2.2, a)
				end)
				S.show("label", P + UP * 6, { tx = "CENTRO!", c = cS, size = 1.1 })
				local _, list = S.hit(u, P, 3, 3 * k, { knock = 0, stun = 0.4, fx = item.fx, bag = bag })
				if list and list[1] then
					st.ride = list[1].u
				end
				st.tilt = 0.25
				st.wob = 0.7
				st.rate = 16
			end },
			{ 0.8, function()
				S.say(P + UP * 5, "VRRRR!", cD, 0.8)
				local tg = (st.ride and st.ride.alive) and st.ride or e
				S.warn(S.ground(G.pos(tg)), 3, 0.6, c)
			end },
			{ 1.4, function()
				local tg = (st.ride and st.ride.alive) and st.ride or nil
				if not (u.alive and tg) then
					return
				end
				S.hitOne(u, tg, 2 * k, { knock = 0, fx = item.fx, bag = bag })
				S.status(tg, "confuse", 1.5, 1, u)
				S.show("sparkle", G.pos(tg) + UP * 3, { c = cS, c2 = cD, n = 8 })
				st.lock = S.ground(G.pos(tg))
				S.warn(st.lock, 3.5, 0.6, c)
			end },
			{ 2.0, function()
				if not (u.alive and segs[1].Parent) then
					return
				end
				local Q = st.lock or S.ground(st.at)
				S.show("label", Q + UP * 6, { tx = "TLING!", c = cS, size = 1.2 })
				if st.lock then
					S.hit(u, Q, 3.5, 6 * k, { knock = 10, up = 30, fx = item.fx, bag = bag })
				end
				st.ride = nil
				st.wob = 0
				local p0 = st.at
				S.anim(0.7, function(a)
					local back = G.pos(u) + UP * 2
					st.at = p0:Lerp(back, a) + UP * 9 * math.sin(a * math.pi)
					st.tilt = 1.2 * a
				end, function()
					S.say(u.model, "PRESA!", cS, 0.5)
					for i = 1, NSEG do
						S.remove(segs[i])
					end
					S.remove(shaft)
					S.remove(small)
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.anelloT or 0) then
				return
			end
			hoop(ps, item, w)
		end,
	}
end
