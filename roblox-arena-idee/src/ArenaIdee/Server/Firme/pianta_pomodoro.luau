-- PIANTA DI POMODORI (stella N, build): la piantina che spara pomodorini su chi si avvicina resta. In piu'
-- ai piedi del nemico spunta un germoglio che lo squadra da capo a piedi: "UN TUTORE PERFETTO!" (il
-- cerchio e' l'avviso). Il tralcio gli si arrampica addosso a spirale e lo tiene fermo come un paletto
-- dell'orto, poi sopra la sua testa sale la barra MATURAZIONE e tre pomodori crescono su di lui, da verdi
-- a rossi: "MATURI!"... e scoppiano tutti insieme: "SPLAT! PASSATA FRESCA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local VINE = Color3.fromRGB(60, 150, 55)
	local UNRIPE = Color3.fromRGB(140, 200, 70)
	local RED = Color3.fromRGB(225, 45, 35)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cV = item.colors[1] or VINE
			local cT = item.colors[2] or RED
			local c = G.fxColor(item.fx, cT)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local L = 3.3
				local N = 8
				local pts = {}
				for j = 0, N do
					local a = j * 0.95
					pts[j] = P + Vector3.new(math.cos(a), 0, math.sin(a)) * 1.9 + UP * (0.2 + j * 0.72)
				end
				local seg = {}
				for j = 1, N do
					seg[j] = S.part({ size = Vector3.new(0.45, 0.45, 1), color = cV, mat = "Grass", life = L })
				end
				local tom = {}
				local spotsT = { 3, 5, 7 }
				for i = 1, 3 do
					tom[i] = S.part({ shape = "Ball", size = Vector3.new(0.2, 0.2, 0.2), color = UNRIPE, life = L })
				end
				local st = { grow = 0, ripe = 0, drop = 0 }
				S.loop(function()
					if not seg[1].Parent then
						return false
					end
					local g = st.grow * N
					for j = 1, N do
						local f = math.clamp(g - (j - 1), 0, 1)
						local a, b = pts[j - 1], pts[j]
						local tip = a:Lerp(b, math.max(0.05, f))
						local len = (tip - a).Magnitude
						if st.grow < 1 then
							seg[j].Transparency = (f <= 0) and 1 or 0
						end
						seg[j].Size = Vector3.new(0.45, 0.45, math.max(0.1, len + 0.3))
						seg[j].CFrame = CFrame.lookAt((a + tip) / 2, tip)
					end
					for i = 1, 3 do
						local s = 0.2 + 1.5 * st.ripe
						local q = pts[spotsT[i]] + (pts[spotsT[i]] - P - UP * (pts[spotsT[i]].Y - P.Y)).Unit * 0.6
						tom[i].Size = Vector3.new(s, s, s)
						tom[i].Color = UNRIPE:Lerp(cT, st.ripe)
						tom[i].CFrame = CFrame.new(q - UP * st.drop * (q.Y - P.Y))
					end
					return S.alive(rec)
				end, L)
				S.warn(P, 3, 0.8, cV)
				S.say(P + UP * 3, "UN TUTORE PERFETTO!", cV, 0.8)
				S.fx("spawn", { pos = P, r = 2, c = cV })
				-- il tralcio si arrampica a spirale
				S.anim(0.9, function(a)
					st.grow = a
				end, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 8, { tx = "LEGATO!", c = cV, size = 1 })
					local _, list = S.hit(u, P, 3, 4 * k, { knock = 0, slow = 2, fx = item.fx, bag = rec })
					for i = 1, #(list or {}) do
						S.status(list[i].u, "glue", 1.5, 1, u)
					end
				end)
				-- la maturazione
				G.after(1.0, function()
					if not S.alive(rec) then
						return
					end
					S.show("meter", P + UP * 9, { tx = "MATURAZIONE", c = cT, dur = 1 })
					S.anim(1, function(a)
						st.ripe = a
					end)
				end, "pomodoro matura")
				G.after(2.0, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.say(P + UP * 8, "MATURI!", cT, 0.6)
					S.warn(P, 3.5, 0.6, c)
				end, "pomodoro maturi")
				G.after(2.6, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.anim(0.1, function(a)
						st.drop = a
					end)
					S.show("label", P + UP * 6, { tx = "SPLAT! PASSATA FRESCA!", c = cT, size = 1.2 })
					S.show("props", P + UP * 2, { mode = "ball", c = cT, c2 = Color3.fromRGB(255, 120, 90), n = 14, size = 0.5 })
					S.fx("blast", { pos = P, r = 3.5, c = cT })
					S.hit(u, P, 3.5, 9 * k, { knock = 26, up = 10, slow = 2, fx = item.fx, bag = rec })
				end, "pomodoro splat")
				G.after(2.8, function()
					for i = 1, 3 do
						S.remove(tom[i])
					end
					for j = 1, N do
						S.fade(seg[j], 0.4)
					end
				end, "pomodoro via")
			end, "pianta_pomodoro")
		end,
	}
end
