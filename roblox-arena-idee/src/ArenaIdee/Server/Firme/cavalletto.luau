-- CAVALLETTO (stella L, build): il quadro che prende vita e spara vernice resta. In piu' accanto a te spunta
-- un cavalletto da pittore che si ricorda di chiamarsi CAVALLETTO: gli spunta una testa di cavallino, si
-- impenna, "IIIIIH!", e parte al galoppo sulle sue tre gambe di legno lungo la corsia accesa, travolgendo chi
-- trova. Arrivato dal nemico si gira e tira un calcione con la gamba di dietro: "PATAPAM!", tra schizzi di colore.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(170, 120, 70)
	local CANVAS = Color3.fromRGB(250, 248, 240)
	local PAINT = Color3.fromRGB(240, 90, 60)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cW = item.colors[1] or WOOD
			local cC = item.colors[2] or CANVAS
			local c = G.fxColor(item.fx, PAINT)
			local L = 3.5
			local legL = S.part({ size = Vector3.new(0.35, 7, 0.35), color = cW, mat = "Wood", life = L })
			local legR = S.part({ size = Vector3.new(0.35, 7, 0.35), color = cW, mat = "Wood", life = L })
			local legB = S.part({ size = Vector3.new(0.35, 7, 0.35), color = cW, mat = "Wood", life = L })
			local canvas = S.part({ size = Vector3.new(4, 3.4, 0.25), color = cC, mat = "Fabric", life = L })
			local stripe = S.part({ size = Vector3.new(3, 0.5, 0.1), color = c, neon = true, life = L })
			local ledge = S.part({ size = Vector3.new(4.4, 0.3, 0.7), color = cW, mat = "Wood", life = L })
			local head = S.part({ size = Vector3.new(1, 1.2, 2.2), color = cW, mat = "Wood", life = L })
			local ear = S.part({ size = Vector3.new(0.9, 0.7, 0.3), color = cW, mat = "Wood", life = L })
			local d0 = S.dir(u)
			local side0 = Vector3.new(-d0.Z, 0, d0.X)
			local st = { pos = S.ground(G.pos(u) + d0 * 2 + side0 * 3.5), face = d0, rear = 0, gallop = 0, kick = 0, hop = 0 }
			S.loop(function(dt, t)
				if not canvas.Parent then
					return false
				end
				local sw = math.sin(t * 22) * 0.35 * st.gallop
				local bob = math.abs(math.sin(t * 22)) * 0.8 * st.gallop + st.hop
				local cf = S.face(st.pos + UP * bob, st.face) * CFrame.new(0, 0, 1) * CFrame.Angles(st.rear, 0, 0) * CFrame.new(0, 0, -1)
				legL.CFrame = cf * CFrame.new(-1.1, 3.4, -0.6) * CFrame.Angles(-0.12 + sw, 0, 0)
				legR.CFrame = cf * CFrame.new(1.1, 3.4, -0.6) * CFrame.Angles(-0.12 - sw, 0, 0)
				legB.CFrame = cf * CFrame.new(0, 6.8, 0.2) * CFrame.Angles(-(0.35 + st.kick) + sw, 0, 0) * CFrame.new(0, -3.4, 0)
				canvas.CFrame = cf * CFrame.new(0, 4.6, -0.95) * CFrame.Angles(-0.12, 0, 0)
				stripe.CFrame = cf * CFrame.new(0, 4.8, -1.12) * CFrame.Angles(-0.12, 0, 0.2)
				ledge.CFrame = cf * CFrame.new(0, 2.8, -1.05)
				head.CFrame = cf * CFrame.new(0, 7.1, -1.6) * CFrame.Angles(0.5 + math.sin(t * 9) * 0.1, 0, 0)
				ear.CFrame = cf * CFrame.new(0, 7.9, -1.1)
				return t < L
			end, L)
			S.anim(0.3, function(a)
				st.hop = 3 * math.sin(a * math.pi)
			end)
			local P, E
			S.seq({
				{ 0.25, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 50)
					P = S.ground(e and G.pos(e) or spot)
					st.face = G.flatDir(st.pos, P)
					if st.face.Magnitude < 0.1 then
						st.face = d0
					end
					E = P - st.face * 3
					local len = math.max(2, (E - st.pos).Magnitude)
					S.part({ size = Vector3.new(3.2, 0.08, len), color = c, neon = true, transp = 0.55, life = 1.3, cf = S.face(st.pos:Lerp(E, 0.5) + UP * 0.06, st.face) })
					S.say(head, "IIIIIH!", cW, 0.6)
					S.anim(0.5, function(a)
						st.rear = 0.6 * math.sin(a * math.pi)
					end)
				end },
				{ 0.8, function()
					if not (S.alive(rec) and u.alive and E) then
						return
					end
					st.gallop = 1
					local from = st.pos
					local prev = from
					local seen = {}
					S.anim(0.6, function(a)
						st.pos = from:Lerp(E, a)
						if u.alive then
							S.sweep(u, prev + UP * 2, st.pos + UP * 2, 2.2, 5 * k, { knock = 12, fx = item.fx, bag = rec }, seen)
						end
						prev = st.pos
					end, function()
						st.gallop = 0
					end)
					S.show("glyphs", from + UP * 2, { tx = "♪", c = c, n = 3, mode = "rise" })
				end },
				{ 1.45, function()
					if not E then
						return
					end
					S.warn(P, 4.5, 0.75, c)
					S.say(head, "OCCHIO AGLI ZOCCOLI!", cW, 0.6)
					local f0 = st.face
					S.anim(0.35, function(a)
						local ang = math.pi * a
						st.face = f0 * math.cos(ang) + Vector3.new(-f0.Z, 0, f0.X) * math.sin(ang)
					end, function()
						st.face = -f0
					end)
				end },
				{ 1.95, function()
					S.anim(0.25, function(a)
						st.kick = -0.5 * a
					end)
				end },
				{ 2.2, function()
					if not (S.alive(rec) and u.alive and P) then
						return
					end
					S.anim(0.12, function(a)
						st.kick = -0.5 + 2.2 * a
					end)
					S.show("label", P + UP * 6, { tx = "PATAPAM!", c = c, size = 1.4 })
					S.show("props", P + UP * 2, { c = c, n = 8, mode = "ball" })
					S.fx("pop", { c = c, pos = P + UP * 2, r = 3 })
					S.hit(u, P, 4.5, 10 * k, { knock = 32, up = 12, slow = 1.5, fx = item.fx, bag = rec })
				end },
				{ 2.6, function()
					S.anim(0.3, function(a)
						st.kick = 1.7 * (1 - a)
					end)
				end },
				{ 3.0, function()
					local list = { legL, legR, legB, canvas, stripe, ledge, head, ear }
					for i = 1, #list do
						S.fade(list[i], 0.4)
					end
				end },
			})
		end,
	}
end
