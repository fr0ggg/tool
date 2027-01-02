-- BARATTOLO A MOLLA (stella M, trap): i barattoli-scherzo restano a terra come sempre. In piu' accanto al
-- nemico spunta un barattolo gigante di "NOCCIOLINE?": il coperchio gira da solo, "CRIC... CRIC...", poi
-- "SBOIIING!": il serpente di stoffa schizza dritto in cielo e sparisce. Tutti guardano in su ("...DOVE E'
-- ANDATO?", il cerchio e' l'avviso). "FIUUU!": ricade proprio sul nemico e gli si arrotola attorno come una
-- molla, "PRESO!", e lo fa saltellare come un pogo, "BOING! BOING!", fino al lancio finale: "SPROING!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(60, 170, 70)
	local YELLOW = Color3.fromRGB(250, 210, 60)
	local N = 7

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cG = item.colors[1] or GREEN
			local cY = item.colors[2] or YELLOW
			local c = G.fxColor(item.fx, cY)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local me = G.pos(u)
				local P = S.ground(e and G.pos(e) or (me + dir * 16))
				local d = G.flatDir(me, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local C = S.ground(P - d * 2 + Vector3.new(-d.Z, 0, d.X) * 4)
				local L = 3.6
				local can = S.part({ shape = "Cylinder", size = Vector3.new(3, 2.6, 2.6), color = cG, mat = "Metal", life = L })
				local band = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 2.7, 2.7), color = cY, life = L })
				local lid = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 2.7, 2.7), color = Color3.fromRGB(190, 190, 200), mat = "Metal", life = L })
				local segs = {}
				for i = 1, N do
					segs[i] = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = (i % 2 == 0) and cY or cG, mat = "Fabric", transp = 1, life = L })
				end
				local st = { y = -3, mode = "in", h = 0, drop = 0, bounce = 0, T = P, lidSpin = 0, lidOff = false }
				S.loop(function(dt, t)
					if not can.Parent then
						return false
					end
					local cbase = C + UP * (1.5 + st.y)
					can.CFrame = CFrame.new(cbase) * CFrame.Angles(0, 0, math.pi / 2)
					band.CFrame = can.CFrame
					if not st.lidOff then
						lid.CFrame = CFrame.new(cbase + UP * 1.6) * CFrame.Angles(0, st.lidSpin, math.pi / 2)
					end
					if st.mode == "coil" and e and e.alive then
						st.T = G.pos(e)
					end
					for i = 1, N do
						local p
						if st.mode == "column" then
							p = cbase + UP * (1.5 + i * st.h / N) + Vector3.new(math.sin(t * 9 + i) * 0.3, 0, 0)
						elseif st.mode == "coil" then
							local a = i * 1.4 + t * 5
							p = st.T + Vector3.new(math.cos(a), 0, math.sin(a)) * 1.5 + UP * (-2 + i * 0.6 + st.bounce + st.drop)
						else
							p = cbase
						end
						segs[i].CFrame = CFrame.new(p)
					end
					return S.alive(rec)
				end, L)
				S.anim(0.25, function(a)
					st.y = -3 * (1 - S.ease.back(a))
				end)
				S.say(can, "NOCCIOLINE?", cY, 0.6)
				S.show("label", C + UP * 5, { tx = "CRIC... CRIC...", c = cY, size = 0.6 })
				S.anim(0.4, function(a)
					st.lidSpin = a * 5
				end)
				S.seq({
					{ 0.55, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.lidOff = true
						S.fly(lid, lid.Position, C + UP * 12 + d * 3, 0.6, 2, function()
							S.fade(lid, 0.2)
						end, 2)
						for i = 1, N do
							segs[i].Transparency = 0
						end
						st.mode = "column"
						S.show("label", C + UP * 7, { tx = "SBOIIING!", c = cG, size = 1.1 })
						S.anim(0.35, function(a)
							st.h = 50 * a * a
						end)
						if e and e.alive then
							P = S.ground(G.pos(e))
						end
						S.warn(P, 3.5, 1.15, c)
						S.say(P + UP * 6, "...DOVE E' ANDATO?", cY, 0.8)
					end },
					{ 1.3, function()
						st.mode = "coil"
						st.drop = 40
						S.show("label", P + UP * 9, { tx = "FIUUU!", c = cY, size = 0.9 })
						S.anim(0.4, function(a)
							st.drop = 40 * (1 - a * a)
						end)
					end },
					{ 1.7, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "PRESO!", c = cG, size = 1 })
						S.hit(u, P, 3.5, 5 * k, { knock = 0, stun = 0.4, fx = item.fx, bag = rec })
						P = S.ground(st.T)
						S.warn(P, 3.2, 1.2, c)
					end },
				})
				local function hop(at, dmg, up, word, big)
					G.after(at, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * (6 + up / 10), { tx = word, c = cG, size = big and 1.4 or 0.8 })
						S.anim(0.3, function(a)
							st.bounce = math.sin(a * math.pi) * 1.2
						end)
						S.hit(u, P, big and 3.6 or 3.2, dmg * k, { knock = big and 10 or 0, up = up, fx = item.fx, bag = rec })
					end, "barattolo hop")
				end
				hop(2.2, 2, 14, "BOING!")
				hop(2.55, 2, 16, "BOING!")
				hop(2.9, 5, 34, "SPROING!", true)
				G.after(3, function()
					st.mode = "in"
					S.show("confetti", P + UP * 3, { c = cG, c2 = cY, n = 10 })
					S.anim(0.4, function(a)
						st.y = -3.2 * a
					end, function()
						S.fade(can, 0.15)
						S.fade(band, 0.15)
					end)
				end, "barattolo fine")
			end, "barattolo a molla")
		end,
	}
end
