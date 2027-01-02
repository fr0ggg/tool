-- STRISCE PEDONALI (stella Q, trap): le strisce dove chi passa si ferma a guardare restano. In piu' sotto il
-- nemico si stende un passaggio pedonale nuovo, con due OCCHIONI sui paletti: "GUARDA A SINISTRA...",
-- "...E A DESTRA!", e lui resta li' confuso. "PRECEDENZA ALLA TARTARUGA!": da un lato arriva una
-- testuggine che attraversa lenta lenta, "CON CALMA...", e lui deve aspettare. A meta' pero' si ferma,
-- "...TURBO!": la striscia si accende e lei sfreccia avanti e indietro sulle strisce, travolgendolo due volte.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local ASPHALT = Color3.fromRGB(45, 45, 50)
	local SHELL = Color3.fromRGB(110, 150, 70)
	local N = 6

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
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
				local L = 3.8
				local road = S.part({ size = Vector3.new(14, 0.08, 7), color = cB, mat = "Asphalt", cf = S.face(P + UP * 0.04, d), life = L })
				for i = 1, N do
					S.part({ size = Vector3.new(1.2, 0.12, 6), color = cW, cf = S.face(P + s * (-5 + (i - 1) * 2) + UP * 0.1, d), life = L })
				end
				local eyes, pupils = {}, {}
				for j = 1, 2 do
					local base = P + d * ((j == 1) and -4.5 or 4.5) + s * 7.5
					S.part({ shape = "Cylinder", size = Vector3.new(4, 0.35, 0.35), color = cB, mat = "Metal", cf = CFrame.new(base + UP * 2) * CFrame.Angles(0, 0, math.pi / 2), life = L })
					eyes[j] = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), color = WHITE, cf = CFrame.new(base + UP * 4.6), life = L })
					pupils[j] = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = Color3.fromRGB(20, 20, 20), life = L })
				end
				local st = { look = 0, x = -9, spin = 0 }
				local turtle = S.prop("reptile", "tortoise", { SHELL, Color3.fromRGB(150, 120, 70) }, 2.4)
				S.remove(turtle, L)
				S.loop(function(dt, t)
					if not road.Parent then
						return false
					end
					for j = 1, 2 do
						local ep = eyes[j].Position
						pupils[j].CFrame = CFrame.new(ep - s * 0.6 + d * st.look * 0.45)
					end
					if turtle.Parent then
						local q = S.ground(P + s * st.x)
						local f = (st.spin > 0) and -s or s
						S.place(turtle, S.face(q, f) * CFrame.Angles(0, 0, math.sin(t * 6) * 0.05))
					end
					return S.alive(rec)
				end, L)
				S.warn(P, 5, 0.6, c)
				S.say(eyes[1], "GUARDA A SINISTRA...", cW, 0.6)
				S.anim(0.3, function(a)
					st.look = -S.ease.out(a)
				end)
				S.seq({
					{ 0.5, function()
						S.say(eyes[2], "...E A DESTRA!", cW, 0.6)
						S.anim(0.25, function(a)
							st.look = -1 + 2 * S.ease.out(a)
						end)
						if not (S.alive(rec) and u.alive) then
							return
						end
						for _, x in ipairs(S.targets(u.team, P, 6)) do
							S.status(x.u, "confuse", 1.2, 1, u)
						end
						S.show("glyphs", P + UP * 5, { tx = "?", c = cW, mode = "orbit", n = 4, r = 2 })
					end },
					-- la testuggine attraversa piano piano
					{ 0.85, function()
						S.say(P - s * 8 + UP * 4, "PRECEDENZA ALLA TARTARUGA!", c, 0.9)
						S.anim(0.9, function(a)
							st.x = -9 + 6.5 * a
						end)
						S.say(turtle, "CON CALMA...", SHELL, 0.9)
						if S.alive(rec) and u.alive then
							for _, x in ipairs(S.targets(u.team, P, 6)) do
								S.status(x.u, "slow", 1.2, 0.5, u)
							end
						end
					end },
					-- si ferma: la corsia si accende
					{ 1.8, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(turtle, "...TURBO!", c, 0.6)
						S.show("glyphs", S.ground(P + s * st.x) + UP * 3, { tx = "!", c = c, n = 3, mode = "burst" })
						S.part({ size = Vector3.new(16, 0.1, 4.6), color = c, neon = true, transp = 0.6, cf = S.face(P + UP * 0.18, d), life = 1.35 })
						S.warn(P, 3.5, 0.6, c)
					end },
					{ 2.4, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 5, { tx = "ZOOOM!", c = c, size = 1.1 })
						local seen, prev = {}, P + s * st.x + UP * 1.2
						S.anim(0.25, function(a)
							st.x = -2.5 + 10 * a
							local now = P + s * st.x + UP * 1.2
							S.sweep(u, prev, now, 2.3, 6 * k, { knock = 14, stun = 0.4, fx = item.fx, bag = rec }, seen)
							prev = now
						end)
					end },
					{ 2.8, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.spin = 1
						S.show("label", P + UP * 5.5, { tx = "E RITORNO!", c = c, size = 1.2 })
						local seen, prev = {}, P + s * st.x + UP * 1.2
						S.anim(0.25, function(a)
							st.x = 7.5 - 15 * a
							local now = P + s * st.x + UP * 1.2
							S.sweep(u, prev, now, 2.3, 5 * k, { knock = 16, up = 10, fx = item.fx, bag = rec }, seen)
							prev = now
						end)
						S.show("smoke", P, { c = cW, n = 3 })
					end },
					{ 3.2, function()
						S.say(turtle, "SCUSA, AVEVO FRETTA!", SHELL, 0.6)
					end },
					{ 3.5, function()
						if road.Parent then
							S.fade(road, 0.25)
						end
						S.fade(turtle, 0.25)
					end },
				})
			end, "strisce_pedonali")
		end,
	}
end
