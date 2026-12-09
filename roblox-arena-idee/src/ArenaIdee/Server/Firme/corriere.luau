-- CORRIERE (stella R, throw): il pacco consegnato dritto in faccia resta. In piu' il corriere affronta la
-- consegna piu' difficile: un PACCO GIGANTE con la freccia "ALTO" stampata sopra arriva a capriole, di
-- spigolo in spigolo, lungo la corsia accesa fino al nemico: "TUMP! TUMP! TUMP!". A ogni capriola la freccia
-- punta da un'altra parte, "QUESTO LATO IN ALTO... O QUESTO?". All'ultima capriola gli atterra addosso (il
-- cerchio e' l'avviso), "CONSEGNATO!", il nastro adesivo salta e le alette del cartone si spalancano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CARD = Color3.fromRGB(200, 155, 95)
	local TAPE = Color3.fromRGB(235, 200, 120)
	local ARROW = Color3.fromRGB(30, 30, 30)
	local B = 4
	local NS = 4

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local k = S.mul(item)
				local cC = item.colors[1] or CARD
				local cT = item.colors[2] or TAPE
				local c = G.fxColor(item.fx, Color3.fromRGB(255, 200, 80))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local axis = UP:Cross(d)
				local A = P - d * (B * NS)
				local L = 3.2
				local box = S.part({ size = Vector3.new(B, B, B), color = cC, mat = "Cardboard", life = L })
				local tape = S.part({ size = Vector3.new(B + 0.05, B + 0.05, 0.8), color = cT, life = L })
				local shaft = S.part({ size = Vector3.new(0.7, 0.08, 1.8), color = ARROW, life = L })
				local head = S.part({ shape = "Wedge", size = Vector3.new(1.6, 0.08, 1), color = ARROW, life = L })
				-- n = capriole fatte, th = angolo della capriola in corso
				local st = { n = 0, th = 0 }
				local rot0 = CFrame.lookAt(Vector3.new(), d)
				S.loop(function(dt, t)
					if not box.Parent then
						return false
					end
					local C = A + d * (B * st.n) + UP * (B / 2)
					local pivot = C + d * (B / 2) - UP * (B / 2)
					local cf0 = CFrame.new(C) * CFrame.fromAxisAngle(axis, st.n * math.pi / 2) * rot0
					local cf = CFrame.new(pivot) * CFrame.fromAxisAngle(axis, st.th) * CFrame.new(-pivot) * cf0
					box.CFrame = cf
					tape.CFrame = cf
					shaft.CFrame = cf * CFrame.new(0, B / 2 + 0.05, 0.4)
					head.CFrame = cf * CFrame.new(0, B / 2 + 0.05, -1) * CFrame.Angles(0, math.pi, 0)
					return S.alive(rec)
				end, L)
				S.part({ size = Vector3.new(B, 0.1, B * NS), cf = CFrame.lookAt(A + d * (B * NS / 2) + UP * 0.1, P + UP * 0.1), color = c, neon = true, transp = 0.55, life = 1.9 })
				S.say(A + UP * 6, "QUESTO LATO IN ALTO...", cT, 0.8)
				local seen = {}
				for i = 1, NS do
					G.after(0.3 + (i - 1) * 0.42, function()
						if not (S.alive(rec) and box.Parent) then
							return
						end
						if i == 2 then
							S.say(box, "...O QUESTO?", cT, 0.6)
							S.warn(P, 3.6, 1.15, c)
						end
						S.anim(0.3, function(a)
							st.th = (math.pi / 2) * a * a
						end, function()
							st.n = i
							st.th = 0
							local land = A + d * (B * i)
							S.shake(land, 0.3)
							if i < NS then
								S.show("label", land + UP * 5, { tx = "TUMP!", c = cC, size = 0.7 })
								if u.alive then
									local _, list = S.hit(u, land, 2.8, 2 * k, { knock = 6, fx = item.fx, bag = rec, skip = seen })
									for q = 1, #list do
										seen[list[q].u] = true
									end
								end
							end
						end)
					end, "corriere capriola")
				end
				S.seq({
					{ 0.3 + (NS - 1) * 0.42 + 0.31, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "CONSEGNATO!", c = cT, size = 1.3 })
						S.show("props", P + UP * 2, { mode = "wedge", c = cC, n = 6, size = 0.6 })
						S.hit(u, P, 3.6, 9 * k, { knock = 16, up = 12, fx = item.fx, bag = rec })
						S.fade(tape, 0.2)
						S.fade(shaft, 0.2)
						S.fade(head, 0.2)
						local top = P + UP * B
						for j = 1, 4 do
							local ang = j * math.pi / 2
							local out = Vector3.new(math.cos(ang), 0, math.sin(ang))
							local flap = S.part({ size = Vector3.new(B, 0.15, B / 2), color = cC, mat = "Cardboard", life = 1.2 })
							S.anim(0.25, function(a)
								local hinge = top + out * (B / 2)
								flap.CFrame = CFrame.lookAt(hinge, hinge + out) * CFrame.Angles(-a * 2.2, 0, 0) * CFrame.new(0, 0, B / 4)
							end, function()
								S.fade(flap, 0.6)
							end)
						end
					end },
					{ 2.6, function()
						S.fade(box, 0.4)
					end },
				})
			end, "corriere")
		end,
	}
end
