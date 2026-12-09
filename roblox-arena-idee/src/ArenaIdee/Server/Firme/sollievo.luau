-- SOLLIEVO (stella O, buff): "fiuuu, meno male!" e ti torna un bel po' di vita, come sempre. In piu' si
-- vede il PESO che avevi sulle spalle: un pesone di ferro pieno di "?!" che ti schiacciava. Fai un gran
-- sospiro di sollievo, "FIUUU!", ti asciughi la goccia di sudore e il peso si stacca e vola via leggero...
-- fino sopra il nemico (il cerchio avvisa). "TONF!": glielo molli in testa, rimbalza una volta, "TONF!",
-- e si sbriciola in tanti piccoli punti di domanda. "TIENILO TU!"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local IRON = Color3.fromRGB(80, 80, 90)
	local MINT = Color3.fromRGB(150, 235, 170)
	local PINK = Color3.fromRGB(255, 160, 190)
	local SWEAT = Color3.fromRGB(140, 200, 255)

	local function relief(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cM = item.colors[1] or MINT
		local cP = item.colors[2] or PINK
		local c = G.fxColor(item.fx, cM)
		local L = 3.6
		local body = S.part({ size = Vector3.new(3.4, 2.4, 3.4), color = IRON, mat = "Metal", life = L })
		local top = S.part({ size = Vector3.new(2.4, 0.6, 2.4), color = IRON, mat = "Metal", life = L })
		local hA = S.part({ size = Vector3.new(0.4, 1.2, 0.4), color = IRON, mat = "Metal", life = L })
		local hB = S.part({ size = Vector3.new(0.4, 1.2, 0.4), color = IRON, mat = "Metal", life = L })
		local hC = S.part({ size = Vector3.new(1.8, 0.4, 0.4), color = IRON, mat = "Metal", life = L })
		local st = { pos = G.pos(u) + UP * 4.2, spin = 0, ride = true, wob = 0.3 }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			if st.ride and u.alive then
				st.pos = G.pos(u) + UP * (4.2 + math.abs(math.sin(t * 5)) * 0.15)
			end
			local cf = CFrame.new(st.pos) * CFrame.Angles(math.sin(t * 6) * st.wob * 0.2, st.spin, math.cos(t * 5) * st.wob * 0.2)
			body.CFrame = cf
			top.CFrame = cf * CFrame.new(0, 1.5, 0)
			hA.CFrame = cf * CFrame.new(-0.7, 2.3, 0)
			hB.CFrame = cf * CFrame.new(0.7, 2.3, 0)
			hC.CFrame = cf * CFrame.new(0, 2.9, 0)
			return true
		end, L)
		S.say(u.model, "UFF... CHE PESO...", IRON, 0.5)
		S.show("glyphs", G.pos(u) + UP * 5, { tx = "?!", c = cP, n = 5, mode = "spin" })
		local e, P
		S.seq({
			{ 0.5, function()
				if not u.alive then
					return
				end
				S.say(u.model, "FIUUU!", cM, 0.7)
				S.fx("poof", { c = cM, pos = G.pos(u) + UP * 2, r = 2 })
				S.fx("heal", { amt = 0, pos = G.pos(u) + UP * 3 })
				local drop = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.7, 0.5), color = SWEAT, mat = "Glass", life = 0.6 })
				S.fly(drop, G.pos(u) + UP * 2.2, G.pos(u) + u.root.CFrame.RightVector * 3, 0.5, 2)
				st.ride = false
				st.wob = 1
				e = S.enemy(u, 50)
				P = S.ground(e and G.pos(e) or S.front(u, 14))
				local from = st.pos
				S.anim(0.9, function(a)
					st.pos = from:Lerp(P + UP * 12, S.ease.inOut(a)) + UP * (math.sin(a * math.pi) * 2)
					st.spin = a * 2
				end)
			end },
			{ 1.0, function()
				if not u.alive then
					return
				end
				P = S.ground(e and e.alive and G.pos(e) or P)
				S.warn(P, 4, 0.9, c)
				S.say(P + UP * 15, "TIENILO TU!", cP, 0.6)
			end },
			{ 1.7, function()
				local from = st.pos
				st.wob = 0
				S.anim(0.2, function(a)
					st.pos = from:Lerp(P + UP * 1.4, a * a)
				end)
			end },
			{ 1.9, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "TONF!", c = IRON, size = 1.3 })
				S.fx("thud", { pos = P, r = 4 })
				S.shake(P, 0.6)
				S.hit(u, P, 4, 9 * k, { knock = 12, stun = 0.6, fx = item.fx, bag = bag })
				-- rimbalza di lato e ricade
				local Q = P + G.flatDir(G.pos(u), P) * 3
				S.warn(Q, 3, 0.55, c)
				S.fly(body, P + UP * 1.4, Q + UP * 1.4, 0.55, 4)
				local from = st.pos
				S.anim(0.55, function(a)
					st.pos = from:Lerp(Q + UP * 1.4, a) + UP * (4 * 4 * a * (1 - a))
					st.spin = 2 + a * 1.5
				end, function()
					if not u.alive then
						return
					end
					S.show("label", Q + UP * 5, { tx = "TONF!", c = IRON, size = 1 })
					S.hit(u, Q, 3, 4 * k, { knock = 20, fx = item.fx, bag = bag })
					for _, p in ipairs({ body, top, hA, hB, hC }) do
						S.fade(p, 0.25)
					end
					S.show("props", Q + UP * 2, { mode = "cube", c = IRON, c2 = cP, n = 10, size = 0.5 })
					S.show("glyphs", Q + UP * 3, { tx = "?", c = cP, n = 8, mode = "burst" })
					S.show("sparkle", G.pos(u) + UP * 3, { c = cM, n = 8 })
					S.say(u.model, "MENO MALE!", cM, 0.7)
				end)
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
				relief(ps, item)
			end, "sollievo")
		end,
	}
end
