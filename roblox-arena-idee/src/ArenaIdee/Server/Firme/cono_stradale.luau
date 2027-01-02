-- CONO STRADALE (stella G, lancio): lanci quattro coni arancioni che atterrano in quadrato attorno al
-- nemico: "LAVORI IN CORSO!". Tra un cono e l'altro si tende il nastro bianco e rosso: il recinto e'
-- l'avviso, e chi ci resta dentro rallenta. Poi il nastro schiocca via, i coni si alzano, si girano con la
-- bocca larga verso il centro come quattro MEGAFONI e gridano insieme "CIRCOLARE!": anelli a strisce
-- bianche e rosse si incontrano in mezzo e chi c'e' resta confuso, senza sapere piu' dove andare.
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
				S.warn(center, R, 1.6, c)
				S.hit(u, center, R, 0, { slow = 1.5, bag = rec })
			end, "cono nastro")
			-- il nastro schiocca via e i coni diventano megafoni
			G.after(1.5, function()
				if not (center and S.alive(rec) and u.alive) then
					return
				end
				S.show("label", center + UP * 6, { tx = "TWANG!", c = WHITE, size = 0.8 })
				for j = 1, 4 do
					local t = tapes[j]
					if t and t.Parent then
						S.fly(t, t.Position, t.Position + UP * 3, 0.3, 1)
						S.fade(t, 0.3)
					end
				end
				for i = 1, 4 do
					local m, p = cones[i], corners[i]
					if m and m.Parent then
						S.anim(0.35, function(a)
							if m.Parent then
								S.place(m, CFrame.lookAt(p + UP * (2.2 * a), center + UP * (2.2 * a)) * CFrame.Angles(a * math.pi / 2, 0, 0))
							end
						end)
					end
				end
				S.say(center + UP * 7, "SI PREGA DI...", c, 0.7)
			end, "cono megafoni")
			-- CIRCOLARE!: quattro anelli a strisce che si incontrano in mezzo
			G.after(2.1, function()
				if not (center and S.alive(rec) and u.alive) then
					return
				end
				S.show("label", center + UP * 7, { tx = "CIRCOLARE!", c = c, size = 1.3 })
				for i = 1, 4 do
					local from = corners[i] + UP * 2.2
					local to = center + UP * 2.2
					for j = 1, 2 do
						local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 1.5, 1.5), color = (j == 1) and WHITE or RED, neon = true, transp = 0.2, life = 1 })
						S.anim(0.3, function(a)
							if ring.Parent then
								local q = from:Lerp(to, math.min(1, a * 1.1 - (j - 1) * 0.1))
								local d = 1.5 + a * 2.5
								ring.Size = Vector3.new(0.25, d, d)
								ring.CFrame = CFrame.lookAt(q, to) * CFrame.Angles(0, math.pi / 2, 0)
							end
						end, function()
							S.fade(ring, 0.15)
						end)
					end
				end
			end, "cono circolare")
			G.after(2.4, function()
				if not (center and S.alive(rec) and u.alive) then
					return
				end
				S.show("ring", center + UP * 1, { c = c, r = R, dur = 0.4 })
				local _, list = S.hit(u, center, R, 10 * k, { knock = 12, stun = 0.4, fx = item.fx, bag = rec })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "confuse", 1.5)
					S.show("bubble", list[i].u, { tx = "DI QUA O DI LA'?", c = c })
				end
				for i = 1, 4 do
					if cones[i] and cones[i].Parent then
						S.fade(cones[i], 0.6)
					end
				end
			end, "cono confusione")
		end,
	}
end
