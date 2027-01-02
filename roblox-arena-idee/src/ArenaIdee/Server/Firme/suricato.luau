-- SURICATO (stella H, build): la torre-sentinella si alza come sempre e tu ci sali in cima. In piu' attorno
-- spuntano tre suricati dalle loro buche: si drizzano sulle zampe e girano la testa di qua e di la' ("?").
-- Appena uno vede il nemico fischia "FIIII! LA'!", tutti si girano, una colonna di luce lo segna (cerchio
-- = avviso) e i tre scavano a tutta velocita' sparandogli addosso la sabbia: lo rallentano e lo confondono.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SAND = Color3.fromRGB(225, 195, 130)
	local HOLE = Color3.fromRGB(70, 50, 30)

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
			local c = G.fxColor(item.fx, SAND)
			local look = u.root.CFrame.LookVector
			look = Vector3.new(look.X, 0, look.Z)
			look = look.Magnitude > 0.01 and look.Unit or Vector3.new(0, 0, -1)
			local B = S.ground(G.pos(u) + look * 3)
			S.base(u, item, { pos = spot }, rec.ps)
			local cats = {}
			for i = 1, 3 do
				local ang = (i - 1) * math.pi * 2 / 3 + math.pi / 3
				local p = S.ground(B + CFrame.Angles(0, ang, 0):VectorToWorldSpace(look) * 5)
				local hole = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 2, 2), color = HOLE, life = 4, cf = CFrame.new(p + UP * 0.06) * CFrame.Angles(0, 0, math.pi / 2) })
				local m = S.model(item, { height = 2 })
				S.remove(m, 4)
				local face = G.flatDir(B, p)
				cats[i] = { m = m, p = p, hole = hole, face = face }
				S.place(m, S.face(p - UP * 2.2, face))
				G.after(0.1 + i * 0.12, function()
					S.anim(0.3, function(a)
						if m.Parent then
							S.place(m, S.face(p - UP * 2.2 * (1 - S.ease.back(a)), face))
						end
					end)
					S.show("props", p, { mode = "cube", c = SAND, n = 3, size = 0.3 })
				end, "suricato su")
				-- di vedetta: la testa gira
				G.after(0.5, function()
					S.anim(0.6, function(a)
						if m.Parent then
							local yaw = math.sin(a * math.pi * 3 + i) * 0.9
							S.place(m, S.face(p, CFrame.Angles(0, yaw, 0):VectorToWorldSpace(face)))
						end
					end)
					S.show("glyphs", p + UP * 3, { tx = "?", c = Color3.new(1, 1, 1), n = 1 })
				end, "suricato guarda")
			end
			local P
			G.after(1.1, function()
				local e = S.enemy(u, 50)
				if not (e and u.alive and S.alive(rec)) then
					return
				end
				P = S.ground(G.pos(e))
				S.say(cats[1].m, "FIIII! LA'!", Color3.new(1, 1, 1), 0.9)
				S.show("spot", P, { c = c, r = 3, dur = 1.6 })
				S.warn(P, 3.5, 0.75, c)
				for i = 1, 3 do
					local ct = cats[i]
					ct.face = G.flatDir(ct.p, P)
					if ct.m.Parent then
						S.place(ct.m, S.face(ct.p, ct.face))
					end
				end
			end, "suricato avvista")
			-- due raffiche di sabbia, poi la sabbia negli occhi
			for j = 1, 2 do
				G.after(1.85 + (j - 1) * 0.5, function()
					if not (P and u.alive and S.alive(rec)) then
						return
					end
					for i = 1, 3 do
						local ct = cats[i]
						if ct.m.Parent then
							local grain = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = SAND, mat = "Sand", life = 0.5 })
							S.fly(grain, ct.p + UP, P + UP, 0.3, 2.5)
							S.show("props", ct.p, { mode = "cube", c = SAND, n = 4, size = 0.25 })
						end
					end
					S.show("label", P + UP * 5, { tx = j == 1 and "SCAVA!" or "SCAVA SCAVA!", c = c, size = 0.9 })
					S.hit(u, P, 3.5, 6 * k, { knock = 10, slow = 1.2, fx = item.fx, bag = rec })
				end, "suricato sabbia")
			end
			G.after(2.4, function()
				if P and u.alive then
					S.warn(P, 3.5, 0.5, c)
				end
			end, "suricato avviso finale")
			G.after(2.9, function()
				if P and u.alive and S.alive(rec) then
					S.show("smoke", P + UP, { c = SAND, n = 6 })
					S.show("label", P + UP * 6, { tx = "SABBIA NEGLI OCCHI!", c = c, size = 1 })
					local _, list = S.hit(u, P, 3.5, 3 * k, { knock = 0, fx = item.fx, bag = rec })
					for i = 1, #list do
						S.status(list[i].u, "confuse", 1.2, 1, u)
					end
				end
				-- giu' nelle buche
				for i = 1, 3 do
					local ct = cats[i]
					S.anim(0.3, function(a)
						if ct.m.Parent then
							S.place(ct.m, S.face(ct.p - UP * 2.2 * a, ct.face))
						end
					end, function()
						S.remove(ct.m)
						S.fade(ct.hole, 0.4)
					end)
				end
			end, "suricato fine")
		end,
	}
end
