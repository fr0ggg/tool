-- CASSA PREMIO (stella G, lancio): lanci la cassa viola che atterra davanti al nemico con un "TUD!". La cassa
-- trema tutta e il coperchio si spalanca: dentro c'e' troppo tesoro! "TROPPA ROBA!": la cassa si inclina
-- verso il nemico e gli rovescia addosso una VALANGA DI MONETE d'oro che scivola lungo la corsia accesa a
-- terra, travolge chi c'e' e lo fa scivolare via. In fondo l'ultima moneta rimbalza: "DING!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 205, 50)
	local PURPLE = Color3.fromRGB(130, 60, 200)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 5
			rec.expires = G.now() + 5
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local gold = G.fxColor(item.fx, item.colors[2] or GOLD)
			local sz = math.clamp(item.size or 1, 0.8, 1.4)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 45)
				local T = S.ground(e and G.pos(e) or S.front(u, 18))
				local d = G.flatDir(G.pos(u), T)
				local A = S.ground(T - d * 7)
				local B = S.ground(A + d * 16)
				local H = 2.4 * sz
				local chest = S.model(item, { height = H })
				S.remove(chest, 3.6)
				S.say(u.model, "PREMIO!", item.colors[1] or PURPLE, 0.6)
				S.warn(A, 3, 0.55, gold)
				S.fly(chest, G.pos(u) + UP * 2, A, 0.55, 6, function()
					if not (S.alive(rec) and chest.Parent) then
						return
					end
					S.place(chest, S.face(A, d))
					S.fx("thud", { pos = A, r = 3 })
					S.show("label", A + UP * 4, { tx = "TUD!", c = gold, size = 0.9 })
					S.hit(u, A, 3, 4 * k, { knock = 20, fx = item.fx, bag = rec })
					local lid = S.lid(chest, { size = Vector3.new(H * 1.2, 0.35, H * 0.9), color = item.colors[1] or PURPLE, hinge = Vector3.new(0, 0, H * 0.45) })
					-- trema, poi si apre e si inclina verso il nemico
					S.anim(0.5, function(a)
						if chest.Parent then
							S.place(chest, S.face(A, d) * CFrame.Angles(0, math.sin(a * 40) * 0.08, 0))
						end
					end, function()
						lid:open(0.3, 120)
						S.say(chest, "TROPPA ROBA!", gold, 0.7)
						S.show("spot", A, { c = gold, r = 2, dur = 0.6 })
						S.anim(0.3, function(a)
							if chest.Parent then
								S.place(chest, S.face(A, d) * CFrame.new(0, 0, -H * 0.5) * CFrame.Angles(-0.6 * a, 0, 0) * CFrame.new(0, 0, H * 0.5))
							end
						end)
					end)
					for i = 1, 4 do
						S.warn(S.ground(A:Lerp(B, i / 4)), 3.5, 0.8, gold)
					end
					local strip = S.part({ size = Vector3.new(4, 0.12, 16), cf = S.face(A:Lerp(B, 0.5) + UP * 0.08, d), color = gold, neon = true, transp = 0.6, life = 0.9 })
					S.fade(strip, 0.85)
					-- la valanga di monete
					G.after(0.85, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local side = Vector3.new(-d.Z, 0, d.X)
						for i = 1, 10 do
							local coin = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 1.1, 1.1), color = gold, mat = "Metal", life = 1.5 })
							local off = side * ((i % 5) - 2) * 0.8
							G.after((i - 1) * 0.04, function()
								S.fly(coin, A + UP * H + off, B - d * (i % 3) * 2 + off + UP * 0.2, 0.6, 1.5, function()
									S.fade(coin, 0.4)
								end, 3)
							end, "cassa moneta")
						end
						local seen, prev = {}, A + UP * 2
						S.anim(0.6, function(a)
							local p = A:Lerp(B, a) + UP * 2
							S.sweep(u, prev, p, 2.5, 9 * k, { knock = 40, slow = 1.5, fx = item.fx, bag = rec }, seen)
							prev = p
						end, function()
							S.show("props", B + UP, { mode = "cyl", c = gold, c2 = GOLD, n = 10, size = 0.5 })
							S.show("label", B + UP * 4, { tx = "DING!", c = gold, size = 1.2 })
							S.fx("coins", { pos = B })
							lid:close(0.3)
							S.fade(chest, 0.6)
						end)
					end, "cassa valanga")
				end, 1)
			end, "cassa")
		end,
	}
end
