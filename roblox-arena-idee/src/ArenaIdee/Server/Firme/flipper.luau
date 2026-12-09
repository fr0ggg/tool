-- FLIPPER (stella H, throw): davanti a te spuntano due palette da flipper e dal cielo cade la pallina
-- d'acciaio. A terra si accende la corsia fino al nemico, poi "CLAK!": le palette scattano e la pallina
-- corre a colpirlo ("DING! 1000"), rimbalza indietro ad arco e le palette la ribattono di nuovo
-- ("DING! 5000"). Al terzo ritorno la pallina si divide in tre a ventaglio: "MULTIBALL!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(200, 205, 215)
	local PAD = Color3.fromRGB(240, 60, 70)
	local LANE = Color3.fromRGB(255, 220, 70)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.6
			rec.expires = G.now() + 4.6
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, LANE)
			local BR = 1 * math.clamp(item.size or 1, 0.8, 1.6)
			local d = dir
			local side = Vector3.new(-d.Z, 0, d.X)
			local F = S.ground(G.pos(u) + d * 3) + UP * 0.7
			local pads = {
				{ piv = F - side * 2.4, s = 1, part = S.part({ size = Vector3.new(0.5, 0.7, 2.4), color = item.colors[2] or PAD, life = 4.4 }) },
				{ piv = F + side * 2.4, s = -1, part = S.part({ size = Vector3.new(0.5, 0.7, 2.4), color = item.colors[2] or PAD, life = 4.4 }) },
			}
			local st = { up = 0 }
			local function putPads()
				for i = 1, 2 do
					local p = pads[i]
					if p.part.Parent then
						local v = (side * p.s + d * (-0.7 + 1.3 * st.up)).Unit
						p.part.CFrame = CFrame.lookAt(p.piv + v * 1.2, p.piv + v * 2.4)
					end
				end
			end
			putPads()
			local H = F + d * 0.6 + UP * BR * 0.3
			local ball = S.part({ shape = "Ball", size = Vector3.new(BR * 2, BR * 2, BR * 2), color = item.colors[1] or STEEL, mat = "Metal", life = 4.4 })
			S.fly(ball, H + UP * 14, H, 0.35, 0)
			S.say(u.model, "PALLINA!", c, 0.6)
			local function lane(T)
				local L = (Vector3.new(T.X - H.X, 0, T.Z - H.Z)).Magnitude
				local dd = G.flatDir(H, T)
				S.part({ size = Vector3.new(1.4, 0.1, L), color = c, neon = true, transp = 0.45, life = 0.7,
					cf = S.face(S.ground(H) + dd * (L / 2) + UP * 0.1, dd) })
				S.warn(T, 3, 0.7, c)
			end
			local function flick()
				S.anim(0.08, function(a)
					st.up = a
					putPads()
				end, function()
					S.anim(0.25, function(a)
						st.up = 1 - a
						putPads()
					end)
				end)
				S.show("label", H + UP * 3, { tx = "CLAK!", c = Color3.new(1, 1, 1), size = 0.8 })
			end
			-- tiro lungo la corsia; all'arrivo colpisce e (se back) torna ad arco sulle palette
			local function shot(T, dmg, score, back)
				if not (S.alive(rec) and u.alive and ball.Parent) then
					return
				end
				flick()
				local from, seen, prev = ball.Position, {}, ball.Position
				local B = T + UP * BR
				S.anim(0.28, function(a)
					if ball.Parent then
						local p = from:Lerp(B, a)
						ball.CFrame = CFrame.new(p)
						S.sweep(u, prev, p, BR + 0.8, dmg, { knock = 25, fx = item.fx, bag = rec }, seen)
						prev = p
					end
				end, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.hit(u, T, 3, dmg, { knock = 25, fx = item.fx, bag = rec, skip = seen })
					S.show("label", T + UP * 5, { tx = score, c = c, size = 1 })
					S.show("sparkle", T + UP * 1, { c = c, n = 8, r = 2 })
					if back then
						S.fly(ball, ball.Position, H, 0.6, 7)
					end
				end)
			end
			local function target(fallback)
				local e = S.enemy(u, 45)
				return e and S.ground(G.pos(e)) or fallback
			end
			local P1 = S.ground(F + d * 22)
			S.seq({
				{ 0.2, function()
					P1 = target(P1)
					lane(P1)
				end },
				{ 0.9, function() shot(P1, 6 * k, "DING! 1000", true) end },
				{ 1.2, function()
					P1 = target(P1)
					lane(P1)
				end },
				{ 1.95, function() shot(P1, 6 * k, "DING! 5000", true) end },
				{ 2.25, function()
					P1 = target(P1)
					local dd = G.flatDir(H, P1)
					local sd = Vector3.new(-dd.Z, 0, dd.X)
					for i = -1, 1 do
						S.warn(S.ground(P1 + sd * i * 4), 2.6, 0.7, c)
					end
				end },
				{ 2.95, function()
					if not (S.alive(rec) and u.alive and ball.Parent) then
						return
					end
					flick()
					S.show("label", H + UP * 5, { tx = "MULTIBALL!", c = c, size = 1.3 })
					local dd = G.flatDir(H, P1)
					local sd = Vector3.new(-dd.Z, 0, dd.X)
					for i = -1, 1 do
						local T = S.ground(P1 + sd * i * 4)
						local b = (i == 0) and ball or S.part({ shape = "Ball", size = ball.Size, color = ball.Color, mat = "Metal", life = 1.2 })
						S.fly(b, H, T + UP * BR, 0.3, 1, function()
							if S.alive(rec) and u.alive then
								S.hit(u, T, 2.6, 3 * k, { knock = 30, up = 14, fx = item.fx, bag = rec })
								S.fx("pop", { c = c, pos = T, r = 2.5 })
							end
							S.fade(b, 0.4)
						end)
					end
				end },
				{ 3.6, function()
					for i = 1, 2 do
						S.fade(pads[i].part, 0.4)
					end
				end },
			})
		end,
	}
end
