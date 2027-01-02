-- TUTORIAL (stella O, aura): tutto rallenta come nel livello di prova, come sempre. In piu' sul nemico parte
-- un tutorial onestissimo: prima una FRECCIA FANTASMA trasparente gli fa vedere la mossa, "GUARDA BENE...",
-- e solo dopo arriva la freccia vera che la ripete identica: "ADESSO SUL SERIO!" (prima una picchiata dall'alto,
-- "TOC!", poi una passata di lato lungo la striscia). Alla fine: "TUTORIAL COMPLETATO!" fra i coriandoli.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DOWN = Vector3.new(0, -1, 0)
	local GHOST = Color3.fromRGB(200, 235, 255)

	-- freccia piatta (asta + punta a rombo) che punta in giu' con la punta in "tip"
	local function arrow(col, transp, life, neon)
		return {
			S.part({ size = Vector3.new(1, 3.4, 0.5), color = col, transp = transp, neon = neon, life = life }),
			S.part({ size = Vector3.new(2.4, 2.4, 0.5), color = col, transp = transp, neon = neon, life = life }),
		}
	end
	local function place(ar, tip, side)
		ar[1].CFrame = CFrame.fromMatrix(tip - DOWN * 3.4, side, UP)
		ar[2].CFrame = CFrame.fromMatrix(tip - DOWN * 1.7, side, UP) * CFrame.Angles(0, 0, math.pi / 4)
	end

	local function lesson(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		local P = S.ground(e and G.pos(e) or S.front(u, 14))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local k = S.mul(item)
		local bag = { item = item }
		local cA = item.colors[1] or Color3.fromRGB(80, 170, 255)
		local c = G.fxColor(item.fx, cA)
		local L = 3.2
		local ghost = arrow(GHOST, 0.6, L, true)
		local real = arrow(cA, 0, L, false)
		local st = { g = P + UP * 14, r = P + UP * 40 }
		S.loop(function()
			if not ghost[1].Parent then
				return false
			end
			place(ghost, st.g, side)
			place(real, st.r, side)
			return u.alive
		end, L)
		S.show("label", P + UP * 10, { tx = "TUTORIAL 1/2", c = cA, size = 0.9 })
		S.say(P + UP * 8, "GUARDA BENE...", GHOST, 0.7)
		S.warn(P, 3.4, 1.3, c)
		local function drop(key, at, done)
			G.after(at, function()
				st[key] = P + UP * 14
				S.anim(0.25, function(a)
					st[key] = P + UP * (14 - 13.4 * a * a)
				end, done)
			end, "tutorial picchiata")
		end
		drop("g", 0.3, function()
			S.show("ring", P + UP * 0.5, { c = GHOST, r = 3.4, dur = 0.3 })
			S.anim(0.3, function(a)
				st.g = P + UP * (0.6 + 13.4 * a)
			end)
		end)
		local Q, A, B
		local seen = {}
		S.seq({
			{ 0.8, function()
				S.say(P + UP * 8, "ADESSO SUL SERIO!", cA, 0.6)
			end },
			{ 1.3, function()
				st.g = P + UP * 40
				st.r = P + UP * 0.6
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "TOC!", c = cA, size = 1.2 })
				S.fx("thud", { pos = P, r = 3.4 })
				S.hit(u, P, 3.4, 7 * k, { knock = 6, stun = 0.5, fx = item.fx, bag = bag })
			end },
			{ 1.5, function()
				if not u.alive then
					return
				end
				Q = S.ground((e and e.alive) and G.pos(e) or P)
				A = Q - side * 7 + UP * 1.5
				B = Q + side * 7 + UP * 1.5
				st.r = P + UP * 40
				S.show("label", Q + UP * 10, { tx = "TUTORIAL 2/2", c = cA, size = 0.9 })
				S.part({ size = Vector3.new(14, 0.08, 3.2), color = c, neon = true, transp = 0.55, cf = CFrame.fromMatrix(Q + UP * 0.06, side, UP), life = 1.0 })
				st.g = A
				S.anim(0.4, function(a)
					st.g = A:Lerp(B, a)
				end)
			end },
			{ 2.1, function()
				if not (u.alive and A) then
					return
				end
				st.g = P + UP * 40
				local prev = A
				S.anim(0.3, function(a)
					local cur = A:Lerp(B, a)
					st.r = cur
					S.sweep(u, prev, cur, 1.8, 6 * k, { knock = 16, fx = item.fx, bag = bag }, seen)
					prev = cur
				end)
			end },
			{ 2.55, function()
				if not u.alive then
					return
				end
				local at = Q or P
				S.show("label", at + UP * 8, { tx = "TUTORIAL COMPLETATO!", c = cA, size = 1.1 })
				S.show("confetti", at + UP * 5, { c = cA, c2 = GHOST, n = 14 })
				for i = 1, 2 do
					S.fade(ghost[i], 0.3)
					S.fade(real[i], 0.3)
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
				lesson(ps, item)
			end, "tutorial")
		end,
	}
end
