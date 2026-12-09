-- BOMBOLA D'OSSIGENO (stella L, buff): l'aria fresca ti fa recuperare vita come sempre. In piu' la bombola
-- ti salta giu' dalla schiena e la valvola si allenta: "PSSSHT!". Il tubo impazzisce e frusta tutto
-- attorno mentre la bombola gira come una trottola; per terra si accende la corsia fino al nemico. Poi
-- parte come un palloncino sgonfiato: "FIUUUU!", BONK sul nemico, rimbalza in aria e ricade floscia: "PFFF...".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(240, 245, 250)
	local SKY = Color3.fromRGB(120, 200, 255)
	local HOSE = Color3.fromRGB(40, 40, 45)
	local N = 6

	local function tank(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cA = G.fxColor(item.fx, item.colors[2] or SKY)
		local e = S.enemy(u, 60)
		local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 16))
		local O0 = S.ground(G.pos(u))
		local d = G.flatDir(O0, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local O = O0 + side * 3
		local ok, m = pcall(S.model, item, { height = 2.4 })
		local body = ok and m or S.part({ shape = "Cylinder", size = Vector3.new(2.4, 1.3, 1.3), color = WHITE })
		S.remove(body, 3.4)
		local hose = {}
		for i = 1, N do
			hose[i] = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = (i == N) and cA or HOSE, neon = i == N, life = 3.4 })
		end
		-- st.mode: "sit" (in piedi), "spin" (trottola col tubo che frusta), "fly" (sdraiata in volo)
		local st = { pos = G.pos(u) + UP * 2, ang = 0, mode = "sit", tilt = 0 }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			if st.mode == "spin" then
				st.ang = st.ang + dt * 14
			end
			local base = CFrame.new(st.pos) * CFrame.Angles(0, st.ang, 0) * CFrame.Angles(st.tilt, 0, 0)
			S.place(body, base)
			local top = (base * CFrame.new(0, 1.3, 0)).Position
			for i = 1, N do
				local f = i / N
				local p
				if st.mode == "spin" then
					local r = f * 5.5
					p = top + Vector3.new(math.cos(st.ang * 1.3 + f), 0, math.sin(st.ang * 1.3 + f)) * r + UP * (math.sin(t * 25 + i) * 0.6 - f * 0.8)
				elseif st.mode == "fly" then
					p = st.pos - st.look * (1.3 + f * 2.5) + UP * math.sin(t * 30 + i) * 0.4 * f
				else
					p = top + UP * (f * 0.6) + side * (math.sin(t * 6 + i) * 0.3 * f)
				end
				if hose[i].Parent then
					hose[i].CFrame = CFrame.new(p)
				end
			end
			return true
		end, 3.4)
		S.say(body, "PSST?", WHITE, 0.5)
		local from = st.pos
		S.anim(0.4, function(a)
			st.pos = from:Lerp(O + UP * 1.2, a) + UP * (12 * a * (1 - a))
		end)
		S.seq({
			{ 0.45, function()
				if not u.alive then
					return
				end
				st.mode = "spin"
				S.say(body, "PSSSHT! VALVOLA ALLENTATA!", cA, 0.9)
				S.show("smoke", O + UP, { c = WHITE, n = 6, r = 2 })
				local len = (P - O).Magnitude
				local mid = (O + P) / 2
				S.part({ size = Vector3.new(2.4, 0.1, len), cf = CFrame.lookAt(mid + UP * 0.08, P + UP * 0.08), color = cA, neon = true, transp = 0.5, life = 1.2 })
				S.warn(P, 3.6, 1.15, cA)
			end },
			{ 1.6, function()
				if not u.alive then
					return
				end
				st.mode = "fly"
				st.look = G.flatDir(O, P)
				if st.look.Magnitude < 0.1 then
					st.look = d
				end
				st.ang = math.atan2(-st.look.X, -st.look.Z)
				st.tilt = -math.pi / 2
				S.say(body, "FIUUUU!", cA, 0.5)
				local seen = {}
				local a0 = O + UP * 1.2
				local prev = a0
				S.anim(0.3, function(a)
					st.pos = a0:Lerp(P + UP * 2, a)
					S.sweep(u, prev, st.pos, 1.6, 2 * k, { knock = 6, fx = item.fx, bag = bag }, seen)
					prev = st.pos
				end)
			end },
			{ 1.95, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "BONK!", c = cA, size = 1.4 })
				S.fx("blast", { c = WHITE, pos = P + UP, r = 3.6 })
				S.hit(u, P, 3.6, 9 * k, { knock = 22, up = 8, fx = item.fx, bag = bag })
				st.mode = "spin"
				st.tilt = 0.6
				local p0 = st.pos
				S.anim(0.9, function(a)
					st.pos = p0:Lerp(P - st.look * 3, a) + UP * (14 * a * (1 - a))
				end)
			end },
			{ 2.9, function()
				st.mode = "sit"
				st.tilt = 1.4
				S.say(body, "PFFF...", WHITE, 0.6)
				if u.alive then
					S.show("sparkle", u.model, { c = cA, n = 8 })
				end
				S.fade(body, 0.4)
				for i = 1, N do
					S.fade(hose[i], 0.4)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.1, function()
				tank(ps, item)
			end, "bombola ossigeno")
		end,
	}
end
