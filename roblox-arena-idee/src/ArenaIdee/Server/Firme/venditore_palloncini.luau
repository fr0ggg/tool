-- VENDITORE DI PALLONCINI (stella Q, buff): il mazzo di palloncini in regalo che ti fa volare resta. In piu'
-- accanto a te arriva il carrettino del palloncinaio: "PALLONCINI FRESCHI!". Dal carretto esce un palloncino
-- lungo che si attorciglia da solo, "SQUIIC! SQUIIC!", e diventa una GIRAFFA di palloncini. La giraffa
-- salta giu' e trotterella dal nemico (il cerchio e' l'avviso), abbassa il collo lunghissimo e gli da' una
-- testata gommosa: "BOP!". Poi si gonfia, si gonfia... "POP!", in una pioggia di coriandoli.
-- "NIENTE PAURA, NE FACCIO UN'ALTRA!"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(230, 50, 60)
	local YEL = Color3.fromRGB(255, 210, 50)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local CART = Color3.fromRGB(80, 170, 220)

	local function gift(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 55)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or RED
		local cY = item.colors[2] or YEL
		local c = G.fxColor(item.fx, cY)
		local L = 3.6
		local O = G.pos(u)
		local d = G.flatDir(O, G.pos(e))
		local side = Vector3.new(-d.Z, 0, d.X)
		local Cpos = S.ground(O + side * 4 + d * 1)
		local cf0 = S.face(Cpos, d)
		local cart = {
			S.part({ size = Vector3.new(2.6, 1.6, 1.8), color = CART, cf = cf0 * CFrame.new(0, 1.6, 0), life = L }),
			S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.2, 1.2), color = WHITE, cf = cf0 * CFrame.new(-1.4, 0.6, 0), life = L }),
			S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.2, 1.2), color = WHITE, cf = cf0 * CFrame.new(1.4, 0.6, 0), life = L }),
			S.part({ size = Vector3.new(0.2, 4, 0.2), color = WHITE, cf = cf0 * CFrame.new(0, 4.4, 0), life = L }),
			S.part({ shape = "Ball", size = Vector3.new(1.4, 1.6, 1.4), color = cR, cf = cf0 * CFrame.new(-0.6, 6.8, 0), life = L }),
			S.part({ shape = "Ball", size = Vector3.new(1.4, 1.6, 1.4), color = cY, cf = cf0 * CFrame.new(0.6, 7, 0.3), life = L }),
		}
		-- la giraffa di palloncini: corpo, collo, testa, quattro zampe
		local gr = {}
		local function bal(sz, ball)
			local p = S.part({ shape = ball and "Ball" or "Cylinder", size = sz, color = cY, transp = 1, life = L })
			gr[#gr + 1] = p
			return p
		end
		local body = bal(Vector3.new(2.4, 1, 1))
		local legs = { bal(Vector3.new(1.5, 0.5, 0.5)), bal(Vector3.new(1.5, 0.5, 0.5)), bal(Vector3.new(1.5, 0.5, 0.5)), bal(Vector3.new(1.5, 0.5, 0.5)) }
		local neck = bal(Vector3.new(3, 0.5, 0.5))
		local head = bal(Vector3.new(1.1, 1.1, 1.1), true)
		local st = { p = Cpos + UP * 2.4, neck = 0.35, step = 0, size = 1 }
		S.loop(function(dt, t)
			if not (body.Parent and u.alive) then
				return false
			end
			local s = st.size
			local f = S.face(st.p, d)
			body.CFrame = f * CFrame.Angles(0, math.pi / 2, 0)
			body.Size = Vector3.new(2.4, 1, 1) * s
			for i = 1, 4 do
				local fx = (i <= 2) and -0.9 or 0.9
				local fz = (i % 2 == 0) and 0.4 or -0.4
				local sw = math.sin(st.step + i * math.pi / 2) * 0.4
				legs[i].CFrame = f * CFrame.new(fz * s, -0.9 * s, fx * s) * CFrame.Angles(sw, 0, math.pi / 2)
				legs[i].Size = Vector3.new(1.5, 0.5, 0.5) * s
			end
			local nb = f * CFrame.new(0, 0.3 * s, -1.1 * s) * CFrame.Angles(-st.neck, 0, 0)
			neck.CFrame = nb * CFrame.new(0, 1.4 * s, 0) * CFrame.Angles(0, 0, math.pi / 2)
			neck.Size = Vector3.new(3, 0.5, 0.5) * s
			head.CFrame = nb * CFrame.new(0, 3 * s, 0)
			head.Size = Vector3.new(1.1, 1.1, 1.1) * s
			return true
		end, L)
		S.say(cart[1], "PALLONCINI FRESCHI!", cR, 0.9)
		for i = 1, #gr do
			S.seq({ { 0.2 + i * 0.08, function()
				if gr[i].Parent then
					gr[i].Transparency = 0
				end
				if i == 1 or i == 5 then
					S.say(cart[1], "SQUIIC!", cY, 0.3)
				end
			end } })
		end
		local P = S.ground(G.pos(e))
		S.seq({
			{ 0.95, function()
				if not (u.alive and body.Parent) then
					return
				end
				P = S.ground(e.alive and G.pos(e) or P)
				S.warn(P, 3.5, 0.9, c)
				local from = st.p
				local to = P - d * 3.4 + UP * 1.6
				S.anim(0.6, function(a)
					st.p = from:Lerp(to, a) + UP * math.abs(math.sin(a * math.pi * 3)) * 0.8
					st.step = a * 18
				end)
			end },
			{ 1.6, function()
				S.anim(0.25, function(a)
					st.neck = 0.35 + 1.25 * a * a
				end)
			end },
			{ 1.85, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "BOP!", c = cY, size = 1.2 })
				S.hit(u, P, 3.5, 6 * k, { knock = 22, stun = 0.5, fx = item.fx, bag = bag })
				S.anim(0.3, function(a)
					st.neck = 1.6 - 1.25 * a
				end)
				S.warn(P, 4.5, 0.85, Color3.fromRGB(255, 90, 140))
			end },
			{ 2.2, function()
				if body.Parent then
					S.say(head, "PFFF...", cY, 0.5)
					S.anim(0.45, function(a)
						st.size = 1 + 0.8 * a + math.sin(a * 30) * 0.05
					end)
				end
			end },
			{ 2.7, function()
				if not u.alive then
					return
				end
				for i = 1, #gr do
					gr[i].Transparency = 1
				end
				S.show("label", P + UP * 7, { tx = "POP!", c = cR, size = 1.4 })
				S.show("confetti", st.p + UP * 2, { c = cR, c2 = cY, n = 14 })
				S.fx("pop", { c = cY, pos = st.p, r = 4 })
				S.hit(u, P, 4.5, 7 * k, { knock = 15, up = 18, fx = item.fx, bag = bag })
				S.say(cart[1], "NIENTE PAURA, NE FACCIO UN'ALTRA!", cR, 1)
			end },
			{ 3.2, function()
				for i = 1, #cart do
					if cart[i].Parent then
						S.fade(cart[i], 0.3)
					end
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
			gift(ps, item)
		end,
	}
end
