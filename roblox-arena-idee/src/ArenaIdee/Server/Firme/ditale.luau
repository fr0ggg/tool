-- DITALE (stella L, melee): i colpetti col dito corazzato restano. Al primo colpo e poi ogni cinque sopra
-- il nemico scende un DITONE gigante col ditale d'argento, che tamburella impaziente per terra tutto
-- attorno a lui: "TIC! TIC! TIC!" (ogni colpetto ha il suo cerchietto prima). Poi si alza in alto,
-- "E ADESSO...", e lo preme giu' come un bottone: "TOC!", con un'onda che lo stordisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SKIN = Color3.fromRGB(240, 195, 160)
	local DIMPLE = Color3.fromRGB(120, 120, 130)

	local function drum(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 35)
		if not e then
			return
		end
		local k = S.mul(item)
		local cT = item.colors[1] or Color3.fromRGB(200, 200, 210)
		local cS = item.colors[2] or SKIN
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 210, 90))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local T = 3.9
		local finger = S.part({ shape = "Cylinder", size = Vector3.new(6, 2.6, 2.6), color = cS, life = T })
		local nail = S.part({ size = Vector3.new(1.6, 2.2, 0.4), color = cS:Lerp(Color3.new(1, 1, 1), 0.4), life = T })
		local thimble = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 2.9, 2.9), color = cT, mat = "Metal", life = T })
		local cap = S.part({ shape = "Ball", size = Vector3.new(2.9, 2.9, 2.9), color = cT, mat = "Metal", life = T })
		local dimples = {}
		for i = 1, 6 do
			dimples[i] = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = DIMPLE, mat = "Metal", life = T })
		end
		local st = { pos = P + UP * 22, tilt = 0 }
		S.loop(function(dt, t)
			if not finger.Parent then
				return false
			end
			local base = S.face(st.pos, d) * CFrame.Angles(st.tilt, 0, 0)
			cap.CFrame = base * CFrame.new(0, 1.45, 0)
			thimble.CFrame = base * CFrame.new(0, 2.7, 0) * CFrame.Angles(0, 0, math.pi / 2)
			finger.CFrame = base * CFrame.new(0, 6.5, 0) * CFrame.Angles(0, 0, math.pi / 2)
			nail.CFrame = base * CFrame.new(0, 5.4, 1.35)
			for i = 1, 6 do
				local a = i * math.pi / 3
				dimples[i].CFrame = base * CFrame.new(math.cos(a) * 1.45, 2.4 + (i % 2) * 0.6, math.sin(a) * 1.45)
			end
			return t < T - 0.05
		end, T)
		S.anim(0.4, function(a)
			st.pos = P + UP * (22 - 14 * S.ease.out(a))
		end)
		S.say(P + UP * 14, "TIC TIC...", c, 0.6)
		local side = Vector3.new(-d.Z, 0, d.X)
		local spots = { P + side * 2.4, P - d * 2.4, P - side * 2.4 }
		for i = 1, 3 do
			local Q = spots[i]
			local t0 = 0.3 + (i - 1) * 0.65
			G.after(t0, function()
				S.warn(Q, 3, 0.55, c)
				local hi = st.pos
				S.anim(0.35, function(a)
					st.pos = hi:Lerp(Q + UP * 3, a)
					st.tilt = 0.25 * a
				end)
			end, "ditale mira")
			G.after(t0 + 0.55, function()
				if not u.alive then
					return
				end
				S.anim(0.08, function(a)
					st.pos = (Q + UP * 3):Lerp(Q, a)
				end)
				S.show("label", Q + UP * 4, { tx = "TIC!", c = cT, size = 0.7 })
				S.fx("thud", { pos = Q, r = 2 })
				S.hit(u, Q, 3, 3 * k, { knock = 5, slow = 0.8, fx = item.fx, bag = w })
			end, "ditale tic")
		end
		S.seq({
			{ 2.25, function()
				S.say(P + UP * 18, "E ADESSO...", cS, 0.8)
				S.warn(P, 4.5, 0.85, c)
				local lo = st.pos
				S.anim(0.6, function(a)
					st.pos = lo:Lerp(P + UP * 14, S.ease.out(a))
					st.tilt = 0.25 * (1 - a)
				end)
			end },
			{ 2.95, function()
				S.anim(0.15, function(a)
					st.pos = (P + UP * 14):Lerp(P + UP * 0.4, a * a)
				end)
			end },
			{ 3.1, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "TOC!", c = cT, size = 1.4 })
				S.show("ring", P + UP * 0.5, { c = c, r = 6 })
				S.shake(P, 1)
				S.hit(u, P, 4.5, 9 * k, { knock = 18, stun = 0.6, fx = item.fx, bag = w })
			end },
			{ 3.35, function()
				for _, p in ipairs({ finger, nail, thimble, cap }) do
					if p.Parent then
						S.fade(p, 0.4)
					end
				end
				for i = 1, 6 do
					S.remove(dimples[i])
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 then
				return
			end
			drum(ps, item, w)
		end,
	}
end
