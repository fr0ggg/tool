-- ESCURSIONE (stella K, buff): passo da escursionista, gambe forti e fiato che torna, come sempre. In piu'
-- accanto a te spunta il cartello del sentiero bianco e rosso: "VETTA: 5 MINUTI!". Dal cielo cade uno ZAINO
-- da montagna enorme (cerchio d'avviso) che si piazza sulla schiena del nemico: "PESA!", e lui arranca tutto
-- curvo. Poi il materassino arrotolato sopra lo zaino scatta come una molla e si srotola: "SBRAAAM!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(215, 40, 40)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local WOOD = Color3.fromRGB(150, 105, 60)
	local PACK = Color3.fromRGB(70, 110, 60)
	local MAT = Color3.fromRGB(60, 150, 220)

	local function backpack(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[2] or RED
		local cP = item.colors[1] or PACK
		local c = G.fxColor(item.fx, cR)
		local O = S.ground(G.pos(u))
		local e = S.enemy(u, 55)
		local P = S.ground(e and G.pos(e) or (O + S.dir(u, ps.aim) * 15))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		-- il cartello: palo, freccia bianca e rossa
		local A = O + side * 2.5
		local pole = S.part({ size = Vector3.new(0.35, 5, 0.35), color = WOOD, mat = "Wood", life = 3.4, cf = CFrame.new(A + UP * 2.5) })
		local arrow = S.part({ size = Vector3.new(0.2, 0.9, 2.6), color = WHITE, life = 3.4, cf = S.face(A + UP * 4.4 + d * 1.2, d) })
		local stripe = S.part({ size = Vector3.new(0.22, 0.3, 2.62), color = cR, life = 3.4, cf = S.face(A + UP * 4.4 + d * 1.2, d) })
		local tip = S.part({ shape = "Wedge", size = Vector3.new(0.2, 0.9, 0.8), color = cR, life = 3.4,
			cf = S.face(A + UP * 4.4 + d * 2.9, d) * CFrame.Angles(math.pi / 2, 0, 0) })
		S.say(arrow, "VETTA: 5 MINUTI!", cR, 0.9)
		-- lo zainone: corpo, patta, tasca, spallacci e il materassino arrotolato in cima
		local life = 3.2
		local pieces = {
			{ p = S.part({ size = Vector3.new(3.2, 4, 2.2), color = cP, mat = "Fabric", life = life }), off = CFrame.new(0, 0, 0) },
			{ p = S.part({ size = Vector3.new(3.3, 0.9, 2.4), color = cR, mat = "Fabric", life = life }), off = CFrame.new(0, 2.1, 0) },
			{ p = S.part({ size = Vector3.new(2, 1.4, 0.6), color = cR, mat = "Fabric", life = life }), off = CFrame.new(0, -0.6, 1.35) },
			{ p = S.part({ size = Vector3.new(0.4, 3.4, 0.3), color = Color3.fromRGB(30, 30, 30), life = life }), off = CFrame.new(-0.9, 0, -1.2) },
			{ p = S.part({ size = Vector3.new(0.4, 3.4, 0.3), color = Color3.fromRGB(30, 30, 30), life = life }), off = CFrame.new(0.9, 0, -1.2) },
		}
		local roll = S.part({ shape = "Cylinder", size = Vector3.new(3.4, 1.2, 1.2), color = MAT, life = life })
		local mat = S.part({ size = Vector3.new(3, 0.25, 0.2), color = MAT, transp = 1, life = life })
		local st = { y = 18, sq = 1, wob = 0, roll = 1, len = 0, tilt = 0 }
		S.loop(function(dt, t)
			if not roll.Parent then
				return false
			end
			local base = S.face(P + UP * (st.y + 4 * st.sq), d) * CFrame.Angles(st.tilt + math.sin(t * 9) * st.wob, 0, math.sin(t * 6) * st.wob)
			for i = 1, #pieces do
				local q = pieces[i]
				local o = q.off
				q.p.CFrame = base * CFrame.new(o.X, o.Y * st.sq, o.Z)
			end
			pieces[1].p.Size = Vector3.new(3.2, 4 * st.sq, 2.2)
			roll.Size = Vector3.new(3.4, 1.2 * st.roll + 0.05, 1.2 * st.roll + 0.05)
			roll.CFrame = base * CFrame.new(0, 2.6 * st.sq + 0.6, 0)
			if st.len > 0.1 then
				local L = st.len
				mat.Transparency = 0
				mat.Size = Vector3.new(3, 0.25, L)
				mat.CFrame = S.face(P + UP * 0.15 + d * (L / 2), d)
			end
			return t < life
		end, life)
		S.warn(P, 3.8, 1.0, c)
		S.show("label", P + UP * 9, { tx = "ZAINO DA 30 CHILI!", c = cP, size = 0.9 })
		S.anim(0.8, function(a)
			st.y = 18 - 17 * a * a
		end)
		S.seq({
			{ 1.0, function()
				if not u.alive then
					return
				end
				S.anim(0.25, function(a)
					st.sq = 1 - 0.3 * math.sin(a * math.pi)
				end)
				S.show("label", P + UP * 7, { tx = "PESA!", c = cR, size = 1.3 })
				S.shake(P, 0.6)
				S.show("smoke", P, { c = Color3.fromRGB(170, 150, 110), n = 5, r = 3 })
				S.hit(u, P, 3.8, 6 * k, { knock = 0, stun = 0.8, slow = 2, fx = item.fx, bag = bag })
				st.wob = 0.12
			end },
			{ 1.4, function()
				S.say(pieces[2].p, "UN ALTRO PASSO... SU!", cR, 0.6)
				S.warn(P + d * 2, 4.5, 0.75, c)
			end },
			-- il materassino scatta e si srotola in avanti
			{ 2.15, function()
				if not u.alive then
					return
				end
				st.wob = 0
				S.anim(0.25, function(a)
					st.roll = 1 - a
					st.len = 9 * S.ease.out(a)
					st.tilt = -0.5 * a
				end)
				S.show("label", P + UP * 8, { tx = "SBRAAAM!", c = MAT, size = 1.4 })
				S.hit(u, P + d * 2, 4.5, 7 * k, { knock = 32, up = 12, fx = item.fx, bag = bag })
			end },
			{ 2.6, function()
				for i = 1, #pieces do
					S.fade(pieces[i].p, 0.4)
				end
				S.fade(roll, 0.3)
				S.fade(mat, 0.5)
				S.fade(pole, 0.4)
				S.fade(arrow, 0.4)
				S.fade(stripe, 0.4)
				S.fade(tip, 0.4)
				if u.alive then
					S.say(u.model, "...ANCORA 5 MINUTI!", cR, 0.7)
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
			backpack(ps, item)
		end,
	}
end
