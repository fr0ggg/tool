-- TAGLIERINA (stella I, strike): sotto il nemico scivola il piano verde a quadretti di una taglierina da
-- ufficio gigante, col cartello "ATTENZIONE ALLE DITA!". Il braccio con la lama si alza cigolando mentre la
-- linea tratteggiata si accende (l'avviso)... "ZAC!": giu' di colpo, e il foglio sotto di lui si divide a
-- meta'. "DI TRAVERSO!": il braccio si sposta, nuova linea, secondo "ZAC!" e il foglio vola in coriandoli.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(60, 150, 90)
	local GRID = Color3.fromRGB(170, 230, 190)
	local STEEL = Color3.fromRGB(200, 205, 215)
	local PAPER = Color3.fromRGB(250, 250, 245)
	local L = 13

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local steel = item.colors[1] or STEEL
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 80, 60))
			local P, d, side, arm, grip, sheet
			local st = { ax = nil, lift = 0 }
			local function placeArm()
				if not (arm and arm.Parent and st.ax) then
					return
				end
				local Hn = P - st.ax * (L / 2) + UP * 0.7
				local F = CFrame.lookAt(Hn, Hn + st.ax) * CFrame.Angles(math.rad(65) * st.lift, 0, 0)
				arm.CFrame = F * CFrame.new(0, 0, -L / 2)
				grip.CFrame = F * CFrame.new(0, 0.7, -L) * CFrame.Angles(0, math.pi / 2, 0)
			end
			local function dashes(ax)
				for i = -3, 3 do
					S.part({ size = Vector3.new(0.4, 0.12, 1.1), color = c, neon = true, life = 0.85, cf = S.face(P + ax * (i * 1.8) + UP * 0.45, ax) })
				end
			end
			local function cut(ax, dmg, opts, label)
				S.anim(0.1, function(a)
					st.lift = 1 - a
					placeArm()
				end)
				S.show("label", P + UP * 7, { tx = label, c = steel, size = 1.3 })
				S.shake(P, 0.6)
				S.show("sparkle", P + UP * 0.8, { c = steel, n = 6 })
				S.line(u, P - ax * (L / 2) + UP * 1.5, P + ax * (L / 2) + UP * 1.5, 2.2, dmg, opts)
			end
			local function lift(time)
				S.anim(time, function(a)
					st.lift = S.ease.out(a)
					placeArm()
				end)
			end
			S.seq({
				-- il piano e il braccio
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 55)
					P = S.ground(e and G.pos(e) or (G.pos(u) + (dir or S.dir(u)) * 16))
					d = G.flatDir(G.pos(u), P)
					if d.Magnitude < 0.1 then
						d = Vector3.new(0, 0, -1)
					end
					side = Vector3.new(-d.Z, 0, d.X)
					S.part({ size = Vector3.new(L, 0.3, L), color = GREEN, life = 3.8, cf = S.face(P + UP * 0.15, d) })
					for i = -2, 2 do
						S.part({ size = Vector3.new(0.12, 0.32, L), color = GRID, life = 3.8, cf = S.face(P + side * (i * 2.6) + UP * 0.16, d) })
					end
					sheet = S.part({ size = Vector3.new(6, 0.1, 6), color = PAPER, life = 3.8, cf = S.face(P + UP * 0.36, d) })
					arm = S.part({ size = Vector3.new(0.8, 0.5, L), color = steel, mat = "Metal", life = 3.8 })
					grip = S.part({ shape = "Cylinder", size = Vector3.new(2.2, 1, 1), color = Color3.fromRGB(30, 30, 35), life = 3.8 })
					st.ax = side
					placeArm()
					S.say(P - d * (L / 2) + side * (L / 2) + UP * 3, "ATTENZIONE ALLE DITA!", Color3.fromRGB(255, 220, 60), 2.2)
					S.say(arm, "CRIIIC...", steel, 0.7)
					S.warn(P, 3, 0.9, c)
					dashes(side)
					lift(0.7)
				end },
				-- primo ZAC
				{ 1.1, function()
					if not (S.alive(rec) and u.alive and P) then
						return
					end
					cut(side, 8 * k, { knock = 25, stun = 0.6, fx = item.fx, bag = rec }, "ZAC!")
					if sheet and sheet.Parent then
						S.remove(sheet)
						for s = -1, 1, 2 do
							local half = S.part({ size = Vector3.new(6, 0.1, 2.9), color = PAPER, life = 1.4, cf = S.face(P + d * (1.5 * s) + UP * 0.4, d) })
							S.fly(half, half.Position, P + d * (5 * s) + UP * 0.4, 0.6, 2, nil, 1)
						end
					end
				end },
				-- di traverso: il braccio si sposta
				{ 1.5, function()
					if not (S.alive(rec) and u.alive and P) then
						return
					end
					st.ax = d
					placeArm()
					S.say(arm, "DI TRAVERSO!", steel, 0.8)
					S.warn(P, 3, 0.8, c)
					dashes(d)
					lift(0.6)
				end },
				-- secondo ZAC
				{ 2.3, function()
					if not (S.alive(rec) and u.alive and P) then
						return
					end
					cut(d, 7 * k, { knock = 40, up = 12, fx = item.fx, bag = rec }, "TAGLIO PERFETTO!")
					S.show("props", P + UP * 2, { mode = "cube", c = PAPER, n = 12, size = 0.5 })
					S.show("confetti", P + UP * 3, { c = PAPER, c2 = GREEN, n = 12 })
				end },
				{ 3.1, function()
					if arm and arm.Parent then
						S.fade(arm, 0.5)
						S.fade(grip, 0.5)
					end
				end },
			})
		end,
	}
end
