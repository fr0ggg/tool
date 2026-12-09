-- ZUCCA INTAGLIATA (stella G, bomba): la zucca salta davanti al nemico, si gira a guardarlo e il
-- coperchio col picciolo si alza: "BU!". Sotto i piedi del nemico si accende una FACCIA DI FIAMMELLE
-- disegnata per terra (due occhi a triangolo e un ghigno largo): e' l'avviso. Poi la faccia divampa,
-- "GHIGNO DI FUOCO!": colonne di fiamme da occhi e bocca lanciano in aria chi ci sta sopra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(255, 140, 30)
	local FLAME = Color3.fromRGB(255, 210, 70)
	local STEM = Color3.fromRGB(40, 90, 30)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local cf = G.fxColor(item.fx, item.colors[2] or FLAME)
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			local R = 6 * sz
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 45)
				local P = S.ground(e and G.pos(e) or S.aim(u, rec.ps.aim, 30))
				local fd = G.flatDir(G.pos(u), P)
				if fd.Magnitude < 0.01 then
					fd = S.dir(u, rec.ps.aim)
				end
				local side = fd:Cross(UP)
				local land = S.ground(P - fd * (R + 3))
				local pump = S.model(item, { height = 2.6 * sz })
				S.remove(pump, 3.4)
				S.say(u.model, "HOP!", ORANGE, 0.5)
				S.fly(pump, G.pos(u) + UP * 2, land, 0.45, 5, function()
					if pump.Parent then
						S.place(pump, S.face(land, fd))
					end
				end, 1)
				local lid
				local face = {}
				S.seq({
					{ 0.55, function()
						if not (S.alive(rec) and pump.Parent) then
							return
						end
						lid = S.lid(pump, { size = Vector3.new(1.6, 0.35, 1.6) * sz, color = item.colors[3] or STEM, hinge = Vector3.new(0, 0, 0.8 * sz) })
						lid:open(0.3, 100)
						S.say(pump, "BU!", ORANGE, 0.8)
						S.show("sparkle", pump, { c = cf, n = 8 })
						S.warn(P, R, 0.85, cf)
						-- la faccia di fiammelle: occhi a rombo e ghigno a mezzaluna
						local spots = {}
						spots[1] = P + side * (R * 0.4) - fd * (R * 0.35)
						spots[2] = P - side * (R * 0.4) - fd * (R * 0.35)
						for i = -2, 2 do
							spots[#spots + 1] = P + side * (i * R * 0.25) + fd * (R * 0.35 - (i * i) * 0.25 * sz)
						end
						for i = 1, #spots do
							local big = i <= 2
							local s = big and 2.2 * sz or 1.5 * sz
							local p = S.part({ size = Vector3.new(s, 0.12, s), cf = S.face(spots[i] + UP * 0.08, fd) * CFrame.Angles(0, math.rad(45), 0), color = cf, neon = true, transp = 0.6, life = 2.2 })
							face[i] = { part = p, pos = spots[i] }
						end
						S.anim(0.85, function(a)
							for i = 1, #face do
								if face[i].part.Parent then
									face[i].part.Transparency = 0.6 - 0.45 * a
								end
							end
						end)
					end },
					{ 1.4, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(P + UP * 6, "GHIGNO DI FUOCO!", ORANGE, 0.9)
						S.shake(P, 1)
						for i = 1, #face do
							if i <= 2 or i == 4 then
								S.fx("geyser", { c = ORANGE, pos = face[i].pos, r = 2.2 * sz })
							end
							S.fade(face[i].part, 0.6)
						end
						S.show("props", P + UP, { mode = "wedge", c = ORANGE, c2 = cf, n = 8, size = 0.5 })
						S.hit(u, P, R, 12 * k, { knock = 20, up = 22, burn = 2, fx = item.fx, bag = rec })
					end },
					{ 2.3, function()
						if lid then
							lid:close(0.2)
						end
						if pump.Parent then
							S.say(pump, "IH IH IH!", cf, 0.6)
							S.fx("poof", { c = ORANGE, pos = land + UP * 1.5, r = 2.5 })
							S.grow(pump, 1, 0.1, 0.4, function()
								S.remove(pump)
							end)
						end
					end },
				})
			end, "zucca intagliata")
		end,
	}
end
