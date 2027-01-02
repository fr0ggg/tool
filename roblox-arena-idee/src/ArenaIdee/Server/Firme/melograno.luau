-- MELOGRANO (stella F, bomba): lanci il melograno ad arco sul nemico. Atterra con un "TOC", la sua
-- coroncina si apre come un fiore e i chicchi rossi schizzano fuori a fontana, ricadendo in cerchio
-- attorno al bersaglio (ogni chicco ha il suo cerchietto: l'avviso). Poi il frutto scoppia ("CRAC!") e i
-- chicchi rotolano tutti insieme verso il centro come una corona che si stringe: chi resta dentro li
-- prende tutti, "PIC PIC PIC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(200, 20, 50)
	local SEED = Color3.fromRGB(255, 60, 90)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 6
			rec.expires = G.now() + 6
			if not (u and u.alive) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, SEED)
			local n = math.clamp((item.p and item.p.cluster) or 6, 4, 9)
			local R = 5.5 * math.clamp(item.size or 1, 0.8, 1.5)
			S.seq({ { 0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local at = e and S.ground(G.pos(e)) or S.front(u, 14, rec.ps.aim)
				local from = G.pos(u) + UP * 2
				S.warn(at, 3.5, 0.7, c)
				local fruit = S.model(item, { height = 1.8 * math.clamp(item.size or 1, 0.7, 2) })
				S.remove(fruit, 3.5)
				S.fly(fruit, from, at + UP * 0.9, 0.7, 6, function()
					if not (S.alive(rec) and u.alive and fruit.Parent) then
						return
					end
					S.show("label", at + UP * 3.5, { tx = "TOC", c = RED, size = 0.6 })
					S.fx("thud", { pos = at, r = 2 })
					S.warn(at, R, 1.1, c)
					-- la coroncina si apre a petali
					local top = S.cf(fruit).Position + UP * 1
					local petals = {}
					for i = 1, 5 do
						petals[i] = S.part({ shape = "Wedge", size = Vector3.new(0.3, 0.7, 0.4), color = item.colors[2] or RED, life = 2.5 })
					end
					S.anim(0.3, function(a)
						for i = 1, 5 do
							if petals[i].Parent then
								petals[i].CFrame = CFrame.new(top) * CFrame.Angles(0, i * 1.256, 0) * CFrame.new(0, 0, -0.3) * CFrame.Angles(-a * 1.2, 0, 0)
							end
						end
					end)
					-- i chicchi a fontana, in cerchio attorno
					local seeds = {}
					for i = 1, n do
						local a = i * math.pi * 2 / n
						local p = S.ground(at + Vector3.new(math.cos(a), 0, math.sin(a)) * R) + UP * 0.35
						local s = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = c, mat = "Glass", life = 2.6 })
						seeds[i] = { part = s, pos = p }
						S.fly(s, top, p, 0.35 + i * 0.03, 4)
						G.after(0.4, function()
							S.warn(p - UP * 0.35, 1.6, 0.7, c)
						end, "melograno chicco")
					end
					S.seq({
						{ 0.9, function()
							S.remove(fruit)
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", at + UP * 4, { tx = "CRAC!", c = RED })
							S.show("props", at + UP, { c = RED, n = 6, mode = "wedge" })
							S.hit(u, at, 3.5, 6 * k, { knock = 10, fx = item.fx, bag = rec })
						end },
						{ 1.1, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", at + UP * 5, { tx = "PIC PIC PIC!", c = c, size = 0.8 })
							for i = 1, n do
								local sd = seeds[i]
								local seen, last = {}, sd.pos
								S.anim(0.45, function(a)
									if not sd.part.Parent then
										return
									end
									local p = sd.pos:Lerp(at + UP * 0.35, S.ease.inOut(a))
									sd.part.CFrame = CFrame.new(p) * CFrame.Angles(a * 8, 0, 0)
									if u.alive then
										S.sweep(u, last, p, 1.4, 2.5 * k, { knock = 4, fx = item.fx, bag = rec }, seen)
									end
									last = p
								end, function()
									S.remove(sd.part)
								end)
							end
							G.after(0.45, function()
								S.fx("pop", { pos = at + UP, r = 3, c = c })
							end, "melograno fine")
						end },
					})
				end, 2)
			end } })
		end,
	}
end
