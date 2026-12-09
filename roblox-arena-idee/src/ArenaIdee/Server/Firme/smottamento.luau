-- SMOTTAMENTO (stella J, strike): i sassi dal cielo cadono come sempre. In piu' accanto al nemico spunta
-- il cartello giallo "CADUTA MASSI!" e dietro di lui si alza una rampa di terra. A terra si accende la
-- corsia (l'avviso) e giu' dalla rampa rotolano due massi che lo travolgono... poi un masso ENORME che
-- rimbalza e gli piomba addosso: "BADABUM!". Alla fine il cartello si piega e cade: "OPS!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 205, 40)
	local BLACK = Color3.fromRGB(25, 25, 25)
	local GREY = Color3.fromRGB(150, 150, 155)
	local DIRT = Color3.fromRGB(125, 90, 60)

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
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local stone = item.colors[1] or Color3.fromRGB(140, 135, 125)
			local c = G.fxColor(item.fx, Color3.fromRGB(230, 150, 60))
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 16))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local Q = P + d * 10
				local RL, RH = 12, 7
				-- il cartello che sbuca da terra
				local S0 = P - side * 6
				local sg = { y = -5, tip = 0 }
				local pole = S.part({ size = Vector3.new(0.4, 5, 0.4), color = GREY, mat = "Metal", life = 4.2 })
				local sign = S.part({ size = Vector3.new(2.6, 2.6, 0.2), color = YELLOW, life = 4.2 })
				local bar = S.part({ size = Vector3.new(0.4, 1.1, 0.25), color = BLACK, life = 4.2 })
				local dot = S.part({ size = Vector3.new(0.4, 0.35, 0.25), color = BLACK, life = 4.2 })
				local function putSign()
					local base = S.face(S0 + UP * sg.y, -d) * CFrame.Angles(0, 0, sg.tip)
					pole.CFrame = base * CFrame.new(0, 2.5, 0)
					sign.CFrame = base * CFrame.new(0, 5.6, 0) * CFrame.Angles(0, 0, math.pi / 4)
					bar.CFrame = base * CFrame.new(0, 5.85, -0.15)
					dot.CFrame = base * CFrame.new(0, 5.0, -0.15)
				end
				putSign()
				S.anim(0.35, function(a)
					sg.y = -5 + 5 * S.ease.back(a)
					putSign()
				end, function()
					S.say(sign, "CADUTA MASSI!", YELLOW, 1.2)
				end)
				-- la rampa di terra dietro il nemico
				local ramp = S.part({ shape = "Wedge", size = Vector3.new(8, 0.2, RL), color = item.colors[2] or DIRT, mat = "Ground", life = 4.2 })
				S.anim(0.6, function(a)
					local h = math.max(0.2, RH * S.ease.out(a))
					if ramp.Parent then
						ramp.Size = Vector3.new(8, h, RL)
						ramp.CFrame = CFrame.lookAt(Q + d * (RL / 2) + UP * (h / 2), Q + d * (RL / 2) + UP * (h / 2) - d)
					end
				end)
				S.shake(Q, 0.8)
				local fin = P - d * 10
				local lane = nil
				G.after(0.5, function()
					if not S.alive(rec) then
						return
					end
					lane = S.part({ size = Vector3.new(4, 0.1, (fin - Q).Magnitude), color = c, neon = true, transp = 0.6, life = 2.4,
						cf = CFrame.lookAt((Q + fin) / 2 + UP * 0.08, fin + UP * 0.08) })
					S.warn(P, 3, 0.75, c)
				end, "smottamento corsia")
				-- un masso che rotola giu' dalla rampa
				local function roll(r, delay, dmg, big)
					G.after(delay, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local b = S.part({ shape = "Ball", size = Vector3.new(2 * r, 2 * r, 2 * r), color = stone, mat = "Slate", life = 2.2 })
						local top = Q + d * RL + UP * (RH + r)
						local foot = Q + UP * r
						local stop = big and (P + UP * r) or (fin + UP * r)
						local L1, L2 = (top - foot).Magnitude, (stop - foot).Magnitude
						local seen = {}
						local prev = top
						if big then
							S.warn(P, r + 1.5, 0.85, c)
							S.say(b, "OH-OH...", stone, 0.6)
						end
						S.anim((L1 + L2) / 28, function(a)
							local s = (L1 + L2) * a
							local p
							if s < L1 then
								p = top:Lerp(foot, s / L1)
							else
								local f = (s - L1) / L2
								p = foot:Lerp(stop, f)
								if big then
									p = p + UP * math.sin(math.pi * f) * 4
								end
							end
							if b.Parent then
								b.CFrame = CFrame.new(p) * CFrame.fromAxisAngle(side, -s / r)
							end
							if not big and u.alive then
								S.sweep(u, prev, p, r, dmg, { knock = 22, fx = item.fx, bag = rec }, seen)
							end
							prev = p
						end, function()
							if not big then
								S.fade(b, 0.3)
								return
							end
							S.remove(b, 0.4)
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 6, { tx = "BADABUM!", c = stone, size = 1.4 })
							S.fx("quake", { pos = P, r = r + 2 })
							S.show("props", P + UP, { mode = "wedge", c = stone, n = 8, size = 0.6 })
							S.hit(u, P, r + 1.5, dmg, { knock = 30, up = 16, stun = 0.5, fx = item.fx, bag = rec })
						end)
					end, "smottamento masso")
				end
				roll(1.4, 1.0, 4 * k, false)
				roll(1.4, 1.4, 4 * k, false)
				roll(2.6, 1.9, 9 * k, true)
				-- il cartello si piega e cade
				G.after(3.3, function()
					if lane and lane.Parent then
						S.fade(lane, 0.3)
					end
					S.say(sign, "OPS!", YELLOW, 0.6)
					S.anim(0.4, function(a)
						sg.tip = a * a * 1.4
						if pole.Parent then
							putSign()
						end
					end, function()
						S.fade(pole, 0.4)
						S.fade(sign, 0.4)
						S.fade(bar, 0.4)
						S.fade(dot, 0.4)
						S.fade(ramp, 0.4)
					end)
				end, "smottamento fine")
			end, "smottamento")
		end,
	}
end
