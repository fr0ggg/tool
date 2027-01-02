-- MOSTRO DEL LAGO (stella C): dietro al nemico compare un laghetto che ribolle ("BLUB BLUB"). Ne esce un
-- collo lunghissimo che sale fino al cielo, si guarda intorno ondeggiando e lancia un verso profondo.
-- Poi per terra si accende la riga dove cadra' e il collo si abbatte come un martello sul nemico
-- (SPLASH!). Infine il collo scivola di nuovo nel lago e resta solo qualche bolla.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(60, 140, 200)
	local N = 7

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			local k = S.mul(item)
			local cols = item.colors or {}
			local skin = cols[1] or Color3.fromRGB(40, 90, 60)
			local belly = cols[3] or Color3.fromRGB(120, 130, 120)
			local c = G.fxColor(item.fx, WATER)
			rec.life = 7
			rec.expires = G.now() + 7
			-- prime bolle davanti a te; dopo un attimo il lago compare dietro al nemico piu' vicino
			S.show("glyphs", S.ground(spot), { tx = "o", c = Color3.new(1, 1, 1), mode = "rise", n = 6, dur = 0.6 })
			S.seq({ { 0.4, function()
				if not (S.alive(rec) and u and u.alive) then
					return
				end
				local sz = math.max(1, math.sqrt(item.size or 1))
				local t = S.enemy(u, 70)
				dir = dir or S.dir(u)
				local tp = t and S.ground(G.pos(t)) or S.ground(spot + dir * 10)
				local fd = G.flatDir(G.pos(u), tp)
				local base = S.ground(tp + fd * 7)
				local fall = -fd -- cade verso il nemico (e verso di te)
				local L = 15 * sz
				-- il lago
				local lake = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1, 1), cf = CFrame.new(base + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2), color = c, transp = 0.2, life = 7 })
				S.anim(0.6, function(a)
					if lake.Parent then
						lake.Size = Vector3.new(0.2, 9 * a + 1, 9 * a + 1)
					end
				end)
				S.say(base + UP * 2, "BLUB BLUB", c, 1)
				S.show("glyphs", base, { tx = "o", c = Color3.new(1, 1, 1), mode = "rise", n = 10, dur = 1.5 })
				local segs = {}
				for i = 1, N do
					local w = (1.9 - i * 0.13) * sz
					segs[i] = S.part({ shape = "Ball", size = Vector3.new(w, w, w), color = (i % 2 == 0) and belly or skin, life = 7 })
					segs[i].CFrame = CFrame.new(base - UP * 3)
				end
				local head = S.part({ size = Vector3.new(1.6, 1.2, 2.4) * sz, color = skin, life = 7 })
				head.CFrame = CFrame.new(base - UP * 3)
				-- disegna il collo: rise = quanto e' uscito (0..1), th = inclinazione verso "fall"
				local function draw(rise, th, sway)
					local side = Vector3.new(-fall.Z, 0, fall.X)
					local axis = UP * math.cos(th) + fall * math.sin(th)
					local last
					for i = 1, N do
						local s = i / N
						local p = base + axis * (L * s * rise) + side * math.sin(s * math.pi * 1.5 + sway) * 1.2 * (1 - th) - UP * (1 - rise) * 2
						segs[i].CFrame = CFrame.new(p)
						last = p
					end
					local tipDir = (axis + fall * 0.6).Unit
					head.CFrame = CFrame.lookAt(last + axis * 0.8, last + axis * 0.8 + tipDir)
				end
				S.seq({
					{ 0.6, function()
						S.anim(1, function(a)
							if S.alive(rec) then
								draw(S.ease.out(a), 0, a * 4)
							end
						end, function()
							if S.alive(rec) then
								S.say(head, "UOOOOOH!", skin, 1)
								S.shake(base, 1)
							end
						end)
					end },
					{ 1.6, function()
						if not S.alive(rec) then
							return
						end
						-- la riga dove cadra' (0,8 s)
						for i = 1, 4 do
							S.warn(S.ground(base + fall * (L * i / 4)), 2.8 * sz, 0.8, c)
						end
						S.anim(0.8, function(a)
							if S.alive(rec) then
								draw(1, -0.25 * math.sin(a * math.pi * 0.5), 4 + a * 3)
							end
						end)
					end },
					{ 2.4, function()
						if not S.alive(rec) then
							return
						end
						S.anim(0.25, function(a)
							if S.alive(rec) then
								draw(1, -0.25 + (math.pi / 2 + 0.2) * a * a, 7)
							end
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							local a = base + UP
							local b = base + fall * L + UP
							S.line(u, a, b, 2.8 * sz, 14 * k, { knock = 50, up = 30, fx = item.fx, bag = rec })
							S.fx("quake", { pos = base + fall * L * 0.6, r = 10 })
							S.show("label", base + fall * L * 0.6 + UP * 4, { tx = "SPLASH!", c = c })
							for i = 1, 3 do
								S.fx("geyser", { pos = S.ground(base + fall * (L * i / 3)), r = 2.5, c = c })
							end
						end)
					end },
					{ 3.3, function()
						-- torna nel lago
						S.anim(0.9, function(a)
							if S.alive(rec) then
								draw(1 - a, math.pi / 2 * (1 - a), 7)
							end
						end, function()
							for i = 1, N do
								S.remove(segs[i])
							end
							S.remove(head)
							S.show("glyphs", base, { tx = "o", c = Color3.new(1, 1, 1), mode = "rise", n = 8, dur = 1.2 })
							S.fade(lake, 1)
						end)
					end },
				})
			end } })
		end,
	}
end
