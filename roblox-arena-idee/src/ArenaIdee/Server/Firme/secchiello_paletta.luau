-- SECCHIELLO E PALETTA (stella P, throw): il lancio del secchiello resta. In piu' un secchiello gigante vola
-- ad arco sul nemico (il cerchio e' l'avviso) e gli si rovescia in testa: "TONF!", lui non vede piu' niente.
-- Arriva svolazzando la paletta e batte sul fondo come chi fa le formine: "TOC! TOC! TOC!", lui rintrona
-- li' sotto. Poi la paletta solleva il secchiello: "TORTA PERFETTA!" e lui esce barcollando, tutto sabbia.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SAND = Color3.fromRGB(230, 200, 140)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.3
			rec.expires = G.now() + 4.3
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cB = item.colors[1] or Color3.fromRGB(230, 50, 50)
			local cP = item.colors[2] or Color3.fromRGB(250, 210, 50)
			local c = G.fxColor(item.fx, cB)
			local L = 4
			-- secchiello: corpo, bordo, manico; paletta: manico e pala
			local body = S.part({ shape = "Cylinder", size = Vector3.new(4, 4.4, 4.4), color = cB, life = L })
			local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 5, 5), color = cB, life = L })
			local sand = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 4.3, 4.3), color = SAND, mat = "Sand", life = L })
			local stick = S.part({ size = Vector3.new(0.5, 4, 0.5), color = cP, life = L })
			local blade = S.part({ size = Vector3.new(2.4, 0.3, 2.6), color = cP, life = L })
			local st = { b = G.pos(u) + UP * 4, flip = 0, s = G.pos(u) + UP * 9, tilt = 0, show = false }
			S.loop(function(dt, t)
				if not body.Parent then
					return false
				end
				-- flip 0 = dritto (bocca in su), 1 = capovolto
				local cf = CFrame.new(st.b) * CFrame.Angles(st.flip * math.pi, 0, 0)
				body.CFrame = cf * CFrame.Angles(0, 0, math.pi / 2)
				rim.CFrame = cf * CFrame.new(0, 2, 0) * CFrame.Angles(0, 0, math.pi / 2)
				sand.CFrame = cf * CFrame.new(0, 2.05, 0) * CFrame.Angles(0, 0, math.pi / 2)
				sand.Transparency = (st.flip > 0.5) and 1 or 0
				local scf = CFrame.new(st.s) * CFrame.Angles(st.tilt, 0, 0)
				stick.CFrame = scf * CFrame.new(0, 2, 0)
				blade.CFrame = scf * CFrame.new(0, -0.1, 0)
				stick.Transparency = st.show and 0 or 1
				blade.Transparency = st.show and 0 or 1
				return S.alive(rec)
			end, L)
			local P
			S.seq({
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 55)
					P = S.ground(e and G.pos(e) or spot)
					S.warn(P, 4, 0.95, c)
					S.say(body, "OPLA'!", cP, 0.6)
					local from = st.b
					S.anim(0.9, function(a)
						st.b = from:Lerp(P + UP * 2.2, a) + UP * math.sin(a * math.pi) * 12
						st.flip = a
					end)
				end },
				{ 1.15, function()
					if not (P and S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 7, { tx = "TONF!", c = cB, size = 1.3 })
					S.show("smoke", P, { c = SAND, n = 5 })
					local n, list = S.hit(u, P, 4, 7 * k, { knock = 0, fx = item.fx, bag = rec })
					for i = 1, #list do
						S.status(list[i].u, "confuse", 2.2)
					end
					st.show = true
					st.s = P + UP * 12
					S.warn(P, 3.5, 0.6, cP)
				end },
			})
			-- tre colpi di paletta sul fondo: la paletta si alza (avviso) e batte
			for i = 1, 3 do
				local t0 = 1.75 + (i - 1) * 0.45
				S.seq({
					{ t0 - 0.3, function()
						if P and S.alive(rec) then
							S.anim(0.25, function(a)
								st.s = P + UP * (4.9 + 2.5 * a)
								st.tilt = -0.6 * a
							end)
						end
					end },
					{ t0, function()
						if not (P and S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.08, function(a)
							st.s = P + UP * (7.4 - 2.5 * a)
							st.tilt = -0.6 * (1 - a)
						end)
						S.show("label", P + UP * (8 + i), { tx = "TOC!", c = cP, size = 0.8 + i * 0.15 })
						S.hit(u, P, 3.5, 3 * k, { knock = 0, stun = 0.35, fx = item.fx, bag = rec })
					end },
				})
			end
			S.seq({
				{ 3.0, function()
					if not P then
						return
					end
					local from = st.b
					S.anim(0.4, function(a)
						st.b = from + UP * 6 * S.ease.out(a)
						st.s = st.b + UP * 3
					end)
					S.say(P + UP * 3, "TORTA PERFETTA!", cP, 0.8)
					S.show("props", P + UP * 1, { c = SAND, n = 8, mode = "cube" })
				end },
				{ 3.5, function()
					for _, p in ipairs({ body, rim, sand, stick, blade }) do
						S.fade(p, 0.4)
					end
				end },
			})
		end,
	}
end
