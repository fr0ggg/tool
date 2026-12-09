-- PERGAMENA MAGICA (stella H, colpo): la scia di fuoco normale resta. In piu' la pergamena si srotola per
-- terra come un lungo nastro fino al nemico, con in fondo il suo grosso sigillo di ceralacca rossa (il
-- nastro e il cerchio sono l'avviso). Il capo vicino a te prende fuoco e la fiamma corre lungo la carta,
-- "SFRIIIII!", bruciando chi ci sta sopra e lasciando il nastro nero. Quando arriva al sigillo:
-- "BUM!", la ceralacca scoppia in un anello di fuoco.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(235, 215, 165)
	local WAX = Color3.fromRGB(170, 20, 30)
	local ASH = Color3.fromRGB(40, 30, 25)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4
			rec.expires = G.now() + 4
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local paper = item.colors[1] or PAPER
			local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(255, 120, 30))
			local W = 2.2 * math.clamp(item.size or 1, 0.8, 1.4)
			local st = {}
			local hid = CFrame.new(spot - UP * 8)
			local roll = S.part({ cf = hid, shape = "Cylinder", size = Vector3.new(W + 0.4, 1, 1), color = paper, life = 4 })
			local tape = S.part({ cf = hid, size = Vector3.new(W, 0.1, 0.2), color = paper, mat = "Fabric", life = 4 })
			local burnt = S.part({ cf = hid, size = Vector3.new(W, 0.12, 0.2), color = ASH, life = 4, transp = 1 })
			local seal = S.part({ cf = hid, shape = "Cylinder", size = Vector3.new(0.4, 2.4, 2.4), color = item.colors[3] or WAX, life = 4 })
			local flame = S.part({ cf = hid, shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = c, neon = true, transp = 1, life = 4 })
			S.seq({
				{ 0.15, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local A = S.ground(G.pos(u) + dir * 3)
					local e = S.enemy(u, 50)
					local d = e and G.flatDir(A, G.pos(e)) or dir
					local B = S.ground(e and (G.pos(e) + d * 2) or (A + d * 20))
					st.A, st.B, st.d = A, B, d
					st.len = math.max(6, (Vector3.new(B.X - A.X, 0, B.Z - A.Z)).Magnitude)
					local perp = Vector3.new(-d.Z, 0, d.X)
					S.say(A + UP * 3, "FRRRR...", paper, 0.6)
					S.warn(B, 4.5, 1.6, c)
					S.anim(0.45, function(a)
						local L = st.len * S.ease.out(a)
						if tape.Parent then
							tape.Size = Vector3.new(W, 0.1, math.max(0.2, L))
							tape.CFrame = S.face(A + d * L / 2 + UP * 0.06, d)
							roll.CFrame = CFrame.lookAt(A + d * L + UP * 0.5, A + d * L + UP * 0.5 + perp) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(a * 20, 0, 0)
						end
					end, function()
						S.fade(roll, 0.2)
						if seal.Parent then
							seal.CFrame = CFrame.new(B + UP * 0.25) * CFrame.Angles(0, 0, math.pi / 2)
						end
					end)
				end },
				{ 0.85, function()
					if not (st.A and S.alive(rec) and u.alive) then
						return
					end
					local A, d = st.A, st.d
					S.say(A + UP * 3, "SFRIIIII!", c, 0.8)
					flame.Transparency = 0.1
					burnt.Transparency = 0
					local seen, prev = {}, A
					S.anim(0.65, function(a)
						local L = st.len * a
						local q = A + d * L
						if flame.Parent then
							flame.CFrame = CFrame.new(q + UP * 0.8)
							burnt.Size = Vector3.new(W, 0.12, math.max(0.2, L))
							burnt.CFrame = S.face(A + d * L / 2 + UP * 0.08, d)
						end
						if math.random() < 0.3 then
							S.fx("drop", { c = c, pos = q })
						end
						S.sweep(u, prev, q, W * 0.7, 4 * k, { knock = 6, burn = 1.5, fx = item.fx, bag = rec }, seen)
						prev = q
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local B = st.B
						S.show("label", B + UP * 5, { tx = "BUM!", c = WAX, size = 1.3 })
						S.boom(u, B, 4.5, 9 * k, { knock = 35, up = 15, fx = item.fx, c = c, bag = rec })
						S.show("ring", B, { c = c, r = 5 })
						S.remove(seal)
						S.fade(flame, 0.3)
						S.fade(tape, 0.8)
						S.fade(burnt, 0.8)
					end)
				end },
			})
		end,
	}
end
