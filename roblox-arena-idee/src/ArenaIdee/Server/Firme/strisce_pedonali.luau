-- STRISCE PEDONALI (stella Q, trap): le strisce dove chi passa si ferma a guardare restano. In piu' sotto il
-- nemico si stende un passaggio pedonale nuovo e ai lati spuntano due OCCHIONI sui paletti: "GUARDA A
-- SINISTRA...", "...E A DESTRA!", e lui gira la testa di qua e di la' finche' gli gira tutto. "VIA LIBERA!":
-- le strisce si ARROTOLANO come un tappeto dal tuo lato, il rotolo bianco e nero corre lungo la corsia accesa
-- e lo travolge; in fondo scoppia e lo lancia in aria tra le strisce volanti: "SROTOLATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local ASPHALT = Color3.fromRGB(45, 45, 50)
	local N = 6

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
			local cW = item.colors[1] or WHITE
			local cB = item.colors[2] or ASPHALT
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 220, 60))
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local s = Vector3.new(-d.Z, 0, d.X)
				local L = 3.4
				local road = S.part({ size = Vector3.new(7, 0.08, 13), color = cB, mat = "Asphalt", cf = S.face(P + UP * 0.04, d), life = L })
				local stripes = {}
				for i = 1, N do
					stripes[i] = S.part({ size = Vector3.new(6, 0.12, 1.2), color = cW, cf = S.face(P + d * (-5 + (i - 1) * 2) + UP * 0.1, d), life = L })
				end
				local roll = S.part({ shape = "Cylinder", size = Vector3.new(6.2, 1, 1), color = cW, transp = 1, life = L })
				local posts, eyes, pupils = {}, {}, {}
				for j = 1, 2 do
					local side = (j == 1) and -1 or 1
					local base = P + s * side * 5.5
					posts[j] = S.part({ shape = "Cylinder", size = Vector3.new(4, 0.35, 0.35), color = cB, mat = "Metal", cf = CFrame.new(base + UP * 2) * CFrame.Angles(0, 0, math.pi / 2), life = L })
					eyes[j] = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), color = WHITE, life = L })
					pupils[j] = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = Color3.fromRGB(20, 20, 20), life = L })
				end
				-- look: -1 sinistra, 1 destra; x: fin dove arriva il rotolo (-6..6 lungo d)
				local st = { look = 0, x = -7, blink = 0, stop = false }
				S.loop(function(dt, t)
					if st.stop or not road.Parent then
						return false
					end
					for j = 1, 2 do
						local side = (j == 1) and -1 or 1
						local ep = P + s * side * 5.5 + UP * 4.6
						eyes[j].Size = Vector3.new(1.8, math.max(0.2, 1.8 * (1 - st.blink)), 1.8)
						eyes[j].CFrame = CFrame.new(ep)
						pupils[j].CFrame = CFrame.new(ep - d * 0.6 + s * st.look * 0.45)
					end
					for i = 1, N do
						local z = -5 + (i - 1) * 2
						stripes[i].Transparency = (z < st.x) and 1 or 0
					end
					if st.x > -6.5 and st.x < 6.5 then
						local r = 0.6 + 1.3 * (st.x + 6) / 12
						local q = P + d * st.x + UP * r
						roll.Size = Vector3.new(6.2, r * 2, r * 2)
						roll.CFrame = CFrame.lookAt(q, q + d) * CFrame.Angles(st.x * 2, 0, 0)
						roll.Transparency = 0
					else
						roll.Transparency = 1
					end
					return S.alive(rec)
				end, L)
				S.warn(P, 5, 0.6, c)
				S.say(eyes[1], "GUARDA A SINISTRA...", cW, 0.7)
				S.anim(0.4, function(a)
					st.look = -S.ease.out(a)
				end)
				S.seq({
					{ 0.6, function()
						S.say(eyes[2], "...E A DESTRA!", cW, 0.7)
						S.anim(0.25, function(a)
							st.look = -1 + 2 * S.ease.out(a)
						end)
						if not (S.alive(rec) and u.alive) then
							return
						end
						for _, x in ipairs(S.targets(u.team, P, 6)) do
							S.status(x.u, "confuse", 1.3, 1, u)
						end
						S.show("glyphs", P + UP * 5, { tx = "?", c = cW, mode = "orbit", n = 4, r = 2 })
					end },
					{ 0.9, function()
						S.anim(0.2, function(a)
							st.blink = math.sin(a * math.pi)
						end)
						-- la corsia del rotolo e il cerchio in fondo: l'avviso
						S.part({ size = Vector3.new(6.4, 0.1, 13), color = c, neon = true, transp = 0.65, cf = S.face(P + UP * 0.16, d), life = 0.6 })
						S.warn(P, 3.5, 0.6, c)
						S.warn(P + d * 6, 4, 1.15, c)
					end },
					{ 1.5, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(P - d * 7 + UP * 4, "VIA LIBERA!", c, 0.7)
						local seen = {}
						local prev = P - d * 6 + UP * 2.5
						S.anim(0.55, function(a)
							st.x = -6 + 12 * a
							local now = P + d * st.x + UP * 2.5
							S.sweep(u, prev, now, 2.5, 7 * k, { knock = 12, stun = 0.5, fx = item.fx, bag = rec }, seen)
							prev = now
						end)
					end },
					{ 2.08, function()
						st.x = 7
						if not (S.alive(rec) and u.alive) then
							return
						end
						local Q = P + d * 6
						S.show("label", Q + UP * 7, { tx = "SROTOLATO!", c = cW, size = 1.3 })
						S.show("props", Q + UP * 2, { c = cW, c2 = cB, n = 10, size = 0.6 })
						S.fx("poof", { c = cW, pos = Q, r = 4 })
						S.hit(u, Q, 4, 6 * k, { knock = 16, up = 22, fx = item.fx, bag = rec })
					end },
					{ 2.4, function()
						-- le strisce tornano al loro posto, tutte in ordine
						S.anim(0.5, function(a)
							st.x = 7 - 14 * a
						end)
						S.show("sparkle", P + UP, { c = cW, n = 6 })
					end },
					{ 3, function()
						st.stop = true
						S.fade(road, 0.35)
						for i = 1, N do
							S.fade(stripes[i], 0.35)
						end
						for j = 1, 2 do
							S.fade(posts[j], 0.35)
							S.fade(eyes[j], 0.35)
							S.fade(pupils[j], 0.35)
						end
					end },
				})
			end, "strisce_pedonali")
		end,
	}
end
