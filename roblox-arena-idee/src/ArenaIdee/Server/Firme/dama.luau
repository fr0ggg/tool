-- DAMA (stella G, throw): per terra si accendono, una dopo l'altra, tre caselle della damiera in diagonale
-- fino al nemico. La pedina ci salta sopra a zig-zag ("TAC! TAC!"), colpendo chi sta sulle caselle, e
-- arrivata sull'ultima grida "DAMA!": dal cielo cade una seconda pedina con una coroncina che le si
-- impila sopra. La pedina doppia fa un gran salto e ricade su un cerchio piu' largo: "MANGIATA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(30, 30, 35)
	local RED = Color3.fromRGB(200, 30, 40)
	local GOLD = Color3.fromRGB(255, 200, 60)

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
			local k = S.mul(item)
			local c1 = item.colors[1] or BLACK
			local c2 = item.colors[2] or RED
			local c = G.fxColor(item.fx, c2)
			local sz = math.clamp(item.size or 1, 0.8, 1.6)
			local D = 2.4 * sz
			local function disk(col)
				local p = S.part({ shape = "Cylinder", size = Vector3.new(0.6, D, D), color = col, mat = "Marble", life = 4.4 })
				local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.65, D * 0.7, D * 0.7), color = c2, mat = "Marble", life = 4.4 })
				return { p = p, rim = rim }
			end
			local function putDisk(dk, pos)
				local cf = CFrame.new(pos) * CFrame.Angles(0, 0, math.rad(90))
				if dk.p.Parent then
					dk.p.CFrame = cf
					dk.rim.CFrame = cf * CFrame.new(0.05, 0, 0)
				end
			end
			local one = disk(c1)
			local cur = S.ground(G.pos(u) + dir * 3) + UP * 0.3
			putDisk(one, cur)
			local hops, P = {}, nil
			S.seq({
				-- le caselle in diagonale
				{ 0.2, function()
					local e = S.enemy(u, 50)
					P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 18))
					local s0 = cur - UP * 0.3
					local d = G.flatDir(s0, P)
					local side = Vector3.new(-d.Z, 0, d.X)
					for i = 1, 3 do
						local h = (i == 3) and P or S.ground(s0:Lerp(P, i / 3) + side * ((i == 1) and 3 or -3))
						hops[i] = h
						G.after((i - 1) * 0.12, function()
							S.part({ size = Vector3.new(4, 0.12, 4), color = (i % 2 == 1) and BLACK or RED, transp = 0.2, life = 0.75 + i * 0.35,
								cf = S.face(h + UP * 0.07, d) })
							S.warn(h, 2.6, 0.5 + i * 0.35, c)
						end, "casella")
					end
					S.say(u.model, "TOCCA A ME!", c, 0.6)
				end },
				-- tre salti a zig-zag
				{ 0.75, function()
					if not (S.alive(rec) and P) then
						return
					end
					for i = 1, 3 do
						G.after((i - 1) * 0.35, function()
							if not S.alive(rec) then
								return
							end
							local from = cur
							local to = hops[i] + UP * 0.3
							S.anim(0.33, function(a)
								cur = from:Lerp(to, a) + UP * (5 * 4 * a * (1 - a))
								putDisk(one, cur)
							end, function()
								cur = to
								S.show("label", to + UP * 3, { tx = "TAC!", c = c, size = 0.8 })
								S.hit(u, hops[i], 2.6, 4 * k, { knock = 10, up = 8, fx = item.fx, bag = rec })
							end)
						end, "salto")
					end
				end },
				-- DAMA! arriva la seconda pedina con la corona
				{ 1.9, function()
					if not (S.alive(rec) and P) then
						return
					end
					S.show("label", P + UP * 5, { tx = "DAMA!", c = GOLD, size = 1.2 })
					local two = disk(c1)
					local crown = S.prop("crown", "crown", { GOLD, c2 }, 1 * sz)
					S.remove(crown, 2.5)
					S.anim(0.35, function(a)
						local p = P + UP * (0.9 + 12 * (1 - a))
						putDisk(two, p)
						if crown.Parent then
							S.place(crown, CFrame.new(p + UP * 0.8))
						end
					end, function()
						S.warn(P, 5, 0.8, GOLD)
						S.fx("pop", { pos = P + UP, r = 2, c = GOLD })
						-- gran salto e ricaduta
						S.anim(0.8, function(a)
							local y = 0.3 + 9 * math.sin(a * math.pi)
							putDisk(one, P + UP * y)
							putDisk(two, P + UP * (y + 0.6))
							if crown.Parent then
								S.place(crown, CFrame.new(P + UP * (y + 1.4)) * CFrame.Angles(0, a * 8, 0))
							end
						end, function()
							if not S.alive(rec) then
								return
							end
							S.show("label", P + UP * 6, { tx = "MANGIATA!", c = c, size = 1.3 })
							S.shake(P, 1)
							S.hit(u, P, 5, 9 * k, { knock = 35, up = 18, fx = item.fx, bag = rec })
							S.fade(one.p, 0.5)
							S.fade(one.rim, 0.5)
							S.fade(two.p, 0.5)
							S.fade(two.rim, 0.5)
							S.fade(crown, 0.5)
						end)
					end)
				end },
			})
		end,
	}
end
