-- RADIOTELESCOPIO (stella I, build): il parabolone che confonde con le onde resta. In piu' accanto a lui
-- spunta una parabolina che punta il cielo: "ASCOLTO LO SPAZIO...". Fa "PING!" e spara un puntino di luce
-- in alto; un attimo dopo l'eco torna giu' dallo spazio proprio dove sta il nemico (cerchio d'avviso):
-- "PONG!". Tre ping, tre pong che lo inseguono, e all'ultimo "SEGNALE RICEVUTO!": resta tutto confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DISH = Color3.fromRGB(240, 240, 245)
	local GREY = Color3.fromRGB(150, 155, 165)
	local SIG = Color3.fromRGB(110, 255, 170)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 5
			rec.expires = G.now() + 5
			if not (u and u.alive and u.root) then
				return
			end
			local look = u.root.CFrame.LookVector
			local J = S.ground(G.pos(u) + look * 3)
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[3] or SIG)
			local sz = math.clamp(item.size or 1, 0.8, 1.4)
			local side = Vector3.new(-look.Z, 0, look.X)
			local B = S.ground(J + side * 4)
			local top = B + UP * 4 * sz
			local pole = S.part({ shape = "Cylinder", size = Vector3.new(4 * sz, 0.5, 0.5), color = GREY, mat = "Metal", life = 4.8,
				cf = CFrame.new(B + UP * 2 * sz) * CFrame.Angles(0, 0, math.pi / 2) })
			local dish = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 4, 4) * sz, color = DISH, life = 4.8 })
			local feed = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = c, neon = true, life = 4.8 })
			local st = { v = look }
			local function point(v)
				st.v = v
				if dish.Parent then
					dish.CFrame = CFrame.lookAt(top, top + v) * CFrame.Angles(0, math.pi / 2, 0)
					feed.CFrame = CFrame.new(top + v * 1.4 * sz)
				end
			end
			local function turn(v, t)
				local from = st.v
				S.anim(t, function(a)
					local m = from:Lerp(v, a)
					if m.Magnitude > 0.05 then
						point(m.Unit)
					end
				end)
			end
			point(look)
			S.fx("build", { c = c, pos = B, r = 2 })
			local e
			local function ping(i)
				if not (S.alive(rec) and u.alive and e and e.alive) then
					return
				end
				local last = i == 3
				turn(UP, 0.12)
				S.show("ring", top, { c = c, r = 3, dur = 0.4 })
				S.show("label", top + UP * 3, { tx = "PING!", c = c, size = 0.7 })
				local P = S.ground(G.pos(e))
				local R = last and 4.5 or 3.5
				S.warn(P, R, 0.65, c)
				local dot = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = c, neon = true, life = 1.2 })
				S.fly(dot, top, top + UP * 30, 0.3, 0, function()
					turn(G.flatDir(top, P), 0.2)
					S.fly(dot, P + UP * 30, P + UP * 0.5, 0.35, 0, function()
						S.remove(dot)
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.fx("pulse", { c = c, pos = P, r = R })
						if last then
							S.show("label", P + UP * 6, { tx = "SEGNALE RICEVUTO!", c = c, size = 1.2 })
							S.show("glyphs", P + UP * 3, { tx = "01", c = c, n = 12, mode = "burst" })
							local n, list = S.hit(u, P, R, 7 * k, { knock = 22, fx = item.fx, bag = rec })
							for j = 1, #list do
								S.status(list[j].u, "confuse", 1.6, 1, u)
							end
						else
							S.show("label", P + UP * 4, { tx = "PONG!", c = DISH, size = 0.8 })
							S.hit(u, P, R, 3 * k, { knock = 8, fx = item.fx, bag = rec })
						end
					end)
				end)
			end
			S.seq({
				{ 0.25, function()
					e = S.enemy(u, 60)
					turn(UP, 0.4)
					S.say(B + UP * 7, "ASCOLTO LO SPAZIO...", c, 1)
					S.show("glyphs", top + UP * 2, { tx = "01", c = c, n = 6 })
				end },
				{ 0.7, function() ping(1) end },
				{ 1.5, function() ping(2) end },
				{ 2.3, function() ping(3) end },
				{ 3.8, function()
					S.fade(pole, 0.5)
					S.fade(dish, 0.5)
					S.fade(feed, 0.5)
				end },
			})
		end,
	}
end
