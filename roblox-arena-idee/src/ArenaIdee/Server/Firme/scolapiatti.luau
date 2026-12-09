-- SCOLAPIATTI (stella N, build): la torretta che spara piatti come frisbee resta. In piu' accanto a te ne
-- spunta un secondo che sgocciola tutto ("SGOCCIOLA!") e poi fa "SERVIZIO AL TAVOLO!": i piatti partono
-- uno dopo l'altro scivolando per terra e si impilano proprio sotto il nemico, che sale in cima alla
-- PILA DI PIATTI. La pila traballa sempre di piu' ("TRABALLA...") e infine crolla: "CRASH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(195, 200, 210)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local DROP = Color3.fromRGB(150, 210, 255)
	local N = 6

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
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cS = item.colors[1] or SILVER
			local cW = item.colors[2] or WHITE
			local c = G.fxColor(item.fx, DROP)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local me = G.pos(u)
				local P = S.ground(e and G.pos(e) or (me + dir * 15))
				local d = G.flatDir(me, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local R = S.ground(me + side * 4 + d)
				local L = 3.8
				local tray = S.part({ size = Vector3.new(4, 0.3, 2), color = cS, mat = "Metal", life = L })
				tray.CFrame = S.face(R + UP * 0.6, side)
				local rails = {}
				for i = 1, 2 do
					rails[i] = S.part({ size = Vector3.new(0.2, 1.4, 4), color = cS, mat = "Metal", life = L })
					rails[i].CFrame = S.face(R + UP * 1.2 + d * ((i == 1) and 0.9 or -0.9), side)
				end
				local plates, slot = {}, {}
				for i = 1, N do
					slot[i] = R + UP * 1.7 + side * ((i - (N + 1) / 2) * 0.55)
					plates[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 2, 2), color = cW, life = L })
					plates[i].CFrame = S.face(slot[i], d)
				end
				S.say(tray, "SGOCCIOLA!", c, 0.6)
				S.show("props", R + UP * 2, { c = c, n = 8, mode = "ball" })
				S.warn(P, 3.2, 1.3, c)
				local st = { wob = 0, stacked = 0, free = false }
				local function stackCf(i, t)
					local h = 0.3 + (i - 1) * 0.3
					local sway = math.sin(t * 9 + i * 0.4) * st.wob * h
					return CFrame.new(P + UP * h + side * sway) * CFrame.Angles(0, 0, math.pi / 2)
				end
				S.loop(function(dt, t)
					if not tray.Parent then
						return false
					end
					if not st.free then
						for i = 1, st.stacked do
							plates[i].CFrame = stackCf(i, t)
						end
					end
					return S.alive(rec)
				end, L)
				G.after(0.35, function()
					S.say(tray, "SERVIZIO AL TAVOLO!", cS, 0.7)
				end, "scolapiatti servizio")
				for i = 1, N do
					G.after(0.45 + i * 0.12, function()
						if not plates[i].Parent then
							return
						end
						S.fly(plates[i], slot[i], P + UP * (0.3 + (i - 1) * 0.3), 0.35, 0.6, function()
							st.stacked = math.max(st.stacked, i)
						end, 3)
					end, "scolapiatti piatto")
				end
				S.seq({
					{ 1.35, function()
						if not u.alive then
							return
						end
						S.show("label", P + UP * 4, { tx = "PILA!", c = cW, size = 1 })
						S.hit(u, P, 3.2, 4 * k, { knock = 1, up = 9, fx = item.fx, bag = rec })
					end },
					{ 1.5, function()
						S.say(P + UP * 6, "TRABALLA...", cS, 0.7)
						S.warn(P, 5.5, 0.85, c)
						S.anim(0.85, function(a)
							st.wob = 0.5 * a
						end)
					end },
					{ 2.35, function()
						st.free = true
						S.show("label", P + UP * 5, { tx = "CRASH!", c = cW, size = 1.4 })
						S.show("props", P + UP * 2, { c = cW, n = 10, mode = "cube" })
						S.shake(P, 0.5)
						for i = 1, N do
							local p = plates[i]
							if p.Parent then
								local a = i / N * math.pi * 2
								S.fly(p, p.Position, S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * 7) + UP * 0.2, 0.4, 3, function()
									S.fade(p, 0.3)
								end, 2)
							end
						end
						if u.alive then
							S.hit(u, P, 5.5, 8 * k, { knock = 20, stun = 0.4, fx = item.fx, bag = rec })
						end
					end },
					{ 2.9, function()
						S.say(tray, "...LI RILAVO IO.", cS, 0.8)
						S.fade(tray, 0.6)
						for i = 1, 2 do
							S.fade(rails[i], 0.6)
						end
					end },
				})
			end, "scolapiatti pila")
		end,
	}
end
