-- LABORATORIO SEGRETO (stella O, build): il laboratorio blindato che spunta da terra e ti protegge resta.
-- Ma il laboratorio e' segreto e ha uscite dappertutto: accanto al nemico sbuca un PERISCOPIO che si guarda
-- intorno, "TUTTO TRANQUILLO...", poi si gira di scatto: "TI VEDO!" e la sirena lampeggia. Sotto i piedi
-- del nemico si disegna una botola (il cerchio e' l'avviso): si spalanca e una molla lo spara in aria, "SBOING!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREY = Color3.fromRGB(110, 115, 125)
	local GREEN = Color3.fromRGB(70, 255, 120)
	local RED = Color3.fromRGB(255, 50, 50)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cG = item.colors[1] or GREY
			local c = G.fxColor(item.fx, item.colors[2] or GREEN)
			local L = 4.1
			local P, Z, d
			local tube, head, lens, siren
			local doors, rings, plate = {}, {}, nil
			local st = { y = -6, look = 0, doors = 0, spring = 0, alarm = false }
			S.seq({
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 50)
					P = S.ground(e and G.pos(e) or spot)
					d = G.flatDir(G.pos(u), P)
					if d.Magnitude < 0.1 then
						d = dir
					end
					Z = P + Vector3.new(-d.Z, 0, d.X) * 5
					tube = S.part({ shape = "Cylinder", size = Vector3.new(6, 0.8, 0.8), color = cG, mat = "Metal", life = L })
					head = S.part({ size = Vector3.new(1.4, 1.2, 2.2), color = cG, mat = "Metal", life = L })
					lens = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1, 1), color = c, neon = true, life = L })
					siren = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = RED, neon = true, transp = 1, life = L })
					for i = 1, 2 do
						doors[i] = S.part({ size = Vector3.new(2.4, 0.3, 4.8), color = cG, mat = "DiamondPlate", life = L })
					end
					for i = 1, 5 do
						rings[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 3.4, 3.4), color = Color3.fromRGB(200, 200, 210), mat = "Metal", transp = 1, life = L })
					end
					plate = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 4, 4), color = c, transp = 1, life = L })
					S.loop(function(dt, t)
						if not tube.Parent then
							return false
						end
						local base = Z + UP * st.y
						tube.CFrame = CFrame.new(base + UP * 3) * CFrame.Angles(0, 0, math.pi / 2)
						local f = CFrame.new(base + UP * 6.4) * CFrame.Angles(0, st.look, 0)
						head.CFrame = f
						lens.CFrame = f * CFrame.new(0, 0, -1.15) * CFrame.Angles(0, math.pi / 2, 0)
						siren.CFrame = f * CFrame.new(0, 0.9, 0)
						if st.alarm then
							siren.Transparency = (math.floor(t * 8) % 2 == 0) and 0 or 0.7
						end
						local o = S.face(P, d)
						for i = 1, 2 do
							local s = i == 1 and 1 or -1
							doors[i].CFrame = o * CFrame.new(s * 2.4, 0.15, 0) * CFrame.Angles(0, 0, s * st.doors) * CFrame.new(-s * 1.2, 0, 0)
						end
						for i = 1, 5 do
							rings[i].CFrame = CFrame.new(P + UP * (-1.5 + i * 0.25 + i * st.spring)) * CFrame.Angles(0, 0, math.pi / 2)
						end
						plate.CFrame = CFrame.new(P + UP * (0 + 6 * st.spring)) * CFrame.Angles(0, 0, math.pi / 2)
						return S.alive(rec)
					end, L)
					S.anim(0.35, function(a)
						st.y = -6 + 6 * S.ease.back(a)
					end)
					S.anim(0.8, function(a)
						st.look = math.sin(a * math.pi * 2) * 1.4
					end)
					S.say(Z + UP * 9, "TUTTO TRANQUILLO...", cG, 0.7)
				end },
				{ 1.0, function()
					if not P then
						return
					end
					local want = math.atan2(-(P - Z).X, -(P - Z).Z)
					local from = st.look
					S.anim(0.12, function(a)
						st.look = from + (want - from) * a
					end)
					st.alarm = true
					S.say(Z + UP * 9, "TI VEDO!", RED, 0.7)
					S.show("glyphs", Z + UP * 8, { tx = "!", c = RED, mode = "burst", n = 3 })
					S.warn(P, 3.6, 0.85, c)
				end },
				{ 1.85, function()
					if not (P and S.alive(rec) and u.alive) then
						return
					end
					S.anim(0.12, function(a)
						st.doors = 1.9 * a
					end)
					S.show("label", P + UP * 4, { tx = "BOTOLA!", c = cG, size = 1 })
					for i = 1, 5 do
						rings[i].Transparency = 0
					end
					plate.Transparency = 0
					S.anim(0.15, function(a)
						st.spring = S.ease.back(a)
					end)
					S.show("label", P + UP * 8, { tx = "SBOING!", c = c, size = 1.4 })
					S.hit(u, P, 3.6, 10 * k, { knock = 4, up = 42, stun = 0.5, fx = item.fx, bag = rec })
				end },
				{ 2.6, function()
					if not P then
						return
					end
					S.anim(0.25, function(a)
						st.spring = 1 - a
					end, function()
						for i = 1, 5 do
							rings[i].Transparency = 1
						end
						plate.Transparency = 1
						S.anim(0.15, function(a)
							st.doors = 1.9 * (1 - a)
						end)
						S.show("label", P + UP * 3, { tx = "CLANK!", c = cG, size = 0.8 })
					end)
					st.alarm = false
					siren.Transparency = 1
					S.say(Z + UP * 9, "MISSIONE COMPIUTA!", c, 0.7)
				end },
				{ 3.3, function()
					if not P then
						return
					end
					S.anim(0.4, function(a)
						st.y = -7 * a
					end)
					for i = 1, 2 do
						S.fade(doors[i], 0.5)
					end
				end },
			})
		end,
	}
end
