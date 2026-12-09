-- SUCCO (stella R, buff): il sorso di vitamine che ti cura resta. In piu' accanto a te spunta un succo in
-- BRICK con la cannuccia: "SLURRRP... GRRGL!", lo svuoti fino all'ultima goccia e il cartone si accartoccia.
-- Poi ci soffi dentro, "FUUU!", e lui si gonfia come un cuscino. Vola sopra il nemico (il cerchio e'
-- l'avviso) e gli piomba in testa: "PAM!", scoppia in uno spruzzo di succo che lo lascia appiccicoso e lento.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(255, 160, 40)
	local YELLOW = Color3.fromRGB(255, 225, 70)
	local WHITE = Color3.fromRGB(250, 250, 250)

	local function brick(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or ORANGE
		local cY = item.colors[2] or YELLOW
		local c = G.fxColor(item.fx, cB)
		local O = S.ground(G.pos(u))
		local d = G.flatDir(O, S.ground(G.pos(e)))
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.2
		local box = S.part({ size = Vector3.new(2.4, 3.6, 1.6), color = cB, life = L })
		local band = S.part({ size = Vector3.new(2.5, 1.2, 1.7), color = WHITE, life = L })
		local fruit = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = cY, life = L })
		local straw = S.part({ size = Vector3.new(0.2, 2.2, 0.2), color = Color3.fromRGB(255, 255, 255), life = L })
		-- sq = accartocciato (0..1), puff = gonfiato (0..1)
		local st = { at = O + side * 3.5 + UP * 3.5, sq = 0, puff = 0, wob = 0 }
		S.loop(function(dt, t)
			if not box.Parent then
				return false
			end
			local sx = (1 - 0.5 * st.sq) * (1 + 0.8 * st.puff)
			local sz = (1 - 0.3 * st.sq) * (1 + 1.3 * st.puff)
			local sy = 1 + 0.3 * st.puff
			local cf = CFrame.lookAt(st.at, st.at + d) * CFrame.Angles(0, 0, math.sin(t * 30) * st.wob)
			box.Size = Vector3.new(2.4 * sx, 3.6 * sy, 1.6 * sz)
			box.CFrame = cf
			band.Size = Vector3.new(2.5 * sx, 1.2 * sy, 1.7 * sz)
			band.CFrame = cf
			fruit.CFrame = cf * CFrame.new(0, 0, -0.85 * sz - 0.2)
			straw.CFrame = cf * CFrame.new(0.5 * sx, 1.8 * sy + 0.9, 0) * CFrame.Angles(0, 0, -0.25)
			return u.alive
		end, L)
		S.say(st.at + UP * 3, "SLURRRP...", cB, 0.6)
		S.anim(0.55, function(a)
			st.sq = a
			st.wob = 0.08 * a
		end)
		local P
		S.seq({
			{ 0.55, function()
				S.show("label", st.at + UP * 4, { tx = "GRRGL!", c = cY, size = 0.8 })
			end },
			{ 0.75, function()
				S.say(st.at + UP * 3, "FUUU!", WHITE, 0.5)
				S.anim(0.4, function(a)
					st.sq = 1 - a
					st.puff = S.ease.back(a)
					st.wob = 0.08 * (1 - a)
				end)
			end },
			{ 1.15, function()
				-- vola dietro al nemico, poi si ferma sopra di lui e lo segna
				local e2 = S.enemy(u, 55) or e
				local from = st.at
				S.anim(0.4, function(a)
					local q = e2.alive and G.pos(e2) or G.pos(e)
					st.at = from:Lerp(S.ground(q) + UP * 9, a) + UP * 4 * math.sin(a * math.pi)
				end, function()
					P = S.ground(st.at)
					S.warn(P, 3.8, 0.6, c)
				end)
			end },
			{ 1.85, function()
				if not P then
					return
				end
				local from = st.at
				S.anim(0.15, function(a)
					st.at = from:Lerp(P + UP * 2, a * a)
				end)
			end },
			{ 2.05, function()
				if not P then
					return
				end
				for _, p in ipairs({ box, band, fruit, straw }) do
					S.remove(p)
				end
				S.fx("pop", { c = cB, pos = P + UP * 2, r = 4 })
				S.show("label", P + UP * 6, { tx = "PAM!", c = cB, size = 1.4 })
				S.show("props", P + UP * 2, { c = cB, c2 = cY, n = 8, mode = "ball" })
				local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 7, 7), color = cB, transp = 0.25, life = 1.6,
					cf = CFrame.new(P + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2) })
				S.fade(pool, 1.4)
				if u.alive then
					S.hit(u, P, 3.8, 10 * k, { knock = 8, slow = 2, fx = item.fx, bag = bag })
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
			G.after(0.15, function()
				brick(ps, item)
			end, "succo")
		end,
	}
end
