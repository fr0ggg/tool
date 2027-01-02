-- ELIMINACODE (stella M, trap): le trappole del numerino restano a terra come sempre. In piu' accanto a te
-- spunta il distributore rosso col tabellone, "IL SUO NUMERO!", e sputa tre bigliettoni numerati che si
-- stampano per terra in fila, dal nemico fino a te. Poi la fila AVANZA: a ogni "DIN!" del tabellone il
-- nemico viene tirato al bigliettino dopo (ogni bigliettino si accende prima: e' l'avviso). Alla fine il
-- distributore sbuffa "SPORTELLO CHIUSO!" e gli spara addosso una raffica di numerini che lo respinge.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(215, 40, 45)
	local WHITE = Color3.fromRGB(245, 245, 240)
	local DARK = Color3.fromRGB(30, 30, 35)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cR = item.colors[1] or RED
			local cW = item.colors[2] or WHITE
			local c = G.fxColor(item.fx, cR)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local me = G.pos(u)
				local P = S.ground(e and G.pos(e) or (me + dir * 16))
				local d = G.flatDir(me, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local A = S.ground(me + d * 2 + side * 3)
				local L = 3.9
				local box = S.part({ size = Vector3.new(2, 3.2, 1.6), color = cR, life = L })
				local screen = S.part({ size = Vector3.new(2.4, 1, 0.4), color = DARK, life = L })
				local roll = S.part({ shape = "Cylinder", size = Vector3.new(1.8, 0.9, 0.9), color = cW, life = L })
				local st = { y = -3.4 }
				S.loop(function()
					if not box.Parent then
						return false
					end
					local cf = S.face(A + UP * (1.6 + st.y), d)
					box.CFrame = cf
					screen.CFrame = cf * CFrame.new(0, 2.2, 0)
					roll.CFrame = cf * CFrame.new(0, 0.4, -0.9)
					return S.alive(rec)
				end, L)
				S.anim(0.3, function(a)
					st.y = -3.4 * (1 - S.ease.back(a))
				end)
				S.say(screen, "IL SUO NUMERO!", cR, 0.9)
				-- tre bigliettoni per terra, dal nemico verso il distributore
				local gap = math.clamp(((A - P).Magnitude - 3) / 3, 1.5, 7)
				local spots, tickets = {}, {}
				for i = 1, 3 do
					spots[i] = S.ground(P - d * gap * (i - 1))
					local tk = S.part({ size = Vector3.new(2.8, 0.15, 1.6), color = cW, life = L })
					tickets[i] = tk
					tk.CFrame = CFrame.new(A + UP * 2)
					G.after(0.1 * i, function()
						if tk.Parent then
							S.fly(tk, tk.Position, spots[i] + UP * 0.1, 0.35, 4, function()
								if tk.Parent then
									tk.CFrame = S.face(spots[i] + UP * 0.1, d)
									S.say(tk, tostring(i), cR, 2.6 - 0.6 * i)
								end
							end, 1)
						end
					end, "eliminacode biglietto")
				end
				local function call(i, at)
					G.after(at - 0.65, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.warn(spots[i], 3, 0.65, c)
						if tickets[i].Parent then
							tickets[i].Material = Enum.Material.Neon
							tickets[i].Color = c
						end
					end, "eliminacode avviso")
					G.after(at, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(screen, "NUMERO " .. i .. "!", cR, 0.55)
						S.show("label", spots[i] + UP * 5, { tx = "DIN!", c = c, size = 0.9 })
						-- il colpo parte da dietro il bigliettino: la spinta tira il nemico verso la fila
						S.hit(u, spots[i] + d * 2.5, 4.2, 3 * k, { knock = 22, slow = 1, fx = item.fx, bag = rec })
						if tickets[i].Parent then
							S.fade(tickets[i], 0.3)
						end
					end, "eliminacode din")
				end
				call(1, 0.95)
				call(2, 1.6)
				call(3, 2.25)
				G.after(2.3, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.say(screen, "SPORTELLO CHIUSO!", cR, 1)
					S.warn(A + d * 7, 3.5, 0.6, c)
					S.warn(A + d * 13, 3.5, 0.6, c)
					S.anim(0.6, function(a)
						st.y = 0.3 * math.sin(a * 40)
					end)
				end, "eliminacode chiuso")
				G.after(2.9, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", A + UP * 5, { tx = "PFFT!", c = cW, size = 1.1 })
					for j = 1, 5 do
						local p = S.part({ size = Vector3.new(1.2, 0.1, 0.8), color = (j % 2 == 0) and cR or cW, life = 0.9 })
						local to = S.ground(A + d * 16 + side * ((j - 3) * 2.2)) + UP * 2
						S.fly(p, A + UP * 2, to, 0.35, 1, nil, 3)
					end
					S.cone(u, A, d, 18, 40, 7 * k, { knock = 30, up = 8, fx = item.fx, bag = rec })
				end, "eliminacode raffica")
				G.after(3.3, function()
					S.anim(0.4, function(a)
						st.y = -3.4 * a
					end)
				end, "eliminacode giu'")
			end, "eliminacode")
		end,
	}
end
