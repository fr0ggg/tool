-- TERMOSIFONE (stella J, build): il muro bollente che scotta resta. In piu' al termosifone tocca lo SPURGO:
-- sulla valvolina in cima compare la chiavetta che gira da sola, "FSSSS...", sbuffi di vapore e "GLU GLU".
-- Per terra si accende la riga fino al nemico (l'avviso)... e "SPRUZZO BOLLENTE!": un getto d'acqua calda
-- lo centra in pieno. Poi il termosifone borbotta "GLUGLUGLU!" e un'onda di calore scotta chi gli sta attorno.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BRASS = Color3.fromRGB(210, 170, 70)
	local STEAM = Color3.fromRGB(240, 245, 255)
	local HOT = Color3.fromRGB(255, 120, 40)
	local WATER = Color3.fromRGB(150, 200, 255)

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
			local aim = { pos = spot }
			local W = S.ground(G.aimPoint(u, aim, 40))
			S.base(u, item, aim, rec.ps)
			local k = S.mul(item)
			local c = G.fxColor(item.fx, HOT)
			local face = G.flatDir(G.pos(u), W)
			if face.Magnitude < 0.5 then
				face = dir
			end
			local side = Vector3.new(-face.Z, 0, face.X)
			local V = W + side * 2.2 + UP * 3.4
			local valve = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 0.7, 0.7), color = BRASS, mat = "Metal", life = 3.6,
				cf = CFrame.lookAt(V, V + side) * CFrame.Angles(0, math.pi / 2, 0) })
			local key = S.part({ size = Vector3.new(0.25, 1, 0.25), color = BRASS, mat = "Metal", life = 3.6 })
			S.anim(1.1, function(a)
				key.CFrame = CFrame.new(V + side * 0.6) * CFrame.fromAxisAngle(side, a * 8)
			end)
			S.say(V + UP * 1.5, "SPURGO!", BRASS, 0.6)
			S.show("smoke", V, { c = STEAM, n = 5 })
			local P, A, d
			S.seq({
				{ 0.4, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 50)
					A = S.ground(V)
					P = S.ground(e and G.pos(e) or (A + face * 14))
					d = G.flatDir(A, P)
					if d.Magnitude < 0.5 then
						d = face
					end
					local len = math.clamp((P - A).Magnitude + 3, 6, 30)
					S.part({ size = Vector3.new(3.6, 0.1, len), color = c, neon = true, transp = 0.5, life = 0.8, cf = S.face(A + d * (len / 2) + UP * 0.1, d) })
					S.warn(P, 3.5, 0.8, c)
					S.say(V + UP * 1.5, "FSSSS... GLU GLU", STEAM, 0.8)
					S.show("smoke", V, { c = STEAM, n = 8 })
				end },
				{ 1.2, function()
					if not (S.alive(rec) and u.alive and P) then
						return
					end
					local len = math.clamp((P - A).Magnitude + 3, 6, 30)
					local B = A + d * len
					S.show("label", P + UP * 6, { tx = "SPRUZZO BOLLENTE!", c = c, size = 1.1 })
					for i = 1, 6 do
						local drop = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = (i % 2 == 0) and WATER or STEAM, transp = 0.2, life = 1 })
						G.after(i * 0.04, function()
							if drop.Parent then
								S.fly(drop, V, B + UP * 1.5, 0.3, 1, function()
									S.remove(drop)
								end)
							end
						end, "termosifone")
					end
					S.fx("line", { c = WATER, from = V, to = B + UP * 1.5, w = 1.4 })
					S.line(u, A + UP * 2, B + UP * 2, 1.8, 6 * k, { knock = 26, up = 8, burn = 1.5, fx = item.fx, bag = rec })
				end },
				{ 1.6, function()
					if S.alive(rec) then
						S.warn(W, 7, 0.8, c)
						S.show("smoke", W + UP * 2, { c = STEAM, n = 6 })
					end
				end },
				{ 2.4, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", W + UP * 6, { tx = "GLUGLUGLU!", c = c, size = 1 })
					S.show("ring", W + UP * 0.5, { c = c, r = 7, n = 2 })
					S.fx("nova", { c = c, pos = W + UP, r = 7 })
					S.hit(u, W, 7, 3 * k, { knock = 20, burn = 1, fx = item.fx, bag = rec })
				end },
				{ 3.0, function()
					S.fade(valve, 0.4)
					S.fade(key, 0.4)
				end },
			})
		end,
	}
end
