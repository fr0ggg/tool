-- CANESTRO (stella E, costruzione): il canestro si monta come sempre (e tu ci sali sopra). In piu'
-- tira da solo tre palloni: prima disegna nell'aria l'arco tratteggiato del tiro fino al nemico, con
-- il cerchio a terra (l'avviso), poi il pallone vola, rimbalza in testa al nemico ("TUNK!") e torna
-- indietro con un altro arco dritto dentro il cerchio del canestro: "SWISH!" e ti cura un po'.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(240, 120, 30)
	local NET = Color3.fromRGB(250, 250, 250)

	local function arcPoint(a, from, to, h)
		return from:Lerp(to, a) + UP * (h * 4 * a * (1 - a))
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 6
			rec.expires = G.now() + 6
			if not (u and u.alive and u.root) then
				return
			end
			local face = u.root.CFrame.LookVector
			face = Vector3.new(face.X, 0, face.Z)
			face = face.Magnitude > 0.01 and face.Unit or Vector3.new(0, 0, -1)
			local hoop = S.ground(G.pos(u) + face * 3)
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local c = item.colors[1] or ORANGE
			local cNet = item.colors[2] or NET
			local h = math.clamp((item.height or 3) * (item.size or 1), 2, 12)
			local rim = hoop + UP * h * 0.85 + face * 0.6
			S.say(rim + UP * 2, "PRONTI? TIRO!", c, 0.8)
			for n = 1, 3 do
				G.after(0.4 + (n - 1) * 1.1, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local t = G.nearestEnemy(u.team, rim, 45)
					if not t then
						return
					end
					local land = S.ground(G.pos(t))
					local H = 6 + (land - rim).Magnitude * 0.15
					-- l'arco tratteggiato del tiro
					for i = 1, 7 do
						S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = c, neon = true, life = 0.8,
							pos = arcPoint(i / 8, rim, land + UP * 2.5, H) })
					end
					S.warn(land, 3, 0.75, c)
					local ball = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = c, mat = "Fabric", life = 2.2, pos = rim })
					S.fly(ball, rim, land + UP * 2.5, 0.75, H, function()
						if not (S.alive(rec) and u.alive and ball.Parent) then
							S.remove(ball)
							return
						end
						local hitN = S.hit(u, land, 3, 5 * k, { knock = 18, up = 8, fx = item.fx, bag = rec })
						S.show("label", land + UP * 4.5, { tx = "TUNK!", c = c })
						-- torna nel canestro
						S.fly(ball, ball.Position, rim + UP * 1.2, 0.7, H * 0.8, function()
							S.anim(0.2, function(a)
								if ball.Parent then
									ball.CFrame = CFrame.new(rim + UP * (1.2 - a * 2.6))
								end
							end, function()
								S.remove(ball)
								if not u.alive then
									return
								end
								S.show("label", rim + UP * 2.5, { tx = "SWISH!", c = cNet, size = 1.2 })
								S.show("ring", rim, { c = cNet, r = 1.6 })
								if hitN > 0 then
									G.heal(u, 4, u)
								end
							end)
						end, 1)
					end, 1.5)
				end, "canestro tiro")
			end
		end,
	}
end
