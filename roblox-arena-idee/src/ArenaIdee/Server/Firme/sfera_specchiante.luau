-- SFERA SPECCHIANTE (stella N, shield): lo scudo lucido che rimanda i colpi resta. In piu' accanto a te
-- compare la palla di vetro della nonna sulla sua colonnina: per un attimo si BEVE i colpi nemici che le
-- passano vicino ("GLUP!") e se li tiene dentro come lucine. Poi traballa... "LA PALLA DELLA NONNA!" e
-- rotola giu' dritta verso il nemico (il cerchio e' dove arriva): "DONK!", e tutte le lucine che aveva
-- bevuto gli scoppiano addosso. Infine rimbalza indietro sulla colonnina, sana e salva: "NEMMENO UN GRAFFIO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STONE = Color3.fromRGB(235, 230, 220)
	local SPARK = Color3.fromRGB(255, 240, 150)

	local function roll(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or Color3.fromRGB(200, 210, 225)
		local cB2 = item.colors[2] or Color3.fromRGB(80, 120, 220)
		local c = G.fxColor(item.fx, cB2)
		local O = S.ground(G.pos(u))
		local d = G.flatDir(O, S.ground(G.pos(e)))
		local A = O + Vector3.new(-d.Z, 0, d.X) * 3.5 + d * 1.5
		local R = 1.4
		local L = 3.6
		local col = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 1, 1), color = STONE, mat = "Marble", life = L, cf = CFrame.new(A + UP * 1.3) * CFrame.Angles(0, 0, math.pi / 2) })
		local cup = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 1.8, 1.8), color = STONE, mat = "Marble", life = L, cf = CFrame.new(A + UP * 2.7) * CFrame.Angles(0, 0, math.pi / 2) })
		local ball = S.part({ shape = "Ball", size = Vector3.new(R * 2, R * 2, R * 2), color = cB, mat = "Glass", life = L })
		pcall(function()
			ball.Reflectance = 0.6
		end)
		local lights = {}
		for i = 1, 3 do
			lights[i] = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = SPARK, neon = true, transp = 1, life = L })
		end
		local top = A + UP * (2.9 + R)
		-- pos = centro della palla, rot = quanto ha rotolato, n = colpi bevuti
		local st = { pos = top, rot = 0, n = 0, wob = 0, look = d }
		S.loop(function(dt, t)
			if not ball.Parent then
				return false
			end
			ball.CFrame = CFrame.lookAt(st.pos, st.pos + st.look) * CFrame.Angles(-st.rot, 0, st.wob * math.sin(t * 25))
			for i = 1, 3 do
				local a = t * 5 + i * 2.1
				lights[i].CFrame = CFrame.new(st.pos + Vector3.new(math.cos(a), math.sin(a * 0.7) * 0.5, math.sin(a)) * 0.7)
			end
			if t < 0.8 then
				local list = S.projectiles(u, st.pos, 14)
				for j = 1, #list do
					S.absorb(list[j])
					st.n = st.n + 1
					if st.n <= 3 then
						lights[st.n].Transparency = 0
					end
					S.show("label", st.pos + UP * 3, { tx = "GLUP!", c = cB2, size = 0.7 })
				end
			end
			return u.alive
		end, L)
		S.show("sparkle", top, { c = cB, n = 12, r = 2 })
		S.say(ball, "BRILLO!", cB2, 0.6)
		G.after(0.7, function()
			if not u.alive then
				return
			end
			local P = S.ground(e.alive and G.pos(e) or (A + d * 14))
			local dd = G.flatDir(A, P)
			st.look = dd
			S.warn(P, 3.6, 1.0, c)
			S.say(A + UP * 6, "LA PALLA DELLA NONNA!", STONE, 0.8)
			S.anim(0.3, function(a)
				st.wob = 0.25 * a
			end)
			G.after(0.3, function()
				st.wob = 0
				local from = st.pos
				local land = A + dd * 2 + UP * R
				local to = P - dd * 0.5 + UP * R
				S.anim(0.2, function(a)
					st.pos = from:Lerp(land, a) + UP * (1.2 * 4 * a * (1 - a))
				end, function()
					S.fx("thud", { pos = A + dd * 2, r = 2 })
					S.anim(0.45, function(a)
						st.pos = land:Lerp(to, a)
						st.rot = (land - to).Magnitude * a / R
					end)
				end)
			end, "sfera rotola")
			G.after(0.95, function()
				if not u.alive then
					return
				end
				local extra = math.min(st.n, 3)
				for i = 1, 3 do
					lights[i].Transparency = 1
				end
				S.show("label", P + UP * 5, { tx = "DONK!", c = cB2, size = 1.3 })
				S.show("sparkle", P + UP * 2, { c = SPARK, n = 10 + extra * 6, r = 3 })
				S.flash(P + UP * 2, cB, 6)
				S.hit(u, P, 3.8, (8 + extra * 3) * k, { knock = 30, up = 8, stun = 0.4, fx = item.fx, bag = bag })
				local back = st.pos
				S.anim(0.55, function(a)
					st.pos = back:Lerp(top, a) + UP * (5 * 4 * a * (1 - a))
					st.rot = st.rot - 0.2
				end, function()
					st.rot = 0
					S.say(ball, "NEMMENO UN GRAFFIO!", cB2, 0.8)
				end)
			end, "sfera colpo")
		end, "sfera traballa")
		G.after(2.7, function()
			for _, p in ipairs({ col, cup, ball }) do
				S.fade(p, 0.5)
			end
		end, "sfera via")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.25, function()
				roll(ps, item)
			end, "sfera specchiante")
		end,
	}
end
