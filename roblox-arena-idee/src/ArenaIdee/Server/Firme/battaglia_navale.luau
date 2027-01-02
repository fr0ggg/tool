-- BATTAGLIA NAVALE (stella O, strike): i tre colpi che cadono dove miri restano come sempre. In piu' sotto
-- il nemico si allaga un laghetto con tre BARCHETTE DI CARTA che gli girano attorno, e dietro di lui si
-- alza la plancia coi buchi. Dal cielo piovono i PIOLI giganti, ognuno col suo cerchio prima: il bianco fa
-- "ACQUA!" (spruzzo), il rosso centra una barchetta, "COLPITO!", che si affloscia e affonda. L'ultimo
-- piolo, enorme, cade in mezzo al laghetto: "AFFONDATO!", e l'onda fa volare via tutti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(60, 140, 240)
	local RED = Color3.fromRGB(240, 50, 50)
	local WHITE = Color3.fromRGB(245, 245, 245)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cGrey = item.colors[1] or Color3.fromRGB(150, 155, 165)
			local cSea = item.colors[2] or WATER
			local c = G.fxColor(item.fx, RED)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.2
				local sea = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 9, 9), color = cSea, transp = 0.25, mat = "Glass", life = L,
					cf = CFrame.new(P + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2) })
				-- la plancia coi buchi, in piedi dietro il nemico
				local B = S.ground(P + d * 6.5)
				local panel = S.part({ size = Vector3.new(5, 4, 0.4), cf = S.face(B + UP * 2.5, -d), color = cGrey, life = L })
				local boats = {}
				for i = 1, 3 do
					local m = S.prop("paper", "boat", { WHITE, Color3.fromRGB(230, 230, 220) }, 1.4)
					S.remove(m, L)
					boats[i] = { m = m, ang = (i - 1) * math.pi * 2 / 3, run = true, pos = P }
				end
				local st = { on = true }
				S.loop(function(dt, t)
					if not (st.on and S.alive(rec)) then
						return false
					end
					for i = 1, 3 do
						local b = boats[i]
						if b.run and b.m.Parent then
							b.ang = b.ang + dt * 1.8
							b.pos = P + Vector3.new(math.cos(b.ang) * 2.6, 0, math.sin(b.ang) * 2.6)
							local tang = Vector3.new(-math.sin(b.ang), 0, math.cos(b.ang))
							S.place(b.m, S.face(b.pos + UP * (0.2 + math.sin(t * 6 + i) * 0.12), tang) * CFrame.Angles(0, 0, math.sin(t * 4 + i) * 0.15))
						end
					end
					return true
				end, L)
				local function sink(b)
					b.run = false
					local cf = S.cf(b.m)
					S.anim(0.5, function(a)
						if b.m.Parent then
							S.place(b.m, cf * CFrame.new(0, -1.6 * a, 0) * CFrame.Angles(a * 1.2, 0, 0))
						end
					end, function()
						S.remove(b.m)
					end)
				end
				local function peg(at, warnAt, R, white, big, dmg, word, onLand)
					local where
					G.after(warnAt, function()
						if not S.alive(rec) then
							return
						end
						where = onLand and onLand("aim") or at
						S.warn(where, R, at - warnAt - 0.05, white and WHITE or c)
					end, "navale avviso")
					G.after(at - 0.3, function()
						if not (where and S.alive(rec)) then
							return
						end
						local s = big and 2 or 1
						local col = white and WHITE or RED
						local stick = S.part({ shape = "Cylinder", size = Vector3.new(2.6 * s, 0.6 * s, 0.6 * s), color = col, life = 1.3 })
						local knob = S.part({ shape = "Ball", size = Vector3.new(1.1 * s, 1.1 * s, 1.1 * s), color = col, life = 1.3 })
						S.anim(0.3, function(a)
							local y = 14 * (1 - a * a)
							if stick.Parent then
								stick.CFrame = CFrame.new(where + UP * (1.3 * s + y)) * CFrame.Angles(0, 0, math.pi / 2)
								knob.CFrame = CFrame.new(where + UP * (2.7 * s + y))
							end
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.fx("geyser", { c = cSea, pos = where, r = R })
							S.show("label", where + UP * (big and 7 or 4.5), { tx = word, c = col, size = big and 1.4 or 0.9 })
							S.hit(u, where, R, dmg * k, { knock = big and 40 or 12, up = big and 14 or nil, fx = item.fx, bag = rec })
							S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = col, neon = not white, life = L,
								cf = S.face(B + UP * (1.5 + (big and 2 or (white and 0 or 1))) + side * (white and -1.4 or (big and 1.4 or 0)) - d * 0.3, -d) })
							if onLand then
								onLand("land")
							end
							S.fade(stick, 0.6)
							S.fade(knob, 0.6)
						end)
					end, "navale piolo")
				end
				peg(1.15, 0.55, 2.4, true, false, 3, "ACQUA!", function(m)
					if m == "aim" then
						local t2 = S.enemy(u, 55)
						return S.ground(t2 and G.pos(t2) or P)
					end
				end)
				peg(1.75, 1.1, 2.6, false, false, 5, "COLPITO!", function(m)
					if m == "aim" then
						boats[1].run = false
						S.say(boats[1].m, "AIUTO!", WHITE, 0.5)
						return S.ground(boats[1].pos)
					end
					sink(boats[1])
				end)
				peg(2.5, 1.8, 3.4, false, true, 8, "AFFONDATO!", function(m)
					if m == "aim" then
						return P
					end
					sink(boats[2])
					sink(boats[3])
					S.shake(P, 2)
					S.show("ring", P + UP * 0.5, { c = cSea, r = 6 })
				end)
				G.after(3.0, function()
					st.on = false
					S.fade(sea, 0.3)
					S.fade(panel, 0.3)
				end, "navale fine")
			end, "battaglia_navale")
		end,
	}
end
