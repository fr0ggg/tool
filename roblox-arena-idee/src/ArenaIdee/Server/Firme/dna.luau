-- DNA (stella G, melee): i due schiocchi a spirale normali restano. Al primo colpo e poi ogni tre,
-- "MUTAZIONE!": attorno al nemico si avvolge una doppia elica gigante, palline colorate e pioli bianchi
-- che salgono girando (il cerchio avvisa). L'elica si stringe e lo strizza, poi sfarfalla e scoppia:
-- il nemico esce MUTATO per un attimo, a caso rimpicciolito, confuso o lento come una lumaca.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RUNG = Color3.fromRGB(240, 240, 250)
	local MUTS = {
		{ "shrink", "MINI!" },
		{ "confuse", "CONFUSO!" },
		{ "slow", "LUMACA!" },
	}

	local function mutate(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local v = S.enemy(u, 40)
		if not v then
			return
		end
		local k = S.mul(item)
		local c1 = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(60, 110, 255))
		local c2 = item.colors[2] or Color3.fromRGB(235, 50, 60)
		local P = S.ground(G.pos(v))
		local N = 6
		local A, B, R = {}, {}, {}
		for i = 1, N do
			A[i] = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = c1, neon = true, life = 2.4 })
			B[i] = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = c2, neon = true, life = 2.4 })
			R[i] = S.part({ size = Vector3.new(0.2, 0.2, 1), color = item.colors[3] or RUNG, life = 2.4 })
		end
		local st = { r = 3.6, spin = 0, grow = 0 }
		S.say(u.model, "MUTAZIONE!", c1, 0.9)
		S.warn(P, 4, 1.0, c1)
		S.loop(function(dt, t)
			if not (u.alive and A[1].Parent) or t > 1.68 then
				return false
			end
			st.spin = st.spin + dt * (3 + t * 5)
			st.grow = math.min(1, t / 0.7)
			for i = 1, N do
				local h = (i - 1) * 0.9 * st.grow
				local ang = st.spin + i * 0.9
				local off = Vector3.new(math.cos(ang), 0, math.sin(ang)) * st.r
				local pa, pb = P + UP * (0.6 + h) + off, P + UP * (0.6 + h) - off
				A[i].CFrame = CFrame.new(pa)
				B[i].CFrame = CFrame.new(pb)
				R[i].Size = Vector3.new(0.2, 0.2, math.max(0.2, (pb - pa).Magnitude))
				R[i].CFrame = CFrame.lookAt((pa + pb) / 2, pb)
			end
			return true
		end, 2)
		S.seq({
			-- l'elica si stringe: lo strizza
			{ 1.0, function()
				if not u.alive then
					return
				end
				S.anim(0.3, function(a)
					st.r = 3.6 - 2.2 * S.ease.out(a)
				end)
				S.show("label", P + UP * 6, { tx = "STRIZZ!", c = c2, size = 1 })
				S.hit(u, P, 4, 5 * k, { knock = 0, stun = 0.6, fx = item.fx, bag = w })
				S.warn(P, 4.5, 0.7, c2)
			end },
			-- scoppia: mutato!
			{ 1.7, function()
				if not u.alive then
					return
				end
				S.show("glitch", P, { c = c1, r = 4.5 })
				S.fx("nova", { c = c2, pos = P, r = 4.5 })
				for i = 1, N do
					local out = G.flatDir(P, A[i].Position)
					S.fly(A[i], A[i].Position, A[i].Position + out * 6, 0.4, 2)
					S.fly(B[i], B[i].Position, B[i].Position - out * 6, 0.4, 2)
					S.fade(A[i], 0.5)
					S.fade(B[i], 0.5)
					S.remove(R[i])
				end
				local _, list = S.hit(u, P, 4.5, 6 * k, { knock = 30, up = 25, fx = item.fx, bag = w })
				for i = 1, #(list or {}) do
					local m = MUTS[math.random(1, #MUTS)]
					S.status(list[i].u, m[1], 2, 0.5, u)
					S.show("label", list[i].u, { tx = m[2], c = c1, size = 0.9 })
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			mutate(ps, item, w)
		end,
	}
end
