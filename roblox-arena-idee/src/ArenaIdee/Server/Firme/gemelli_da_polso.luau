-- GEMELLI DA POLSO (stella S, shoot): i due gemelli sparati sempre in coppia restano. Al primo tiro e poi
-- ogni cinque, ai due lati del nemico atterrano due GEMELLI giganti con la faccina, identici: "IO SONO
-- GEMELLO!" "ANCH'IO!". Si passano il nemico come una pallina: uno si inclina, "A TE!", e lo spinge verso
-- il fratello, che risponde "A TE!" (ogni volta il cerchio avvisa). Poi saltano insieme in alto e
-- ricadono a tempo, "SINCRONIZZATI!", con un doppio tonfo che lo sbalza via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(205, 210, 220)
	local BLUE = Color3.fromRGB(50, 90, 200)
	local EYE = Color3.fromRGB(25, 25, 35)

	local function go(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		w.gemelliT = G.now() + 3.4
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or SILVER
		local cB = item.colors[2] or BLUE
		local c = G.fxColor(item.fx, cB)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.4
		local tw = {}
		for i = 1, 2 do
			tw[i] = {
				disc = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 3.4, 3.4), color = cB, mat = "Metal", life = L }),
				rim = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 3.9, 3.9), color = cS, mat = "Metal", life = L }),
				post = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 0.6, 0.6), color = cS, mat = "Metal", life = L }),
				bar = S.part({ size = Vector3.new(0.7, 2.6, 0.7), color = cS, mat = "Metal", life = L }),
				e1 = S.part({ shape = "Ball", size = Vector3.new(0.55, 0.55, 0.55), color = EYE, life = L }),
				e2 = S.part({ shape = "Ball", size = Vector3.new(0.55, 0.55, 0.55), color = EYE, life = L }),
			}
		end
		local sgn = { -1, 1 }
		local home = { P - side * 5.5, P + side * 5.5 }
		-- pos = punto a terra di ogni gemello, tilt = inclinazione (negativo = indietro, positivo = spinta)
		local st = { pos = { home[1] + UP * 12, home[2] + UP * 12 }, tilt = { 0, 0 } }
		S.loop(function(dt, t)
			if not tw[1].disc.Parent then
				return false
			end
			for i = 1, 2 do
				local p = st.pos[i] + UP * 2.2
				local f = -side * sgn[i]
				local cf = CFrame.lookAt(p, p + f) * CFrame.Angles(-st.tilt[i], 0, 0) * CFrame.new(0, math.abs(math.sin(t * 5 + i)) * 0.15, 0)
				local m = tw[i]
				m.rim.CFrame = cf * CFrame.new(0, 0, 0.1) * CFrame.Angles(0, math.pi / 2, 0)
				m.disc.CFrame = cf * CFrame.Angles(0, math.pi / 2, 0)
				m.post.CFrame = cf * CFrame.new(0, 0, 1.1) * CFrame.Angles(0, math.pi / 2, 0)
				m.bar.CFrame = cf * CFrame.new(0, 0, 2)
				m.e1.CFrame = cf * CFrame.new(-0.6, 0.45, -0.35)
				m.e2.CFrame = cf * CFrame.new(0.6, 0.45, -0.35)
			end
			return u.alive
		end, L)
		S.anim(0.35, function(a)
			for i = 1, 2 do
				st.pos[i] = home[i] + UP * 12 * (1 - a * a)
			end
		end, function()
			S.fx("thud", { pos = home[1], r = 2 })
			S.fx("thud", { pos = home[2], r = 2 })
		end)
		local function pass(i, t0, dmg)
			S.seq({
				{ t0, function()
					S.warn(P, 4, 0.6, c)
					S.anim(0.45, function(a)
						st.tilt[i] = -0.5 * S.ease.out(a)
					end)
				end },
				{ t0 + 0.6, function()
					S.anim(0.12, function(a)
						st.tilt[i] = -0.5 + 1.1 * a
						st.pos[i] = home[i] - side * sgn[i] * 1.8 * a
					end, function()
						S.anim(0.3, function(a)
							st.tilt[i] = 0.6 * (1 - a)
							st.pos[i] = home[i] - side * sgn[i] * 1.8 * (1 - a)
						end)
					end)
					S.say(tw[i].disc, "A TE!", cB, 0.5)
					if u.alive then
						S.hit(u, P + side * sgn[i] * 2, 4.5, dmg, { knock = 18, fx = item.fx, bag = bag })
					end
				end },
			})
		end
		S.seq({
			{ 0.35, function()
				S.say(tw[1].disc, "IO SONO GEMELLO!", cB, 0.6)
			end },
			{ 0.6, function()
				S.say(tw[2].disc, "ANCH'IO!", cB, 0.6)
			end },
		})
		pass(1, 0.6, 4 * k)
		pass(2, 1.3, 4 * k)
		S.seq({
			{ 2.05, function()
				S.warn(P, 4.5, 0.7, c)
				S.show("bubble", P + UP * 6, { tx = "SINCRONIZZATI!", c = cB })
				for i = 1, 2 do
					local from = st.pos[i]
					local to = P + side * sgn[i] * 1.6
					S.anim(0.7, function(a)
						st.pos[i] = from:Lerp(to, a) + UP * (9 * math.sin(a * math.pi))
						st.tilt[i] = math.sin(a * math.pi) * 0.4
					end)
				end
			end },
			{ 2.75, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "TUD-TUD!", c = cS, size = 1.2 })
				S.shake(P, 0.8)
				S.hit(u, P, 4.5, 8 * k, { knock = 10, up = 26, fx = item.fx, bag = bag })
			end },
			{ 3.0, function()
				for i = 1, 2 do
					for _, p in pairs(tw[i]) do
						S.fade(p, 0.3)
					end
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 or G.now() < (w.gemelliT or 0) then
				return
			end
			go(ps, item, w)
		end,
	}
end
