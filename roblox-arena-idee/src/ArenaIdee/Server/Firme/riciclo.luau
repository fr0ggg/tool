-- RICICLO (stella N, throw): le tre frecce boomerang che rubano vita restano. In piu' attorno al nemico si
-- stampa a terra il SIMBOLO DEL RICICLO gigante e le tre frecce si mettono a correre in tondo come un
-- nastro trasportatore: "SI DIFFERENZIA!". A ogni giro chi e' dentro prende un "DING!", poi le frecce si
-- stringono al centro: "COMPATTATO!". Infine tornano da te portandoti la vita riciclata: "RIGENERATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)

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
			local cA = item.colors[1] or Color3.fromRGB(40, 170, 70)
			local cB = item.colors[2] or Color3.fromRGB(140, 230, 120)
			local c = G.fxColor(item.fx, cA)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 16))
				local L = 3.4
				local arrows = {}
				for i = 1, 3 do
					arrows[i] = {
						S.part({ size = Vector3.new(0.6, 0.5, 3.6), color = (i == 2) and cB or cA, life = L }),
						S.part({ shape = "Wedge", size = Vector3.new(0.6, 1.8, 1.8), color = (i == 2) and cB or cA, life = L }),
					}
				end
				-- corner = vertice del triangolo; s = posizione lungo il giro; R = grandezza; y = altezza
				local st = { s = 0, speed = 0.6, R = 6, y = 0.4, home = nil }
				local function corner(j)
					local a = (j % 3) * math.pi * 2 / 3
					return P + Vector3.new(math.cos(a), 0, math.sin(a)) * st.R + UP * st.y
				end
				S.loop(function(dt)
					if not arrows[1][1].Parent then
						return false
					end
					st.s = st.s + dt * st.speed
					for i = 1, 3 do
						local q = st.s + (i - 1)
						local j = math.floor(q)
						local f = q - j
						local a, b = corner(j), corner(j + 1)
						local pos = a:Lerp(b, 0.15 + 0.55 * f)
						if st.home then
							pos = pos:Lerp(st.home, st.homeA)
						end
						local look = CFrame.lookAt(pos, pos + (b - a))
						arrows[i][1].CFrame = look
						arrows[i][2].CFrame = look * CFrame.new(0, 0, -2.6) * CFrame.Angles(math.pi / 2, 0, 0)
					end
					return S.alive(rec)
				end, L)
				S.fx("spawn", { c = cA, pos = P, r = 6 })
				S.say(P + UP * 6, "SI DIFFERENZIA!", cA, 0.9)
				S.warn(P, 6, 1.9, c)
				S.anim(0.6, function(a)
					st.speed = 0.6 + 2.4 * a
				end)
				for i = 1, 3 do
					S.seq({ { 0.4 + i * 0.5, function()
						if S.alive(rec) and u.alive then
							S.show("label", P + UP * (4 + i), { tx = "DING!", c = cB, size = 0.9 })
							S.hit(u, P, 6, 3 * k, { knock = 0, slow = 0.5, fx = item.fx, bag = rec })
						end
					end } })
				end
				S.seq({
					{ 1.95, function()
						S.warn(P, 3, 0.6, c)
						S.anim(0.55, function(a)
							st.R = 6 - 5 * S.ease.inOut(a)
							st.y = 0.4 + 1.5 * a
						end)
					end },
					{ 2.55, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "COMPATTATO!", c = cA, size = 1.3 })
						S.fx("pulse", { c = cA, pos = P + UP, r = 4 })
						local n = S.hit(u, P, 3, 9 * k, { knock = 10, up = 12, stun = 0.4, fx = item.fx, bag = rec })
						st.home = G.pos(u) + UP * 2
						st.homeA = 0
						S.anim(0.5, function(a)
							st.homeA = a
							if u.alive then
								st.home = G.pos(u) + UP * 2
							end
						end, function()
							if not u.alive then
								return
							end
							if n > 0 then
								G.heal(u, 6 * k, u)
							end
							S.fx("heal", { amt = math.floor(6 * k), pos = G.pos(u) + UP * 3 })
							S.show("glyphs", G.pos(u), { tx = "♻", c = cB, n = 3, mode = "orbit" })
							S.say(u.model, "RIGENERATO!", cB, 0.7)
						end)
					end },
				})
			end, "riciclo giro")
		end,
	}
end
