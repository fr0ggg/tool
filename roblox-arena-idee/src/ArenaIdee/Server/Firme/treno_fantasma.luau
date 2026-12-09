-- TRENO FANTASMA (stella M, mount): il vagoncino travolge come sempre. In piu' dietro al nemico spunta
-- l'ingresso di cartone del treno fantasma, due porte nere coi binari che gli passano sotto. Prima gli
-- piomba in testa un pipistrello di gomma appeso all'elastico, "SQUIIK!", poi dal binario salta su un
-- fantasma di lenzuolo su una molla, "BUUU!", che lo confonde. Infine le porte si spalancano e il
-- vagoncino sbuca a tutta velocita' lungo i binari accesi: "AAAH! CHE PAURA... DA RIDERE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SHEET = Color3.fromRGB(245, 245, 250)
	local RUBBER = Color3.fromRGB(60, 40, 70)

	return {
		onSpawn = function(rec)
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local cB = item.colors[1] or Color3.fromRGB(30, 25, 35)
			local cV = item.colors[2] or Color3.fromRGB(140, 70, 200)
			local c = G.fxColor(item.fx, cV)
			local L = 4.2
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or S.front(u, 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = S.dir(u)
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local D = S.ground(P + d * 8)
				local E = S.ground(P - d * 9)
				local all = {}
				local function add(p)
					all[#all + 1] = p
					return p
				end
				-- ingresso: architrave e due porte (cardini ai lati)
				add(S.part({ size = Vector3.new(7, 1.2, 0.6), color = cV, life = L, cf = S.face(D + UP * 6, -d) }))
				local doors = {}
				for s = -1, 1, 2 do
					doors[s] = add(S.part({ size = Vector3.new(3, 5.4, 0.3), color = cB, life = L }))
				end
				local function doorsAt(ang)
					for s = -1, 1, 2 do
						local hinge = S.face(D + side * s * 3 + UP * 2.7, -d)
						doors[s].CFrame = hinge * CFrame.Angles(0, ang * s, 0) * CFrame.new(-s * 1.5, 0, 0)
					end
				end
				doorsAt(0)
				for s = -1, 1, 2 do
					local mid = (D + E) / 2 + side * s * 1.2 + UP * 0.1
					add(S.part({ size = Vector3.new(0.25, 0.2, (D - E).Magnitude), color = Color3.fromRGB(120, 120, 130), mat = "Metal", life = L, cf = S.face(mid, d) }))
				end
				S.fx("build", { c = cV, pos = D, r = 4 })
				S.say(D + UP * 7.5, "TRENO FANTASMA!", cV, 1)
				-- 1) pipistrello di gomma sull'elastico
				S.warn(P, 3, 0.6, c)
				local okB, bat = pcall(S.prop, "bird", "bat", { RUBBER, cV, RUBBER }, 1.6)
				if not okB or not bat then
					bat = S.part({ shape = "Ball", size = Vector3.new(1.4, 1, 1.4), color = RUBBER })
				end
				S.remove(bat, L)
				local band = add(S.part({ size = Vector3.new(0.12, 1, 0.12), color = Color3.fromRGB(230, 200, 60), life = L }))
				S.anim(1.3, function(a)
					local y = 3.2 + 9 * (1 - a) + math.sin(a * 18) * (1 - a) * 2
					if bat.Parent then
						S.place(bat, S.face(P + UP * y, -d))
					end
					local top = P + UP * 16
					band.Size = Vector3.new(0.12, 16 - y, 0.12)
					band.CFrame = CFrame.new(top - UP * (16 - y) / 2)
				end)
				G.after(0.6, function()
					if S.alive(rec) and u.alive then
						S.say(P + UP * 6, "SQUIIK!", cV, 0.7)
						S.hit(u, P, 3, 4 * k, { knock = 4, fx = item.fx, bag = rec })
					end
				end, "treno pipistrello")
				-- 2) fantasma di lenzuolo su una molla
				local G2 = P + side * 2
				G.after(0.7, function()
					if S.alive(rec) then
						S.warn(P, 3.5, 0.6, c)
					end
				end, "treno avviso 2")
				G.after(1.3, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local okG, ghost = pcall(S.prop, "blob", "ghost", { SHEET, SHEET, cB }, 3)
					if not okG or not ghost then
						ghost = S.part({ shape = "Ball", size = Vector3.new(2.4, 3, 2.4), color = SHEET })
					end
					S.remove(ghost, 1.6)
					local spring = S.part({ shape = "Cylinder", size = Vector3.new(1, 0.6, 0.6), color = Color3.fromRGB(190, 190, 200), mat = "Metal", life = 1.6 })
					S.anim(1.2, function(a)
						local y = 3.5 * S.ease.elastic(math.min(1, a * 2))
						if ghost.Parent then
							S.place(ghost, S.face(G2 + UP * (y + 1), -side))
						end
						spring.Size = Vector3.new(math.max(0.2, y + 0.6), 0.6, 0.6)
						spring.CFrame = CFrame.new(G2 + UP * (y / 2 + 0.3)) * CFrame.Angles(0, 0, math.pi / 2)
					end, function()
						if ghost.Parent then
							S.fade(ghost, 0.3)
						end
					end)
					S.say(G2 + UP * 6, "BUUU!", SHEET, 0.8)
					S.show("glyphs", P + UP * 2, { tx = "?!", c = c, n = 6, mode = "burst" })
					local _, list = S.hit(u, P, 3.5, 4 * k, { knock = 6, fx = item.fx, bag = rec })
					for i = 1, #(list or {}) do
						S.status(list[i].u, "confuse", 1.2)
					end
				end, "treno fantasma lenzuolo")
				-- 3) porte spalancate e vagoncino lungo i binari (avviso 0,7 s)
				G.after(1.6, function()
					if S.alive(rec) then
						S.warn((D + P) / 2, 3, 0.7, Color3.fromRGB(255, 80, 80))
						S.warn(P, 3.5, 0.7, Color3.fromRGB(255, 80, 80))
					end
				end, "treno avviso 3")
				G.after(2.1, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.anim(0.25, function(a)
						doorsAt(a * 1.6)
					end)
					local okC, cart = pcall(S.prop, "train", "rollercar", { cB, cV, cB }, 3)
					if not okC or not cart then
						cart = S.part({ size = Vector3.new(3, 2.5, 4), color = cB })
					end
					S.remove(cart, 1.6)
					local seen = {}
					local last = D
					S.say(cart, "AAAH!", cV, 0.8)
					S.anim(0.6, function(a)
						local p = D + (E - D) * a
						if cart.Parent then
							S.place(cart, S.face(p + UP * 1.5, -d))
						end
						if S.alive(rec) and u.alive then
							S.sweep(u, last, p, 3, 10 * k, { knock = 26, up = 10, fx = item.fx, bag = rec }, seen)
						end
						last = p
					end, function()
						S.fx("poof", { c = cV, pos = E + UP * 2, r = 3 })
						S.show("label", E + UP * 5, { tx = "CHE PAURA... DA RIDERE!", c = SHEET, size = 1 })
						if cart.Parent then
							S.fade(cart, 0.3)
						end
					end)
				end, "treno vagoncino")
				G.after(3.4, function()
					for i = 1, #all do
						if all[i].Parent then
							S.fade(all[i], 0.4)
						end
					end
					if bat.Parent then
						S.fade(bat, 0.4)
					end
				end, "treno via")
			end, "treno fantasma")
		end,
	}
end
