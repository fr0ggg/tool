-- CASCATA (stella F, colpo dal cielo): sopra il nemico compare uno sperone di roccia sospeso nel cielo e ne
-- scende un filo d'acqua che si allarga sempre di piu' (il cerchio a terra avvisa). In cima alla roccia
-- spunta un barile di legno che traballa ("OH-OH!")... e giu', si tuffa con la cascata e si sfascia sul
-- nemico ("BADABUM!"). La cascata diventa piena e spinge via chi resta sotto; nella nebbiolina, un arcobaleno.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ROCK = Color3.fromRGB(110, 105, 100)
	local WOOD = Color3.fromRGB(140, 90, 45)
	local HOOP = Color3.fromRGB(60, 50, 45)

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
			local k = S.mul(item)
			local cw = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(90, 170, 255))
			local R = 7 * math.clamp(item.size or 1, 0.8, 1.5)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local at = S.ground(e and G.pos(e) or (spot or S.front(u, 16)))
				local back = G.flatDir(at, G.pos(u))
				local H = 24
				local lip = at + UP * H
				-- lo sperone di roccia: lastra e due massi
				local slab = S.part({ size = Vector3.new(9, 2.2, 7), cf = S.face(lip + back * 2.5, back), color = ROCK, mat = "Slate", life = 4.6 })
				local b1 = S.part({ shape = "Ball", size = Vector3.new(3.4, 3.4, 3.4), pos = lip + back * 4 + UP * 1.5, color = ROCK, mat = "Slate", life = 4.6 })
				local b2 = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.6, 2.6), pos = lip + back * 3 + UP * 1.2 + Vector3.new(-back.Z, 0, back.X) * 3, color = ROCK, mat = "Slate", life = 4.6 })
				S.fx("poof", { pos = lip, r = 4, c = Color3.new(1, 1, 1) })
				-- il filo d'acqua che si allarga (avviso a terra)
				local water = S.part({ size = Vector3.new(0.6, H, 0.6), cf = CFrame.new(at + UP * H / 2), color = cw, transp = 0.4, mat = "Glass", life = 4.6 })
				S.warn(at, R, 1.5, cw)
				S.say(at + UP * 4, "SCROSCIO...", cw, 1)
				S.anim(1.5, function(a)
					if water.Parent then
						local w = 0.6 + a * R * 0.5
						water.Size = Vector3.new(w, H, w * 0.6)
					end
				end)
				-- il barile in cima che traballa
				local barrel = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 2.2, 2.2), color = WOOD, mat = "Wood", life = 4 })
				local hoops = {
					S.part({ shape = "Cylinder", size = Vector3.new(0.25, 2.35, 2.35), color = HOOP, mat = "Metal", life = 4 }),
					S.part({ shape = "Cylinder", size = Vector3.new(0.25, 2.35, 2.35), color = HOOP, mat = "Metal", life = 4 }),
				}
				local bcf = CFrame.new(lip + back * 1.5 + UP * 2.4)
				local function drawBarrel(cf)
					barrel.CFrame = cf * CFrame.Angles(0, 0, math.pi / 2)
					hoops[1].CFrame = cf * CFrame.new(0, 0.8, 0) * CFrame.Angles(0, 0, math.pi / 2)
					hoops[2].CFrame = cf * CFrame.new(0, -0.8, 0) * CFrame.Angles(0, 0, math.pi / 2)
				end
				drawBarrel(bcf)
				S.seq({
					{ 0.6, function()
						S.say(barrel, "OH-OH!", Color3.new(1, 1, 1), 0.7)
						S.anim(0.55, function(a)
							if barrel.Parent then
								drawBarrel(bcf * CFrame.Angles(math.sin(a * 30) * 0.25, 0, 0))
							end
						end)
					end },
					{ 1.15, function()
						local from = bcf.Position
						S.anim(0.35, function(a)
							if barrel.Parent then
								drawBarrel(CFrame.new(from:Lerp(at + UP * 1.2, a * a)) * CFrame.Angles(a * 9, 0, a * 3))
							end
						end)
					end },
					-- BADABUM: il barile si sfascia
					{ 1.5, function()
						S.remove(barrel)
						S.remove(hoops[1])
						S.remove(hoops[2])
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", at + UP * 5, { tx = "BADABUM!", c = WOOD, size = 1.3 })
						S.show("props", at + UP, { c = WOOD, n = 10, mode = "cube" })
						S.fx("geyser", { pos = at, r = R, c = cw })
						S.shake(at, 1)
						S.hit(u, at, R, 14 * k, { knock = 35, up = 15, slow = 1.5, fx = item.fx, bag = rec })
						if water.Parent then
							water.Size = Vector3.new(R * 1.2, H, R * 0.8)
						end
						-- cascata piena: spinge fuori chi resta sotto
						S.loop(function(dt, tt)
							if tt > 1.2 or not S.alive(rec) then
								return false
							end
							local list = S.targets(u.team, at, R)
							for i = 1, #list do
								local v = list[i].u
								local off = G.pos(v) - at
								off = Vector3.new(off.X, 0, off.Z)
								G.pull(v, (off.Magnitude > 0.2 and off.Unit or back) * 16 * dt)
							end
							return true
						end, 1.3)
					end },
					{ 2.4, function()
						if S.alive(rec) then
							S.show("rainbow", at + UP * 2, { c = cw, r = R + 2 })
							S.show("smoke", at, { c = Color3.new(1, 1, 1), n = 6 })
						end
					end },
					{ 3.3, function()
						S.fade(water, 0.6)
						S.fade(slab, 0.8)
						S.fade(b1, 0.8)
						S.fade(b2, 0.8)
					end },
				})
			end, "firma cascata")
		end,
	}
end
