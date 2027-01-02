-- GELATAIO (stella R, shoot): le raffiche di palline gelate restano. Al primo colpo e poi ogni quarto, accanto
-- al nemico cala la SPATOLA da gelateria gigante: "UNA SPATOLATA!". Passa radente per terra lungo la scia
-- accesa, dritta attraverso di lui, e si lascia dietro un'onda di gelato a tre gusti. Poi "AMMUCCHIA!": tutto
-- il gelato gli vola addosso e si ammucchia a montagnola come in vetrina, e lui resta gelato dentro. Per finire
-- la spatola gli fa sopra il ricciolo, girando come una trottola: "E RICCIOLO!", e la montagna scoppia.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(210, 215, 225)
	local HANDLE = Color3.fromRGB(70, 140, 220)
	local NG = 8
	-- posti della montagnola: { raggio, altezza, grandezza }
	local MOUND = { { 1.8, 1, 2.2 }, { 1.8, 1, 2.2 }, { 1.8, 1, 2.2 }, { 1.8, 1, 2.2 }, { 1, 2.4, 1.8 }, { 1, 2.4, 1.8 }, { 1, 2.4, 1.8 }, { 0, 3.6, 1.5 } }

	local function paddle(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		w.spatolaT = G.now() + 3.3
		local k = S.mul(item)
		local bag = { item = item }
		local flav = { item.colors[1] or Color3.fromRGB(250, 230, 170), item.colors[2] or Color3.fromRGB(250, 140, 170), item.colors[3] or Color3.fromRGB(150, 230, 180) }
		local c = G.fxColor(item.fx, Color3.fromRGB(170, 220, 255))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local A, B = P - side * 7, P + side * 7
		local L = 3.1
		local blade = S.part({ size = Vector3.new(0.25, 2.4, 3.2), color = STEEL, mat = "Metal", life = L })
		local stick = S.part({ shape = "Cylinder", size = Vector3.new(4, 0.6, 0.6), color = HANDLE, life = L })
		local st = { pos = A + UP * 12, tw = 0 }
		S.loop(function(dt, t)
			if not blade.Parent then
				return false
			end
			local cf = CFrame.lookAt(st.pos, st.pos + side) * CFrame.Angles(0, st.tw, 0) * CFrame.Angles(0.5, 0, 0)
			blade.CFrame = cf * CFrame.Angles(0, math.pi / 2, 0)
			stick.CFrame = cf * CFrame.new(0, 2.8, 1.2) * CFrame.Angles(0, 0, math.pi / 2)
			return u.alive
		end, L)
		S.say(P + UP * 6, "UNA SPATOLATA!", HANDLE, 0.7)
		S.part({ size = Vector3.new(3, 0.1, 14), cf = CFrame.lookAt(P + UP * 0.1, P + UP * 0.1 + side), color = c, neon = true, transp = 0.5, life = 0.65 })
		S.warn(P, 3, 0.6, c)
		S.anim(0.5, function(a)
			st.pos = (A + UP * 12):Lerp(A + UP * 1.2, S.ease.out(a))
		end)
		local balls = {}
		S.seq({
			{ 0.6, function()
				local seen = {}
				local last = st.pos
				S.anim(0.4, function(a)
					st.pos = (A + UP * 1.2):Lerp(B + UP * 1.2, a)
					local want = math.floor(a * NG)
					while #balls < want do
						local i = #balls + 1
						balls[i] = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = flav[(i % 3) + 1], life = L - 0.6, cf = CFrame.new(S.ground(st.pos) + UP * 0.7) })
					end
					if u.alive then
						S.sweep(u, last, st.pos, 2, 4 * k, { knock = 6, fx = item.fx, bag = bag }, seen)
					end
					last = st.pos
				end)
			end },
			{ 1.05, function()
				S.say(P + UP * 6, "AMMUCCHIA!", flav[2], 0.6)
				S.warn(P, 3, 0.6, c)
				for i = 1, #balls do
					local m = MOUND[i]
					local ang = i * 2.1
					local to = P + Vector3.new(math.cos(ang) * m[1], m[2], math.sin(ang) * m[1])
					balls[i].Size = Vector3.new(m[3], m[3], m[3])
					S.fly(balls[i], balls[i].Position, to, 0.45, 3)
				end
				S.anim(0.4, function(a)
					st.pos = (B + UP * 1.2):Lerp(P + UP * 7, a)
				end)
			end },
			{ 1.65, function()
				if not (u.alive and e.alive) then
					return
				end
				S.hit(u, P, 3, 3 * k, { knock = 0, freeze = 0.9, fx = item.fx, bag = bag })
				S.show("label", P + UP * 6, { tx = "TUTTO GELATO!", c = flav[1], size = 0.8 })
				S.warn(P, 4, 0.65, c)
				S.anim(0.65, function(a)
					st.tw = a * math.pi * 8
					st.pos = P + UP * (7 - 2.5 * a)
				end)
			end },
			{ 2.3, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "E RICCIOLO!", c = flav[3], size = 1.3 })
				S.show("props", P + UP * 2, { mode = "ball", c = flav[2], n = 10, size = 0.5 })
				S.hit(u, P, 4, 7 * k, { knock = 14, up = 10, fx = item.fx, bag = bag })
				for i = 1, #balls do
					local b = balls[i]
					local out = b.Position + Vector3.new(math.cos(i * 2.1), 0, math.sin(i * 2.1)) * 6
					S.fly(b, b.Position, S.ground(out) + UP * 0.5, 0.4, 4, function()
						S.fade(b, 0.2)
					end)
				end
				S.fade(blade, 0.5)
				S.fade(stick, 0.5)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.spatolaT or 0) then
				return
			end
			paddle(ps, item, w)
		end,
	}
end
