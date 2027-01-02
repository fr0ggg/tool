-- FAI DA TE (stella Q, buff): piu' forza e pelle dura, come sempre. In piu' accanto a te volano tre gambe
-- e una seduta e si monta da solo uno SGABELLO fatto a mano: "PASSO 1... PASSO 2... FATTO DA ME!". Una
-- gamba e' un po' corta, ma lo sgabello e' fiero lo stesso: parte zoppicando verso il nemico, "TOC-tic,
-- TOC-tic", e con l'ultimo salto (cerchio d'avviso) gli si siede addosso: "TUMP!". Poi dondola sulla
-- gamba corta, "DONDOLO!", e si smonta in assi: "LA PROSSIMA VOLTA A QUATTRO GAMBE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(200, 150, 90)
	local LEGS = { { 0, 2.6 }, { 2.09, 2.6 }, { 4.19, 2.0 } }

	local function stool(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cA = item.colors[1] or Color3.fromRGB(255, 140, 40)
		local c = G.fxColor(item.fx, cA)
		local O = S.ground(G.pos(u))
		local d0 = S.dir(u, ps.aim)
		local A = O + d0 * 3 + Vector3.new(-d0.Z, 0, d0.X) * 3
		local L = 3.8
		local seat = S.part({ shape = "Cylinder", size = Vector3.new(0.45, 3.2, 3.2), color = WOOD, mat = "Wood", life = L })
		local legs, offs = {}, {}
		for i = 1, 3 do
			legs[i] = S.part({ size = Vector3.new(0.45, LEGS[i][2], 0.45), color = (i == 3) and cA or WOOD, mat = "Wood", life = L })
			offs[i] = Vector3.new(math.random(-6, 6), 5 + i, math.random(-6, 6))
		end
		offs[4] = Vector3.new(0, 7, 0)
		local st = { pos = A, rock = 0, f = { 0, 0, 0, 0 }, lean = 0, gone = false }
		S.loop(function()
			if st.gone or not seat.Parent then
				return false
			end
			local cf = CFrame.new(st.pos) * CFrame.Angles(st.lean, 0, st.rock)
			for i = 1, 3 do
				local a = LEGS[i][1]
				local h = LEGS[i][2]
				local local_ = cf * CFrame.new(math.cos(a) * 1.05, 2.6 - h / 2, math.sin(a) * 1.05)
				legs[i].CFrame = local_ + offs[i] * (1 - st.f[i])
			end
			seat.CFrame = (cf * CFrame.new(0, 2.8, 0) * CFrame.Angles(0, 0, math.pi / 2)) + offs[4] * (1 - st.f[4])
			return u.alive
		end, L)
		-- montaggio: i pezzi volano al loro posto uno per volta
		local steps = { "PASSO 1...", "PASSO 2...", nil, "FATTO DA ME!" }
		for i = 1, 4 do
			G.after((i - 1) * 0.15, function()
				S.anim(0.18, function(a)
					st.f[i] = S.ease.back(a)
				end)
				if steps[i] then
					S.say(A + UP * 6, steps[i], c, 0.4)
				end
			end, "fai_da_te monta")
		end
		local P
		S.seq({
			{ 0.75, function()
				local e = u.alive and S.enemy(u, 45)
				P = S.ground(e and G.pos(e) or (O + d0 * 14))
				local from = st.pos
				local to = P - G.flatDir(from, P) * 1.5
				S.anim(1, function(a)
					local hop = math.abs(math.sin(a * math.pi * 4))
					st.pos = from:Lerp(to, a) + UP * (hop * 1.2)
					st.rock = math.sin(a * math.pi * 4) * 0.25
				end)
				for i = 0, 1 do
					G.after(0.2 + i * 0.5, function()
						S.show("label", st.pos + UP * 5, { tx = "TOC-tic", c = WOOD, size = 0.6 })
					end, "fai_da_te toc")
				end
			end },
			{ 1.1, function()
				if P then
					S.warn(P, 3.8, 0.95, c)
				end
			end },
			{ 1.75, function()
				local from = st.pos
				S.anim(0.3, function(a)
					st.pos = from:Lerp(P, a) + UP * (math.sin(a * math.pi) * 3.5)
					st.rock = 0
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "TUMP!", c = c, size = 1.3 })
					S.fx("thud", { pos = P, r = 3.8 })
					S.hit(u, P, 3.8, 8 * k, { knock = 6, stun = 0.6, fx = item.fx, bag = bag })
					S.warn(P, 4.2, 0.55, c)
				end)
			end },
			{ 2.1, function()
				S.say(P + UP * 6, "DONDOLO!", WOOD, 0.6)
				S.anim(0.55, function(a)
					st.rock = math.sin(a * math.pi * 3) * 0.35 * (1 - a * 0.3)
				end)
			end },
			{ 2.62, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "TOC!", c = WOOD, size = 1 })
				S.hit(u, P, 4.2, 4 * k, { knock = 18, up = 6, fx = item.fx, bag = bag })
			end },
			{ 2.9, function()
				st.gone = true
				S.say(u.model, "LA PROSSIMA VOLTA A QUATTRO GAMBE!", cA, 1)
				for i = 1, 3 do
					S.fly(legs[i], legs[i].Position, legs[i].Position + Vector3.new(math.random(-4, 4), 0, math.random(-4, 4)), 0.4, 2, function()
						S.fade(legs[i], 0.3)
					end, 1)
				end
				S.fade(seat, 0.5)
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
				stool(ps, item)
			end, "fai_da_te")
		end,
	}
end
