-- SALAME (stella R, melee): i colpi normali restano. Al primo colpo e poi ogni quattro, a meta' strada tra
-- te e il nemico, compare un salame gigante che si affetta da solo, "ZAC! ZAC! ZAC!": cinque fette tonde
-- cadono in piedi in fila sulla striscia accesa (l'avviso). Poi partono una dopo l'altra come ruote,
-- "ROTOLA!", e gli passano sopra in fila indiana; l'ultima e' la piu' veloce: "E L'ULTIMA!".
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
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local L = 3
		local S0 = P - d * 9
		local E0 = P + d * 5
		local top = S0 + UP * 8
		local axis = CFrame.lookAt(top, top + d) * CFrame.Angles(0, math.pi / 2, 0)
		local log = S.part({ shape = "Cylinder", size = Vector3.new(6, 2.2, 2.2), color = cR, life = 1.4, cf = axis })
		local cap = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 2.3, 2.3), color = cW, life = 1.4, cf = axis * CFrame.new(3, 0, 0) })
		S.say(top + UP * 2, "AFFETTO!", cW, 0.6)
		local sl = {}
		local st = { pos = {}, spin = {} }
		for i = 1, N do
			sl[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 2.2, 2.2), color = cR, life = L, cf = CFrame.new(P - UP * 30) })
			st.spin[i] = 0
		end
		S.loop(function(dt, t)
			if not sl[1].Parent then
				return false
			end
			for i = 1, N do
				local p = st.pos[i]
				if p then
					sl[i].CFrame = CFrame.lookAt(p, p + d) * CFrame.Angles(-st.spin[i], 0, 0)
				end
			end
			return u.alive
		end, L)
		-- la striscia: da dove partono le fette fino a oltre il nemico
		G.after(0.35, function()
			S.part({ size = Vector3.new(2.6, 0.1, 14), cf = CFrame.lookAt((S0 + E0) / 2 + UP * 0.12, (S0 + E0) / 2 + UP * 0.12 + d), color = c, neon = true, transp = 0.55, life = 2 })
			S.warn(P, 2.6, 0.65, c)
		end, "salame striscia")
		-- ZAC ZAC: il salame si accorcia e le fette cadono in piedi in fila
		for i = 1, N do
			G.after(0.08 + i * 0.1, function()
				if not sl[i].Parent then
					return
				end
				local len = 6 - i * 0.9
				if log.Parent then
					log.Size = Vector3.new(len, 2.2, 2.2)
					log.CFrame = axis * CFrame.new(-(6 - len) / 2, 0, 0)
					cap.CFrame = axis * CFrame.new(3 - (6 - len), 0, 0)
				end
				if i % 2 == 1 then
					S.show("label", top + UP * 3, { tx = "ZAC!", c = cW, size = 0.8 })
				end
				local to = S0 - d * (i - 1) * 0.9 + UP * 1.1
				S.fly(sl[i], top, to, 0.3, 2, function()
					st.pos[i] = to
				end)
			end, "salame zac")
		end
		G.after(0.75, function()
			S.fade(log, 0.3)
			S.fade(cap, 0.3)
		end, "salame via")
		-- le ruote partono una dopo l'altra
		for i = 1, N do
			G.after(0.95 + (i - 1) * 0.22, function()
				if not (u.alive and sl[i].Parent) then
					return
				end
				if i == 1 then
					S.show("label", S0 + UP * 5, { tx = "ROTOLA!", c = cR, size = 1.1 })
				elseif i == N then
					S.say(S0 + UP * 4, "E L'ULTIMA!", cW, 0.6)
				end
				local from = st.pos[i] or (S0 + UP * 1.1)
				local to = E0 + UP * 1.1
				local seen = {}
				local last = from
				local dmg = (i == N) and 5 * k or 3 * k
				S.anim((i == N) and 0.4 or 0.55, function(a)
					local p = from:Lerp(to, a)
					st.pos[i] = p
					st.spin[i] = a * 12
					S.sweep(u, last, p, 2.2, dmg, { knock = (i == N) and 14 or 4, up = (i == N) and 8 or 0, fx = item.fx, bag = bag }, seen)
					last = p
				end, function()
					S.fade(sl[i], 0.3)
				end)
			end, "salame ruota")
		end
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
