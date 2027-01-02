-- FILO INTERDENTALE (stella S, shoot): il filo che aggancia e tira a te resta. Al primo colpo e poi ogni cinque
-- il filo alla menta ha voglia di giocare al RIPIGLINO, il gioco delle figure di spago: due manine verdi lo
-- tendono a quadrato attorno al nemico, "LA CULLA!" (il cerchio avvisa), poi lo girano e lo stringono a rombo,
-- "IL DIAMANTE!", con le corde incrociate che gli passano addosso. Alla fine tirano i due capi come un
-- elastico, "TESO... TESO...", e lo lasciano andare: "TWANG!", il filo schiocca e lo sbalza via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MINT = Color3.fromRGB(150, 235, 200)
	local WHITE = Color3.fromRGB(245, 250, 250)

	local function cradle(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or WHITE
		local cM = item.colors[2] or MINT
		local c = G.fxColor(item.fx, cM)
		local L = 3
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local hands = {}
		for i = 1, 2 do
			hands[i] = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = cM, life = L })
		end
		local strings = {}
		for i = 1, 6 do
			strings[i] = S.part({ size = Vector3.new(0.12, 0.12, 1), color = cS, neon = true, life = L })
		end
		-- r = grandezza della figura, rot = rotazione, flat = 0 quadrato .. 1 tutto in linea, back = tirato verso di te
		local st = { r = 0.3, rot = 0, flat = 0, back = 0, buzz = 0 }
		local function seg(p, a, b)
			local v = b - a
			p.Size = Vector3.new(0.12, 0.12, math.max(0.2, v.Magnitude))
			p.CFrame = CFrame.lookAt((a + b) / 2, b)
		end
		S.loop(function(dt, t)
			if not hands[1].Parent then
				return false
			end
			local C = P + UP * 2.6 - d * st.back
			local pts = {}
			for i = 1, 4 do
				local an = st.rot + (i - 1) * math.pi / 2 + math.pi / 4
				local q = side * math.cos(an) + d * math.sin(an) * (1 - st.flat)
				pts[i] = C + q * st.r + UP * math.sin(t * 40 + i) * st.buzz
			end
			for i = 1, 4 do
				seg(strings[i], pts[i], pts[i % 4 + 1])
			end
			seg(strings[5], pts[1], pts[3])
			seg(strings[6], pts[2], pts[4])
			hands[1].CFrame = CFrame.new(C + side * (st.r + 0.8))
			hands[2].CFrame = CFrame.new(C - side * (st.r + 0.8))
			return u.alive
		end, L)
		S.show("bubble", u, { tx = "GIOCHIAMO AL RIPIGLINO?", c = cM })
		S.anim(0.35, function(a)
			st.r = 0.3 + 4.2 * S.ease.back(a)
		end)
		S.warn(P, 4.5, 0.75, c)
		S.seq({
			{ 0.3, function()
				S.show("label", P + UP * 7, { tx = "LA CULLA!", c = cM, size = 0.9 })
			end },
			{ 0.75, function()
				if not u.alive then
					return
				end
				S.anim(0.3, function(a)
					st.rot = a * math.pi / 4
					st.r = 4.5 - 1.5 * a
				end)
				S.show("label", P + UP * 7, { tx = "IL DIAMANTE!", c = cS, size = 1 })
				S.hit(u, P, 3.5, 3 * k, { knock = 2, slow = 1.2, fx = item.fx, bag = bag })
				S.warn(P, 5, 0.85, c)
			end },
			{ 1.1, function()
				S.say(P + UP * 6, "TESO... TESO...", cM, 0.7)
				S.anim(0.5, function(a)
					st.flat = S.ease.out(a)
					st.r = 3 + 2 * a
					st.back = 1.5 * a
					st.buzz = 0.05 * a
				end)
			end },
			{ 1.6, function()
				S.anim(0.1, function(a)
					st.back = 1.5 - 4 * a
				end)
			end },
			{ 1.65, function()
				if not u.alive then
					return
				end
				st.buzz = 0.6
				S.show("label", P + UP * 7, { tx = "TWANG!", c = c, size = 1.4 })
				S.show("ring", P + UP * 2, { c = cM, r = 6 })
				S.shake(P, 0.3)
				S.hit(u, P - d * 2, 5.5, 8 * k, { knock = 40, up = 10, fx = item.fx, bag = bag })
				S.anim(0.6, function(a)
					st.buzz = 0.6 * (1 - a)
				end)
			end },
			{ 2.4, function()
				for i = 1, 6 do
					S.fade(strings[i], 0.4)
				end
				S.fade(hands[1], 0.4)
				S.fade(hands[2], 0.4)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 then
				return
			end
			G.after(0.1, function()
				cradle(ps, item)
			end, "filo_interdentale")
		end,
	}
end
