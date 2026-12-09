-- NASTRATRICE (stella Q, shoot): le strisce di nastro da pacchi partono come sempre. Al primo colpo e poi ogni
-- cinque accanto a te compare la NASTRATRICE gigante che tira una striscia lunghissima: "SCRRRR...". Ma il
-- nastro si attorciglia su se stesso: "SI E' ATTORCIGLIATO!", una palla appiccicosa che non si stacca.
-- "SCROLLA! SCROLLA!": la palla vola via e si spiaccica sul nemico (il cerchio e' l'avviso), che resta
-- attaccato al filo di nastro. "E ORA... STRAPPO!": "SCRRRAP!", la nastratrice tira e se lo porta vicino.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(205, 45, 40)
	local TAPE = Color3.fromRGB(200, 150, 80)
	local GREY = Color3.fromRGB(80, 80, 90)

	local function tangle(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not (e and u.root) then
			return
		end
		w.tapeT = G.now() + 3.6
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or RED
		local cT = item.colors[2] or TAPE
		local c = G.fxColor(item.fx, cT)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.6
		local body = S.part({ size = Vector3.new(1.4, 1.6, 3.2), color = cR, life = L })
		local grip = S.part({ size = Vector3.new(1, 2.6, 1), color = cR, life = L })
		local roll = S.part({ shape = "Cylinder", size = Vector3.new(1.1, 2.6, 2.6), color = cT, life = L })
		local blade = S.part({ size = Vector3.new(1.3, 0.2, 0.5), color = GREY, mat = "Metal", life = L })
		local strip = S.part({ size = Vector3.new(1, 0.1, 1), color = cT, transp = 0.15, life = L })
		local ball = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = cT, transp = 1, life = L })
		-- st.ball: dove sta la palla; st.mode: "flail" striscia che sbatte, "ball" palla, "tie" filo teso
		local st = { gun = G.pos(u) + d * 4 + side * 3 + UP * 3, shake = 0, mode = "flail", ball = nil, r = 0.4 }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local wob = Vector3.new(math.sin(t * 45), math.cos(t * 39), 0) * st.shake
			local Gc = S.face(st.gun + wob, d)
			body.CFrame = Gc
			grip.CFrame = Gc * CFrame.new(0, -1.8, 0.8)
			roll.CFrame = Gc * CFrame.new(0, 1.3, 0.3) * CFrame.Angles(t * -8, 0, 0)
			roll.CFrame = roll.CFrame * CFrame.Angles(0, 0, 0)
			roll.CFrame = Gc * CFrame.new(0, 1.3, 0.3) * CFrame.Angles(0, 0, 0) * CFrame.new(0, 0, 0)
			roll.CFrame = CFrame.new(roll.Position) * Gc.Rotation * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(t * 6, 0, 0)
			blade.CFrame = Gc * CFrame.new(0, -0.6, -1.7)
			local mouth = (Gc * CFrame.new(0, -0.6, -1.9)).Position
			local tip
			if st.mode == "flail" then
				tip = mouth + d * 5 + UP * (math.sin(t * 14) * 2.5) + side * (math.cos(t * 11) * 2)
			else
				tip = st.ball or mouth
			end
			local len = (tip - mouth).Magnitude
			if len > 0.2 and st.mode ~= "none" then
				strip.Transparency = 0.15
				strip.Size = Vector3.new(0.9, 0.1, len)
				strip.CFrame = CFrame.lookAt((mouth + tip) / 2, tip)
			else
				strip.Transparency = 1
			end
			if st.ball then
				ball.Size = Vector3.new(st.r, st.r, st.r)
				ball.CFrame = CFrame.new(st.ball) * CFrame.Angles(t * 3, t * 2, 0)
			end
			return u.alive
		end, L)
		S.fx("spawn", { c = cR, pos = st.gun, r = 2 })
		S.say(body, "SCRRRR...", cT, 0.6)
		S.seq({
			{ 0.55, function()
				st.mode = "ball"
				ball.Transparency = 0
				local mouth = (S.face(st.gun, d) * CFrame.new(0, -0.6, -1.9)).Position
				st.ball = mouth + d * 3
				S.anim(0.3, function(a)
					st.r = 0.4 + 2.4 * S.ease.back(a)
				end)
				S.say(body, "SI E' ATTORCIGLIATO!", cR, 0.7)
				S.warn(P, 3.2, 1.05, c)
			end },
			{ 0.95, function()
				st.shake = 0.6
				S.show("label", st.gun + UP * 3, { tx = "SCROLLA! SCROLLA!", c = cR, size = 0.8 })
			end },
			{ 1.45, function()
				st.shake = 0
				local from = st.ball
				local to = P + UP * 1.5
				S.anim(0.4, function(a)
					st.ball = from:Lerp(to, a) + UP * (5 * 4 * a * (1 - a))
				end)
			end },
			{ 1.85, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "STAC!", c = c, size = 1.1 })
				S.fx("pop", { c = cT, pos = P + UP, r = 2.5 })
				local n, list = S.hit(u, P, 3.2, 5 * k, { knock = 0, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "glue", 1.2)
				end
				st.mode = "tie"
			end },
			{ 2.1, function()
				S.say(body, "E ORA... STRAPPO!", cR, 0.6)
				S.warn(P, 3.5, 0.65, c)
				st.shake = 0.25
			end },
			{ 2.75, function()
				if not u.alive then
					return
				end
				st.shake = 0
				S.show("label", P + UP * 7, { tx = "SCRRRAP!", c = cT, size = 1.3 })
				S.hit(u, P + d * 2, 4, 7 * k, { knock = 20, up = 4, fx = item.fx, bag = bag })
				local from = st.ball
				local to = st.gun - d * 1
				S.anim(0.3, function(a)
					st.ball = from:Lerp(to, a)
					st.r = 2.8 * (1 - a) + 0.3
				end)
			end },
			{ 3.1, function()
				st.mode = "none"
				for _, p in ipairs({ body, grip, roll, blade, strip, ball }) do
					S.fade(p, 0.4)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 or G.now() < (w.tapeT or 0) then
				return
			end
			tangle(ps, item, w)
		end,
	}
end
