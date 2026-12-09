-- BUFF (stella G, potere): il potenziamento di squadra normale resta. In piu' cinque "+" verdi e dorati ti
-- girano attorno, "+1! +2! +3!...", e poi si fondono in un unico PIU' GIGANTE. Vola sopra il nemico (il
-- cerchio e' l'avviso) e gli piomba addosso: "PIU'!". Ma non e' finita: il "+" ruota di traverso e
-- diventa un "x": "PER DUE!", e lo colpisce di nuovo con il doppio della forza.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(80, 230, 110)
	local GOLD = Color3.fromRGB(255, 205, 70)
	local N = 5

	local function sign(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local green = item.colors[1] or GREEN
		local gold = item.colors[2] or GOLD
		local fxc = G.fxColor(item.fx, green)
		local L = 3.6
		-- i cinque "+" piccoli (due barre ciascuno)
		local small = {}
		for i = 1, N do
			local col = (i % 2 == 1) and green or gold
			small[i] = {
				S.part({ size = Vector3.new(1.6, 0.45, 0.45), color = col, neon = true, transp = 1, life = 1.6 }),
				S.part({ size = Vector3.new(0.45, 1.6, 0.45), color = col, neon = true, transp = 1, life = 1.6 }),
			}
			G.after((i - 1) * 0.15, function()
				if u.alive and small[i][1].Parent then
					small[i][1].Transparency = 0
					small[i][2].Transparency = 0
					S.show("label", G.pos(u) + UP * (5 + i * 0.6), { tx = "+" .. i .. "!", c = col, size = 0.6 })
				end
			end, "buff")
		end
		-- il "+" gigante
		local bigA = S.part({ size = Vector3.new(6, 1.5, 1.5), color = green, neon = true, transp = 1, life = L })
		local bigB = S.part({ size = Vector3.new(1.5, 6, 1.5), color = gold, neon = true, transp = 1, life = L })
		-- mode: "orbita" (attorno a te), "grande" (il + gigante in st.pos con rotazione st.rot)
		local st = { mode = "orbita", gather = 0, pos = G.pos(u) + UP * 6, rot = 0, spin = 0 }
		S.loop(function(dt, t)
			if not bigA.Parent then
				return false
			end
			if st.mode == "orbita" then
				if not (u.alive and u.root) then
					return false
				end
				local ctr = G.pos(u) + UP * 5
				for i = 1, N do
					local a = t * 3 + i * math.pi * 2 / N
					local r = 4 * (1 - st.gather)
					local p = ctr + Vector3.new(math.cos(a) * r, 1 + st.gather, math.sin(a) * r)
					local cf = CFrame.new(p) * CFrame.Angles(0, -a, 0)
					if small[i][1].Parent then
						small[i][1].CFrame = cf
						small[i][2].CFrame = cf
					end
				end
				st.pos = ctr + UP
			else
				local cam = (st.look and st.look.Magnitude > 0.1) and st.look or Vector3.new(0, 0, -1)
				local cf = CFrame.lookAt(st.pos, st.pos + cam) * CFrame.Angles(0, 0, st.rot) * CFrame.Angles(0, st.spin, 0)
				bigA.CFrame = cf
				bigB.CFrame = cf
			end
			return true
		end, L)
		S.anim(0.4, function(a)
			st.gather = a
		end)
		G.after(1.0, function()
			if not (u.alive and u.root) then
				return
			end
			for i = 1, N do
				S.fade(small[i][1], 0.15)
				S.fade(small[i][2], 0.15)
			end
			st.mode = "grande"
			bigA.Transparency = 0
			bigB.Transparency = 0
			S.show("sparkle", st.pos, { c = gold, n = 8 })
			local e = S.enemy(u, 45)
			if not e then
				S.show("confetti", st.pos, { c = green, c2 = gold, n = 12 })
				S.fade(bigA, 0.4)
				S.fade(bigB, 0.4)
				return
			end
			local P = S.ground(G.pos(e))
			st.look = G.flatDir(G.pos(u), P)
			S.warn(P, 4.5, 1.6, fxc)
			S.say(u.model, "PIU' FORZA!", gold, 0.6)
			local from = st.pos
			local over = P + UP * 9
			S.anim(0.4, function(a)
				st.pos = from:Lerp(over, S.ease.inOut(a)) + UP * math.sin(a * math.pi) * 3
				st.spin = a * math.pi * 2
			end)
			S.seq({
				{ 0.6, function()
					if not u.alive then
						return
					end
					S.anim(0.15, function(a)
						st.pos = over:Lerp(P + UP * 2.5, a * a)
					end, function()
						if not u.alive then
							return
						end
						S.show("label", P + UP * 6, { tx = "PIU'!", c = green, size = 1.2 })
						S.fx("thud", { pos = P, r = 3 })
						S.hit(u, P, 4.5, 5 * k, { knock = 4, fx = item.fx, bag = bag })
					end)
				end },
				{ 1.0, function()
					if not u.alive then
						return
					end
					-- il + si gira di traverso e diventa un "x"
					local p0 = st.pos
					S.anim(0.35, function(a)
						st.pos = p0 + UP * (3 * math.sin(a * math.pi * 0.5))
						st.rot = (math.pi / 4) * S.ease.back(a)
					end)
					S.say(p0 + UP * 5, "PER DUE!", gold, 0.6)
					S.warn(P, 4.5, 0.75, gold)
				end },
				{ 1.75, function()
					if not u.alive then
						return
					end
					local p0 = st.pos
					S.anim(0.12, function(a)
						st.pos = p0:Lerp(P + UP * 2.5, a * a)
					end, function()
						if not u.alive then
							return
						end
						S.show("label", P + UP * 7, { tx = "x2!", c = gold, size = 1.5 })
						S.show("ring", P + UP * 0.3, { c = gold, r = 5, dur = 0.4 })
						S.shake(P, 0.6)
						S.hit(u, P, 4.5, 10 * k, { knock = 30, up = 14, fx = item.fx, bag = bag })
						S.fade(bigA, 0.5)
						S.fade(bigB, 0.5)
					end)
				end },
			})
		end, "buff")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			sign(ps, item)
		end,
	}
end
