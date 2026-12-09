-- CINTURA NERA (stella R, melee): il calcio rotante da maestro resta. Al primo colpo e poi ogni quattro
-- parte l'ESAME DI CINTURA... per il nemico! Sopra di lui compare una cintura bianca ad anello che scende
-- alla vita (il cerchio e' l'avviso) e si stringe da sola: "GIALLA!", "VERDE!", cambiando colore a ogni
-- stretta. All'ultima diventa nera, si annoda da sola con un fiocco enorme, "NODO DA MAESTRO!", e lo fa
-- girare come una trottola in aria. Tu ti inchini soddisfatto: "PROMOSSO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local N = 8
	local GRADES = {
		{ "GIALLA!", Color3.fromRGB(250, 220, 50) },
		{ "VERDE!", Color3.fromRGB(70, 180, 80) },
	}

	local function go(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cBlack = item.colors[1] or Color3.fromRGB(25, 25, 25)
		local c = G.fxColor(item.fx, Color3.fromRGB(240, 240, 240))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local L = 3
		local seg = {}
		for i = 1, N do
			seg[i] = S.part({ size = Vector3.new(0.25, 0.6, 2), color = Color3.new(1, 1, 1), mat = "Fabric", life = L })
		end
		local knot = S.part({ size = Vector3.new(2.2, 1.1, 0.5), color = cBlack, mat = "Fabric", transp = 1, life = L })
		local st = { r = 3.5, y = 8, spin = 0 }
		S.loop(function()
			if not seg[1].Parent then
				return false
			end
			local C = P + UP * st.y
			local len = 2 * math.pi * st.r / N * 1.15
			for i = 1, N do
				local a = (i / N) * math.pi * 2 + st.spin
				local pos = C + Vector3.new(math.cos(a), 0, math.sin(a)) * st.r
				local tan = Vector3.new(-math.sin(a), 0, math.cos(a))
				seg[i].Size = Vector3.new(0.25, 0.6, len)
				seg[i].CFrame = CFrame.lookAt(pos, pos + tan)
			end
			local front = C - d * (st.r + 0.3)
			knot.CFrame = S.face(front, d) * CFrame.Angles(0, 0, st.spin * 3)
			return true
		end, L)
		local function paint(col)
			for i = 1, N do
				seg[i].Color = col
			end
		end
		S.say(u.model, "ESAME DI CINTURA!", cBlack, 0.7)
		S.warn(P, 3, 1.3, c)
		S.anim(0.4, function(a)
			st.y = 8 - 5.8 * S.ease.out(a)
		end)
		local function cinch(i, t0)
			G.after(t0, function()
				local r0 = st.r
				S.anim(0.12, function(a)
					st.r = r0 + (1.5 - r0) * a
				end, function()
					if not u.alive then
						return
					end
					paint(GRADES[i][2])
					S.show("label", P + UP * 5.5, { tx = GRADES[i][1], c = GRADES[i][2], size = 0.9 })
					S.hit(u, P, 3, 3 * k, { knock = 0, slow = 1, fx = item.fx, bag = bag })
					G.after(0.12, function()
						S.anim(0.12, function(a)
							st.r = 1.5 + 1.3 * a
						end)
					end, "cintura allenta")
				end)
			end, "cintura stretta")
		end
		cinch(1, 0.8)
		cinch(2, 1.25)
		G.after(1.2, function()
			S.warn(P, 3, 0.75, c)
		end, "cintura avviso")
		G.after(1.8, function()
			local r0 = st.r
			S.anim(0.15, function(a)
				st.r = r0 + (1.4 - r0) * a
			end, function()
				if not u.alive then
					return
				end
				paint(cBlack)
				knot.Transparency = 0
				S.show("label", P + UP * 6, { tx = "NODO DA MAESTRO!", c = cBlack, size = 1.2 })
				S.show("confetti", P + UP * 3, { c = cBlack, c2 = Color3.new(1, 1, 1), n = 20 })
				S.hit(u, P, 3, 8 * k, { knock = 10, up = 14, stun = 0.5, fx = item.fx, bag = bag })
				S.anim(0.7, function(a)
					st.spin = a * math.pi * 6
					st.y = 2.2 + 6 * S.ease.out(a)
				end, function()
					for i = 1, N do
						S.fade(seg[i], 0.3)
					end
					S.fade(knot, 0.3)
				end)
				S.say(u.model, "PROMOSSO!", cBlack, 0.7)
			end)
		end, "cintura nodo")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.beltT or 0) then
				return
			end
			w.beltT = G.now() + 3.2
			G.after(0.1, function()
				go(ps, item)
			end, "cintura_nera")
		end,
	}
end
