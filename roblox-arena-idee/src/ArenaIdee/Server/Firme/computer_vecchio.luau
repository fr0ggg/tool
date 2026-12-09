-- COMPUTER VECCHIO (stella O, throw): il catorcio pesante che travolge resta. In piu' accanto al nemico
-- atterra con un tonfo un vecchio COMPUTER beige col monitor a tubo: "AVVIO IN CORSO...". E' lentissimo:
-- sullo schermo una tartarughina attraversa la barra del caricamento e intorno tutto rallenta (il cerchio
-- avvisa). Poi "SPEGNI E RIACCENDI!": lo schermo si spegne all'antica, si stringe in una riga, poi in un
-- puntino bianco... e il puntino scoppia in un lampo che sbalza via il nemico: "BZZT!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SCREEN = Color3.fromRGB(40, 90, 200)
	local TURTLE = Color3.fromRGB(80, 190, 90)
	local WHITE = Color3.fromRGB(245, 250, 255)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cB = item.colors[1] or Color3.fromRGB(225, 210, 175)
			local cG = item.colors[2] or Color3.fromRGB(150, 150, 150)
			local c = G.fxColor(item.fx, Color3.fromRGB(120, 170, 255))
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
				local side = Vector3.new(-d.Z, 0, d.X)
				local C = S.ground(P + side * 5 - d * 1.5)
				local f = G.flatDir(C, P)
				local L = 3.4
				local case = S.part({ size = Vector3.new(4.4, 1.4, 4), color = cB, life = L })
				local mon = S.part({ size = Vector3.new(3.8, 3.4, 3.4), color = cB, life = L })
				local scr = S.part({ size = Vector3.new(3, 2.6, 0.12), color = Color3.fromRGB(20, 20, 25), life = L })
				local slot = S.part({ size = Vector3.new(1.6, 0.15, 0.1), color = cG, life = L })
				local bar = S.part({ size = Vector3.new(0.1, 0.3, 0.1), color = WHITE, neon = true, life = L })
				local shell = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = TURTLE, neon = true, life = L })
				-- y = altezza (caduta), sx/sy = misura dello schermo, prog = caricamento, on = acceso
				local st = { y = 12, sx = 1, sy = 1, prog = 0, on = false }
				S.loop(function(dt, t)
					if not case.Parent then
						return false
					end
					local base = CFrame.lookAt(C + UP * st.y, C + UP * st.y + f)
					case.CFrame = base * CFrame.new(0, 0.7, 0)
					slot.CFrame = base * CFrame.new(0.8, 0.8, -2.02)
					mon.CFrame = base * CFrame.new(0, 3.1, 0.2)
					local sc = base * CFrame.new(0, 3.2, -1.52)
					scr.Size = Vector3.new(math.max(0.1, 3 * st.sx), math.max(0.08, 2.6 * st.sy), 0.12)
					scr.CFrame = sc
					local bw = math.max(0.1, 2.4 * st.prog)
					bar.Size = Vector3.new(bw, 0.3, 0.1)
					bar.CFrame = sc * CFrame.new(-1.2 + bw / 2, -0.7, -0.05)
					shell.CFrame = sc * CFrame.new(-1.2 + 2.4 * st.prog, -0.25 + math.abs(math.sin(t * 6)) * 0.08, -0.12)
					bar.Transparency = st.on and 0 or 1
					shell.Transparency = st.on and 0 or 1
					return S.alive(rec)
				end, L)
				S.anim(0.35, function(a)
					st.y = 12 * (1 - a * a)
				end, function()
					S.fx("thud", { pos = C, r = 4 })
					S.show("label", C + UP * 6, { tx = "TUNF!", c = cB, size = 0.9 })
				end)
				S.seq({
					{ 0.4, function()
						if not S.alive(rec) then
							return
						end
						st.on = true
						scr.Color = SCREEN
						scr.Material = Enum.Material.Neon
						S.say(mon, "AVVIO IN CORSO...", WHITE, 1)
						S.warn(P, 5, 0.65, c)
						S.anim(1.1, function(a)
							st.prog = 0.3 * a
						end)
					end },
					{ 1.05, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 5, { tx = "ATTENDERE...", c = c, size = 0.8 })
						S.show("glyphs", P + UP * 3, { tx = "...", c = WHITE, n = 4, mode = "spin" })
						S.hit(u, P, 5, 2 * k, { knock = 1, slow = 2, fx = item.fx, bag = rec })
					end },
					{ 1.5, function()
						if not S.alive(rec) then
							return
						end
						S.say(mon, "SPEGNI E RIACCENDI!", WHITE, 0.8)
						S.warn(P, 4.5, 0.85, c)
						st.on = false
						scr.Color = WHITE
						S.anim(0.25, function(a)
							st.sy = 1 - a
						end, function()
							S.anim(0.3, function(a)
								st.sx = 1 - a
							end)
						end)
					end },
					{ 2.35, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "BZZT!", c = WHITE, size = 1.4 })
						S.show("flash", P, { c = WHITE, r = 14 })
						S.fx("pulse", { c = c, pos = P + UP, r = 4.5 })
						S.fx("line", { c = WHITE, from = scr.Position, to = P + UP * 2, w = 0.8 })
						S.hit(u, P, 4.5, 9 * k, { knock = 20, up = 10, stun = 0.4, fx = item.fx, bag = rec })
						scr.Color = Color3.fromRGB(20, 20, 25)
						scr.Material = Enum.Material.SmoothPlastic
						st.sx = 1
						st.sy = 1
					end },
					{ 2.8, function()
						S.show("smoke", C + UP * 4, { c = cG, n = 4 })
						for _, p in ipairs({ case, mon, scr, slot, bar, shell }) do
							if p.Parent then
								S.fade(p, 0.5)
							end
						end
					end },
				})
			end, "computer_vecchio")
		end,
	}
end
