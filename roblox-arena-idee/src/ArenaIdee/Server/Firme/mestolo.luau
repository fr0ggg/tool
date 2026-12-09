-- MESTOLO (stella J, shoot): la zuppa calda a parabola che rallenta resta. Al primo tiro e poi ogni
-- quattro, sotto il nemico si allarga una pozza di minestra (il cerchio d'avviso) e ci si pianta dentro
-- un mestolo gigante che comincia a mescolare: "GIRA... GIRA...", due giri tutt'attorno al nemico in un
-- mulinello di brodo. Poi si alza, "ASSAGGIO!", e pesca proprio da sotto i suoi piedi: chi c'e' sopra
-- vola in aria con lo schizzo. Una goccia ti arriva sulla lingua: "MANCA IL SALE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(200, 205, 210)
	local SOUP = Color3.fromRGB(225, 110, 45)

	local function mescola(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local steel = item.colors[1] or STEEL
		local soup = item.colors[2] or SOUP
		local c = G.fxColor(item.fx, soup)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local R = 4.5
		local L = 3.2
		local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.14, 0.5, 0.5), color = soup, mat = "Glass", transp = 0.15, life = L })
		local handle = S.part({ shape = "Cylinder", size = Vector3.new(8, 0.5, 0.5), color = steel, mat = "Metal", life = L })
		local cup = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.6, 2.6), color = steel, mat = "Metal", life = L })
		local st = { r = 0.3, ang = 0, rad = 2.8, y = 10, tilt = 0.25 }
		local function cupPos()
			return P + Vector3.new(math.cos(st.ang), 0, math.sin(st.ang)) * st.rad + UP * (st.y + 1)
		end
		S.loop(function(dt, t)
			if not (pool.Parent and u.alive) then
				return false
			end
			pool.Size = Vector3.new(0.14, st.r * 2, st.r * 2)
			pool.CFrame = CFrame.new(P + UP * 0.07) * CFrame.Angles(0, 0, math.pi / 2)
			local cp = cupPos()
			local out = Vector3.new(math.cos(st.ang), 0, math.sin(st.ang))
			local top = cp + UP * 8 + out * 8 * st.tilt
			cup.CFrame = CFrame.new(cp)
			handle.CFrame = CFrame.lookAt((cp + top) / 2, top) * CFrame.Angles(0, math.pi / 2, 0)
			return t < L
		end, L)
		S.anim(0.4, function(a)
			st.r = 0.3 + (R - 0.3) * S.ease.out(a)
		end)
		S.warn(P, R, 1.2, c)
		S.say(u.model, "A TAVOLA!", steel, 0.7)
		S.anim(0.3, function(a)
			st.y = 10 * (1 - a)
		end)
		local seens = { {}, {} }
		local prev
		S.seq({
			{ 0.4, function()
				S.show("label", P + UP * 6, { tx = "GIRA... GIRA...", c = soup, size = 0.9 })
				S.fx("vortex", { c = c, pos = P, r = R, time = 1.2 })
				local a0 = st.ang
				S.anim(1.2, function(a)
					st.ang = a0 + a * math.pi * 4
					local cp = cupPos()
					if prev and u.alive and a > 0.15 then
						local lap = (a < 0.55) and 1 or 2
						S.sweep(u, prev, cp, 2.4, 3 * k, { knock = 4, slow = 1.5, fx = item.fx, bag = w }, seens[lap])
					end
					prev = cp
				end)
			end },
			{ 1.6, function()
				if not u.alive then
					return
				end
				S.say(P + UP * 9, "ASSAGGIO!", c, 0.8)
				S.warn(P, 3, 0.65, c)
				local r0, y0 = st.rad, st.y
				S.anim(0.4, function(a)
					st.rad = r0 * (1 - a)
					st.y = y0 + 3 * S.ease.out(a)
					st.tilt = 0.25 * (1 - a)
				end)
			end },
			{ 2.25, function()
				if not u.alive then
					return
				end
				S.anim(0.12, function(a)
					st.y = 3 - 4 * a
				end, function()
					S.anim(0.25, function(a)
						st.y = -1 + 7 * S.ease.out(a)
					end)
				end)
				S.fx("geyser", { c = soup, pos = P, r = 3 })
				S.show("label", P + UP * 7, { tx = "SPLASH!", c = soup, size = 1.2 })
				S.hit(u, P, 3, 8 * k, { knock = 8, up = 26, slow = 1.5, fx = item.fx, bag = w })
			end },
			{ 2.6, function()
				if not (u.alive and u.root) then
					return
				end
				local drop = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = soup, life = 0.8 })
				S.fly(drop, cupPos(), G.pos(u) + UP * 2, 0.4, 3, function()
					S.remove(drop)
					if u.alive then
						S.say(u.model, "MANCA IL SALE!", steel, 0.8)
					end
				end)
				S.fade(pool, 0.5)
				S.fade(cup, 0.5)
				S.fade(handle, 0.5)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() - (w.zuppaT or -10) < 3.2 then
				return
			end
			w.zuppaT = G.now()
			mescola(ps, item, w)
		end,
	}
end
