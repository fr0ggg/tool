-- TENDA (stella F, costruzione): la tenda che cura si monta come sempre. In piu' i quattro picchetti
-- saltano via da terra e volano verso il nemico piu' vicino tirandosi dietro le corde: dove stanno per
-- piantarsi si accende un cerchio. "TOC!": lo inchiodano al suolo, legato alla tenda. Poi le corde si
-- tendono come elastici e lo rispediscono lontano ("TOING!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ROPE = Color3.fromRGB(255, 140, 40)
	local STEEL = Color3.fromRGB(170, 175, 185)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 8
			rec.expires = G.now() + 8
			if not (u and u.alive and u.root) then
				return
			end
			local face = u.root.CFrame.LookVector
			face = Vector3.new(face.X, 0, face.Z)
			face = face.Magnitude > 0.01 and face.Unit or Vector3.new(0, 0, -1)
			local tent = S.ground(G.pos(u) + face * 3)
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cr = G.fxColor(item.fx, item.colors[2] or ROPE)
			local side = Vector3.new(-face.Z, 0, face.X)
			S.say(tent + UP * 6, "SI MONTA IL CAMPO!", item.colors[1] or cr, 1)
			G.after(0.3, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local t = G.nearestEnemy(u.team, tent, 45)
				if not t then
					return
				end
				local P = S.ground(G.pos(t))
				S.warn(P, 3.5, 0.7, cr)
				-- picchetti e corde: ogni corda va dall'angolo della tenda al suo picchetto
				local pegs, ropes, corners = {}, {}, {}
				local ofs = { side * 2.5 + face * 2, -side * 2.5 + face * 2, side * 2.5 - face * 2, -side * 2.5 - face * 2 }
				for i = 1, 4 do
					corners[i] = tent + ofs[i] + UP * 0.4
					pegs[i] = S.part({ size = Vector3.new(0.35, 1.6, 0.35), color = STEEL, mat = "Metal", pos = corners[i], life = 3 })
					ropes[i] = S.part({ size = Vector3.new(0.15, 0.15, 1), color = cr, life = 3 })
					local land = P + Vector3.new(math.cos(i * 1.57), 0, math.sin(i * 1.57)) * 1.4
					S.fly(pegs[i], corners[i], land + UP * 0.5, 0.7, 6, nil, 2)
				end
				local taut = 0
				S.loop(function(dt, tt)
					if not pegs[1].Parent or tt > 2.4 then
						return false
					end
					for i = 1, 4 do
						local a, b = corners[i], pegs[i].Position
						local len = (b - a).Magnitude
						if len > 0.1 and ropes[i].Parent then
							local wob = taut > 0 and math.sin(tt * 60 + i) * 0.15 or 0
							ropes[i].Size = Vector3.new(0.15 + taut * 0.1, 0.15 + taut * 0.1, len)
							ropes[i].CFrame = CFrame.lookAt((a + b) / 2 + UP * wob, b)
						end
					end
					return true
				end, 2.5)
				local caught = {}
				S.seq({
					{ 0.7, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 4, { tx = "TOC!", c = STEEL })
						S.fx("thud", { pos = P, r = 2 })
						local _, list = S.hit(u, P, 3.5, 6 * k, { knock = 0, fx = item.fx, bag = rec })
						for i = 1, #list do
							caught[#caught + 1] = list[i].u
							S.status(list[i].u, "glue", 1.3, 1, u)
						end
					end },
					{ 1.2, function()
						-- le corde si tendono (si vede: diventano accese e vibrano)
						taut = 1
						for i = 1, 4 do
							if ropes[i].Parent then
								ropes[i].Material = Enum.Material.Neon
							end
						end
						S.warn(P, 3.5, 0.6, cr)
						S.say(P + UP * 3, "TIRA... TIRA...", cr, 0.6)
					end },
					{ 1.8, function()
						for i = 1, 4 do
							S.fly(pegs[i], pegs[i].Position, corners[i], 0.3, 3)
							S.remove(pegs[i], 0.35)
							S.remove(ropes[i], 0.35)
						end
						if not (S.alive(rec) and u.alive) then
							return
						end
						for i = 1, #caught do
							local v = caught[i]
							if v.alive then
								S.hitOne(u, v, 7 * k, { knock = 70, up = 30, fx = item.fx, bag = rec })
								S.show("label", v, { tx = "TOING!", c = cr })
							end
						end
					end },
				})
			end, "picchetti")
		end,
	}
end
