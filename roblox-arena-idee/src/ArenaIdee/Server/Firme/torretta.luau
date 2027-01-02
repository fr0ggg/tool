-- TORRETTA (stella C): i pezzi cadono uno sull'altro e la torretta si monta da sola ("CLANK! CLANK!").
-- Poi gira la testa avanti e indietro con un ventaglio di luce rossa che cerca: quando un nemico ci
-- finisce dentro si blocca, "BERSAGLIO!", un laser lo segue per 0,6 s (l'avviso) e parte una raffica
-- di cinque colpi. Dopo qualche raffica la canna diventa rovente, "SURRISCALDATA!": cerchio a terra e
-- la torretta salta in aria in mille bulloni.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(255, 50, 50)
	local STEEL = Color3.fromRGB(90, 95, 105)
	local HOT = Color3.fromRGB(255, 140, 40)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			local k = S.mul(item)
			local c = G.fxColor(item.fx, RED)
			rec.life = 11
			rec.expires = G.now() + 11
			local at = S.ground(spot)
			local h = 3.2 * math.max(1, math.sqrt(item.size or 1))
			local base = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 3.4, 3.4), color = STEEL, mat = "Metal", life = 12 })
			S.fly(base, at + UP * 14, at + UP * 0.4, 0.35, 0, function()
				base.CFrame = CFrame.new(at + UP * 0.4) * CFrame.Angles(0, 0, math.pi / 2)
				S.say(at + UP * 2, "CLANK!", STEEL, 0.5)
				S.fx("thud", { pos = at, r = 2 })
			end)
			local gun = S.model(item, { height = h })
			S.place(gun, CFrame.new(at + UP * 30))
			local facing = dir or S.dir(u)
			local yaw = math.atan2(-facing.X, -facing.Z)
			local ready = false
			S.seq({
				{ 0.4, function()
					S.fly(gun, at + UP * 20, at + UP * 0.8, 0.35, 0, function()
						S.say(gun, "CLANK!", STEEL, 0.5)
						S.fx("thud", { pos = at, r = 3 })
						ready = true
					end)
				end },
			})
			local beam = S.part({ size = Vector3.new(0.15, 0.15, 30), color = c, neon = true, transp = 0.6, life = 12 })
			local busyUntil = 0
			local bursts = 0
			local sweep = 0
			S.loop(function(dt, t)
				if not (S.alive(rec) and u and u.alive and gun.Parent) then
					S.remove(gun)
					S.remove(beam)
					S.remove(base)
					return false
				end
				if not ready then
					return true
				end
				local now = G.now()
				local head = at + UP * (h * 0.75)
				local look = Vector3.new(-math.sin(yaw), 0, -math.cos(yaw))
				S.place(gun, CFrame.lookAt(at + UP * 0.8, at + UP * 0.8 + look))
				beam.CFrame = CFrame.lookAt(head + look * 15, head + look * 30)
				if now < busyUntil then
					return true
				end
				if bursts >= 3 or t > 9.5 then
					-- surriscaldata
					S.remove(beam)
					S.say(gun, "SURRISCALDATA!", HOT, 1)
					S.show("tint", gun, { c = HOT, dur = 0.8 })
					S.show("smoke", gun, { c = Color3.fromRGB(80, 80, 80), n = 8 })
					S.warn(at, 5, 0.8, HOT)
					S.seq({
						{ 0.8, function()
							S.remove(gun)
							S.remove(base)
							if S.alive(rec) and u.alive then
								S.boom(u, at + UP * 1.5, 5, 7 * k, { fx = item.fx, knock = 45, c = HOT, bag = rec })
								S.show("props", at + UP * 2, { mode = "cyl", c = STEEL, n = 12, size = 0.4 })
							end
						end },
					})
					return false
				end
				-- cerca: la testa va avanti e indietro
				sweep = sweep + dt
				yaw = yaw + math.sin(sweep * 1.6) * dt * 2.2
				for _, e in ipairs(G.targets(u.team, head, 40)) do
					local o = e.u
					local d = G.flatDir(head, G.pos(o))
					if d:Dot(look) > 0.93 then
						-- bloccato: laser che lo segue, poi raffica
						busyUntil = now + 1.4
						bursts = bursts + 1
						yaw = math.atan2(-d.X, -d.Z)
						S.show("label", o, { tx = "BERSAGLIO!", c = c })
						S.anim(0.6, function()
							if o.alive and gun.Parent then
								local dd = G.flatDir(head, G.pos(o))
								yaw = math.atan2(-dd.X, -dd.Z)
								S.fx("line", { from = head, to = G.pos(o), c = c, w = 0.05 })
							end
						end)
						for i = 0, 4 do
							G.after(0.6 + i * 0.1, function()
								if S.alive(rec) and u.alive and gun.Parent then
									local tp = o.alive and G.pos(o) or head + look * 30
									S.fx("muzzle", { pos = head, c = HOT })
									S.fx("line", { from = head, to = tp, c = HOT, w = 0.2 })
									if o.alive then
										S.hitOne(u, o, 2.5 * k, { knock = 8, fx = item.fx, bag = rec })
									end
								end
							end, "raffica")
						end
						break
					end
				end
				return true
			end, 11)
		end,
	}
end
