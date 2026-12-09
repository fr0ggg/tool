-- ROSMARINO (stella S, buff): il rametto che ti da' forza resta. In piu' accanto al nemico spunta un
-- ALBERELLO di rosmarino a punta, tutto aghetti, con le palline lilla: "ADDOBBIAMO!". Il festone lilla gli
-- gira attorno a spirale e lo lega come un regalo (il cerchio e' l'avviso): "IMPACCHETTATO!". Poi l'alberello
-- si mette a girare e si riavvolge il festone di colpo: "TIRA!", e lui si srotola come una trottola e
-- vola via tutto confuso, mentre la stellina in punta fa "DING!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(45, 95, 60)
	local LILAC = Color3.fromRGB(190, 150, 230)
	local WOOD = Color3.fromRGB(110, 75, 45)
	local STAR = Color3.fromRGB(255, 225, 110)
	local NB = 10
	local vert = CFrame.Angles(0, 0, math.pi / 2)

	-- punto i del festone a spirale attorno a un centro
	local function spiral(c, rad, i, ang)
		local a = ang + i * 1.15
		return c + Vector3.new(math.cos(a) * rad, 0.8 + i * 0.42, math.sin(a) * rad)
	end

	local function go(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or GREEN
		local cL = item.colors[2] or LILAC
		local c = G.fxColor(item.fx, cL)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local T = S.ground(P + Vector3.new(-d.Z, 0, d.X) * 5)
		local L = 3.6
		local trunk = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 0.8, 0.8), color = WOOD, mat = "Wood", life = L })
		local tiers, beads, balls = {}, {}, {}
		for i = 1, 4 do
			tiers[i] = S.part({ shape = "Cylinder", size = Vector3.new(1.3, 5.2 - i, 5.2 - i), color = cG, mat = "Grass", life = L })
			balls[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = cL, life = L })
		end
		local star = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = STAR, neon = true, life = L })
		for i = 1, NB do
			beads[i] = S.part({ size = Vector3.new(0.7, 0.35, 0.7), color = (i % 2 == 0) and cL or STAR, life = L })
		end
		-- y = quanto e' spuntato, w = 0 festone sull'albero / 1 attorno al nemico, spin = giro dell'albero
		local st = { y = 0, w = 0, spin = 0, ang = 0 }
		S.loop(function(dt, t)
			if not trunk.Parent then
				return false
			end
			st.ang = st.ang + dt * (2 + st.spin * 14)
			local base = T - UP * (6 * (1 - st.y))
			trunk.CFrame = CFrame.new(base + UP * 0.7) * vert
			for i = 1, 4 do
				local cf = CFrame.new(base + UP * (0.9 + i * 1.15)) * CFrame.Angles(0, st.ang * 0.5 * st.spin, 0)
				tiers[i].CFrame = cf * vert
				local a = i * 1.7 + st.ang * 0.5 * st.spin
				balls[i].CFrame = CFrame.new(cf.Position + Vector3.new(math.cos(a), -0.6, math.sin(a)) * (2.4 - i * 0.5))
			end
			star.CFrame = CFrame.new(base + UP * 6.2) * CFrame.Angles(0, t * 3, 0)
			for i = 1, NB do
				local a0 = spiral(base, 2.3 - i * 0.17, i, st.ang)
				local a1 = spiral(P, 2.4, i, -st.ang * 1.5)
				beads[i].CFrame = CFrame.new(a0:Lerp(a1, st.w))
			end
			return u.alive
		end, L)
		S.anim(0.45, function(a)
			st.y = S.ease.back(a)
		end, function()
			S.say(star, "ADDOBBIAMO!", cL, 0.9)
		end)
		S.warn(P, 3.5, 1.1, c)
		S.seq({
			{ 0.5, function()
				S.anim(0.6, function(a)
					st.w = S.ease.inOut(a)
				end)
			end },
			{ 1.1, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "IMPACCHETTATO!", c = cL, size = 1 })
				local _, list = S.hit(u, P, 3.5, 4 * k, { knock = 2, fx = item.fx, bag = bag })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "glue", 1.2)
				end
			end },
			{ 1.3, function()
				S.say(trunk, "TIRA!", cG, 0.8)
				S.warn(P, 4.5, 0.6, c)
				S.anim(0.6, function(a)
					st.spin = a
				end)
			end },
			{ 1.9, function()
				S.anim(0.35, function(a)
					st.w = 1 - a
				end)
				if not u.alive then
					return
				end
				-- il colpo parte dall'albero: il nemico si srotola via dalla parte opposta
				local _, list = S.hit(u, P + G.flatDir(P, T) * 1.5, 4.5, 8 * k, { knock = 28, up = 12, fx = item.fx, bag = bag })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "confuse", 1.2)
				end
				S.show("glyphs", P + UP * 4, { tx = "@", c = cL, n = 6, mode = "spin" })
			end },
			{ 2.3, function()
				S.say(star, "DING!", STAR, 0.6)
				S.show("sparkle", T + UP * 6, { c = STAR, n = 10 })
			end },
			{ 2.8, function()
				S.fade(trunk, 0.3)
				S.fade(star, 0.3)
				for i = 1, 4 do
					S.fade(tiers[i], 0.3)
					S.fade(balls[i], 0.3)
				end
				for i = 1, NB do
					S.fade(beads[i], 0.3)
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
			G.after(0.2, function()
				go(ps, item)
			end, "rosmarino")
		end,
	}
end
