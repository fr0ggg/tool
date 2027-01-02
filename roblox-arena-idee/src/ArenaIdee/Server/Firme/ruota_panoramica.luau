-- RUOTA PANORAMICA (stella E, lancio): la ruota si stacca ("SI PARTE!") e rotola sull'arena verso il
-- nemico con raggi e cerchione che girano, travolgendo chi trova. Le cabine colorate restano dritte
-- mentre girano; una alla volta si sganciano ("CLONK!"), volano in alto e ricadono come bombe colorate
-- sul nemico: prima a terra compare la loro ombra che si allarga (l'avviso), poi scoppiano in coriandoli.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(235, 235, 240)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 6
			rec.expires = G.now() + 6
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local R = 4 * math.clamp((item.size or 0.5) * 2, 0.8, 1.5)
			local cols = { item.colors[2] or Color3.fromRGB(230, 50, 50), item.colors[3] or Color3.fromRGB(80, 170, 255),
				Color3.fromRGB(255, 210, 50), Color3.fromRGB(120, 220, 90) }
			dir = S.dir(u, rec.ps.aim)
			local start = S.ground(G.pos(u) + dir * 3)
			local rim, spokes, cabs = {}, {}, {}
			for i = 1, 8 do
				rim[i] = S.part({ size = Vector3.new(0.5, R * 0.8, 0.5), color = item.colors[1] or STEEL, mat = "Metal", life = 6 })
			end
			for i = 1, 4 do
				spokes[i] = S.part({ size = Vector3.new(R * 2, 0.25, 0.25), color = STEEL, mat = "Metal", life = 6 })
				cabs[i] = { p = S.part({ size = Vector3.new(1.4, 1.3, 1.5), color = cols[i], life = 6 }), on = true, ang = (i - 1) * math.pi / 2 }
			end
			local hub = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 1.4, 1.4), color = Color3.fromRGB(255, 220, 60), neon = true, life = 6 })
			local fw, roll, center = dir, 0, start + UP * R
			local function put()
				local W = CFrame.fromMatrix(center, fw, UP) * CFrame.Angles(0, 0, -roll)
				for i = 1, 8 do
					rim[i].CFrame = W * CFrame.Angles(0, 0, i * math.pi / 4) * CFrame.new(R, 0, 0)
				end
				for i = 1, 4 do
					spokes[i].CFrame = W * CFrame.Angles(0, 0, i * math.pi / 4)
					local cb = cabs[i]
					if cb.on then
						local p = (W * CFrame.Angles(0, 0, cb.ang) * CFrame.new(R, 0, 0)).Position - UP * 0.9
						cb.p.CFrame = CFrame.fromMatrix(p, fw, UP)
					end
				end
				hub.CFrame = W * CFrame.Angles(0, math.pi / 2, 0)
			end
			put()
			S.say(center + UP * R, "SI PARTE!", cols[1], 0.7)
			local seen, dropped = {}, 0
			local function drop(cb)
				local t = S.enemy(u, 40)
				local land = t and S.ground(G.pos(t)) or S.ground(center + fw * 8)
				cb.on = false
				local p = cb.p
				local from = p.Position
				local shadow = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 1, 1), color = Color3.fromRGB(20, 20, 20), transp = 0.45, life = 1.5,
					cf = CFrame.new(land + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2) })
				S.say(from + UP * 1.5, "CLONK!", p.Color, 0.5)
				S.warn(land, 3.2, 0.7, p.Color)
				S.anim(0.7, function(a)
					if shadow.Parent then
						shadow.Size = Vector3.new(0.1, 1 + a * 5, 1 + a * 5)
					end
					if p.Parent then
						p.CFrame = CFrame.new(from:Lerp(land + UP * 0.6, a) + UP * (12 * 4 * a * (1 - a))) * CFrame.Angles(a * 6, a * 4, 0)
					end
				end, function()
					S.remove(shadow)
					S.remove(p)
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.hit(u, land, 3.2, 6 * k, { knock = 22, up = 12, fx = item.fx, bag = rec })
					S.fx("pop", { pos = land, r = 3, c = p.Color })
					S.show("confetti", land + UP * 2, { c = p.Color, c2 = STEEL, n = 14 })
				end)
			end
			local L = 26
			S.warn(S.ground(start + fw * 6), R, 0.6, cols[1])
			-- 0.6 s ferma che dondola, poi 3 s di corsa
			S.anim(3.6, function(a, dt)
				if not (S.alive(rec) and hub.Parent) then
					return
				end
				local tt = a * 3.6
				if tt < 0.6 then
					roll = math.sin(tt * 18) * 0.06
				else
					local b = (tt - 0.6) / 3
					local last = center
					local d = L * b
					center = start + fw * d + UP * R
					roll = d / R
					local hits = S.sweep(u, last, center, R * 0.8, 5 * k, { knock = 35, up = 15, fx = item.fx, bag = rec }, seen)
					if #hits > 0 then
						S.show("label", center + UP * (R + 1), { tx = "SBANG!", c = cols[2] })
					end
					local want = math.floor(b * 4) + 1
					if dropped < want - 1 and dropped < 3 then
						dropped = dropped + 1
						drop(cabs[dropped])
					end
				end
				put()
			end, function()
				local list = { hub }
				for i = 1, 8 do
					list[#list + 1] = rim[i]
				end
				for i = 1, 4 do
					list[#list + 1] = spokes[i]
					if cabs[i].on then
						list[#list + 1] = cabs[i].p
					end
				end
				for i = 1, #list do
					S.fade(list[i], 0.5)
				end
				S.fx("poof", { pos = center, r = R, c = STEEL })
			end)
		end,
	}
end
