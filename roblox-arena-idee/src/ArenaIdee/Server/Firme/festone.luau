-- FESTONE (stella I, trap): i due festoni tesi che impigliano restano. In piu' ai due lati del nemico
-- spuntano due scalette e sopra due piccoli ADDOBBATORI che devono appendere il festone di bandierine.
-- Ma non sono d'accordo: "PIU' A DESTRA!", "PIU' A SINISTRA!", e a ogni correzione il festone ciondolante
-- passa di qua e di la' attraverso il nemico (il cerchio avvisa) e lo impiastriccia. Alla fine: "PERFETTO!",
-- e per festeggiare gli sparano addosso due cannoncini di coriandoli: "EVVIVA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(150, 100, 60)
	local ROPE = Color3.fromRGB(245, 240, 225)
	local SKIN = Color3.fromRGB(255, 225, 190)
	local NP = 9
	local H = 5

	local function legBar(p, a, b)
		p.Size = Vector3.new(0.25, 0.25, (b - a).Magnitude)
		p.CFrame = CFrame.lookAt((a + b) / 2, b)
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4
			rec.expires = G.now() + 4
			if not (u and u.alive and u.root) then
				return
			end
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cols = { item.colors[1] or Color3.fromRGB(230, 50, 50), item.colors[2] or Color3.fromRGB(255, 210, 40), item.colors[3] or Color3.fromRGB(70, 170, 255) }
			local c = G.fxColor(item.fx, cols[2])
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 15))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local A, B = P + side * 6, P - side * 6
				local L = 3.6
				-- scalette a libretto e addobbatori in cima
				local helpers = {}
				for i, base in ipairs({ A, B }) do
					local top = base + UP * 3.4
					for j = -1, 1, 2 do
						local leg = S.part({ size = Vector3.new(0.25, 0.25, 1), color = WOOD, mat = "Wood", life = L })
						legBar(leg, base + d * j * 1.1, top)
					end
					local body = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = cols[i == 1 and 1 or 3], life = L, cf = CFrame.new(top + UP * 0.8) })
					local head = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = SKIN, life = L, cf = CFrame.new(top + UP * 1.8) })
					local pop = S.part({ shape = "Cylinder", size = Vector3.new(1, 0.5, 0.5), color = cols[2], life = L })
					pop.CFrame = CFrame.lookAt(top + UP * 0.8 - side * (i == 1 and 0.8 or -0.8), P + UP * 2) * CFrame.Angles(0, math.pi / 2, 0)
					pop.Transparency = 1
					helpers[i] = { top = top, body = body, head = head, pop = pop }
					S.fx("poof", { c = cols[i], pos = top, r = 1.5 })
				end
				local segs, flags = {}, {}
				for i = 1, NP - 1 do
					segs[i] = S.part({ size = Vector3.new(0.15, 0.15, 1), color = ROPE, mat = "Fabric", life = L })
					flags[i] = S.part({ shape = "Wedge", size = Vector3.new(0.1, 1, 0.9), color = cols[(i - 1) % 3 + 1], mat = "Fabric", life = L })
				end
				-- st.off = di quanto il centro del festone pende verso (o via da) te
				local st = { off = 4, on = true }
				local hA, hB = helpers[1].top + UP * 0.9, helpers[2].top + UP * 0.9
				S.loop(function(dt, t)
					if not (segs[1].Parent and st.on) then
						return false
					end
					local pts = {}
					for i = 1, NP do
						local s = (i - 1) / (NP - 1)
						local bow = math.sin(math.pi * s)
						pts[i] = hA:Lerp(hB, s) - UP * (2.6 * bow) + d * (st.off * bow)
					end
					for i = 1, NP - 1 do
						local a, b = pts[i], pts[i + 1]
						local m = (a + b) / 2
						segs[i].Size = Vector3.new(0.15, 0.15, math.max(0.1, (b - a).Magnitude))
						segs[i].CFrame = CFrame.lookAt(m, b)
						flags[i].CFrame = CFrame.lookAt(m - UP * 0.5, m - UP * 0.5 + (b - a), d)
					end
					return S.alive(rec)
				end, L)
				local function swing(to, who, word)
					S.say(helpers[who].head, word, cols[who == 1 and 1 or 3], 0.6)
					S.warn(P, 3, 0.6, c)
					G.after(0.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local from = st.off
						S.anim(0.3, function(a)
							st.off = from + (to - from) * S.ease.inOut(a)
						end)
						G.after(0.15, function()
							if S.alive(rec) and u.alive then
								S.show("ring", P + UP * 2.4, { c = c, r = 3, dur = 0.25 })
								S.hit(u, P, 3, 3 * k, { knock = 6, slow = 0.8, fx = item.fx, bag = rec })
							end
						end, "festone passata")
					end, "festone swing")
				end
				S.seq({
					{ 0.3, function()
						swing(-4, 1, "PIU' A DESTRA!")
					end },
					{ 1.2, function()
						swing(4, 2, "PIU' A SINISTRA!")
					end },
					{ 2.05, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.3, function(a)
							st.off = 4 * (1 - a)
						end)
						S.show("label", P + UP * 7, { tx = "PERFETTO!", c = cols[2], size = 1.1 })
						S.warn(P, 3.6, 0.7, c)
						for i = 1, 2 do
							helpers[i].pop.Transparency = 0
						end
					end },
					{ 2.75, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						for i = 1, 2 do
							local from = helpers[i].pop.Position
							S.fx("line", { c = cols[i == 1 and 1 or 3], from = from, to = P + UP * 2, w = 0.3 })
						end
						S.show("confetti", P + UP * 3, { c = cols[1], c2 = cols[3], n = 18 })
						S.show("label", P + UP * 6, { tx = "EVVIVA!", c = cols[1], size = 1.4 })
						S.hit(u, P, 3.6, 7 * k, { knock = 12, up = 10, fx = item.fx, bag = rec })
					end },
					{ 3.1, function()
						st.on = false
						for i = 1, NP - 1 do
							local f = flags[i]
							local p0 = f.Position
							S.fly(f, p0, p0 + UP * (4 + i % 3) + d * ((i % 2 == 0) and 3 or -3), 0.4, 2, function()
								S.fade(f, 0.15)
							end, 2)
							S.fade(segs[i], 0.3)
						end
						for i = 1, 2 do
							S.fade(helpers[i].body, 0.3)
							S.fade(helpers[i].head, 0.3)
							S.fade(helpers[i].pop, 0.3)
						end
					end },
				})
			end, "festone")
		end,
	}
end
