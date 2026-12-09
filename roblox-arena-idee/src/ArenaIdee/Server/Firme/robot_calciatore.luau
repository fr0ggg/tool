-- ROBOT CALCIATORE (stella S, throw): il tiro calcolato che rimbalza tra i nemici resta. In piu' accanto a
-- te si piazza il robottino calciatore per la PUNIZIONE A GIRO: davanti al nemico spuntano tre sagome-barriera
-- di gommapiuma e sopra il robot scorrono i conti, "EFFETTO: 87%". Rincorsa, calcio: la barriera salta tutta
-- insieme, "HOP!"... ma il pallone gira largo attorno a lei e piomba sul nemico (il cerchio e' l'avviso):
-- "GOL!". Rimbalza, il robot lo rimette giu' di testa, e le sagome si guardano tra loro: "...EH?".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(240, 240, 240)
	local BLACK = Color3.fromRGB(35, 35, 40)
	local FOAM = Color3.fromRGB(255, 190, 60)
	local GRASS = Color3.fromRGB(90, 230, 110)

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
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cW = item.colors[1] or WHITE
			local cK = item.colors[2] or BLACK
			local c = G.fxColor(item.fx, GRASS)
			local side = Vector3.new(-dir.Z, 0, dir.X)
			local R = S.ground(G.pos(u) + side * 4)
			local L = 4
			local bits = {
				{ S.part({ size = Vector3.new(1.8, 2, 1.2), color = cW, mat = "Metal", life = L }), CFrame.new(0, 2.6, 0) },
				{ S.part({ size = Vector3.new(1.4, 1.1, 1.2), color = cK, mat = "Metal", life = L }), CFrame.new(0, 4.2, 0) },
				{ S.part({ size = Vector3.new(1, 0.25, 0.1), color = c, neon = true, life = L }), CFrame.new(0, 4.3, -0.62) },
				{ S.part({ size = Vector3.new(0.5, 1.6, 0.5), color = cK, mat = "Metal", life = L }), CFrame.new(-0.5, 0.8, 0) },
			}
			local leg = S.part({ size = Vector3.new(0.5, 1.6, 0.5), color = cK, mat = "Metal", life = L })
			local ball = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = cW, life = L })
			local st = { pos = R, d = dir, kick = 0, hop = 0, look = 0 }
			local wall = {}
			S.loop(function()
				if not ball.Parent then
					return false
				end
				local f = S.face(st.pos, st.d)
				for i = 1, #bits do
					bits[i][1].CFrame = f * bits[i][2]
				end
				leg.CFrame = f * CFrame.new(0.5, 1.6, 0) * CFrame.Angles(st.kick, 0, 0) * CFrame.new(0, -0.8, 0)
				for i = 1, #wall do
					local w = wall[i]
					local turn = st.look * ((i == 2) and 0 or ((i == 1) and 1 or -1)) * 1.2
					w.p.CFrame = S.face(w.at + UP * (2 + st.hop), w.d) * CFrame.Angles(0, turn, 0)
					w.h.CFrame = w.p.CFrame * CFrame.new(0, 2.6, 0)
				end
				return true
			end, L)
			S.say(bits[2][1], "PUNIZIONE! CALCOLO...", c, 0.8)
			local P, d, A
			S.seq({
				{ 0.25, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 55)
					P = S.ground(e and G.pos(e) or (R + dir * 16))
					d = G.flatDir(R, P)
					if d.Magnitude < 0.1 then
						d = dir
					end
					st.d = d
					local sd = Vector3.new(-d.Z, 0, d.X)
					for i = 1, 3 do
						wall[i] = {
							at = S.ground(P - d * 5 + sd * (i - 2) * 1.6),
							d = -d,
							p = S.part({ size = Vector3.new(1.4, 4, 0.4), color = FOAM, mat = "Fabric", life = L - 0.3 }),
							h = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = FOAM, mat = "Fabric", life = L - 0.3 }),
						}
					end
					A = R + d * 1.5 + UP * 0.8
					ball.CFrame = CFrame.new(A)
					S.show("holo", bits[2][1], { tx = "EFFETTO: 87%", c = c, dur = 1 })
					S.warn(P, 4, 1.6, c)
					local from = st.pos
					S.anim(0.4, function(a)
						st.pos = from - d * 3 * S.ease.out(a)
					end)
				end },
				{ 0.75, function()
					if not P then
						return
					end
					local from = st.pos
					S.anim(0.35, function(a)
						st.pos = from + d * 2.4 * a
						st.kick = -0.6 * a
					end)
				end },
				{ 1.1, function()
					if not (P and S.alive(rec) and u.alive) then
						return
					end
					S.anim(0.15, function(a)
						st.kick = -0.6 + 2 * a
					end)
					S.show("label", A + UP * 3, { tx = "TOC!", c = cW, size = 0.7 })
					local sd = Vector3.new(-d.Z, 0, d.X)
					local C = (A + P) / 2 + sd * 9 + UP * 4
					local to = P + UP * 1.5
					S.anim(0.8, function(a)
						local b = A * ((1 - a) * (1 - a)) + C * (2 * a * (1 - a)) + to * (a * a)
						ball.CFrame = CFrame.new(b) * CFrame.Angles(a * 20, a * 9, 0)
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "GOL!", c = c, size = 1.4 })
						S.show("confetti", P + UP * 3, { c = cW, c2 = c, n = 18 })
						S.hit(u, P, 4, 10 * k, { knock = 20, up = 10, fx = item.fx, bag = rec })
						S.warn(P, 3.5, 0.65, cW)
						S.anim(0.65, function(a)
							ball.CFrame = CFrame.new(to + UP * (9 * 4 * a * (1 - a)) + d * 0.5 * a)
						end, function()
							if S.alive(rec) and u.alive then
								S.show("label", P + UP * 5, { tx = "E DI TESTA!", c = cW, size = 0.9 })
								S.hit(u, P, 3.5, 4 * k, { knock = 12, fx = item.fx, bag = rec })
							end
							S.fade(ball, 0.4)
						end)
					end)
				end },
				{ 1.3, function()
					if not P then
						return
					end
					S.show("label", P - d * 5 + UP * 6, { tx = "HOP!", c = FOAM, size = 0.9 })
					S.anim(0.5, function(a)
						st.hop = 3 * math.sin(a * math.pi)
					end)
				end },
				{ 2.5, function()
					if not wall[2] then
						return
					end
					S.anim(0.3, function(a)
						st.look = a
					end)
					S.say(wall[2].h, "...EH?", FOAM, 0.7)
				end },
				{ 3.4, function()
					for i = 1, #bits do
						S.fade(bits[i][1], 0.4)
					end
					S.fade(leg, 0.4)
					for i = 1, #wall do
						S.fade(wall[i].p, 0.3)
						S.fade(wall[i].h, 0.3)
					end
				end },
			})
		end,
	}
end
