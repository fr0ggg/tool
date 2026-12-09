-- COLAZIONE A BUFFET (stella P, build): il tavolo della colazione che cura chi ti sta vicino resta, come
-- sempre. In piu' dal tavolo partono i pancake, uno alla volta, "UN ALTRO!": volano e scivolano sotto i
-- piedi del nemico (il cerchio e' l'avviso), e la pila cresce e lo fa saltare sempre piu' in alto. Poi
-- "SCIROPPO!": dall'alto cola un filo dorato sulla pila e lui resta appiccicato. La torre traballa,
-- traballa... e crolla: "TUTTI A TAVOLA!", e i pancake volano dappertutto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CAKE = Color3.fromRGB(225, 170, 90)
	local SYRUP = Color3.fromRGB(200, 120, 30)
	local CLOTH = Color3.fromRGB(250, 250, 250)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cT = item.colors[1] or CLOTH
			local cP = item.colors[2] or CAKE
			local c = G.fxColor(item.fx, SYRUP)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local L = 3.7
				local T = S.ground(G.pos(u) + d * 4)
				local table0 = S.part({ size = Vector3.new(4, 0.4, 2.4), color = cT, mat = "Fabric", life = L })
				table0.CFrame = CFrame.lookAt(T + UP * 2.6, T + UP * 2.6 + d)
				local legL = S.part({ size = Vector3.new(0.3, 2.4, 0.3), color = Color3.fromRGB(150, 100, 60), cf = table0.CFrame * CFrame.new(-1.7, -1.3, 0), life = L })
				local legR = S.part({ size = Vector3.new(0.3, 2.4, 0.3), color = Color3.fromRGB(150, 100, 60), cf = table0.CFrame * CFrame.new(1.7, -1.3, 0), life = L })
				local cakes = {}
				local stack = 0
				local wob = { a = 0 }
				local placed = {}
				S.loop(function(dt, t)
					if not table0.Parent then
						return false
					end
					for i = 1, #placed do
						local x = placed[i]
						if x.on then
							local tilt = wob.a * math.sin(t * 9) * 0.06 * i
							x.p.CFrame = CFrame.new(P + UP * (0.3 + (i - 1) * 0.65)) * CFrame.Angles(tilt, i * 0.7, tilt * 0.5) * CFrame.Angles(0, 0, math.pi / 2)
						end
					end
					return S.alive(rec)
				end, L)
				S.say(T + UP * 5, "COLAZIONE!", cP, 0.6)
				S.warn(P, 3, 1.6, c)
				local function throwCake(i, word)
					if not (S.alive(rec) and u.alive) then
						return
					end
					local p = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 3.2, 3.2), color = cP, life = L })
					cakes[i] = p
					local x = { p = p, on = false }
					S.say(T + UP * 4, word, cP, 0.5)
					S.fly(p, T + UP * 3, P + UP * (0.3 + (i - 1) * 0.65), 0.4, 3, function()
						stack = stack + 1
						placed[stack] = x
						x.on = true
						if u.alive then
							S.hit(u, P, 3, 3 * k, { knock = 0, up = 10 + i * 4, fx = item.fx, bag = rec })
							S.show("label", P + UP * (5 + i), { tx = "FLAP!", c = cP, size = 0.9 })
						end
					end, 1)
				end
				S.seq({
					{ 0.25, function()
						throwCake(1, "UN ALTRO!")
					end },
					{ 0.7, function()
						throwCake(2, "UN ALTRO!")
					end },
					{ 1.15, function()
						throwCake(3, "ANCORA!")
					end },
					{ 1.6, function()
						throwCake(4, "L'ULTIMO!")
					end },
					{ 2.1, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(P + UP * 7, "SCIROPPO!", SYRUP, 0.7)
						local drip = S.part({ shape = "Cylinder", size = Vector3.new(6, 0.4, 0.4), color = SYRUP, transp = 0.15, life = 0.7 })
						drip.CFrame = CFrame.new(P + UP * 6) * CFrame.Angles(0, 0, math.pi / 2)
						local _, list = S.hit(u, P, 3, 3 * k, { knock = 0, fx = item.fx, bag = rec })
						for i = 1, #(list or {}) do
							S.status(list[i].u, "glue", 1)
						end
						wob.a = 1
						S.warn(P, 5, 0.8, c)
						S.say(P + UP * 9, "TRABALLA...", cP, 0.6)
					end },
					{ 2.9, function()
						for i = 1, #placed do
							placed[i].on = false
							local a = i * 2.1
							local p = placed[i].p
							S.fly(p, p.Position, S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * (4 + i)) + UP * 0.3, 0.5, 3, function()
								S.fade(p, 0.3)
							end, 2)
						end
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "TUTTI A TAVOLA!", c = cP, size = 1.3 })
						S.show("props", P + UP, { c = cP, c2 = SYRUP, n = 10, mode = "cyl" })
						S.hit(u, P, 5, 8 * k, { knock = 16, up = 10, fx = item.fx, bag = rec })
					end },
					{ 3.2, function()
						S.fade(table0, 0.4)
						S.fade(legL, 0.4)
						S.fade(legR, 0.4)
					end },
				})
			end, "colazione_buffet")
		end,
	}
end
