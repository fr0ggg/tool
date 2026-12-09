-- OCCHIOLINO (stella I, sparo): le stelline normali partono come sempre. Al primo colpo e poi ogni quarto,
-- sopra il nemico si apre un occhione gigante con le ciglia lunghe, e la pupilla lo guarda. Prima un
-- occhiolino lento: "CIAO!", la palpebra si chiude e una pioggia di scintille lo incanta. Poi sbatte le
-- ciglia due volte di fila, fortissimo: "FLAP FLAP!", e il colpo di vento lo fa volare via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local SKIN = Color3.fromRGB(245, 205, 180)
	local BLACK = Color3.fromRGB(25, 20, 30)
	local PINK = Color3.fromRGB(255, 130, 190)

	local function eye(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 55)
		if not e or (item.occhioFino or 0) > G.now() then
			return
		end
		item.occhioFino = G.now() + 2.6
		local k = S.mul(item)
		local iris = item.colors[2] or Color3.fromRGB(90, 180, 255)
		local c = G.fxColor(item.fx, PINK)
		local P = S.ground(G.pos(e))
		local f = G.flatDir(P, G.pos(u))
		if f.Magnitude < 0.5 then
			f = -S.dir(u, ps.aim)
		end
		local face = S.face(P + UP * 10, f)
		local ball = S.part({ shape = "Ball", size = Vector3.new(5, 5, 5), color = WHITE, life = 2.4 })
		local irisP = S.part({ shape = "Ball", size = Vector3.new(2.4, 2.4, 2.4), color = iris, life = 2.4 })
		local pupil = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = BLACK, life = 2.4 })
		local lid = S.part({ size = Vector3.new(5.4, 0.4, 0.6), color = SKIN, life = 2.4 })
		local lashes = {}
		for i = 1, 3 do
			lashes[i] = S.part({ size = Vector3.new(0.25, 1.4, 0.2), color = BLACK, life = 2.4 })
		end
		local st = { h = 0.4, sc = 0.1, flut = 0 }
		S.loop(function(dt, t)
			if not ball.Parent then
				return false
			end
			local s = st.sc
			local cf = face * CFrame.new(0, math.sin(t * 3) * 0.3, 0)
			ball.Size = Vector3.new(5, 5, 5) * s
			ball.CFrame = cf
			irisP.CFrame = cf * CFrame.new(0, -0.8 * s, -1.6 * s)
			pupil.CFrame = cf * CFrame.new(0, -0.9 * s, -2.05 * s)
			local h = st.h * s
			lid.Size = Vector3.new(5.4 * s, math.max(0.2, h), 0.6)
			lid.CFrame = cf * CFrame.new(0, 2.7 * s - h / 2, -2.6 * s)
			for i = 1, 3 do
				local x = (i - 2) * 1.5 * s
				local tiltA = (i - 2) * 0.35 + math.sin(t * 40) * st.flut
				lashes[i].CFrame = cf * CFrame.new(x, 2.7 * s - h - 0.2, -2.9 * s) * CFrame.Angles(-0.6, 0, -tiltA) * CFrame.new(0, -0.6, 0)
			end
			return true
		end, 2.4)
		S.anim(0.3, function(a)
			st.sc = 0.1 + 0.9 * S.ease.back(a)
		end)
		S.warn(P, 4, 0.7, c)
		S.say(P + UP * 14, "PSST!", iris, 0.6)
		local function blink(tc, to)
			S.anim(tc, function(a)
				st.h = 0.4 + 5 * a
			end, function()
				S.anim(to, function(a)
					st.h = 5.4 - 5 * a
				end)
			end)
		end
		S.seq({
			{ 0.55, function()
				blink(0.15, 0.25)
			end },
			{ 0.7, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "CIAO!", c = PINK, size = 1 })
				S.show("sparkle", P + UP * 2, { c = PINK, c2 = WHITE, n = 14 })
				local _, list = S.hit(u, P, 4, 4 * k, { knock = 0, fx = item.fx, bag = w })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "charm", 1, 1, u)
				end
				S.warn(P, 5.5, 0.75, WHITE)
				st.flut = 0.25
			end },
			{ 1.45, function()
				blink(0.08, 0.1)
				S.seq({ { 0.2, function()
					blink(0.08, 0.1)
				end } })
				if not u.alive then
					return
				end
				st.flut = 0
				S.show("label", P + UP * 7, { tx = "FLAP FLAP!", c = iris, size = 1.2 })
				S.show("ring", P, { c = WHITE, r = 5.5 })
				S.hit(u, P, 5.5, 6 * k, { knock = 30, up = 16, fx = item.fx, bag = w })
			end },
			{ 1.9, function()
				local all = { ball, irisP, pupil, lid, lashes[1], lashes[2], lashes[3] }
				for i = 1, #all do
					S.fade(all[i], 0.4)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			eye(ps, item, w)
		end,
	}
end
