-- DISCO LASER (stella L, throw): il disco di luce che curva e torna in mano resta. In piu' un DISCO gigante e
-- lucido rotola di taglio verso il nemico come una ruota... ma e' un disco RIGATO! Arriva e sbatte, "DI-",
-- torna indietro di scatto e riparte, "DI-DI-", poi ancora "DI-DI-DI-", come una canzone che si incanta (ogni
-- volta il cerchio avvisa). Alla fine "...DISCO RIGATO!": salta in aria, si mette in piano e gli cade addosso
-- girando come un piatto del giradischi.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LIGHT = Color3.fromRGB(120, 220, 255)
	local LABEL = Color3.fromRGB(255, 255, 255)
	local R = 3.5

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
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cD = item.colors[1] or LIGHT
			local c = G.fxColor(item.fx, cD)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir or Vector3.new(0, 0, -1)
				end
				local L = 3.6
				local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.5, R * 2, R * 2), color = cD, neon = true, transp = 0.25, life = L })
				local lab = S.part({ shape = "Cylinder", size = Vector3.new(0.6, R * 0.9, R * 0.9), color = item.colors[2] or LABEL, life = L })
				local hole = S.part({ shape = "Cylinder", size = Vector3.new(0.7, 0.5, 0.5), color = Color3.fromRGB(20, 20, 30), life = L })
				-- pos = centro del disco; flat = 0 di taglio (ruota), 1 in piano (giradischi)
				local st = { pos = S.ground(G.pos(u)) + d * 3 + UP * R, roll = 0, flat = 0, spin = 0 }
				S.loop(function(dt)
					if not disc.Parent then
						return false
					end
					dt = dt or 0.03
					st.spin = st.spin + dt * 12
					local cf = CFrame.lookAt(st.pos, st.pos + d) * CFrame.Angles(0, 0, st.flat * math.pi / 2)
					cf = cf * CFrame.Angles(st.roll + st.spin * st.flat, 0, 0)
					disc.CFrame = cf
					lab.CFrame = cf
					hole.CFrame = cf
					return true
				end, L)
				local hitAt = P - d * (R - 0.5)
				local backAt = P - d * 8
				local function roll(to, t, done)
					local from = st.pos
					local goal = Vector3.new(to.X, from.Y, to.Z)
					local r0 = st.roll
					local sign = ((goal - from):Dot(d) >= 0) and -1 or 1
					S.anim(t, function(a)
						st.pos = from:Lerp(goal, a)
						st.roll = r0 + sign * (goal - from).Magnitude * a / R
					end, done)
				end
				local words = { "DI-", "DI-DI-", "DI-DI-DI-" }
				local times = { 0.25, 0.95, 1.5 }
				S.warn(P, 3.5, 0.7, c)
				for i = 1, 3 do
					S.seq({ { times[i], function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						roll(hitAt, (i == 1) and 0.45 or 0.3, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * (6 + i), { tx = words[i], c = c, size = 0.8 + i * 0.15 })
							S.hit(u, P, 3.5, 3 * k, { knock = 0, stun = 0.2, fx = item.fx, bag = rec })
							S.warn(P, (i == 3) and 4.5 or 3.5, (i == 3) and 0.8 or 0.55, c)
							if i < 3 then
								roll(backAt, 0.12)
							end
						end)
					end } })
				end
				S.seq({
					{ 1.85, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local from = st.pos
						S.anim(0.5, function(a)
							st.pos = from + UP * (7 * math.sin(a * math.pi * 0.5))
							st.flat = a
						end)
					end },
					{ 2.35, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local from = st.pos
						local to = P + UP * 0.6
						S.anim(0.2, function(a)
							st.pos = from:Lerp(to, a * a)
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 9, { tx = "...DISCO RIGATO!", c = c, size = 1.2 })
							S.show("ring", P, { c = c, c2 = LABEL, n = 3, r = 6 })
							S.shake(P, 0.6)
							S.hit(u, P, 4.5, 7 * k, { knock = 22, up = 10, fx = item.fx, bag = rec })
						end)
					end },
					{ 3.0, function()
						S.fade(disc, 0.4)
						S.fade(lab, 0.4)
						S.fade(hole, 0.4)
					end },
				})
			end, "disco rigato")
		end,
	}
end
