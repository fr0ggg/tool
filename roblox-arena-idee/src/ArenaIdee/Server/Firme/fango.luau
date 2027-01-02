-- FANGO (stella D, lancio): una palla di fango vola ad arco sul nemico (cerchio d'avviso dove cade).
-- "SPLOF!": si apre una pozza marrone che ribolle di bolle; chi ci sta dentro affonda, rallenta e
-- fa "SPLOF SPLOF" a ogni passo (piccoli colpi). Poi la pozza si secca: diventa beige e crepata
-- ("SECCO!") e chi e' ancora dentro resta incollato, rigido come una statua di terra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MUD = Color3.fromRGB(105, 70, 40)
	local DRY = Color3.fromRGB(200, 170, 120)
	local FLAT = CFrame.Angles(0, 0, math.pi / 2)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 7
			rec.expires = G.now() + 7
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local mud = G.fxColor(item.fx, item.colors[1] or MUD)
			local R = 5 * math.clamp(item.size or 1, 0.7, 1.8)
			dir = dir or S.dir(u)
			S.seq({ { 0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 40)
				local land = e and S.ground(G.pos(e)) or S.front(u, 14)
				S.warn(land, R, 0.75, mud)
				S.say(u.model, "PALLA DI FANGO!", mud, 0.8)
				local ball = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = mud, mat = "Slate", life = 2 })
				S.fly(ball, G.pos(u) + UP * 2, land + UP * 0.5, 0.75, 9, function()
					S.remove(ball)
					if not (S.alive(rec) and u.alive) then
						return
					end
					local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.2, R * 2, R * 2), color = mud, mat = "Slate", cf = CFrame.new(land + UP * 0.1) * FLAT, life = 6 })
					S.show("label", land + UP * 3, { tx = "SPLOF!", c = mud, size = 1.2 })
					S.show("props", land, { mode = "ball", c = mud, n = 10, r = R + 2, size = 0.5 })
					S.hit(u, land, R, 6 * k, { knock = 8, slow = 1.5, fx = item.fx, bag = rec })
					-- bolle che salgono e scoppiano
					local bub = {}
					for i = 1, 3 do
						bub[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = mud, mat = "Glass", life = 6 })
					end
					local dry, nextTick, ticks = 0, 0.9, 0
					S.loop(function(dt, t)
						if not (S.alive(rec) and pool.Parent and u.alive) then
							return false
						end
						for i = 1, 3 do
							local ph = (t * 1.3 + i * 0.33) % 1
							local off = Vector3.new(math.cos(i * 2.1) * R * 0.5, ph * 0.8, math.sin(i * 2.1) * R * 0.5)
							bub[i].Size = Vector3.new(0.4, 0.4, 0.4) * (1 + ph * 1.5)
							bub[i].CFrame = CFrame.new(land + off)
							bub[i].Transparency = dry * 0.9 + ph * 0.3
						end
						if t >= nextTick and ticks < 3 and dry == 0 then
							ticks = ticks + 1
							nextTick = nextTick + 0.9
							local _, list = S.hit(u, land, R, 2 * k, { knock = 0, slow = 1, bag = rec })
							for j = 1, #(list or {}) do
								S.show("label", G.pos(list[j].u) + UP * 3, { tx = (ticks % 2 == 1) and "SPLOF" or "SPLOF SPLOF", c = mud })
							end
						end
						if t >= 4.6 then
							for i = 1, 3 do
								S.remove(bub[i])
							end
							return false
						end
						return true
					end, 5)
					-- la pozza si secca (l'avviso e' il colore che cambia per 0,9 s)
					S.seq({
						{ 2.8, function()
							if S.alive(rec) and pool.Parent then
								S.say(land + UP * 2, "SI STA SECCANDO...", DRY, 0.9)
								S.anim(0.9, function(a)
									if pool.Parent then
										pool.Color = mud:Lerp(DRY, a)
										dry = a
									end
								end)
							end
						end },
						{ 3.7, function()
							if not (S.alive(rec) and u.alive and pool.Parent) then
								return
							end
							pool.Material = Enum.Material.Sandstone
							S.show("label", land + UP * 3, { tx = "SECCO!", c = DRY, size = 1.2 })
							S.show("props", land, { mode = "wedge", c = DRY, n = 8, r = R })
							local _, list = S.hit(u, land, R, 5 * k, { knock = 0, bag = rec })
							for j = 1, #(list or {}) do
								local t = list[j].u
								S.status(t, "glue", 1.6, 1, u)
								S.show("tint", t, { c = DRY, dur = 1.6 })
							end
							S.fade(pool, 1.6)
						end },
					})
				end, 2)
			end } })
		end,
	}
end
