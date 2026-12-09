-- INTERRUTTORE A LEVA (stella O, strike): il fulmine enorme dove miri resta. In piu' accanto a te spunta il
-- quadro con la grossa leva: "PRONTI?"... "CLAC!". Dal terreno escono quattro lampadine giganti in fila
-- verso il nemico e si accendono una dopo l'altra, "DING! DING! DING!"; l'ultima, enorme, sopra di lui
-- sfarfalla (il cerchio e' l'avviso) e scoppia: "ZAP!". La leva torna su da sola: "OPS!", e tutto si spegne.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local IRON = Color3.fromRGB(120, 125, 135)
	local WOOD = Color3.fromRGB(150, 100, 60)
	local GLOW = Color3.fromRGB(255, 230, 90)
	local OFF = Color3.fromRGB(200, 200, 190)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cI = item.colors[1] or IRON
			local c = G.fxColor(item.fx, item.colors[2] or GLOW)
			local L = 3.9
			local me = S.ground(G.pos(u))
			local d = dir
			local side = Vector3.new(-d.Z, 0, d.X)
			local K = me + side * 4 + UP * 2.5
			local board = S.part({ size = Vector3.new(0.4, 4, 3), color = WOOD, mat = "Wood", life = L, cf = S.face(K, side) * CFrame.Angles(0, math.pi / 2, 0) })
			local blade = S.part({ size = Vector3.new(0.3, 2.6, 0.3), color = cI, mat = "Metal", life = L })
			local knob = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = Color3.fromRGB(200, 40, 40), life = L })
			local bulbs = {}
			local st = { lever = -0.9, P = nil }
			S.loop(function(dt, t)
				if not board.Parent then
					return false
				end
				local hinge = CFrame.lookAt(K - side * 0.5, K - side * 2) * CFrame.new(0, -1.2, 0) * CFrame.Angles(st.lever, 0, 0)
				blade.CFrame = hinge * CFrame.new(0, 1.3, 0)
				knob.CFrame = hinge * CFrame.new(0, 2.7, 0)
				return S.alive(rec)
			end, L)
			S.say(board, "PRONTI?", c, 0.6)
			S.seq({
				{ 0.35, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 50)
					local P = S.ground(e and G.pos(e) or spot)
					st.P = P
					S.anim(0.15, function(a)
						st.lever = -0.9 + 1.8 * a
					end)
					S.show("label", K + UP * 3, { tx = "CLAC!", c = cI, size = 1 })
					S.shake(K, 1)
					for i = 1, 4 do
						local big = i == 4
						local q = big and P or me:Lerp(P, i / 4.6)
						local h = big and 9 or 2.5
						local ball = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1) * (big and 4 or 2.2), color = OFF, mat = "Glass", transp = 0.25, life = L - 0.35 })
						local screw = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 1, 1) * (big and 1.7 or 1), color = cI, mat = "Metal", life = L - 0.35 })
						local top = q + UP * h
						screw.CFrame = CFrame.new(top + UP * (big and 2.6 or 1.5)) * CFrame.Angles(0, 0, math.pi / 2)
						ball.CFrame = CFrame.new(top)
						if not big then
							S.anim(0.2, function(a)
								ball.CFrame = CFrame.new(q + UP * (h * a))
								screw.CFrame = CFrame.new(q + UP * (h * a + 1.5)) * CFrame.Angles(0, 0, math.pi / 2)
							end)
						end
						bulbs[i] = { ball = ball, screw = screw, top = top }
					end
					S.warn(P, 4.5, 1.25, c)
				end },
				{ 0.6, function()
					for i = 1, 3 do
						G.after((i - 1) * 0.2, function()
							local b = bulbs[i]
							if b and b.ball.Parent then
								b.ball.Color = c
								b.ball.Material = Enum.Material.Neon
								S.say(b.top + UP * 2, "DING!", c, 0.4)
							end
						end, "leva lampadina")
					end
				end },
				{ 1.25, function()
					local b = bulbs[4]
					if not b then
						return
					end
					S.say(b.top + UP * 4, "BZZ... BZZ...", c, 0.6)
					S.anim(0.5, function(a)
						if b.ball.Parent then
							b.ball.Material = (math.floor(a * 9) % 2 == 0) and Enum.Material.Neon or Enum.Material.Glass
							b.ball.Color = c
						end
					end)
				end },
				{ 1.85, function()
					local P = st.P
					local b = bulbs[4]
					if not (P and b and S.alive(rec) and u.alive) then
						return
					end
					S.fx("bolt", { big = true, c = c, from = b.top, to = P })
					S.show("label", P + UP * 7, { tx = "ZAP!", c = c, size = 1.4 })
					S.show("props", b.top, { c = OFF, mode = "wedge", n = 8 })
					S.flash(P + UP * 3, c, 6)
					b.ball.Transparency = 1
					S.hit(u, P, 4.5, 9 * k, { knock = 12, up = 10, stun = 0.8, fx = item.fx, bag = rec })
				end },
				{ 2.35, function()
					S.anim(0.2, function(a)
						st.lever = 0.9 - 1.8 * S.ease.back(a)
					end)
					S.say(board, "OPS!", cI, 0.6)
					for i = 1, 3 do
						local b = bulbs[i]
						if b and b.ball.Parent then
							b.ball.Color = OFF
							b.ball.Material = Enum.Material.Glass
						end
					end
				end },
				{ 3.1, function()
					S.fade(board, 0.4)
					S.fade(blade, 0.4)
					S.fade(knob, 0.4)
					for i = 1, #bulbs do
						S.fade(bulbs[i].ball, 0.4)
						S.fade(bulbs[i].screw, 0.4)
					end
				end },
			})
		end,
	}
end
