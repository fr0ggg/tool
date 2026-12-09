-- NASTRO BIADESIVO (stella N, trap): le strisce che incollano restano. In piu' sotto il nemico si srotola
-- una striscia gigante di biadesivo con sopra la sua pellicola rossa (il cerchio e' l'avviso): lui resta
-- incollato, "INCOLLATO!". Poi la pellicola comincia a staccarsi da sola da un capo, ma tiene duro:
-- "NON SI STACCA..." strattone, "...NON SI STACCA!" altro strattone. Al terzo "SCRRRAP!" viene via di
-- colpo e, siccome anche lei e' appiccicosa, si porta il nemico in aria con se'.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 245, 240)
	local RED = Color3.fromRGB(215, 50, 50)
	local N = 8
	local LEN = 10

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cW = item.colors[1] or WHITE
			local cR = item.colors[2] or RED
			local c = G.fxColor(item.fx, cR)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.3
				local A = P - side * (LEN / 2)
				local st = { len = 0, pp = 0, hand = A + UP * 0.5 }
				local base = S.part({ size = Vector3.new(3, 0.2, 0.1), color = cW, life = L })
				local roll = S.part({ shape = "Cylinder", size = Vector3.new(3.2, 1.6, 1.6), color = cW, life = 0.5 })
				local seg = {}
				for i = 1, N do
					seg[i] = S.part({ size = Vector3.new(3, 0.12, LEN / N + 0.05), color = cR, transp = 1, life = L })
				end
				S.loop(function()
					if not base.Parent then
						return false
					end
					base.Size = Vector3.new(3, 0.2, math.max(0.1, st.len))
					base.CFrame = CFrame.lookAt(A + side * (st.len / 2) + UP * 0.1, A + side * LEN + UP * 0.1)
					if roll.Parent then
						roll.CFrame = CFrame.lookAt(A + side * st.len + UP * 0.8, A + side * st.len + UP * 0.8 + side) * CFrame.Angles(st.len, 0, 0)
					end
					-- la pellicola: staccata fino a pp (va verso la "mano"), il resto e' piatto
					local peel = A + side * st.pp + UP * 0.28
					for i = 1, N do
						local s = (i - 0.5) * LEN / N
						local p, nxt
						if s >= st.pp or st.pp < 0.05 then
							p = A + side * s + UP * 0.28
							nxt = p + side
						else
							local a = (st.pp - s) / st.pp
							p = peel:Lerp(st.hand, a)
							nxt = peel:Lerp(st.hand, math.min(1, a + 0.1))
							if (nxt - p).Magnitude < 0.01 then
								nxt = p + UP
							end
						end
						local tg = (nxt - p).Unit
						seg[i].CFrame = CFrame.fromMatrix(p, d, tg:Cross(d), tg)
					end
					return S.alive(rec)
				end, L)
				-- si srotola sotto di lui
				S.warn(P, 4, 0.9, c)
				S.say(P + UP * 5, "OCCHIO AI PIEDI!", c, 0.6)
				S.anim(0.5, function(a)
					st.len = LEN * a
				end, function()
					for i = 1, N do
						seg[i].Transparency = 0
					end
				end)
				G.after(0.9, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 6, { tx = "INCOLLATO!", c = cW, size = 1 })
					local _, list = S.hit(u, P, 4, 3 * k, { knock = 0, fx = item.fx, bag = rec })
					for i = 1, #(list or {}) do
						S.status(list[i].u, "glue", 2.2, 1, u)
					end
					-- la pellicola comincia a staccarsi
					S.anim(0.4, function(a)
						st.pp = 3 * a
						st.hand = (A + UP * 0.5):Lerp(A - side * 1.5 + UP * 5, a)
					end)
				end, "biadesivo incolla")
				local tugs = { { 1.45, "NON SI STACCA..." }, { 2.0, "...NON SI STACCA!" } }
				for n = 1, 2 do
					G.after(tugs[n][1], function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(A + UP * 7, tugs[n][2], c, 0.5)
						local h0 = st.hand
						S.anim(0.3, function(a)
							st.hand = h0 + UP * (2.5 * math.sin(a * math.pi)) - side * (1.2 * math.sin(a * math.pi))
							st.pp = 3 + n * 0.6 * math.sin(a * math.pi)
						end)
						S.hit(u, P, 4, 2 * k, { knock = 0, stun = 0.3, fx = item.fx, bag = rec })
						if n == 2 then
							S.warn(P, 4.5, 0.65, c)
						end
					end, "biadesivo strattone")
				end
				G.after(2.65, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 7, { tx = "SCRRRAP!", c = c, size = 1.3 })
					S.show("sparkle", P + UP, { c = cW, n = 8 })
					S.hit(u, P, 4.5, 8 * k, { knock = 10, up = 34, fx = item.fx, bag = rec })
					local h0 = st.hand
					S.anim(0.2, function(a)
						st.pp = 3 + (LEN - 3) * a
						st.hand = h0 + UP * (9 * a) + side * (LEN * 0.6 * a)
					end, function()
						for i = 1, N do
							S.fade(seg[i], 0.4)
						end
					end)
					S.fade(base, 0.6)
				end, "biadesivo strappo")
			end, "biadesivo")
		end,
	}
end
