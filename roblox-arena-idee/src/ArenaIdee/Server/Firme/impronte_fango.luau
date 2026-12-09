-- IMPRONTE DI FANGO (stella N, trap): le impronte fangose in cui si affonda restano. In piu' attorno al
-- nemico compare una LEZIONE DI BALLO: quattro impronte di fango numerate si stampano per terra a quadrato,
-- "CIAF! CIAF!", e una voce conta il passo: "UN! DUE! TRE! QUATTRO!". Ogni impronta si accende e poi schizza
-- fango su chi c'e' in mezzo. Alla fine le orme scivolano al centro, si uniscono in una pozza e... "BLOP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MUD = Color3.fromRGB(110, 75, 45)
	local DARK = Color3.fromRGB(70, 45, 25)
	local COUNT = { "UN!", "DUE!", "TRE!", "QUATTRO!" }
	local STEP = { { -1.6, -1.6 }, { 1.6, -1.6 }, { 1.6, 1.6 }, { -1.6, 1.6 } }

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
			local cM = item.colors[1] or MUD
			local cD = item.colors[2] or DARK
			local c = G.fxColor(item.fx, cM)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local me = G.pos(u)
				local P = S.ground(e and G.pos(e) or (me + dir * 15))
				local d = G.flatDir(me, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.9
				local spots, prints = {}, {}
				for i = 1, 4 do
					spots[i] = S.ground(P + side * STEP[i][1] + d * STEP[i][2]) + UP * 0.08
					prints[i] = S.part({ size = Vector3.new(1.1, 0.12, 2), color = cM, life = L })
					prints[i].CFrame = S.face(spots[i] - UP * 3, d)
					G.after(0.12 * i, function()
						if prints[i].Parent then
							prints[i].CFrame = S.face(spots[i], d) * CFrame.Angles(0, (i % 2 == 0) and 0.25 or -0.25, 0)
							S.show("label", spots[i] + UP * 1.5, { tx = "CIAF!", c = cM, size = 0.6 })
						end
					end, "impronta")
				end
				S.say(P + UP * 7, "LEZIONE DI BALLO NEL FANGO!", cM, 0.9)
				for i = 1, 4 do
					local at = 0.9 + (i - 1) * 0.2
					G.after(at - 0.6, function()
						if not S.alive(rec) then
							return
						end
						S.warn(spots[i], 3.2, 0.6, c)
						if prints[i].Parent then
							prints[i].Color = c
							prints[i].Material = Enum.Material.Neon
						end
					end, "impronta avviso")
					G.after(at, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(spots[i] + UP * 3, COUNT[i], cD, 0.4)
						S.show("props", spots[i] + UP, { c = cM, n = 4, mode = "ball" })
						print("DBG step", i, G.now(), S.hit(u, spots[i], 3.2, 2.5 * k, { knock = 3, slow = 1, fx = item.fx, bag = rec }), k, e and G.pos(e), P)
						if prints[i].Parent then
							prints[i].Color = cD
							prints[i].Material = Enum.Material.SmoothPlastic
						end
					end, "impronta passo")
				end
				local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 0.2, 0.2), color = cD, life = L })
				pool.CFrame = CFrame.new(P + UP * 0.06) * CFrame.Angles(0, 0, math.pi / 2)
				G.after(1.5, function()
					if not S.alive(rec) then
						return
					end
					S.say(P + UP * 6, "E ORA... INCHINO!", cM, 0.7)
					S.warn(P, 5, 0.75, c)
					for i = 1, 4 do
						S.fly(prints[i], spots[i], P + UP * 0.08, 0.4, 0, function()
							S.remove(prints[i])
						end)
					end
					S.anim(0.6, function(a)
						local r = 0.2 + 9.8 * a
						if pool.Parent then
							pool.Size = Vector3.new(0.15, r, r)
						end
					end)
				end, "impronte pozza")
				G.after(2.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 6, { tx = "BLOP!", c = cM, size = 1.3 })
					S.fx("geyser", { c = cM, pos = P, r = 4 })
					S.show("props", P + UP * 2, { c = cD, n = 10, mode = "ball" })
					print("DBG blop", G.now(), S.hit(u, P, 5, 7 * k, { knock = 6, up = 10, slow = 2.5, fx = item.fx, bag = rec }), e and G.pos(e))
					S.fade(pool, 0.8)
				end, "impronte blop")
			end, "impronte ballo")
		end,
	}
end
