-- SOGLIOLA (stella I, throw): la lanci di taglio come un frisbee come sempre. Al primo lancio e poi ogni
-- quarto, la sogliola atterra piatta piatta proprio davanti al nemico, "FLOP", e si MIMETIZZA: prende il
-- colore della sabbia e si vedono solo i suoi due occhietti, tutti e due dalla stessa parte, che girano
-- di qua e di la' (il cerchio e' l'avviso). Poi "SORPRESA!": scatta su come una trappola a molla, lo
-- schiaffeggia in aria e gli butta la sabbia negli occhi. Infine "flop flop" e sparisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SAND = Color3.fromRGB(200, 180, 130)
	local BEIGE = Color3.fromRGB(215, 190, 150)
	local WHITE = Color3.fromRGB(250, 250, 245)
	local BLACK = Color3.fromRGB(20, 20, 20)
	local FRONT = -1.7

	local function ambush(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		local P = e and S.ground(G.pos(e)) or S.aim(u, ps.aim, 24)
		local k = S.mul(item)
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 200, 90))
		local cBody = item.colors[1] or BEIGE
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.5 then
			d = Vector3.new(0, 0, -1)
		end
		-- pezzi della sogliola nello spazio del pesce (avanti = -Z), tutti piatti
		local fish = {
			{ S.part({ shape = "Cylinder", size = Vector3.new(0.35, 3.4, 3.4), color = cBody, life = 2.6 }), CFrame.new(0, 0, 0) * CFrame.Angles(0, 0, math.pi / 2) },
			{ S.part({ shape = "Wedge", size = Vector3.new(1.8, 0.25, 1.3), color = item.colors[2] or cBody, life = 2.6 }), CFrame.new(0, 0, 2.2) },
			{ S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = WHITE, life = 2.6 }), CFrame.new(0.5, 0.3, -0.8) },
			{ S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = WHITE, life = 2.6 }), CFrame.new(0.9, 0.3, -0.1) },
		}
		local pupils = {
			S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = BLACK, life = 2.6 }),
			S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = BLACK, life = 2.6 }),
		}
		local st = { cf = CFrame.new(G.pos(u)), look = 0, flip = 0 }
		local L = P - d * 1.6
		local function put()
			local base = st.cf * CFrame.new(0, 0, FRONT) * CFrame.Angles(-st.flip, 0, 0) * CFrame.new(0, 0, -FRONT)
			for i = 1, #fish do
				if fish[i][1].Parent then
					fish[i][1].CFrame = base * fish[i][2]
				end
			end
			for i = 1, 2 do
				if pupils[i].Parent then
					local eye = fish[i + 2][2].Position
					pupils[i].CFrame = base * CFrame.new(eye + Vector3.new(math.sin(st.look + i) * 0.15, 0.22, math.cos(st.look) * 0.15))
				end
			end
		end
		-- volo di taglio, girando come un frisbee
		local from = G.pos(u) + UP * 1.5
		S.anim(0.35, function(a)
			local p = from:Lerp(L + UP * 0.25, a) + UP * (3 * a * (1 - a))
			st.cf = S.face(p, d) * CFrame.Angles(0, a * 14, 0)
			put()
		end, function()
			st.cf = S.face(L + UP * 0.2, d)
			put()
			S.show("label", L + UP * 2, { tx = "FLOP", c = cBody, size = 0.6 })
			S.show("smoke", L, { c = SAND, n = 3 })
			S.warn(P, 3.5, 0.85, c)
			-- mimetizzata: diventa color sabbia, restano gli occhietti che girano
			S.anim(0.4, function(a)
				for i = 1, 2 do
					if fish[i][1].Parent then
						fish[i][1].Color = cBody:Lerp(SAND, a)
						fish[i][1].Material = (a > 0.5) and Enum.Material.Sand or Enum.Material.SmoothPlastic
					end
				end
			end)
			S.loop(function(dt, tt)
				if not fish[1][1].Parent or tt > 0.85 then
					return false
				end
				st.look = st.look + dt * 9
				st.cf = S.face(L + UP * (0.2 - 0.12 * math.min(1, tt * 3)), d)
				put()
				return true
			end, 1)
			S.say(L + UP * 1.5, "...", SAND, 0.7)
		end)
		S.seq({
			-- SORPRESA: scatta su come una molla
			{ 1.2, function()
				if not (u.alive and fish[1][1].Parent) then
					return
				end
				for i = 1, 2 do
					fish[i][1].Color = cBody
					fish[i][1].Material = Enum.Material.SmoothPlastic
				end
				S.anim(0.3, function(a)
					st.flip = math.sin(a * math.pi) * 2.2
					put()
				end)
				S.show("label", P + UP * 5, { tx = "SORPRESA!", c = c, size = 1.2 })
				S.show("smoke", P + UP, { c = SAND, n = 6 })
				S.hit(u, P, 3.5, 10 * k, { knock = 12, up = 25, slow = 1.5, fx = item.fx, bag = w })
				local list = S.targets(u.team, P, 3.5)
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1, 1, u)
				end
			end },
			{ 1.7, function()
				if fish[1][1].Parent then
					S.say(L + UP * 1.5, "flop flop", cBody, 0.6)
				end
			end },
			{ 2.1, function()
				for i = 1, #fish do
					if fish[i][1].Parent then
						S.fade(fish[i][1], 0.4)
					end
				end
				for i = 1, 2 do
					S.remove(pupils[i])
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
			ambush(ps, item, w)
		end,
	}
end
