-- AUTOCISTERNA (stella J, bomb): l'autocisterna arriva davanti a te e... "OPS! PERDITA!": dalla valvola
-- dietro schizza un getto di benzina che fa una pozza sotto il nemico (cerchio) e lascia una scia per
-- terra. Una scintilla corre lungo la scia "FSSSS!" e la pozza prende fuoco: "FWOOOM!". Ma la fiamma
-- torna indietro lungo la scia... "OH-OH...": l'autocisterna salta in aria in una palla di fuoco.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FUEL = Color3.fromRGB(70, 50, 90)
	local SPARK = Color3.fromRGB(255, 230, 90)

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
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 120, 30))
			local B = S.ground(typeof(spot) == "Vector3" and spot or S.front(u, 7))
			local d0 = dir or S.dir(u, rec.ps.aim)
			local truck = S.model(item, { height = 4.5 * sz })
			S.place(truck, S.face(B, d0))
			S.remove(truck, 3)
			S.fx("spawn", { c = item.colors[1], pos = B, r = 4 })
			local st = {}
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = e and S.ground(G.pos(e)) or S.ground(B + d0 * 14)
				local d = G.flatDir(B, P)
				if d.Magnitude < 0.1 then
					d = d0
				end
				local L = math.min(24, (P - B).Magnitude)
				P = S.ground(B + d * L)
				st.P = P
				local V = B + UP * 3.5 * sz
				local R = 4.5
				S.say(truck, "OPS! PERDITA!", item.colors[2] or c, 0.8)
				S.warn(P, R, 1.45, c)
				-- il getto: gocce ad arco fino alla pozza
				for i = 1, 4 do
					G.after((i - 1) * 0.1, function()
						local drop = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = FUEL, mat = "Glass", transp = 0.2, life = 1 })
						S.fly(drop, V, P + UP * 0.3, 0.45, 5, function()
							S.remove(drop)
						end)
					end, "cisterna gocce")
				end
				local puddle = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 1, 1), color = FUEL, mat = "Glass", transp = 0.25, life = 2.4, cf = CFrame.new(P + UP * 0.07) * CFrame.Angles(0, 0, math.pi / 2) })
				local trail = S.part({ size = Vector3.new(0.6, 0.08, L), color = FUEL, mat = "Glass", transp = 0.3, life = 2.4, cf = S.face(B + d * (L / 2) + UP * 0.06, d) })
				S.anim(0.5, function(a)
					if puddle.Parent then
						puddle.Size = Vector3.new(0.12, R * 2 * a, R * 2 * a)
					end
				end)
				-- la scintilla corre lungo la scia
				G.after(0.75, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local sp = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = SPARK, neon = true, life = 1 })
					S.say(B + d * 2 + UP * 2, "FSSSS!", SPARK, 0.6)
					S.anim(0.45, function(a)
						if sp.Parent then
							sp.CFrame = CFrame.new(B:Lerp(P, a) + UP * (0.4 + math.random() * 0.3))
						end
					end, function()
						S.remove(sp)
					end)
				end, "cisterna scintilla")
				G.after(1.2, function()
					S.fade(puddle, 0.3)
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 6, { tx = "FWOOOM!", c = c, size = 1.3 })
					S.show("spot", P, { c = c, r = R })
					S.boom(u, P, R, 10 * k, { knock = 20, up = 12, burn = 2, fx = item.fx, bag = rec, c = c })
					-- la fiamma torna indietro verso la cisterna
					local fl = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = c, neon = true, life = 1 })
					S.anim(0.6, function(a)
						if fl.Parent then
							fl.CFrame = CFrame.new(P:Lerp(B, a) + UP * 0.7)
						end
					end, function()
						S.remove(fl)
						S.fade(trail, 0.2)
					end)
					if truck.Parent then
						S.say(truck, "OH-OH...", Color3.new(1, 1, 1), 0.7)
					end
					S.warn(B, 7 * sz, 0.85, c)
				end, "cisterna pozza")
				G.after(2.05, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					if truck.Parent then
						S.remove(truck)
					end
					S.show("label", B + UP * 8, { tx = "KABOOOM!", c = c, size = 1.6 })
					S.show("smoke", B + UP * 3, { c = Color3.fromRGB(50, 45, 45), n = 8, r = 6 })
					S.show("props", B + UP * 2, { mode = "cyl", c = item.colors[1] or Color3.fromRGB(200, 200, 205), n = 8, size = 0.8 })
					S.show("shake", B, { r = 30, size = 1 })
					S.boom(u, B, 7 * sz, 13 * k, { knock = 45, up = 16, burn = 1.5, fx = item.fx, bag = rec, c = c })
				end, "cisterna botto")
			end, "autocisterna")
		end,
	}
end
