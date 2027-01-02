-- PALLA DI CANNONE (stella E, lancio): ti cade in mano una palla di ferro con la miccia accesa che
-- sfrigola ("TSSS..."). La corsia verso il nemico si accende per terra (l'avviso) e la palla parte
-- rotolando pesantissima: a ogni giro il terreno trema "BUM!" e chi e' sulla strada viene sbalzato di
-- lato come un birillo ("BIRILLO!"). In fondo si ferma, parte il conto alla rovescia della miccia
-- (cerchio d'avviso) e fa un piccolo botto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local IRON = Color3.fromRGB(45, 45, 50)
	local SPARK = Color3.fromRGB(255, 170, 40)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, SPARK)
			local D = 2.4 * math.clamp(item.size or 1, 0.8, 1.8)
			dir = dir or S.dir(u)
			local ball = S.model(item, { height = D })
			S.remove(ball, 4.5)
			local fuse = S.part({ size = Vector3.new(0.25, 0.9, 0.25), color = Color3.fromRGB(110, 80, 50), life = 4.5 })
			local flame = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = c, neon = true, life = 4.5 })
			local roll = CFrame.new()
			local function put(p)
				S.place(ball, CFrame.new(p) * roll)
				local top = p + UP * (D / 2 + 0.4)
				fuse.CFrame = CFrame.new(top)
				flame.CFrame = CFrame.new(top + UP * (0.45 + math.random() * 0.1))
			end
			local hand = G.pos(u) + dir * 2 + UP * 6
			S.anim(0.3, function(a)
				if ball.Parent then
					put(hand:Lerp(S.ground(G.pos(u) + dir * 2.5) + UP * D / 2, S.ease.bounce(a)))
				end
			end)
			S.say(u.model, "TSSS...", c, 0.8)
			S.seq({
				{ 0.3, function()
					if not (S.alive(rec) and u.alive and ball.Parent) then
						return
					end
					local A = S.ground(G.pos(u) + dir * 2.5)
					local e = S.enemy(u, 40)
					local d = e and G.flatDir(A, G.pos(e)) or dir
					local L = e and math.clamp((G.pos(e) - A).Magnitude + 8, 16, 30) or 22
					local B = S.ground(A + d * L)
					local side = Vector3.new(-d.Z, 0, d.X)
					S.fx("line", { from = A + UP * 0.2, to = B + UP * 0.2, c = c, w = D + 1 })
					for i = 1, 3 do
						S.warn(S.ground(A:Lerp(B, i / 3)), D + 0.8, 0.7, c)
					end
					S.say(u.model, "VAAAI!", c, 0.6)
					G.after(0.7, function()
						if not (S.alive(rec) and ball.Parent) then
							return
						end
						local seen = {}
						local last = A + UP
						local thuds = 0
						local axis = Vector3.new(side.X, 0, side.Z)
						S.anim(1, function(a, dt)
							if not ball.Parent then
								return
							end
							local p = A:Lerp(B, S.ease.out(a))
							roll = CFrame.fromAxisAngle(axis, -a * L / (D / 2))
							put(p + UP * D / 2)
							if a * 4 >= thuds + 1 then
								thuds = thuds + 1
								S.show("label", p + UP * 3, { tx = "BUM!", c = IRON, size = 0.6 })
								S.shake(p, 0.4)
							end
							local hits = S.sweep(u, last, p + UP, D / 2 + 1, 9 * k, { knock = 10, fx = item.fx, bag = rec }, seen)
							for j = 1, #hits do
								local o = hits[j]
								local s = (side:Dot(G.pos(o) - p) >= 0) and side or -side
								G.knock(o, s * 70 + d * 25 + UP * 30)
								S.say(o.model, "BIRILLO!", Color3.new(1, 1, 1), 0.8)
								S.show("props", o, { c = IRON, n = 6, mode = "cyl" })
							end
							last = p + UP
						end, function()
							if not (S.alive(rec) and ball.Parent) then
								return
							end
							-- la miccia finisce: conto alla rovescia e piccolo botto
							S.warn(B, 6, 0.8, c)
							S.show("count", ball, { n = 2, tx = "BUM!", c = c, c2 = Color3.new(1, 1, 1), dur = 1.2 })
							S.anim(0.8, function(b)
								if fuse.Parent then
									fuse.Size = Vector3.new(0.25, 0.9 * (1 - b) + 0.05, 0.25)
									flame.Size = Vector3.new(0.5, 0.5, 0.5) * (1 + b)
								end
							end, function()
								S.remove(fuse)
								S.remove(flame)
								S.remove(ball)
								if not (S.alive(rec) and u.alive) then
									return
								end
								S.boom(u, B + UP, 6, 8 * k, { knock = 50, up = 20, fx = item.fx, c = c, bag = rec })
								S.show("smoke", B, { c = IRON, n = 8 })
							end)
						end)
					end, "rotola")
				end },
			})
		end,
	}
end
