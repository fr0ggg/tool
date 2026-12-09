-- BOSCAIOLO (stella R, strike): l'albero che cade sui nemici resta. In piu' accanto al nemico spunta un pino
-- con due occhioni. Il boscaiolo non ha bisogno di attrezzi: fa un bel respiro e grida "TIMBEEER!" cosi'
-- forte che le onde della voce arrivano fino all'albero. Il pino si spaventa, "EH?!", trema tutto e...
-- "SVENGO...": sviene e cade piano piano, morbido come un materasso, lungo la striscia accesa (l'avviso).
-- Dal nido in cima volano via tre uccellini, "CIP CIP!", e il pino si risveglia: "DOVE SONO?".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BARK = Color3.fromRGB(120, 80, 45)
	local PINE = Color3.fromRGB(40, 120, 60)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local BLACK = Color3.fromRGB(25, 25, 25)
	local RED = Color3.fromRGB(200, 40, 40)
	local H = 12

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.6
			rec.expires = G.now() + 4.6
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cP = item.colors[1] or PINE
				local cB = item.colors[2] or BARK
				local c = G.fxColor(item.fx, cP)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local O = G.pos(u)
				local d = G.flatDir(O, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local B = S.ground(P + side * 6)
				local L = 4.2
				local parts = {}
				local function add(p, off)
					parts[#parts + 1] = { p = p, off = off }
				end
				add(S.part({ shape = "Cylinder", size = Vector3.new(H * 0.5, 1.4, 1.4), color = cB, mat = "Wood", life = L }), CFrame.new(0, H * 0.25, 0) * CFrame.Angles(0, 0, math.pi / 2))
				for i = 1, 3 do
					local s = 6.5 - i * 1.5
					add(S.part({ shape = "Ball", size = Vector3.new(s, s * 0.8, s), color = cP, mat = "Grass", life = L }), CFrame.new(0, H * 0.35 + i * 2.3, 0))
				end
				for j = -1, 1, 2 do
					add(S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = WHITE, life = L }), CFrame.new(j * 0.7, H * 0.4, -1.2))
					add(S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = BLACK, life = L }), CFrame.new(j * 0.7, H * 0.4, -1.65))
				end
				add(S.part({ shape = "Cylinder", size = Vector3.new(0.6, 1.8, 1.8), color = cB, mat = "Wood", life = L }), CFrame.new(0, H * 0.35 + 8, 0) * CFrame.Angles(0, 0, math.pi / 2))
				local fall = -side
				local axis = fall:Cross(UP)
				local st = { rise = 0, tilt = 0, shiver = 0, bounce = 0 }
				S.loop(function(dt, t)
					if not parts[1].p.Parent then
						return false
					end
					local wob = math.sin(t * 40) * st.shiver
					local F = CFrame.fromMatrix(B - UP * H * (1 - st.rise), -fall, UP) * CFrame.Angles(0, 0, -(st.tilt * math.pi / 2 - st.bounce) + wob)
					F = CFrame.fromMatrix(F.Position, F.XVector, F.YVector)
					for i = 1, #parts do
						parts[i].p.CFrame = CFrame.fromMatrix(B - UP * H * (1 - st.rise), axis, UP) * CFrame.Angles(-(st.tilt * math.pi / 2 - st.bounce) + wob, 0, 0) * CFrame.fromMatrix(Vector3.new(), side, UP) * parts[i].off
					end
					return true
				end, L)
				S.anim(0.4, function(a)
					st.rise = S.ease.back(a)
				end)
				S.say(u.model, "TIMBEEER!", RED, 0.9)
				for i = 0, 2 do
					G.after(i * 0.15, function()
						local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 2, 2), color = WHITE, transp = 0.4, life = 0.6 })
						S.anim(0.5, function(a)
							if ring.Parent then
								local s = 2 + a * 6
								ring.Size = Vector3.new(0.3, s, s)
								ring.CFrame = CFrame.lookAt(O:Lerp(B + UP * 5, a), B + UP * 5) * CFrame.Angles(0, math.pi / 2, 0)
								ring.Transparency = 0.4 + 0.6 * a
							end
						end)
					end, "boscaiolo voce")
				end
				local tip = B + fall * H
				S.seq({
					{ 0.55, function()
						S.say(B + UP * (H + 2), "EH?!", WHITE, 0.6)
						st.shiver = 0.05
						S.part({ size = Vector3.new(4, 0.12, H), cf = CFrame.lookAt((B + tip) / 2 + UP * 0.1, tip + UP * 0.1), color = c, neon = true, transp = 0.5, life = 1.3 })
						S.warn(P, 3.5, 1.2, c)
					end },
					{ 1.15, function()
						S.say(B + UP * (H + 2), "SVENGO...", WHITE, 0.6)
					end },
					{ 1.6, function()
						st.shiver = 0
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.6, function(a)
							st.tilt = a * a
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 5, { tx = "PUFF!", c = cP, size = 1.2 })
							S.shake(P, 0.4)
							S.line(u, B, tip, 3, 11 * k, { knock = 14, up = 8, stun = 0.6, fx = item.fx, bag = rec })
							S.anim(0.4, function(a)
								st.bounce = math.sin(a * math.pi) * 0.25
							end)
							for j = 1, 3 do
								local bird = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.6, 0.9), color = Color3.fromRGB(90, 160, 230), life = 1.2 })
								S.fly(bird, tip + UP, tip + side * (j - 2) * 6 + UP * 10, 1, 3)
							end
							S.say(tip + UP * 3, "CIP CIP!", Color3.fromRGB(90, 160, 230), 0.7)
						end)
					end },
					{ 3.3, function()
						S.say(B + fall * 4 + UP * 3, "DOVE SONO?", WHITE, 0.6)
					end },
					{ 3.7, function()
						for i = 1, #parts do
							S.fade(parts[i].p, 0.4)
						end
					end },
				})
			end, "boscaiolo")
		end,
	}
end
