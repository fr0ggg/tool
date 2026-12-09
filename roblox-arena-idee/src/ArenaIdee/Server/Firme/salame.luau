-- SALAME (stella R, melee): i colpi normali restano. Al primo colpo e poi ogni quattro sopra il nemico
-- compare un salame gigante che si affetta da solo, "ZAC! ZAC! ZAC!": cinque fette tonde cadono in piedi
-- tutt'attorno a lui e si mettono a girare come trottole in cerchio, sempre piu' strette, "GIRA GIRA!"
-- (il cerchio e' l'avviso). Alla fine cascano tutte insieme di piatto sui suoi piedi: "PLAF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local N = 5

	local function slices(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 30)
		if not e then
			return
		end
		w.slT = G.now() + 3.2
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or Color3.fromRGB(150, 30, 50)
		local cW = item.colors[2] or Color3.fromRGB(245, 235, 225)
		local c = G.fxColor(item.fx, cR)
		local P = S.ground(G.pos(e))
		local L = 2.9
		local top = P + UP * 8
		local log = S.part({ shape = "Cylinder", size = Vector3.new(6, 2.2, 2.2), color = cR, life = 1.4, cf = CFrame.new(top) })
		local cap = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 2.3, 2.3), color = cW, life = 1.4, cf = CFrame.new(top + Vector3.new(3, 0, 0)) })
		S.say(top + UP * 2, "AFFETTO!", cW, 0.6)
		local sl = {}
		local st = { r = 5, ang = 0, tilt = 0, spin = 0, on = {} }
		for i = 1, N do
			sl[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 2.2, 2.2), color = cR, life = L, cf = CFrame.new(P - UP * 30) })
			st.on[i] = false
		end
		S.loop(function(dt, t)
			if not sl[1].Parent then
				return false
			end
			st.ang = st.ang + dt * (2 + (5 - st.r))
			st.spin = st.spin + dt * 14
			for i = 1, N do
				if st.on[i] then
					local a = st.ang + i * 2 * math.pi / N
					local rad = Vector3.new(math.cos(a), 0, math.sin(a))
					local tan = Vector3.new(-rad.Z, 0, rad.X)
					local pos = P + rad * st.r + UP * (1.1 - 0.9 * st.tilt)
					sl[i].CFrame = CFrame.lookAt(pos, pos + tan) * CFrame.Angles(0, 0, st.tilt * math.pi / 2) * CFrame.Angles(st.spin * (1 - st.tilt), 0, 0)
				end
			end
			return u.alive
		end, L)
		S.warn(P, 5.5, 1.1, c)
		-- ZAC ZAC: il salame si accorcia e le fette cadono in piedi
		for i = 1, N do
			G.after(0.08 + i * 0.1, function()
				if not sl[i].Parent then
					return
				end
				local len = 6 - i * 0.9
				if log.Parent then
					log.Size = Vector3.new(len, 2.2, 2.2)
					log.CFrame = CFrame.new(top - Vector3.new((6 - len) / 2, 0, 0))
					cap.CFrame = CFrame.new(top + Vector3.new(3 - (6 - len), 0, 0))
				end
				if i % 2 == 1 then
					S.show("label", top + UP * 3, { tx = "ZAC!", c = cW, size = 0.8 })
				end
				local a = st.ang + i * 2 * math.pi / N
				local to = P + Vector3.new(math.cos(a), 0, math.sin(a)) * 5 + UP * 1.1
				S.fly(sl[i], top, to, 0.3, 2, function()
					st.on[i] = true
				end)
			end, "salame zac")
		end
		S.seq({
			{ 0.75, function()
				S.fade(log, 0.3)
				S.fade(cap, 0.3)
				S.say(P + UP * 5, "GIRA GIRA!", cR, 0.7)
				S.anim(1.0, function(a)
					st.r = 5 - 3.2 * a
				end)
			end },
			{ 1.15, function()
				if u.alive then
					S.hit(u, P, 5, 4 * k, { slow = 1.2, fx = item.fx, bag = bag })
					S.warn(P, 3, 0.65, cW)
				end
			end },
			{ 1.8, function()
				if not u.alive then
					return
				end
				S.anim(0.15, function(a)
					st.tilt = a
				end)
				S.show("label", P + UP * 6, { tx = "PLAF!", c = cR, size = 1.3 })
				S.hit(u, P, 3, 8 * k, { stun = 0.7, up = 6, fx = item.fx, bag = bag })
			end },
			{ 2.4, function()
				for i = 1, N do
					S.fade(sl[i], 0.4)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.slT or 0) then
				return
			end
			slices(ps, item, w)
		end,
	}
end
