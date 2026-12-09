-- SABBIA (stella F, colpo): soffi sul palmo della mano, "FFFU!", e una scia di granelli dorati vola
-- fino al nemico e gli gira attorno alla testa come un piccolo mulinello (cerchio color sabbia a terra).
-- Poi il mulinello gli scoppia negli occhi: "GRANELLI OVUNQUE!", lampo bianco, due toppe di sabbia sugli occhi
-- e una duna che gli cresce sotto i piedi e lo rallenta. Quando la duna frana, "FRANA!", lo sbilancia.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SAND = Color3.fromRGB(225, 195, 130)
	local GOLD = Color3.fromRGB(250, 215, 110)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local c = item.colors[1] or SAND
			local glow = G.fxColor(item.fx, GOLD)
			local R = 4.5 * math.clamp(item.size or 1, 0.8, 1.5)
			S.say(u.model, "FFFU!", c, 0.7)
			local palm = u.root.Position + u.root.CFrame.LookVector * 1.5 + UP * 1.5
			local grains = {}
			for i = 1, 8 do
				grains[i] = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = (i % 2 == 0) and c or glow, mat = "Sand", life = 2 })
				grains[i].CFrame = CFrame.new(palm)
			end
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 45)
				local at = S.ground(e and G.pos(e) or S.aim(u, rec.ps.aim, 40))
				local head = at + UP * 4
				S.warn(at, R, 1.1, glow)
				-- i granelli volano in fila e poi girano attorno alla testa, sempre piu' stretti
				for i = 1, 8 do
					S.fly(grains[i], palm, head + Vector3.new(math.cos(i), 0, math.sin(i)) * 2, 0.5 + i * 0.03, 2)
				end
				S.seq({ { 0.75, function()
					S.anim(0.35, function(a)
						for i = 1, 8 do
							local g = grains[i]
							if g.Parent then
								local ang = i / 8 * math.pi * 2 + a * 12
								local rr = 2 * (1 - a * 0.7)
								g.CFrame = CFrame.new(head + Vector3.new(math.cos(ang) * rr, math.sin(a * 10 + i) * 0.4, math.sin(ang) * rr))
							end
						end
					end)
				end } })
				-- scoppio negli occhi
				S.seq({ { 1.1, function()
					for i = 1, 8 do
						S.remove(grains[i])
					end
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.fx("poof", { c = c, pos = head, r = 3.5 })
					S.show("props", head, { mode = "ball", c = c, n = 10 })
					local _, list = S.hit(u, at, R, 10 * k, { knock = 6, stun = 0.8, slow = 2.2, fx = item.fx, bag = rec })
					for i = 1, math.min(#list, 3) do
						local o = list[i].u
						S.show("label", G.pos(o) + UP * 5, { tx = "GRANELLI OVUNQUE!", c = glow })
						S.show("flash", G.pos(o), { c = Color3.new(1, 1, 1), r = 4 })
						-- due toppe di sabbia sugli occhi che lo seguono
						local eyes = {}
						for s = 1, 2 do
							eyes[s] = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1, 1), color = c, mat = "Sand", life = 1.8 })
						end
						S.anim(1.6, function()
							if o.alive and o.root then
								local cf = o.root.CFrame
								for s = 1, 2 do
									eyes[s].CFrame = cf * CFrame.new(s == 1 and 0.4 or -0.4, 1.6, -0.75) * CFrame.Angles(0, math.pi / 2, 0)
								end
							end
						end)
					end
					-- la duna che cresce sotto i piedi
					local dune = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = c, mat = "Sand", life = 2.4 })
					S.anim(0.3, function(a)
						if dune.Parent then
							local w = R * 2 * S.ease.back(a)
							dune.Size = Vector3.new(w, 2.4 * a, w)
							dune.CFrame = CFrame.new(at + UP * 0.2)
						end
					end)
					S.warn(at, R, 1.4, c)
					G.after(1.5, function()
						if dune.Parent then
							S.fx("poof", { c = c, pos = at + UP, r = R })
							S.fade(dune, 0.4)
						end
						if S.alive(rec) and u.alive then
							S.show("label", at + UP * 3, { tx = "FRANA!", c = c, size = 0.9 })
							S.hit(u, at, R, 4 * k, { knock = 25, fx = item.fx, bag = rec })
						end
					end, "sabbia frana")
				end } })
			end, "sabbia")
		end,
	}
end
