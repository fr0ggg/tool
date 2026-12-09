-- CONO STRADALE (stella G, lancio): lanci quattro coni arancioni che atterrano in quadrato attorno al
-- nemico: "LAVORI IN CORSO!". Tra un cono e l'altro si tende il nastro bianco e rosso: il recinto e'
-- l'avviso, e chi ci resta dentro rallenta. Poi il nastro si spezza "TWANG!", i coni saltano in aria e
-- piombano in testa a chi e' ancora dentro: colpito, confuso, col cono sugli occhi ("NON VEDO!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(255, 120, 20)
	local RED = Color3.fromRGB(220, 30, 30)
	local WHITE = Color3.fromRGB(250, 250, 250)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.4
			rec.expires = G.now() + 3.4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or ORANGE)
			local R = 4.5 * math.clamp(item.size or 1, 0.8, 1.5)
			local center
			local cones, corners, tapes = {}, {}, {}
			G.after(0.15, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				center = S.ground(e and G.pos(e) or spot)
				local f = G.flatDir(G.pos(u), center)
				if f.Magnitude < 0.1 then
					f = dir or S.dir(u)
				end
				local sd = Vector3.new(-f.Z, 0, f.X)
				S.warn(center, R, 1.9, c)
				S.say(u.model, "LAVORI IN CORSO!", c, 0.8)
				for i = 1, 4 do
					local a = (i % 2 == 1) and 1 or -1
					local b = (i <= 2) and 1 or -1
					corners[i] = S.ground(center + (f * a + sd * b) * (R * 0.72))
					local okM, m = pcall(S.model, item, { height = 1.8 })
					if okM and m then
						cones[i] = m
						S.fly(m, G.pos(u) + UP * 2, corners[i], 0.45 + i * 0.05, 6, nil, 1)
						S.remove(m, 3.2)
					end
				end
			end, "cono lancio")
			-- il nastro bianco e rosso fra i coni
			G.after(0.8, function()
				if not (center and S.alive(rec) and u.alive) then
					return
				end
				local order = { 1, 2, 4, 3 }
				for j = 1, 4 do
					local a = corners[order[j]]
					local b = corners[order[j % 4 + 1]]
					local mid = (a + b) / 2 + UP * 1.4
					tapes[j] = S.part({ size = Vector3.new(0.12, 0.35, (b - a).Magnitude), cf = CFrame.lookAt(mid, b + UP * 1.4), color = (j % 2 == 1) and RED or WHITE, life = 2 })
				end
				S.show("label", center + UP * 5, { tx = "LAVORI IN CORSO!", c = c })
				S.hit(u, center, R, 0, { slow = 1.5, bag = rec })
			end, "cono nastro")
			-- il nastro si spezza, i coni saltano in testa
			G.after(1.6, function()
				if not (center and S.alive(rec) and u.alive) then
					return
				end
				S.show("label", center + UP * 6, { tx = "TWANG!", c = WHITE })
				for j = 1, 4 do
					local t = tapes[j]
					if t and t.Parent then
						S.fly(t, t.Position, t.Position + (t.Position - center - UP * 1.4).Unit * 4 + UP * 2, 0.4, 2, nil, 1)
						S.fade(t, 0.4)
					end
				end
				for i = 1, 4 do
					if cones[i] and cones[i].Parent then
						S.fly(cones[i], corners[i], center + UP * (4 + i * 0.3), 0.45, 5, nil, 1)
					end
				end
			end, "cono twang")
			G.after(2.1, function()
				if not (center and S.alive(rec) and u.alive) then
					return
				end
				S.fx("pop", { c = c, pos = center + UP * 3, r = R })
				local _, list = S.hit(u, center, R, 10 * k, { knock = 15, stun = 0.4, fx = item.fx, bag = rec })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "confuse", 1.5)
					S.show("bubble", list[i].u, { tx = "NON VEDO!", c = c })
				end
				for i = 1, 4 do
					if cones[i] and cones[i].Parent then
						S.fly(cones[i], center + UP * (4 + i * 0.3), S.ground(corners[i] + (corners[i] - center) * 0.6), 0.5, 3, nil, 2)
						S.fade(cones[i], 0.8)
					end
				end
			end, "cono in testa")
		end,
	}
end
