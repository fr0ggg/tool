-- POSTO IN MEZZO (stella P, trap): il sedile che ti incastra resta. In piu' attorno al nemico spunta da terra
-- una FILA DI TRE SEDILI d'aereo e lui si ritrova proprio nel posto in mezzo (il cerchio e' l'avviso).
-- Comincia la guerra dei braccioli: "MIO!" "MIO!", i due braccioli lo stringono, "STRIZZ!". Poi il sedile
-- davanti si reclina tutto indietro, "RECLINO!", dritto sul suo naso. Per finire la cappelliera sopra di
-- lui si apre, "CLAC!", e ne cade un borsone morbido: "TUMP!". Sopra si accende la lucina: "DIN!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(50, 80, 170)
	local GREY = Color3.fromRGB(150, 155, 165)
	local BAG = Color3.fromRGB(200, 70, 90)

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
			local cB = item.colors[1] or BLUE
			local cG = item.colors[2] or GREY
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 220, 90))
			local L = 4
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (S.ground(G.pos(u)) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				-- la fila guarda verso di te: i sedili laterali, il sedile davanti (tra te e lui)
				local back = -d
				local seats = {}
				local where = { P + side * 3, P - side * 3, P - d * 2.8 }
				for i = 1, 3 do
					seats[i] = S.prop("chair", "chair", { cB, cG }, 3.5)
					S.remove(seats[i], L)
				end
				local mid = S.part({ size = Vector3.new(2.4, 3.2, 0.5), color = cB, mat = "Fabric", life = L })
				local armL = S.part({ size = Vector3.new(0.5, 0.5, 2.2), color = cG, life = L })
				local armR = S.part({ size = Vector3.new(0.5, 0.5, 2.2), color = cG, life = L })
				local bin = S.part({ size = Vector3.new(7, 1.4, 2.4), cf = S.face(P + UP * 8 + d * 0.4, back), color = cG, life = L })
				local hatch = S.lid(bin, { size = Vector3.new(7, 1.4, 0.2), pos = Vector3.new(0, 0, -1.25), hinge = Vector3.new(0, 0.7, 0), axis = "x", color = cB })
				S.remove(hatch.part, L)
				local st = { sink = 4, arm = 1.6, recline = 0 }
				S.loop(function()
					if not mid.Parent then
						return false
					end
					for i = 1, 2 do
						if seats[i].Parent then
							S.place(seats[i], S.face(where[i] - UP * st.sink, back))
						end
					end
					if seats[3].Parent then
						S.place(seats[3], S.face(where[3] - UP * st.sink, back) * CFrame.Angles(math.rad(st.recline), 0, 0))
					end
					local F = S.face(P - UP * st.sink, back)
					mid.CFrame = F * CFrame.new(0, 2.6, 1.3)
					armL.CFrame = F * CFrame.new(-st.arm, 2, 0)
					armR.CFrame = F * CFrame.new(st.arm, 2, 0)
					return S.alive(rec)
				end, L)
				S.anim(0.3, function(a)
					st.sink = 4 * (1 - S.ease.back(a))
				end)
				S.warn(P, 3.4, 1.4, c)
				S.say(P + UP * 6, "POSTO IN MEZZO!", cB, 0.8)
				S.seq({
					{ 0.45, function()
						S.say(where[1] + UP * 5, "MIO!", cG, 0.5)
						S.anim(0.2, function(a)
							st.arm = 1.6 - 0.5 * a
						end)
					end },
					{ 0.75, function()
						S.say(where[2] + UP * 5, "MIO!", cG, 0.5)
					end },
					{ 1.0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.12, function(a)
							st.arm = 1.1 - 0.6 * a
						end)
						S.show("label", P + UP * 5, { tx = "STRIZZ!", c = cB, size = 1 })
						S.hit(u, P, 3.4, 3 * k, { knock = 0, slow = 1.4, fx = item.fx, bag = rec })
					end },
					{ 1.15, function()
						S.say(where[3] + UP * 5, "PERMESSO, RECLINO...", cB, 0.6)
						S.warn(P, 3.4, 0.6, c)
					end },
					{ 1.75, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.15, function(a)
							st.recline = 40 * S.ease.out(a)
						end)
						S.show("label", P + UP * 6, { tx = "RECLINO!", c = cB, size = 1 })
						S.hit(u, P, 3.4, 4 * k, { knock = 5, stun = 0.4, fx = item.fx, bag = rec })
					end },
					{ 1.95, function()
						hatch:open(0.25, 100)
						S.show("label", P + UP * 9.5, { tx = "CLAC!", c = cG, size = 0.8 })
						S.warn(P, 3.6, 0.75, c)
						st.arm = 1.6
					end },
					{ 2.2, function()
						local bag = S.part({ size = Vector3.new(2.4, 1.5, 1.6), color = BAG, mat = "Fabric", life = 1.6 })
						S.fly(bag, P + UP * 8, P + UP * 1, 0.45, 0, nil, 0.5)
						S.fade(bag, 1.4)
					end },
					{ 2.65, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "TUMP!", c = BAG, size = 1.3 })
						S.shake(P, 0.4)
						S.hit(u, P, 3.6, 7 * k, { knock = 6, up = 4, stun = 0.6, fx = item.fx, bag = rec })
						S.show("spot", P + UP * 9, { c = Color3.fromRGB(255, 240, 160), r = 1 })
						S.say(P + UP * 9, "DIN!", Color3.fromRGB(255, 240, 160), 0.6)
					end },
					{ 3.2, function()
						hatch:close(0.25)
						S.anim(0.5, function(a)
							st.sink = 4 * a
							st.recline = 40 * (1 - a)
						end)
						S.fade(bin, 0.6)
					end },
				})
			end, "posto_in_mezzo")
		end,
	}
end
