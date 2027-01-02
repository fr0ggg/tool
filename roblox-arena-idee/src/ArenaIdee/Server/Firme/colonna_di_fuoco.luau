-- COLONNA DI FUOCO (stella M, strike): una fiammella con due occhietti fa capolino da un buco nel terreno,
-- si guarda attorno ("DOVE SEI?"), si rintana e rispunta piu' vicina, come una talpa. Al terzo buco e' proprio
-- sotto il nemico (cerchio d'avviso): "ECCOTI!", e diventa una COLONNA di fuoco altissima, con base e
-- capitello di pietra come quelle dei templi, che lo spara in aria. Alla fine il capitello gli cade in testa: "TONF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FIRE = Color3.fromRGB(255, 120, 20)
	local GOLD = Color3.fromRGB(255, 210, 70)
	local STONE = Color3.fromRGB(225, 215, 195)
	local VERT = CFrame.Angles(0, 0, math.pi / 2)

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
			local k = S.mul(item)
			local cF = G.fxColor(item.fx, item.colors[1] or FIRE)
			local cG = item.colors[2] or GOLD
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local E = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), E)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.7
				local hole = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 2.4, 2.4), color = Color3.fromRGB(35, 25, 20), life = L })
				local flame = S.part({ shape = "Ball", size = Vector3.new(1.6, 2.4, 1.6), color = cF, neon = true, life = L })
				local eyes = {
					S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = Color3.fromRGB(20, 20, 20), life = L }),
					S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = Color3.fromRGB(20, 20, 20), life = L }),
				}
				local st = { H = G.pos(u), up = 0, look = 0, on = true }
				S.loop(function(dt, t)
					if not flame.Parent then
						return false
					end
					if not st.on then
						return true
					end
					hole.CFrame = CFrame.new(st.H + UP * 0.08) * VERT
					local y = -1.4 + 2.4 * st.up
					local fl = 1 + 0.12 * math.sin(t * 20)
					flame.Size = Vector3.new(1.6 * fl, 2.4 / fl, 1.6 * fl)
					local face = CFrame.new(st.H + UP * y) * CFrame.Angles(0, st.look + 0.6 * math.sin(t * 3), 0)
					flame.CFrame = face
					eyes[1].CFrame = face * CFrame.new(0.35, 0.4, -0.7)
					eyes[2].CFrame = face * CFrame.new(-0.35, 0.4, -0.7)
					return true
				end, L)
				local look = math.atan2(d.X, d.Z) + math.pi
				st.look = look
				local spots = {
					S.ground(G.pos(u) + d * 4 + side * 2),
					S.ground(G.pos(u):Lerp(E, 0.55) - side * 2),
				}
				local texts = { "DOVE SEI?", "...DI QUA?" }
				local function peek(P, text, stay)
					st.H = P
					S.show("smoke", P + UP * 0.5, { c = Color3.fromRGB(90, 70, 50), n = 4, r = 1.2 })
					S.anim(0.2, function(a)
						st.up = S.ease.back(a)
					end)
					if text then
						S.say(flame, text, cG, 0.45)
					end
					if not stay then
						G.after(0.4, function()
							S.anim(0.12, function(a)
								st.up = 1 - a
							end)
						end, "colonna rintana")
					end
				end
				peek(spots[1], texts[1])
				G.after(0.6, function()
					if S.alive(rec) and u.alive then
						peek(spots[2], texts[2])
					end
				end, "colonna buco2")
				local T = E
				G.after(1.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					T = S.ground(e and e.alive and G.pos(e) or E)
					peek(T, "ECCOTI!", true)
					S.warn(T, 4, 0.7, cF)
				end, "colonna buco3")
				local base, shaft, capital
				G.after(1.9, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					st.on = false
					S.fade(flame, 0.1)
					S.fade(eyes[1], 0.1)
					S.fade(eyes[2], 0.1)
					base = S.part({ size = Vector3.new(7, 1.2, 7), color = STONE, mat = "Marble", life = 1.8, cf = CFrame.new(T + UP * 0.6) })
					shaft = S.part({ shape = "Cylinder", size = Vector3.new(1, 5, 5), color = cF, neon = true, transp = 0.1, life = 1.8 })
					capital = S.part({ size = Vector3.new(7, 1.2, 7), color = STONE, mat = "Marble", life = 2.2 })
					S.anim(0.3, function(a)
						local h = 1 + 26 * S.ease.out(a)
						shaft.Size = Vector3.new(h, 5, 5)
						shaft.CFrame = CFrame.new(T + UP * (1.2 + h / 2)) * VERT
						capital.CFrame = CFrame.new(T + UP * (1.8 + h))
					end)
					S.fx("geyser", { c = cF, pos = T, r = 4 })
					S.shake(T, 0.8)
					S.show("label", T + UP * 12, { tx = "COLONNA!", c = cG, size = 1.4 })
					S.hit(u, T, 4, 12 * k, { knock = 10, up = 24, burn = 2, fx = item.fx, bag = rec })
				end, "colonna fuoco")
				G.after(2.4, function()
					if not (S.alive(rec) and u.alive and capital) then
						return
					end
					local P = S.ground(e and e.alive and G.pos(e) or T)
					S.warn(P, 4, 0.65, STONE)
					S.fade(shaft, 0.4)
					S.fade(base, 0.4)
					local c0 = capital.Position
					S.say(capital, "OPS...", STONE, 0.5)
					G.after(0.25, function()
						S.anim(0.4, function(a)
							if capital.Parent then
								capital.CFrame = CFrame.new(c0:Lerp(P + UP * 0.6, a * a)) * CFrame.Angles(a * 0.6, 0, a * 0.4)
							end
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 6, { tx = "TONF!", c = STONE, size = 1.2 })
							S.fx("thud", { pos = P, r = 4 })
							S.hit(u, P, 4, 5 * k, { knock = 8, stun = 0.5, fx = item.fx, bag = rec })
							S.fade(capital, 0.4)
							S.fade(hole, 0.3)
						end)
					end, "colonna capitello")
				end, "colonna crollo")
			end, "colonna_di_fuoco")
		end,
	}
end
