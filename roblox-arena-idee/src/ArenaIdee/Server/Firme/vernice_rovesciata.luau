-- VERNICE ROVESCIATA (stella N, trap): le pozze che confondono restano. In piu' tra te e il nemico un
-- barattolo si rovescia, "OPS!", e la vernice scorre in tre strisce arcobaleno fino a una pozza sotto di
-- lui. Nella pittura spunta una pinna... "C'E' QUALCOSA LI' DENTRO!": un DELFINO DI VERNICE salta fuori ad
-- arco e si tuffa proprio nella pozza del nemico (il cerchio avvisa), "SPLASH!", schizzandolo di colori.
-- Poi rispunta e da' un colpo di coda sulla pittura: "SCIAF!", e via tutto colorato e confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RAIN = { Color3.fromRGB(235, 60, 70), Color3.fromRGB(250, 210, 50), Color3.fromRGB(60, 140, 235) }
	local CAN = Color3.fromRGB(200, 205, 210)
	local FLAT = CFrame.Angles(0, 0, math.pi / 2)
	local LEN = 9

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.9
			rec.expires = G.now() + 3.9
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cols = { item.colors[1] or RAIN[1], RAIN[2], RAIN[3] }
			local c = G.fxColor(item.fx, cols[1])
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local A = S.ground(P - d * LEN)
				local L = 3.6
				local can = S.part({ shape = "Cylinder", size = Vector3.new(2.2, 2, 2), color = item.colors[2] or CAN, mat = "Metal", life = 1.4 })
				S.anim(0.3, function(a)
					if can.Parent then
						can.CFrame = CFrame.lookAt(A - d * 1.2 + UP * 1, A + UP * 1) * CFrame.Angles(-1.5 * S.ease.bounce(a), 0, 0) * CFrame.new(0, 0.1, 0) * FLAT
					end
				end)
				S.say(A + UP * 4, "OPS!", c, 0.5)
				local strip = {}
				for i = 1, 3 do
					strip[i] = S.part({ size = Vector3.new(1.3, 0.12, 0.1), color = cols[i], life = L })
				end
				local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.14, 1, 1), color = cols[3], life = L, cf = CFrame.new(P + UP * 0.07) * FLAT })
				S.warn(P, 4.5, 1.2, c)
				S.anim(0.5, function(a)
					for i = 1, 3 do
						local len = LEN * a
						local mid = A + d * (len / 2) + side * ((i - 2) * 1.3) + UP * 0.08
						strip[i].Size = Vector3.new(1.3, 0.12, math.max(0.1, len))
						strip[i].CFrame = CFrame.lookAt(mid, mid + d)
					end
					local r = 0.5 + 8.5 * a * a
					pool.Size = Vector3.new(0.14, r, r)
				end)
				-- il delfino: corpo, testa, muso, pinna, coda (a colori)
				local body = S.part({ shape = "Cylinder", size = Vector3.new(4, 1.6, 1.6), color = cols[1], life = L, cf = CFrame.new(A - UP * 10) })
				local head = S.part({ shape = "Ball", size = Vector3.new(1.7, 1.7, 1.7), color = cols[2], life = L, cf = CFrame.new(A - UP * 10) })
				local nose = S.part({ shape = "Cylinder", size = Vector3.new(0.9, 0.6, 0.6), color = cols[2], life = L, cf = CFrame.new(A - UP * 10) })
				local fin = S.part({ shape = "Wedge", size = Vector3.new(0.3, 1.2, 1.4), color = cols[3], life = L, cf = CFrame.new(A - UP * 10) })
				local tail = S.part({ size = Vector3.new(2.4, 0.25, 0.9), color = cols[3], life = L, cf = CFrame.new(A - UP * 10) })
				local function place(p, look)
					local F = CFrame.lookAt(p, p + look)
					body.CFrame = F * CFrame.Angles(0, math.pi / 2, 0)
					head.CFrame = F * CFrame.new(0, 0, -2.2)
					nose.CFrame = F * CFrame.new(0, -0.2, -3.2) * CFrame.Angles(0, math.pi / 2, 0)
					fin.CFrame = F * CFrame.new(0, 1.2, 0.2)
					tail.CFrame = F * CFrame.new(0, 0, 2.4)
				end
				local function leap(from, to, h, t, done)
					S.anim(t, function(a)
						local p = from:Lerp(to, a) + UP * (h * 4 * a * (1 - a) - 1.5)
						local dy = h * 4 * (1 - 2 * a)
						local look = (to - from) + UP * dy
						if look.Magnitude < 0.01 then
							look = d
						end
						place(p, look.Unit)
					end, done)
				end
				S.seq({
					{ 0.75, function()
						-- prima si vede solo la pinna che gira nella pittura
						S.say(A + d * 3 + UP * 4, "C'E' QUALCOSA LI' DENTRO!", cols[2], 0.7)
						local M = A + d * 2
						S.anim(0.6, function(a)
							if fin.Parent then
								fin.CFrame = S.face(M + d * 3 * a + side * math.sin(a * 6) * 1.2 + UP * 0.5, d)
							end
						end)
					end },
					{ 1.4, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.warn(P, 4.5, 0.65, c)
						leap(A + d * 4, P, 9, 0.65, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 7, { tx = "SPLASH!", c = cols[2], size = 1.3 })
							S.show("props", P + UP * 2, { c = cols[1], c2 = cols[3], n = 10, mode = "ball", size = 0.5 })
							local _, list = S.hit(u, P, 4.5, 7 * k, { knock = 6, stun = 0.6, fx = item.fx, bag = rec })
							for i = 1, #list do
								S.status(list[i].u, "confuse", 2.2, 1, u)
								S.show("tint", list[i].u, { c = cols[1], c2 = cols[3], dur = 1.8 })
							end
							S.warn(P, 5, 0.65, c)
						end)
					end },
					{ 2.15, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						leap(P - d * 1.5, P + d * 1.5, 5, 0.6, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 7, { tx = "SCIAF!", c = cols[3], size = 1.3 })
							S.shake(P, 0.6)
							S.hit(u, P, 5, 6 * k, { knock = 26, up = 10, fx = item.fx, bag = rec })
							S.say(P + d * 3 + UP * 3, "IIIH IIIH!", cols[2], 0.6)
						end)
					end },
					{ 3.0, function()
						for i = 1, 3 do
							S.fade(strip[i], 0.5)
						end
						S.fade(pool, 0.5)
						S.fade(body, 0.3)
						S.fade(head, 0.3)
						S.fade(nose, 0.3)
						S.fade(fin, 0.3)
						S.fade(tail, 0.3)
					end },
				})
			end, "vernice delfino")
		end,
	}
end
