-- FACCIA DA LIMONE (stella O, aura): fai una faccia cosi' aspra che chi ti sta attorno rimpicciolisce, come
-- sempre. In piu' sopra la tua testa spunta un LIMONE con la faccia tutta storta, "AAASPRO!", che vola
-- sopra il nemico (il cerchio e' l'avviso) e fa il brivido piu' aspro del mondo: "BRRRR!", un'onda a zig
-- zag che lo fa rimpicciolire. Poi il limone ha un'idea: "CI VUOLE UNO ZUCCHERO!", e dal cielo cade una
-- ZOLLETTA gigante proprio sul nemico piccolino, "ZUCCHERINO!". Il limone finalmente sorride: "AAH, DOLCE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 225, 40)
	local GREEN = Color3.fromRGB(120, 200, 70)
	local INK = Color3.fromRGB(40, 30, 20)
	local SUGAR = Color3.fromRGB(250, 250, 245)

	local function sour(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cY = item.colors[1] or YELLOW
		local cG = item.colors[2] or GREEN
		local c = G.fxColor(item.fx, cY)
		local P = S.ground(G.pos(e))
		local L = 3.4
		local lemon = S.part({ shape = "Ball", size = Vector3.new(3.4, 2.6, 2.6), color = cY, mat = "SmoothPlastic", life = L })
		local tips = { S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = cY, life = L }), S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = cY, life = L }) }
		local leaf = S.part({ size = Vector3.new(0.9, 0.12, 0.5), color = cG, life = L })
		local eyeL = S.part({ size = Vector3.new(0.6, 0.14, 0.1), color = INK, life = L })
		local eyeR = S.part({ size = Vector3.new(0.6, 0.14, 0.1), color = INK, life = L })
		local mouth = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.15), color = INK, life = L })
		local cube = S.part({ size = Vector3.new(3.2, 3.2, 3.2), color = SUGAR, mat = "Sand", transp = 1, life = L })
		local st = { pos = G.pos(u) + UP * 5.5, shiver = 0, smile = 0, cube = nil }
		S.loop(function(dt, t)
			if not lemon.Parent then
				return false
			end
			local look = u.alive and G.pos(u) or P
			local q = st.pos + Vector3.new(math.sin(t * 60) * 0.15 * st.shiver, 0, 0)
			local cf = CFrame.lookAt(q, Vector3.new(look.X, q.Y, look.Z))
			lemon.CFrame = cf
			tips[1].CFrame = cf * CFrame.new(-1.7, 0, 0)
			tips[2].CFrame = cf * CFrame.new(1.7, 0, 0)
			leaf.CFrame = cf * CFrame.new(0.4, 1.3, 0) * CFrame.Angles(0, 0, 0.4)
			-- occhi strizzati (a V) che si aprono quando sorride
			local sq = 0.5 * (1 - st.smile)
			eyeL.CFrame = cf * CFrame.new(-0.55, 0.4, -1.25) * CFrame.Angles(0, 0, -sq)
			eyeR.CFrame = cf * CFrame.new(0.55, 0.4, -1.25) * CFrame.Angles(0, 0, sq)
			mouth.Size = Vector3.new(0.35 + 1.1 * st.smile, 0.35 - 0.1 * st.smile, 0.15)
			mouth.CFrame = cf * CFrame.new(0, -0.45, -1.28)
			if st.cube then
				cube.CFrame = CFrame.new(st.cube) * CFrame.Angles(0, t * 2, 0.2)
			end
			return true
		end, L)
		local Q
		S.say(lemon, "AAASPRO!", cY, 0.7)
		S.anim(0.4, function(a)
			st.shiver = 1 - a
		end)
		S.seq({
			{ 0.4, function()
				if not u.alive then
					return
				end
				local e1 = S.enemy(u, 50)
				if e1 then
					P = S.ground(G.pos(e1))
				end
				S.warn(P, 5, 1.2, c)
				local from = st.pos
				S.anim(0.6, function(a)
					st.pos = from:Lerp(P + UP * 6, S.ease.inOut(a)) + UP * math.sin(a * math.pi) * 2
				end)
			end },
			{ 1.0, function()
				S.show("label", P + UP * 9, { tx = "BRRRR!", c = cY, size = 1 })
				S.anim(0.6, function(a)
					st.shiver = a
				end)
			end },
			{ 1.6, function()
				if not u.alive then
					return
				end
				st.shiver = 0
				S.show("ring", P + UP * 1, { c = cY, r = 5, n = 3 })
				S.show("glyphs", P + UP * 3, { tx = "!?", c = cG, n = 5 })
				local n, list = S.hit(u, P, 5, 6 * k, { knock = 4, fx = item.fx, bag = bag })
				for i = 1, n do
					S.status(list[i].u, "shrink", 2.2)
				end
			end },
			{ 1.8, function()
				if not u.alive then
					return
				end
				S.say(lemon, "CI VUOLE UNO ZUCCHERO!", cY, 0.8)
				-- la zolletta cade dove il nemico (piccolino) e' adesso: il cerchio resta fermo li'
				local e2 = S.enemy(u, 50)
				Q = S.ground((e2 and e2.alive) and G.pos(e2) or P)
				S.warn(Q, 3.8, 0.7, SUGAR)
				cube.Transparency = 0
				st.cube = Q + UP * 16
				local lp = st.pos
				S.anim(0.7, function(a)
					st.cube = (Q + UP * 16):Lerp(Q + UP * 1.6, a * a)
					st.pos = lp:Lerp(Q + UP * 6 + Vector3.new(2.5, 0, 0), S.ease.out(a))
				end)
			end },
			{ 2.5, function()
				if not (u.alive and Q) then
					return
				end
				S.show("label", Q + UP * 6, { tx = "ZUCCHERINO!", c = SUGAR, size = 1.3 })
				S.show("props", Q + UP * 2, { mode = "cube", c = SUGAR, c2 = cY, n = 10, size = 0.4 })
				S.fx("thud", { pos = Q, r = 4 })
				S.shake(Q, 0.5)
				S.hit(u, Q, 3.8, 9 * k, { knock = 12, up = 6, fx = item.fx, bag = bag })
				S.anim(0.3, function(a)
					st.smile = a
				end)
				S.fade(cube, 0.4)
			end },
			{ 2.8, function()
				S.say(lemon, "AAH, DOLCE!", cY, 0.4)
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
				sour(ps, item)
			end, "faccia_da_limone")
		end,
	}
end
