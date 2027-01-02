-- STURALAVANDINI (stella D, lancio): lo tiri ad arco sul nemico (cerchio d'avviso sotto di lui) e gli
-- si ventosa in faccia: "PLOP!". Resta attaccato con un elastico rosso che lo collega a te: lui non
-- vede niente, gira a vuoto e se sbatte contro un amico ("BONK!") si fanno male tutti e due. Poi
-- l'elastico si tende e diventa rosso acceso ("TIRA!"): lo strattoni verso di te e la ventosa si
-- stacca con uno "SPLOK!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CORD = Color3.fromRGB(230, 50, 50)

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
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[2] or CORD)
			local plunger = S.model(item, { height = 2 })
			S.remove(plunger, 6)
			S.place(plunger, CFrame.new(u.root.Position + UP * 2))
			S.say(u.model, "OCCHIO!", c, 0.7)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					S.remove(plunger)
					return
				end
				local t = S.enemy(u, 40)
				local land = S.ground(t and G.pos(t) or (spot or S.front(u, 12)))
				S.warn(land, 2.8, 0.6, c)
				S.fly(plunger, u.root.Position + UP * 2, land + UP * 3, 0.6, 6, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local tp = t and t.alive and G.pos(t)
					if not (tp and Vector3.new(tp.X - land.X, 0, tp.Z - land.Z).Magnitude < 3.5) then
						S.show("label", land + UP * 2, { tx = "MANCATO!", c = c })
						S.fade(plunger, 0.6)
						return
					end
					S.hitOne(u, t, 6 * k, { knock = 5, fx = item.fx, bag = rec })
					S.status(t, "confuse", 2.4, 1, u)
					S.show("label", land + UP * 4, { tx = "PLOP!", c = c, size = 1.3 })
					S.say(t.model or tp, "VENTOSA IN FACCIA!", Color3.new(1, 1, 1), 1.2)
					local cord = S.part({ shape = "Cylinder", size = Vector3.new(1, 0.25, 0.25), color = c, life = 3.6 })
					local bumped = {}
					local yanked = false
					local free = false
					S.warn(land, 4, 2.4, c)
					S.loop(function(dt, tt)
						if free or not (S.alive(rec) and t.alive and u.alive and u.root and plunger.Parent and cord.Parent) then
							S.remove(cord)
							return false
						end
						local face = t.root and t.root.CFrame.LookVector or G.flatDir(G.pos(t), G.pos(u))
						local head = G.pos(t) + UP * 2.2 + face * 0.9
						S.place(plunger, CFrame.lookAt(head + face * 1, head - face))
						local a = u.root.Position + UP * 1.5
						local len = math.max(0.1, (head - a).Magnitude)
						local thick = yanked and 0.45 or 0.25
						cord.Size = Vector3.new(len, thick, thick)
						cord.CFrame = CFrame.lookAt((a + head) / 2, head) * CFrame.Angles(0, math.pi / 2, 0)
						-- alla cieca: chi gli sta vicino si prende una testata (una volta sola)
						if not yanked then
							local near = S.targets(u.team, G.pos(t), 3.5)
							for j = 1, #near do
								local o = near[j].u
								if o ~= t and not bumped[o] then
									bumped[o] = true
									S.hitOne(u, o, 3 * k, { knock = 20, bag = rec })
									S.hitOne(u, t, 2 * k, { knock = 10, bag = rec })
									S.show("label", G.pos(o) + UP * 3, { tx = "BONK!", c = c })
								end
							end
						end
						return true
					end, 3.6)
					G.after(2.4, function()
						if not (S.alive(rec) and t.alive and u.alive) then
							return
						end
						yanked = true
						cord.Material = Enum.Material.Neon
						S.say(u.model, "TIRA!", c, 0.8)
						S.warn(S.ground(G.pos(t)), 3, 0.6, c)
						G.after(0.6, function()
							if not (S.alive(rec) and t.alive and u.alive) then
								return
							end
							local back = G.flatDir(G.pos(t), G.pos(u))
							G.knock(t, back * 70 + UP * 25)
							S.hitOne(u, t, 7 * k, { knock = 0, fx = item.fx, bag = rec })
							S.show("label", G.pos(t) + UP * 4, { tx = "SPLOK!", c = c, size = 1.3 })
							free = true
							S.remove(cord)
							local from = S.cf(plunger).Position
							S.fly(plunger, from, u.root.Position + UP * 2, 0.4, 3, function()
								S.fade(plunger, 0.4)
							end, 2)
						end, "sturalavandini")
					end, "sturalavandini")
				end, 2)
			end, "sturalavandini")
		end,
	}
end
