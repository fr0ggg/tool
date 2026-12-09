-- MIELE (stella D, trappola): un barattolo di miele cade davanti a te, traballa e si rovescia verso il
-- nemico: il coperchio salta via e lungo la corsia accesa scorre un'ONDA DORATA che appiccica e
-- trascina chi incontra. Poi dal fondo arriva un orso goloso che annusa la scia ("SNIFF SNIFF..."),
-- sotto di lui si accende il cerchio e con una gran musata spinge via chi sta sul suo miele: "GNAM!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local HONEY = Color3.fromRGB(240, 170, 30)
	local GLASS = Color3.fromRGB(255, 235, 170)
	local BEAR = Color3.fromRGB(120, 75, 40)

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
			local c = G.fxColor(item.fx, item.colors[1] or HONEY)
			dir = dir or S.dir(u)
			local base = S.ground(spot or (G.pos(u) + dir * 5))
			local jar = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 2.2, 2.2), color = GLASS, mat = "Glass", transp = 0.3, life = 7 })
			local fill = S.part({ shape = "Cylinder", size = Vector3.new(2, 2, 2), color = c, life = 7 })
			local lid = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 2.4, 2.4), color = Color3.fromRGB(200, 60, 40), life = 7 })
			local tilt, aimDir, drop = 0, dir, 12
			S.loop(function(dt, t)
				if not (S.alive(rec) and jar.Parent) then
					return false
				end
				local cf = S.face(base, aimDir) * CFrame.new(0, 1.3 + drop, 0) * CFrame.Angles(-tilt, 0, 0) * CFrame.Angles(0, 0, math.pi / 2)
				jar.CFrame = cf
				fill.CFrame = cf * CFrame.new(-0.2, 0, 0)
				if lid:GetAttribute("Off") ~= true then
					lid.CFrame = cf * CFrame.new(1.4, 0, 0)
				end
				return true
			end, 7)
			S.anim(0.35, function(a)
				drop = 12 * (1 - a * a)
			end)
			S.say(base + UP * 4, "PLONK!", c, 0.8)
			G.after(0.4, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local t = S.enemy(u, 40)
				local goal = S.ground(t and G.pos(t) or (base + dir * 14))
				aimDir = G.flatDir(base, goal)
				local far = S.ground(goal + aimDir * 4)
				-- avviso: la corsia dell'onda
				for i = 1, 4 do
					S.warn(S.ground(base:Lerp(far, i / 4)), 2.6, 0.7, c)
				end
				S.anim(0.6, function(a)
					tilt = S.ease.back(a) * math.pi / 2
				end)
				S.seq({
					{ 0.5, function()
						lid:SetAttribute("Off", true)
						S.fly(lid, lid.Position, base - aimDir * 5 + UP * 0.3, 0.6, 5, function()
							S.fade(lid, 0.6)
						end, 2)
						S.say(jar, "GLUG GLUG", c, 0.9)
					end },
					{ 0.7, function()
						local wave = S.part({ size = Vector3.new(4, 1.2, 1.5), color = c, mat = "Glass", transp = 0.15, life = 4 })
						local trail = S.part({ size = Vector3.new(3.5, 0.15, 0.1), color = c, mat = "Glass", transp = 0.25, life = 4.5 })
						local seen = {}
						local prev = base
						S.anim(0.7, function(a)
							local p = base:Lerp(far, a)
							wave.CFrame = S.face(p + UP * 0.6, aimDir)
							local mid = (base + p) / 2
							trail.Size = Vector3.new(3.5, 0.15, math.max(0.1, (p - base).Magnitude))
							trail.CFrame = S.face(mid + UP * 0.08, aimDir)
							local hits = S.sweep(u, prev, p, 1.8, 4 * k, { knock = 25, fx = item.fx, bag = rec }, seen)
							for j = 1, #hits do
								S.status(hits[j], "sticky", 2, 1, u)
								S.say(hits[j].model or p, "BLEAH, APPICCICA!", c, 1)
							end
							prev = p
						end, function()
							S.fade(wave, 0.3)
							S.fade(trail, 2.5)
						end)
					end },
					{ 1.6, function()
						-- l'orso goloso arriva da dietro il barattolo
						local bear = S.prop("quad", "bear", { item.colors[2] or BEAR, BEAR }, 3.4)
						S.remove(bear, 4.5)
						local mid = base:Lerp(far, 0.6)
						local from = base - aimDir * 8 + Vector3.new(-aimDir.Z, 0, aimDir.X) * 4
						S.anim(1, function(a)
							if bear.Parent then
								local p = from:Lerp(mid - aimDir * 3, a)
								S.place(bear, S.face(p + UP * (1.7 + math.abs(math.sin(a * 12)) * 0.3), aimDir))
							end
						end)
						S.say(bear, "SNIFF SNIFF...", BEAR, 1.2)
						S.warn(mid, 5, 1.3, c)
						G.after(1.3, function()
							if not (S.alive(rec) and u.alive and bear.Parent) then
								return
							end
							S.anim(0.25, function(a)
								if bear.Parent then
									S.place(bear, S.face(mid - aimDir * 3 + aimDir * a * 3 + UP * 1.7, aimDir))
								end
							end)
							S.hit(u, mid, 5, 8 * k, { knock = 60, up = 25, fx = item.fx, bag = rec })
							S.show("label", mid + UP * 4, { tx = "GNAM!", c = c, size = 1.4 })
							S.show("glyphs", mid, { tx = "♥", c = c, n = 5, mode = "rise" })
							S.fade(bear, 1.2)
						end, "miele")
					end },
				})
			end, "miele")
		end,
	}
end
