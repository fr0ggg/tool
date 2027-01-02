-- CANNONE SONICO (stella H, strike): il cannone spunta da terra davanti a te con una grossa tromba sulla
-- bocca e un equalizzatore di cinque barre luminose sul fianco. "PROVA... PROVA...": si gira verso il
-- nemico, a terra si accende il ventaglio dell'onda e le barre salgono sempre piu' su ("BASSI AL MASSIMO!").
-- Poi "BWOOOM!": tre archi d'onda escono uno dopo l'altro, ognuno piu' lungo, e spazzano via chi trovano.
-- Il cannone rincula all'indietro, le barre crollano e si spegne con un fischio: "FIIIII...".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BARS = { Color3.fromRGB(80, 255, 120), Color3.fromRGB(180, 255, 60), Color3.fromRGB(255, 230, 60), Color3.fromRGB(255, 140, 40), Color3.fromRGB(255, 60, 60) }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.4)
			local c = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(150, 70, 230))
			local H = 3 * sz
			local st = { pos = S.ground(G.pos(u) + (dir or S.dir(u)) * 4), d = dir or S.dir(u), lvl = 0.2, back = 0 }
			local gun = S.model(item, { height = H })
			S.remove(gun, 3.6)
			local horn = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 2.4 * sz, 2.4 * sz), color = c, neon = true, transp = 0.2, life = 3.6 })
			local bars = {}
			for i = 1, 5 do
				bars[i] = S.part({ size = Vector3.new(0.3 * sz, 1, 0.3 * sz), color = BARS[i], neon = true, life = 3.6 })
			end
			S.grow(gun, 0.2, 1, 0.4)
			S.loop(function(dt, t)
				if not (S.alive(rec) and gun.Parent) then
					return false
				end
				local cf = S.face(st.pos + UP * (H / 2) - st.d * st.back, st.d)
				S.place(gun, cf)
				local pump = 1 + 0.15 * math.sin(t * 25) * st.lvl
				if horn.Parent then
					horn.CFrame = cf * CFrame.new(0, 0, -H * 0.7) * CFrame.Angles(0, math.pi / 2, 0)
					horn.Size = Vector3.new(0.4, 2.4 * sz * pump, 2.4 * sz * pump)
				end
				local side = cf.RightVector
				for i = 1, 5 do
					if bars[i].Parent then
						local h = 0.3 + st.lvl * (i / 5) * 2.2 * sz * (0.6 + 0.4 * math.abs(math.sin(t * 9 + i * 1.7)))
						bars[i].Size = Vector3.new(0.3 * sz, h, 0.3 * sz)
						bars[i].CFrame = cf * CFrame.new(0, 0, (i - 3) * 0.45 * sz) + side * (H * 0.45) + UP * (h / 2 - H * 0.2)
					end
				end
				return true
			end, 3.6)
			S.say(gun, "PROVA... PROVA...", c, 0.8)
			-- mira (bloccata) e avviso: ventaglio a terra, barre che salgono
			G.after(0.3, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				if e then
					local d = G.flatDir(st.pos, G.pos(e))
					if d.Magnitude > 0.5 then
						st.d = d
					end
				end
				S.fx("cone", { c = c, dir = st.d, from = st.pos + UP * 0.2, range = 24 })
				S.warn(st.pos + st.d * 12, 9, 0.9, c)
				S.say(gun, "BASSI AL MASSIMO!", BARS[5], 0.8)
				S.anim(0.9, function(a)
					st.lvl = 0.2 + 0.8 * a
				end)
			end, "sonico")
			-- tre archi d'onda, uno piu' lungo dell'altro
			local function wave(n)
				if not (S.alive(rec) and u.alive) then
					return
				end
				local range = 8 + n * 7
				local mouth = st.pos + UP * (H / 2) + st.d * H
				local arc = S.part({ size = Vector3.new(4 + n * 3, 2.5, 0.4), color = c, neon = true, transp = 0.35, life = 0.5 })
				S.anim(0.4, function(a)
					if arc.Parent then
						local p = mouth + st.d * (range * a)
						arc.CFrame = S.face(p, st.d)
						arc.Size = Vector3.new((4 + n * 3) * (0.5 + a), 2.5, 0.4)
						arc.Transparency = 0.35 + a * 0.6
					end
				end)
				S.show("label", mouth + st.d * (range * 0.6) + UP * 3, { tx = (n == 3) and "BWOOOM!" or "BWOM!", c = c, size = 0.8 + n * 0.2 })
				S.cone(u, st.pos, st.d, range, 55, 5 * k, { knock = 25 + n * 8, fx = item.fx, bag = rec })
				st.back = 0.4 * n
			end
			G.after(1.2, function()
				wave(1)
				S.shake(st.pos, 1.2)
			end, "sonico")
			G.after(1.38, function()
				wave(2)
			end, "sonico")
			G.after(1.56, function()
				wave(3)
			end, "sonico")
			-- fine: le barre crollano e il fischio
			G.after(2, function()
				if not (S.alive(rec) and gun.Parent) then
					return
				end
				S.anim(0.6, function(a)
					st.lvl = 1 - a
				end)
				S.say(gun, "FIIIII...", Color3.fromRGB(240, 240, 255), 1)
				S.show("ring", gun, { c = c, r = 4, n = 2 })
			end, "sonico")
			G.after(3, function()
				S.fade(horn, 0.4)
				for i = 1, 5 do
					S.fade(bars[i], 0.4)
				end
				S.fade(gun, 0.5)
			end, "sonico")
		end,
	}
end
