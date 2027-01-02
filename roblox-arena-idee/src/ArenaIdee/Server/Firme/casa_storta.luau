-- CASA STORTA (stella M, force): la gravita' matta che fa rotolare i nemici al centro resta. In piu'
-- sotto il nemico spunta il pavimento a scacchi della casa storta, che si inclina "CRIIIC...", e dal
-- lato alto scivolano giu' una sedia e un pallone che lo travolgono. Accanto, la casetta tutta storta
-- pende sempre di piu' (il cerchio e' l'avviso) finche' "PATAPUM!" gli si sdraia sopra. Poi si rialza
-- con una molla, traballando: "QUASI DRITTA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CHECK = Color3.fromRGB(245, 240, 230)

	local function house(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cV = item.colors[1] or Color3.fromRGB(150, 80, 200)
		local cY = item.colors[2] or Color3.fromRGB(250, 210, 60)
		local c = G.fxColor(item.fx, cV)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.6
		-- pavimento a scacchi che si inclina (ruota attorno all'asse d)
		local floor = S.part({ size = Vector3.new(9, 0.3, 9), color = CHECK, life = L })
		local tiles = {}
		for i = 1, 2 do
			tiles[i] = S.part({ size = Vector3.new(4.5, 0.32, 4.5), color = cV, life = L })
		end
		local TILE = { { -1, -1 }, { 1, 1 } }
		local st = { tilt = 0, lean = 0.12, t = 0 }
		local H = P + side * 6
		local E = P + side * 3.5
		local okH, home = pcall(S.prop, "house", "cottage", { cV, cY, cV }, 6)
		if not okH or not home then
			home = S.part({ size = Vector3.new(5, 6, 5), color = cV })
		end
		S.remove(home, L)
		S.loop(function(dt)
			if not floor.Parent then
				return false
			end
			st.t = st.t + dt
			local base = CFrame.new(P + UP * 0.2) * CFrame.fromAxisAngle(d, st.tilt) * S.face(Vector3.new(), d)
			floor.CFrame = base
			for i = 1, 2 do
				tiles[i].CFrame = base * CFrame.new(TILE[i][1] * 2.25, 0, TILE[i][2] * 2.25)
			end
			if home.Parent then
				local wob = math.sin(st.t * 9) * 0.03
				local cf = CFrame.new(E) * CFrame.fromAxisAngle(d, -(st.lean + wob)) * S.face(H - E, d)
				if home:IsA("Model") then
					S.place(home, cf)
				else
					home.CFrame = cf * CFrame.new(0, 3, 0)
				end
			end
			return true
		end, L)
		S.fx("build", { c = cV, pos = H, r = 4 })
		S.say(P + UP * 6, "CRIIIC...", cY, 0.8)
		S.warn(P, 4.5, 0.7, c)
		S.anim(0.6, function(a)
			st.tilt = -0.3 * S.ease.inOut(a)
		end)
		-- sedia e pallone scivolano dal lato alto attraverso il nemico
		G.after(0.7, function()
			if not u.alive then
				return
			end
			local okC, chair = pcall(S.prop, "chair", "chair", { cY, cV, cY }, 3)
			if not okC or not chair then
				chair = S.part({ size = Vector3.new(2, 3, 2), color = cY })
			end
			S.remove(chair, 1)
			local ball = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), color = cY, life = 1 })
			local a0, b0 = P + side * 5 + d * 1.5, P - side * 8 + d * 1.5
			local a1, b1 = P + side * 5 - d * 1.5, P - side * 8 - d * 1.5
			local seen, last = {}, a0
			S.anim(0.5, function(a)
				local q = a * a
				local p1 = a0 + (b0 - a0) * q
				local p2 = a1 + (b1 - a1) * q
				S.place(chair, CFrame.lookAt(p1 + UP * 0.6, p1 + UP * 0.6 - side) * CFrame.Angles(0, 0, a * 3))
				ball.CFrame = CFrame.new(p2 + UP * 1.2)
				if u.alive then
					S.sweep(u, last, (p1 + p2) / 2, 3, 5 * k, { knock = 16, fx = item.fx, bag = w }, seen)
				end
				last = (p1 + p2) / 2
			end, function()
				S.fx("poof", { c = cY, pos = b0, r = 2 })
			end)
			S.say(P + UP * 5, "SCIVOLAAA!", cY, 0.6)
		end, "casa storta sedia")
		-- la casa si sdraia sopra il nemico (avviso 0,8 s)
		G.after(1.4, function()
			if not u.alive then
				return
			end
			S.warn(P + side * 0.5, 4.5, 0.8, Color3.fromRGB(255, 80, 80))
			S.anim(0.4, function(a)
				st.tilt = -0.3 * (1 - a)
			end)
			S.anim(0.8, function(a)
				st.lean = 0.12 + 0.25 * a + (a > 0.75 and (a - 0.75) * 5.6 or 0)
			end, function()
				st.lean = math.pi / 2
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "PATAPUM!", c = cV, size = 1.3 })
				S.fx("thud", { pos = P, r = 5 })
				S.shake(P, 1.2)
				local _, list = S.hit(u, P + side * 0.5, 4.5, 10 * k, { knock = 12, fx = item.fx, bag = w })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "confuse", 1.2)
				end
				G.after(0.4, function()
					S.anim(0.5, function(a)
						st.lean = math.pi / 2 * (1 - S.ease.elastic(a)) + 0.12 * a
					end)
					if home.Parent then
						S.say(home, "QUASI DRITTA!", cY, 0.8)
					end
				end, "casa storta molla")
			end)
		end, "casa storta crollo")
		G.after(3.1, function()
			S.fade(floor, 0.4)
			S.fade(tiles[1], 0.4)
			S.fade(tiles[2], 0.4)
			if home.Parent then
				S.fade(home, 0.4)
			end
		end, "casa storta via")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or G.now() - (w.stortaT or -10) < 4 then
				return
			end
			w.stortaT = G.now()
			house(ps, item, w)
		end,
	}
end
