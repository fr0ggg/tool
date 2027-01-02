-- PEDANA DI SALTO (stella M, trappola): le tue due pedane a molla restano. In piu' sotto i piedi del nemico
-- sbuca una TERZA PEDANA, tutta impaziente: la molla si schiaccia "TIC... TIC..." (il cerchio e' l'avviso) e
-- poi "BOING!" lo spara in cielo. Quando ricade la pedana e' ancora li': si ricarica e "BOING-BOING!" lo
-- rilancia piu' in alto. Alla fine si sgonfia tutta soddisfatta: "PFFFT...".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 210, 40)
	local BLACK = Color3.fromRGB(30, 30, 30)
	local STEEL = Color3.fromRGB(180, 180, 190)
	local NC = 3

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cY = item.colors[1] or YELLOW
			local c = G.fxColor(item.fx, cY)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local L = 3.4
				local flat = CFrame.new(P) * CFrame.Angles(0, 0, math.pi / 2)
				S.part({ shape = "Cylinder", size = Vector3.new(0.3, 4.6, 4.6), color = BLACK, cf = flat * CFrame.new(0.15, 0, 0), life = L })
				local pad = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 4, 4), color = cY, life = L })
				local stripe = S.part({ size = Vector3.new(3.6, 0.52, 0.6), color = BLACK, life = L })
				local coils = {}
				for i = 1, NC do
					coils[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 2.6, 2.6), color = STEEL, mat = "Metal", life = L })
				end
				local st = { h = 0, w = 1 }
				S.loop(function()
					if not pad.Parent then
						return false
					end
					local top = P + UP * (0.4 + st.h)
					pad.CFrame = CFrame.new(top) * CFrame.Angles(0, 0, math.pi / 2)
					pad.Size = Vector3.new(0.5, 4 * st.w, 4 * st.w)
					stripe.CFrame = CFrame.new(top + UP * 0.02)
					for i = 1, NC do
						coils[i].CFrame = CFrame.new(P + UP * (0.3 + st.h * i / (NC + 1))) * CFrame.Angles(0, 0, math.pi / 2)
					end
					return S.alive(rec)
				end, L)
				S.fx("uproot", { pos = P, r = 2.5 })
				S.anim(0.25, function(a)
					st.h = 1.6 * S.ease.back(a)
				end)
				-- molla che si carica, poi scatta
				local function launch(n, dmg, up)
					S.warn(P, 4, 0.75, c)
					S.say(pad, (n == 1) and "TIC... TIC..." or "ANCORA!", cY, 0.6)
					S.anim(0.6, function(a)
						st.h = 1.6 - 1.3 * a
					end)
					G.after(0.75, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.1, function(a)
							st.h = 0.3 + 2.8 * a
						end, function()
							S.anim(0.3, function(a)
								st.h = 3.1 - 1.5 * a
							end)
						end)
						S.show("label", P + UP * 6, { tx = (n == 1) and "BOING!" or "BOING-BOING!", c = c, size = 1 + n * 0.2 })
						S.show("ring", P + UP * 0.5, { c = cY, r = 4 })
						S.hit(u, P, 4, dmg * k, { knock = 6, up = up, fx = item.fx, bag = rec })
					end, "pedana_salto boing")
				end
				launch(1, 7, 26)
				G.after(1.45, function()
					if S.alive(rec) and u.alive then
						launch(2, 9, 34)
					end
				end, "pedana_salto ancora")
				G.after(2.75, function()
					S.say(pad, "PFFFT...", cY, 0.7)
					S.show("smoke", P + UP, { c = STEEL, n = 4 })
					S.anim(0.5, function(a)
						st.h = 1.6 * (1 - a)
						st.w = 1 + 0.4 * a
					end)
				end, "pedana_salto sgonfia")
			end, "pedana_salto")
		end,
	}
end
