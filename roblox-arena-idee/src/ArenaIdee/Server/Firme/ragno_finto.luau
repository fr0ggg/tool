-- RAGNO FINTO (stella O, throw): il ragnetto di gomma lanciato resta. In piu' accanto al nemico atterra un
-- ragnone di gomma A CARICA: la chiavetta sulla schiena gira, "CRIC CRIC CRIC", poi parte a zig-zag
-- attorno a lui con le otto zampe che frullano, "TICCHE TICCHE TICCHE!". Si ferma, lo fissa con gli
-- occhioni... e gli salta in faccia con la ventosa: "SCIAFF!" (il cerchio e' l'avviso). "TOGLIMELO!":
-- il nemico gira confuso finche' il ragno si stacca con un "PLOP!" e mostra il cartellino: "FINTO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(30, 25, 35)
	local PURPLE = Color3.fromRGB(150, 70, 200)
	local WHITE = Color3.fromRGB(250, 250, 250)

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
			local cK = item.colors[1] or BLACK
			local cV = item.colors[2] or PURPLE
			local c = G.fxColor(item.fx, cV)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local me = G.pos(u)
				local P = S.ground(e and G.pos(e) or (me + dir * 14))
				local d = G.flatDir(me, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.8
				local body = S.part({ shape = "Ball", size = Vector3.new(2.2, 1.4, 2.6), color = cK, mat = "SmoothPlastic", life = L })
				local head = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.1, 1.3), color = cK, life = L })
				local eyes = {}
				for i = 1, 2 do
					eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.55, 0.55, 0.55), color = WHITE, life = L })
				end
				local key = S.part({ size = Vector3.new(1.4, 0.9, 0.15), color = Color3.fromRGB(200, 200, 210), mat = "Metal", life = L })
				local legs = {}
				for i = 1, 8 do
					legs[i] = S.part({ size = Vector3.new(0.18, 0.18, 1.8), color = (i % 2 == 0) and cV or cK, life = L })
				end
				-- st.pos = dove sta il ragno, st.look = dove guarda, st.run = zampe che frullano
				local st = { pos = P + side * 6 + UP * 0.8, look = -side, run = 0, key = 0, on = true, stuck = false }
				S.loop(function(dt, t)
					if not (st.on and body.Parent) then
						return false
					end
					if st.stuck and e and e.alive then
						st.pos = G.pos(e) + UP * 1.6 - d * 1.2
						st.look = d
					end
					local cf = CFrame.lookAt(st.pos, st.pos + st.look)
					if st.stuck then
						cf = cf * CFrame.Angles(math.rad(80), 0, 0)
					end
					body.CFrame = cf
					head.CFrame = cf * CFrame.new(0, 0.1, -1.6)
					eyes[1].CFrame = cf * CFrame.new(-0.35, 0.45, -2.1)
					eyes[2].CFrame = cf * CFrame.new(0.35, 0.45, -2.1)
					key.CFrame = cf * CFrame.new(0, 1.1, 0.3) * CFrame.Angles(0, st.key, 0)
					for i = 1, 8 do
						local s = (i <= 4) and -1 or 1
						local j = (i - 1) % 4
						local wig = math.sin(t * 30 + i * 1.7) * 0.6 * st.run
						legs[i].CFrame = cf * CFrame.new(s * 1.2, -0.1, -0.9 + j * 0.6) * CFrame.Angles(0, s * (math.pi / 2 + (j - 1.5) * 0.45) + wig, s * -0.4) * CFrame.new(0, 0, -0.8)
					end
					return S.alive(rec)
				end, L)
				local land = st.pos
				local from = me + UP * 3
				S.anim(0.3, function(a)
					st.pos = from:Lerp(land, a) + UP * (16 * a * (1 - a))
				end)
				S.say(st.pos + UP * 3, "CRIC CRIC CRIC", cV, 0.6)
				S.anim(0.5, function(a)
					st.key = a * 12
				end)
				S.seq({
					{ 0.5, function()
						-- zig-zag attorno al nemico
						S.show("label", P + UP * 6, { tx = "TICCHE TICCHE!", c = cV, size = 0.8 })
						st.run = 1
						local a0 = math.atan2(side.Z, side.X)
						local last = st.pos
						S.anim(0.8, function(a)
							local ang = a0 + a * math.pi * 1.6
							local r = 4.5 + math.sin(a * 30) * 1.2
							st.pos = P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * r + UP * 0.8
							local mv = st.pos - last
							if mv.Magnitude > 0.01 then
								st.look = Vector3.new(mv.X, 0, mv.Z).Unit
							end
							last = st.pos
						end, function()
							st.run = 0
							if e and e.alive then
								st.look = G.flatDir(st.pos, G.pos(e))
								if st.look.Magnitude < 0.1 then
									st.look = d
								end
							end
						end)
					end },
					{ 1.3, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						if e and e.alive then
							P = S.ground(G.pos(e))
						end
						S.warn(P, 3.5, 0.65, c)
						S.say(st.pos + UP * 2.5, "...", WHITE, 0.5)
					end },
					{ 1.65, function()
						local from2 = st.pos
						S.anim(0.3, function(a)
							st.pos = from2:Lerp(P + UP * 4, a) + UP * (10 * a * (1 - a))
						end)
					end },
					{ 1.95, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.stuck = true
						S.show("label", P + UP * 7, { tx = "SCIAFF!", c = cV, size = 1.2 })
						local _, list = S.hit(u, P, 3.5, 7 * k, { knock = 0, stun = 0.5, fx = item.fx, bag = rec })
						for i = 1, #list do
							S.status(list[i].u, "confuse", 1.4, 1, u)
							S.show("glyphs", list[i].u, { tx = "?!", c = cV, n = 6, mode = "orbit" })
						end
						S.say(P + UP * 8, "TOGLIMELO!", WHITE, 0.8)
					end },
					{ 2.5, function()
						if e and e.alive then
							P = S.ground(G.pos(e))
						end
						S.warn(P, 3.5, 0.6, c)
					end },
					{ 3.1, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.stuck = false
						S.show("label", P + UP * 6, { tx = "PLOP!", c = WHITE, size = 1 })
						S.hit(u, P, 3.5, 3 * k, { knock = 6, up = 12, fx = item.fx, bag = rec })
						local out = P + side * 7 + UP * 0.8
						S.anim(0.4, function(a)
							st.pos = (P + UP * 4):Lerp(out, a) + UP * math.sin(a * math.pi) * 4
						end)
						S.say(out + UP * 3, "FINTO!", cV, 0.8)
					end },
					{ 3.6, function()
						S.fade(body, 0.2)
						S.fade(head, 0.2)
						S.fade(key, 0.2)
						for i = 1, 2 do
							S.fade(eyes[i], 0.2)
						end
						for i = 1, 8 do
							S.fade(legs[i], 0.2)
						end
					end },
				})
			end, "ragno finto")
		end,
	}
end
