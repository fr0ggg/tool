-- AMBRA (stella H, strike): sopra il nemico spunta un ramo di pino e dalla corteccia cola una goccia di
-- resina che si gonfia piano piano ("GLOP..."), col cerchio d'avviso a terra. Poi cade: "SPLOT!", il
-- nemico resta chiuso in una grossa bolla d'ambra con il cartellino "ESEMPLARE RARO", fermo come un
-- insetto di un milione di anni fa. Dopo un attimo l'ambra si crepa ("CRIC...") e scoppia: "CRACK!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local AMBER = Color3.fromRGB(255, 150, 30)
	local BARK = Color3.fromRGB(100, 70, 45)
	local TAG = Color3.fromRGB(245, 235, 200)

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
			local c = G.fxColor(item.fx, item.colors[1] or AMBER)
			local R = math.clamp(4 * (item.size or 1), 3.5, 6)
			local P, branch, drop, ball
			S.seq({
				-- il ramo e la goccia che si gonfia
				{ 0.2, function()
					local e = S.enemy(u, 55)
					P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 16))
					local d = G.flatDir(G.pos(u), P)
					local top = P + UP * 12
					branch = S.part({ size = Vector3.new(1, 1, 10), color = BARK, mat = "Wood", life = 3.6,
						cf = CFrame.lookAt(top + UP * 1.2, top + UP * 1.2 + Vector3.new(-d.Z, 0, d.X)) })
					for i = 1, 3 do
						S.part({ size = Vector3.new(0.3, 0.3, 2), color = Color3.fromRGB(40, 110, 50), life = 3.6, parent = branch.Parent,
							cf = branch.CFrame * CFrame.new(0, 0.4, (i - 2) * 3) * CFrame.Angles(0.8, (i - 2) * 0.7, 0) })
					end
					drop = S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = c, mat = "Glass", transp = 0.25, life = 1.2 })
					S.anim(0.8, function(a)
						if drop.Parent then
							local s = 0.3 + 1.5 * a
							drop.Size = Vector3.new(s, s * 1.2, s)
							drop.CFrame = CFrame.new(top - UP * (s * 0.6))
						end
					end)
					S.say(top + UP * 3, "GLOP...", c, 0.8)
					S.warn(P, R, 1.0, c)
				end },
				-- la goccia cade: imprigionato
				{ 1.1, function()
					if not (S.alive(rec) and drop and drop.Parent) then
						return
					end
					local from = drop.Position
					S.anim(0.2, function(a)
						if drop.Parent then
							drop.CFrame = CFrame.new(from:Lerp(P + UP * 2, a * a))
						end
					end, function()
						S.remove(drop)
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "SPLOT!", c = c, size = 1.2 })
						ball = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = c, mat = "Glass", transp = 0.45, life = 2.3 })
						S.anim(0.25, function(a)
							if ball.Parent then
								local s = R * 1.6 * S.ease.back(a)
								ball.Size = Vector3.new(s, s, s)
								ball.CFrame = CFrame.new(P + UP * 2.5)
							end
						end)
						S.hit(u, P, R, 8 * k, { knock = 0, stun = 1.6, fx = item.fx, bag = rec })
						local tag = S.part({ size = Vector3.new(2.4, 1.2, 0.15), color = TAG, life = 2.3,
							cf = CFrame.lookAt(P + UP * 0.8 + G.flatDir(P, G.pos(u)) * R * 0.9, G.pos(u) + UP * 0.01) })
						S.say(tag, "ESEMPLARE RARO", BARK, 1.3)
						S.show("sparkle", P + UP * 3, { c = c, n = 8 })
					end)
				end },
				-- si crepa
				{ 2.0, function()
					if not (S.alive(rec) and ball and ball.Parent) then
						return
					end
					S.say(ball, "CRIC...", TAG, 0.6)
					S.warn(P, R + 2, 0.7, c)
					S.anim(0.7, function(a)
						if ball.Parent then
							ball.CFrame = CFrame.new(P + UP * 2.5 + Vector3.new(math.sin(a * 60) * 0.2 * a, 0, 0))
						end
					end)
				end },
				-- CRACK
				{ 2.75, function()
					if not (S.alive(rec) and u.alive and ball and ball.Parent) then
						return
					end
					S.remove(ball)
					S.show("label", P + UP * 7, { tx = "CRACK!", c = c, size = 1.4 })
					S.show("props", P + UP * 2.5, { mode = "wedge", c = c, c2 = TAG, n = 10, size = 0.7 })
					S.shake(P, 0.9)
					S.hit(u, P, R + 2, 6 * k, { knock = 45, up = 18, fx = item.fx, bag = rec })
					if branch and branch.Parent then
						S.fade(branch, 0.5)
					end
				end },
			})
		end,
	}
end
