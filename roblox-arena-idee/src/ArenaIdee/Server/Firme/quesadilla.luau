-- QUESADILLA (stella S, throw): la quesadilla che rimbalza e lascia formaggio filante resta. In piu' accanto
-- al nemico atterra un triangolino piegato in otto. "APRI...": si spiega una volta, poi un'altra, poi
-- un'altra ancora, e ogni falda che si apre sbatte per terra tirandosi dietro il formaggio (prima di ogni
-- "SPLAP!" il suo cerchio si accende), finche' non e' una tortilla gigante stesa con lui sopra. Alla fine il
-- formaggio filante si tende come un elastico e "STRING!": lo fa saltare in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TORT = Color3.fromRGB(240, 210, 140)
	local CHEESE = Color3.fromRGB(255, 215, 70)
	local N = 8
	local R = 4.6

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local c1 = item.colors[1] or TORT
				local c2 = item.colors[2] or CHEESE
				local c = G.fxColor(item.fx, c2)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local C = P - d * 2
				local a0 = math.atan2(-d.Z, -d.X)
				local L = 4
				local sec = {}
				for i = 1, N do
					sec[i] = { ang = a0, from = a0, to = a0, a = 1, p = S.part({ size = Vector3.new(R, 0.2, 3.7), color = (i % 2 == 0) and c2 or c1, life = L }) }
				end
				local st = { y = 6, on = false }
				S.loop(function()
					if not sec[1].p.Parent then
						return false
					end
					for i = 1, N do
						local s = sec[i]
						local ang = s.from + (s.to - s.from) * s.a
						local rad = Vector3.new(math.cos(ang), 0, math.sin(ang))
						local lift = math.sin(math.pi * s.a) * ((s.to ~= s.from) and 1.8 or 0)
						local ctr = C + rad * (R / 2) + UP * (0.15 + i * 0.03 + lift + st.y)
						s.p.CFrame = CFrame.fromMatrix(ctr, rad, UP) * CFrame.Angles(math.pi * s.a * ((s.to ~= s.from) and 1 or 0), 0, 0)
					end
					return true
				end, L)
				S.anim(0.35, function(a)
					st.y = 6 * (1 - a)
				end, function()
					S.say(C + UP * 6, "APRI...", c2, 0.7)
				end)
				local function unfold(list, delta, t0, dmg, hitPos)
					G.after(t0, function()
						for j = 1, #list do
							local s = sec[list[j]]
							s.from = s.from + (s.to - s.from) * s.a
							s.to = s.from + delta[j]
							s.a = 0
						end
						S.anim(0.3, function(a)
							for j = 1, #list do
								sec[list[j]].a = a
							end
						end, function()
							for j = 1, #list do
								local s = sec[list[j]]
								s.from = s.to
							end
							S.show("label", C + UP * 4, { tx = "SPLAP!", c = c1, size = 0.9 })
							if dmg and S.alive(rec) and u.alive then
								S.hit(u, hitPos, 3, dmg * k, { knock = 4, slow = 1.2, fx = item.fx, bag = rec })
							end
						end)
					end, "quesadilla falda")
				end
				local half = math.pi
				local Ph = C + d * 2.4
				S.warn(Ph, 3, 1.0, c)
				unfold({ 5, 6, 7, 8 }, { half, half, half, half }, 1.0, 5, Ph)
				unfold({ 3, 4, 7, 8 }, { half / 2, half / 2, half / 2, half / 2 }, 1.45, nil, nil)
				S.seq({ { 1.35, function()
					S.warn(C + d * 2, 3, 0.6, c)
				end } })
				unfold({ 2, 4, 6, 8 }, { half / 4, half / 4, half / 4, half / 4 }, 1.9, 3, C + d * 2)
				local strings = {}
				S.seq({
					{ 2.3, function()
						S.warn(C, R, 0.65, c)
						for i = 1, 3 do
							strings[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 0.25, 0.25), color = c2, neon = true, life = 1.6 })
						end
						S.anim(0.95, function(a)
							for i = 1, 3 do
								local s = strings[i]
								if s and s.Parent then
									local an = a0 + i * 2.1
									local base = C + Vector3.new(math.cos(an), 0, math.sin(an)) * R * 0.8 + UP * 0.3
									local top = C + UP * (1 + 9 * a * a)
									local v = top - base
									s.Size = Vector3.new(math.max(0.3, v.Magnitude), 0.25, 0.25)
									s.CFrame = CFrame.lookAt((base + top) / 2, top) * CFrame.Angles(0, math.pi / 2, 0)
								end
							end
						end)
					end },
					{ 2.95, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", C + UP * 7, { tx = "STRING!", c = c2, size = 1.3 })
						S.hit(u, C, R, 7 * k, { knock = 6, up = 22, fx = item.fx, bag = rec })
					end },
					{ 3.4, function()
						for i = 1, N do
							S.fade(sec[i].p, 0.4)
						end
						for i = 1, 3 do
							if strings[i] then
								S.fade(strings[i], 0.3)
							end
						end
					end },
				})
			end, "quesadilla")
		end,
	}
end
