-- BOA DI PIUME (stella Q, melee): le sventolate che fanno il solletico restano. Al primo colpo e poi ogni
-- quattro le piume del boa volano via e ai due lati del nemico si aprono due VENTAGLI DI PIUME giganti, da
-- gran finale di varieta': "E ORA... IL GRAN FINALE!". Ondeggiano a tempo e gli fanno il solletico, "IH IH
-- IH!" (il cerchio e' l'avviso), poi si chiudono di colpo l'uno sull'altro: "FLAP!". Lui esce sparato in
-- alto e attorno scende piano piano una pioggia di piume.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FUCHSIA = Color3.fromRGB(240, 60, 170)
	local ROSE = Color3.fromRGB(255, 170, 215)
	local GOLD = Color3.fromRGB(240, 200, 90)
	local NP = 5
	local LEN = 5.5

	local function finale(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.boaT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or FUCHSIA
		local c2 = item.colors[2] or ROSE
		local c = G.fxColor(item.fx, c1)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 2.6
		local fans = {}
		for f = 1, 2 do
			local sx = (f == 1) and 1 or -1
			local plumes = {}
			for i = 1, NP do
				plumes[i] = S.part({ size = Vector3.new(1.5, 0.25, LEN), color = (i % 2 == 0) and c2 or c1, mat = "Fabric", life = L })
			end
			local handle = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = GOLD, mat = "Metal", life = L })
			fans[f] = { piv = P + side * sx * 4.2 + UP * 0.6, inward = -side * sx, plumes = plumes, handle = handle }
		end
		local st = { grow = 0, tilt = 0, wig = 0 }
		S.loop(function(dt, t)
			if not fans[1].handle.Parent then
				return false
			end
			for f = 1, 2 do
				local fa = fans[f]
				local tau = st.tilt + math.sin(t * 9 + f * 3) * 0.18 * st.wig
				local U = UP * math.cos(tau) + fa.inward * math.sin(tau)
				local len = LEN * st.grow
				fa.handle.CFrame = CFrame.new(fa.piv)
				for i = 1, NP do
					local phi = (i - (NP + 1) / 2) * 0.42
					local v = U * math.cos(phi) + d * math.sin(phi)
					local p = fa.plumes[i]
					p.Size = Vector3.new(1.5, 0.25, math.max(0.1, len))
					p.CFrame = CFrame.lookAt(fa.piv + v * len / 2, fa.piv + v * len, side)
				end
			end
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.grow = S.ease.back(a)
		end)
		S.say(P + UP * 9, "E ORA... IL GRAN FINALE!", c1, 0.8)
		S.warn(P, 3.6, 1.2, c)
		S.seq({
			{ 0.3, function()
				st.wig = 1
			end },
			{ 0.75, function()
				S.show("label", P + UP * 6, { tx = "IH IH IH!", c = c2, size = 0.8 })
				if u.alive then
					S.hit(u, P, 3.6, 2 * k, { knock = 0, fx = item.fx, bag = bag })
				end
			end },
			{ 1.05, function()
				st.wig = 0
				S.anim(0.15, function(a)
					st.tilt = 1.45 * a * a
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 7, { tx = "FLAP!", c = c1, size = 1.3 })
					local n, list = S.hit(u, P, 3.6, 9 * k, { knock = 6, up = 18, fx = item.fx, bag = bag })
					for i = 1, n do
						S.status(list[i].u, "confuse", 1.2)
					end
				end)
			end },
			{ 1.4, function()
				for i = 1, 6 do
					local ang = i * 1.05
					local from = P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 2 + UP * 9
					local to = S.ground(P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 5) + UP * 0.3
					local fe = S.part({ size = Vector3.new(0.5, 0.1, 1.4), color = (i % 2 == 0) and c2 or c1, mat = "Fabric", life = 1.4 })
					S.fly(fe, from, to, 1.1, -1, nil, 1)
					S.fade(fe, 1.2)
				end
				S.anim(0.3, function(a)
					st.tilt = 1.45 * (1 - a)
				end)
			end },
			{ 2.2, function()
				for f = 1, 2 do
					S.fade(fans[f].handle, 0.3)
					for i = 1, NP do
						S.fade(fans[f].plumes[i], 0.3)
					end
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.boaT or 0) then
				return
			end
			G.after(0.1, function()
				finale(ps, item, w)
			end, "boa_di_piume")
		end,
	}
end
