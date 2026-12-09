-- BIBLIOTECARIO (stella R, strike): lo "Shhh!" che lascia tutti immobili resta. In piu' arriva il CARRELLO DEI
-- LIBRI da rimettere a posto, spinto dal bibliotecario gentilissimo che sussurra "SCUSATE... PERMESSO...": passa
-- cigolando dritto attraverso il nemico (la corsia a terra avvisa), "IIK IIK", poi gira e ripassa di traverso.
-- Alla fine frena accanto a lui, "OPS!", e tre libri volano giu' dal ripiano in ordine alfabetico, "A!" "B!" e
-- la grossa enciclopedia "C!", dritti in testa. Il bibliotecario, piano piano: "...SCUSATE IL DISTURBO".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(140, 95, 55)
	local GOLD = Color3.fromRGB(230, 190, 90)
	local WHEEL = Color3.fromRGB(45, 45, 50)
	local BOOKS = { Color3.fromRGB(200, 60, 60), Color3.fromRGB(60, 120, 200), Color3.fromRGB(70, 170, 90), Color3.fromRGB(230, 170, 50), Color3.fromRGB(150, 80, 180), Color3.fromRGB(240, 120, 60) }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cW = item.colors[1] or WOOD
			local cG = item.colors[2] or GOLD
			local c = G.fxColor(item.fx, cG)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 4
				-- il carrello, costruito attorno a un punto di riferimento (posizione + direzione di marcia)
				local spec = {
					{ Vector3.new(2.4, 0.3, 4), Vector3.new(0, 1, 0), cW },
					{ Vector3.new(2.4, 0.3, 4), Vector3.new(0, 2.6, 0), cW },
					{ Vector3.new(0.25, 2.6, 4), Vector3.new(-1.2, 2, 0), cW },
					{ Vector3.new(0.25, 2.6, 4), Vector3.new(1.2, 2, 0), cW },
					{ Vector3.new(2.6, 0.25, 0.25), Vector3.new(0, 3.6, 2.2), cG },
				}
				local parts = {}
				for i = 1, #spec do
					parts[i] = S.part({ size = spec[i][1], color = spec[i][3], mat = "Wood", life = L })
				end
				for i = 1, 4 do
					parts[#parts + 1] = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = WHEEL, life = L })
					spec[#spec + 1] = { nil, Vector3.new((i <= 2) and -1 or 1, 0.35, (i % 2 == 0) and -1.6 or 1.6) }
				end
				for i = 1, 6 do
					parts[#parts + 1] = S.part({ size = Vector3.new(0.5, 1.1, 1.3), color = BOOKS[i], life = L })
					local shelf = (i <= 3) and 1.7 or 3.3
					spec[#spec + 1] = { nil, Vector3.new(-0.6 + ((i - 1) % 3) * 0.6, shelf, -0.8 + ((i - 1) % 3) * 0.4) }
				end
				local st = { pos = P - side * 11, face = side, wob = 0 }
				local flying = {}
				S.loop(function(dt, t)
					if not parts[1].Parent then
						return false
					end
					local F = CFrame.lookAt(st.pos, st.pos + st.face) * CFrame.Angles(0, 0, math.sin(t * 30) * 0.04 * st.wob)
					for i = 1, #parts do
						if parts[i].Parent and not flying[parts[i]] then
							parts[i].CFrame = F * CFrame.new(spec[i][2])
						end
					end
					return S.alive(rec)
				end, L)
				S.say(st.pos + UP * 5, "SCUSATE... PERMESSO...", cG, 1)
				-- una passata: corsia accesa, poi il carrello la percorre di corsa
				local function pass(t0, A, B, dmg)
					G.after(t0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local mid = (A + B) / 2
						local lane = S.part({ size = Vector3.new(3.4, 0.08, (B - A).Magnitude), color = c, neon = true, transp = 0.6, life = 1.2 })
						lane.CFrame = CFrame.lookAt(S.ground(mid) + UP * 0.05, S.ground(mid) + UP * 0.05 + (B - A))
						S.warn(S.ground(mid), 2.6, 0.6, c)
					end, "bibliotecario corsia")
					G.after(t0 + 0.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local seen = {}
						local last = A
						st.face = G.flatDir(A, B)
						st.wob = 1
						S.show("label", A + UP * 4, { tx = "IIK IIK", c = cG, size = 0.7 })
						local ee = S.enemy(u, 80)
						G.report("DBGPASS " .. tostring(G.now()),  ee and tostring(G.hitDist(ee, A, B)) or "noenemy", tostring(A), tostring(B), ee and tostring(G.pos(ee)) or "")
						S.anim(0.45, function(a)
							st.pos = A:Lerp(B, a)
							S.sweep(u, last, st.pos + UP * 2, 2.4, dmg * k, { knock = 10, fx = item.fx, bag = rec }, seen)
							last = st.pos + UP * 2
						end, function()
							st.wob = 0
						end)
					end, "bibliotecario passata")
				end
				local A1 = S.ground(P - side * 11)
				local B1 = S.ground(P + side * 9)
				st.pos = A1
				pass(0.1, A1, B1, 3)
				G.after(1.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e2 = S.enemy(u, 55)
					local P2 = S.ground((e2 and G.pos(e2)) or P)
					local B2 = S.ground(P2 + G.flatDir(B1, P2) * 7)
					pass(0, B1, B2, 3)
					G.after(1.15, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local e3 = S.enemy(u, 55)
						local P3 = S.ground((e3 and G.pos(e3)) or P2)
						S.say(st.pos + UP * 5, "OPS!", cG, 0.6)
						S.warn(P3, 3, 0.9, c)
						local names = { "A!", "B!", "C!" }
						for j = 1, 3 do
							local bk = parts[#parts - 3 + j]
							G.after(0.3 + (j - 1) * 0.15, function()
								if not (bk.Parent and S.alive(rec) and u.alive) then
									return
								end
								flying[bk] = true
								if j == 3 then
									bk.Size = Vector3.new(1.2, 2.6, 3)
								end
								S.fly(bk, bk.Position, P3 + UP * (2 + j * 0.4), 0.45, 5, function()
									S.show("label", P3 + UP * (5 + j), { tx = names[j], c = BOOKS[3 + j], size = 0.8 + j * 0.2 })
									local last = j == 3
									S.hit(u, P3, 3, (last and 6 or 2) * k, { knock = last and 14 or 2, up = last and 8 or 0, stun = last and 0.6 or nil, fx = item.fx, bag = rec })
									S.fade(bk, 0.3)
								end, 2)
							end, "bibliotecario libro")
						end
						G.after(1.4, function()
							S.say(st.pos + UP * 5, "...SCUSATE IL DISTURBO", cG, 0.8)
							for i = 1, #parts do
								if parts[i].Parent then
									S.fade(parts[i], 0.4)
								end
							end
						end, "bibliotecario fine")
					end, "bibliotecario frenata")
				end, "bibliotecario seconda")
			end, "bibliotecario")
		end,
	}
end
