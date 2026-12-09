-- ELASTICITA' (stella K, melee): il braccio di gomma colpisce lontano come sempre. Al primo colpo e poi
-- ogni tre, il braccio si allunga verso il CIELO ("SI ALLUNGAAA!") e fa un grande arco fin sopra il
-- nemico; li' il pugno si gonfia come un pallone ("GONFIA!") mentre a terra si accende il cerchio. Poi
-- piomba giu' e RIMBALZA tre volte sulla sua testa, "BOING! BOING! boing!", sempre piu' piano, e alla
-- fine il braccio torna a posto con uno "SDENG!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local N = 9

	local function spring(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local c1 = item.colors[1] or Color3.fromRGB(220, 50, 50)
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(60, 110, 230))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local right = Vector3.new(-d.Z, 0, d.X)
		local L = 3.2
		local fist = S.model(item, { height = 2.4 })
		S.remove(fist, L)
		local segs = {}
		for i = 1, N do
			segs[i] = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = c1, life = L })
		end
		local function hand()
			return G.pos(u) + UP * 1.5 + right * 1.2
		end
		local st = { f = hand(), scale = 1 }
		S.loop(function()
			if not (fist and fist.Parent and u.alive) then
				return false
			end
			local H = hand()
			local F = st.f
			local C = (H + F) / 2 + UP * (6 + (F - H).Magnitude * 0.25)
			for i = 1, N do
				local a = i / (N + 1)
				local p = H * (1 - a) * (1 - a) + C * 2 * a * (1 - a) + F * a * a
				segs[i].CFrame = CFrame.new(p)
			end
			S.place(fist, CFrame.lookAt(F, F - UP + d * 0.01) * CFrame.Angles(-math.pi / 2, 0, 0))
			return true
		end, L)
		S.say(u.model, "SI ALLUNGAAA!", c1, 0.7)
		local top = P + UP * 10
		local from = st.f
		S.anim(0.5, function(a)
			st.f = from:Lerp(top, S.ease.out(a))
		end)
		S.warn(P, 4, 1.15, c)
		local bounces = { { 1.15, 7, "BOING!", 1.2 }, { 1.65, 4, "BOING!", 1 }, { 2.1, 3, "boing", 0.8 } }
		S.seq({
			{ 0.5, function()
				if fist.Parent then
					S.say(fist, "GONFIA!", c, 0.6)
					S.grow(fist, 1, 1.8, 0.4)
				end
			end },
			{ 1.15, function()
				if u.alive then
					S.warn(P, 3.5, 1.05, c)
				end
			end },
		})
		for i = 1, #bounces do
			local b = bounces[i]
			S.seq({ { b[1] - 0.15, function()
				if not (u.alive and fist.Parent) then
					return
				end
				local hi = st.f
				S.anim(0.15, function(a)
					st.f = hi:Lerp(P + UP * 2.2, a * a)
				end, function()
					if not (u.alive and fist.Parent) then
						return
					end
					S.show("label", P + UP * (4 + b[4] * 2), { tx = b[3], c = c, size = b[4] })
					S.fx("pulse", { c = c, pos = P, r = 3.5 })
					S.hit(u, P, 3.5, b[2] * k, { knock = 6, stun = 0.35, fx = item.fx, bag = w })
					local low = st.f
					local h = 7 - i * 2
					S.anim(0.3, function(a)
						st.f = low + UP * (h * S.ease.out(a))
					end)
				end)
			end } })
		end
		S.seq({ { 2.6, function()
			if not (fist and fist.Parent) then
				return
			end
			S.say(fist, "SDENG!", c1, 0.5)
			local f0 = st.f
			S.anim(0.3, function(a)
				st.f = f0:Lerp(hand(), S.ease.inOut(a))
			end, function()
				S.remove(fist)
				for i = 1, N do
					S.remove(segs[i])
				end
			end)
		end } })
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			spring(ps, item, w)
		end,
	}
end
