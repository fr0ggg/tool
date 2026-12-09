-- NATURA MORTA (stella P, strike): la pioggia di frutta dipinta resta. In piu' dietro al nemico sale da
-- terra un quadro con la cornice d'oro: un tavolino, una fruttiera, una mela, una pera e una brocca.
-- "FERMI TUTTI! IN POSA!"... ma la frutta non sa stare ferma: la mela trema, "NON CE LA FACCIO!", e gli
-- salta in testa (TOC!), la pera fa una capriola e gli piomba addosso (BONK!), e alla fine la fruttiera si
-- ribalta e gli si pianta in testa come un cappello: "E ORA IN POSA CI STAI TU!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(225, 180, 60)
	local CANVAS = Color3.fromRGB(240, 228, 200)
	local WOOD = Color3.fromRGB(140, 90, 50)
	local PEAR = Color3.fromRGB(170, 210, 70)
	local JUG = Color3.fromRGB(70, 120, 200)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			if not (u and u.alive and u.root) then
				return
			end
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cR = item.colors[1] or Color3.fromRGB(220, 40, 40)
			local cG = item.colors[2] or PEAR
			local c = G.fxColor(item.fx, cR)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local L = 3.9
				local st = { rise = -7, shake = 0, hat = false }
				local F = P + d * 4.5 + UP * 3.6
				local B = CFrame.lookAt(F, F - d)
				local mk = function(spec)
					spec.life = L
					return S.part(spec)
				end
				-- cornice, tela e oggetti: ognuno con la sua posa rispetto al quadro (nil = libero)
				local items = {
					{ mk({ size = Vector3.new(7.4, 0.5, 0.5), color = GOLD, mat = "Metal" }), CFrame.new(0, 3.1, 0) },
					{ mk({ size = Vector3.new(7.4, 0.5, 0.5), color = GOLD, mat = "Metal" }), CFrame.new(0, -3.1, 0) },
					{ mk({ size = Vector3.new(0.5, 6.7, 0.5), color = GOLD, mat = "Metal" }), CFrame.new(-3.45, 0, 0) },
					{ mk({ size = Vector3.new(0.5, 6.7, 0.5), color = GOLD, mat = "Metal" }), CFrame.new(3.45, 0, 0) },
					{ mk({ size = Vector3.new(6.6, 6, 0.15), color = CANVAS, mat = "Fabric" }), CFrame.new(0, 0, 0.2) },
					{ mk({ size = Vector3.new(5, 0.3, 1.2), color = WOOD, mat = "Wood" }), CFrame.new(0, -1.6, -0.6) },
					{ mk({ shape = "Cylinder", size = Vector3.new(2.6, 0.5, 0.5), color = JUG }), CFrame.new(-1.9, -0.15, -0.6) * CFrame.Angles(0, 0, math.pi / 2) },
				}
				local apple = mk({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = cR })
				local pear = mk({ shape = "Ball", size = Vector3.new(1, 1.2, 1), color = cG })
				local bowl = mk({ shape = "Cylinder", size = Vector3.new(0.7, 2.2, 2.2), color = Color3.fromRGB(245, 245, 250) })
				local poses = { apple = CFrame.new(-0.6, -0.9, -0.7), pear = CFrame.new(1.9, -0.85, -0.7), bowl = CFrame.new(0.5, -1.1, -0.7) * CFrame.Angles(0, 0, math.pi / 2) }
				local free = {}
				S.loop(function(dt, t)
					if not bowl.Parent then
						return false
					end
					local base = B + UP * st.rise
					for i = 1, #items do
						items[i][1].CFrame = base * items[i][2]
					end
					if not free.apple then
						apple.CFrame = base * poses.apple * CFrame.new(math.sin(t * 45) * 0.12 * st.shake, 0, 0)
					end
					if not free.pear then
						pear.CFrame = base * poses.pear
					end
					if st.hat and e and e.alive then
						bowl.CFrame = CFrame.new(G.pos(e) + UP * 2.7) * CFrame.Angles(0, 0, math.pi / 2)
					elseif not free.bowl then
						bowl.CFrame = base * poses.bowl
					end
					return S.alive(rec)
				end, L)
				S.anim(0.35, function(a)
					st.rise = -7 + 7 * S.ease.back(a)
				end)
				S.say(F + UP * 4.5, "FERMI TUTTI! IN POSA!", GOLD, 0.8)
				local function target()
					return S.ground((e and e.alive) and G.pos(e) or P)
				end
				-- un frutto salta dal quadro al nemico: arco, giravolte e colpo all'arrivo
				local function jump(part, key, to, time, h, spin, onLand)
					free[key] = true
					local from = part.Position
					S.anim(time, function(a)
						local p = from:Lerp(to, a) + UP * (h * 4 * a * (1 - a))
						part.CFrame = CFrame.new(p) * CFrame.Angles(a * spin, 0, a * spin * 0.5)
					end, onLand)
				end
				local P1, P2, P3 = P, P, P
				S.seq({
					{ 0.5, function()
						st.shake = 1
						S.say(apple, "NON CE LA FACCIO!", cR, 0.7)
						P1 = target()
						S.warn(P1, 2.8, 0.75, c)
					end },
					{ 1.0, function()
						st.shake = 0
						jump(apple, "apple", P1 + UP * 0.6, 0.3, 4, 6, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P1 + UP * 5, { tx = "TOC!", c = cR, size = 1 })
							S.hit(u, P1, 2.8, 5 * k, { knock = 6, stun = 0.3, fx = item.fx, bag = rec })
							S.fade(apple, 0.4)
						end)
					end },
					{ 1.4, function()
						S.say(pear, "HOP!", cG, 0.5)
						P2 = target()
						S.warn(P2, 3, 0.7, c)
					end },
					{ 1.65, function()
						jump(pear, "pear", P2 + UP * 0.6, 0.45, 7, 12, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P2 + UP * 5, { tx = "BONK!", c = cG, size = 1.1 })
							S.fx("pop", { c = cG, pos = P2 + UP, r = 3 })
							S.hit(u, P2, 3, 6 * k, { knock = 12, fx = item.fx, bag = rec })
							S.fade(pear, 0.4)
						end)
					end },
					{ 2.15, function()
						S.say(F + UP * 4.5, "E ORA IN POSA CI STAI TU!", GOLD, 0.8)
						P3 = target()
						S.warn(P3, 2.8, 0.65, c)
					end },
					{ 2.4, function()
						jump(bowl, "bowl", P3 + UP * 2.7, 0.4, 5, math.pi, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P3 + UP * 6, { tx = "IN POSA!", c = GOLD, size = 1.2 })
							local _, list = S.hit(u, P3, 2.8, 7 * k, { stun = 0.9, fx = item.fx, bag = rec })
							if list and list[1] then
								e = list[1].u
								st.hat = true
							else
								S.fade(bowl, 0.4)
							end
						end)
					end },
					{ 3.5, function()
						st.hat = false
						S.fade(bowl, 0.3)
						for i = 1, #items do
							S.fade(items[i][1], 0.35)
						end
					end },
				})
			end, "natura_morta")
		end,
	}
end
