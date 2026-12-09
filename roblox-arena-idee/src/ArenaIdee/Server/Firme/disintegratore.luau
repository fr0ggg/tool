-- DISINTEGRATORE (stella I, beam): il raggio sottile resta. Al primo colpo e poi ogni tre attorno al nemico
-- si disegna una gabbia di fili verdi, come un modellino al computer, e una lastra di luce lo scansiona su e
-- giu' ("SCANSIONE..."). Poi "ZAP!": la gabbia si accartoccia, il nemico si sbriciola per un attimo in
-- cubetti verdi e resta rallentato, mentre sei cubetti tornano nel fucile: "RICICLATO!" (un po' di vita).
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(90, 255, 120)

	local function scan(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 55)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or GREEN)
		local P = S.ground(G.pos(e))
		local C = P + UP * 3
		local hx, hy = 2.2, 3.2
		-- dodici spigoli della gabbia: centro e misura
		local E = {}
		for _, sx in ipairs({ -1, 1 }) do
			for _, sz in ipairs({ -1, 1 }) do
				E[#E + 1] = { Vector3.new(sx * hx, 0, sz * hx), Vector3.new(0.15, hy * 2, 0.15) }
				E[#E + 1] = { Vector3.new(sx * hx, sz * hy, 0), Vector3.new(0.15, 0.15, hx * 2) }
				E[#E + 1] = { Vector3.new(0, sx * hy, sz * hx), Vector3.new(hx * 2, 0.15, 0.15) }
			end
		end
		local edges = {}
		for i = 1, #E do
			edges[i] = S.part({ size = E[i][2] * 0.05, cf = CFrame.new(C + E[i][1]), color = c, neon = true, life = 1.6 })
		end
		local function shape(grow, shrink)
			for i = 1, #E do
				local p = edges[i]
				if p.Parent then
					p.Size = E[i][2] * math.max(0.05, grow * (1 - shrink))
					p.CFrame = CFrame.new(C + E[i][1] * (1 - shrink))
				end
			end
		end
		S.anim(0.3, function(a)
			shape(a, 0)
		end)
		local plane = S.part({ size = Vector3.new(hx * 2, 0.1, hx * 2), color = c, neon = true, transp = 0.6, life = 1.1, cf = CFrame.new(P) })
		S.anim(0.85, function(a)
			if plane.Parent then
				plane.CFrame = CFrame.new(P + UP * (hy * 2 * math.abs(math.sin(a * math.pi * 2))))
			end
		end, function()
			S.remove(plane)
		end)
		S.show("meter", C + UP * 4.5, { tx = "SCANSIONE", c = c, dur = 0.85 })
		S.warn(P, 3, 0.9, c)
		G.after(0.9, function()
			if not u.alive then
				return
			end
			S.anim(0.12, function(a)
				shape(1, a)
			end, function()
				for i = 1, #edges do
					S.remove(edges[i])
				end
			end)
			S.show("label", C + UP * 3, { tx = "ZAP!", c = c, size = 1.2 })
			S.show("props", C, { c = c, n = 14, mode = "cube" })
			local n, list = S.hit(u, P, 3.2, 9 * k, { knock = 6, slow = 1.5, fx = item.fx, bag = w })
			for j = 1, #list do
				S.show("glitch", list[j].u, { c = c, dur = 0.8 })
			end
			if n > 0 then
				-- i cubetti tornano nel fucile
				for i = 1, 6 do
					local from = C + Vector3.new(math.random() * 3 - 1.5, math.random() * 3 - 1.5, math.random() * 3 - 1.5)
					local q = S.part({ size = Vector3.new(0.5, 0.5, 0.5), color = c, neon = true, life = 1.4, cf = CFrame.new(from) })
					G.after(0.25 + i * 0.07, function()
						if u.alive and u.root then
							S.fly(q, from, u.root.Position + UP, 0.45, 3, function()
								S.remove(q)
							end, 2)
						end
					end, "disintegratore")
				end
				G.after(1.2, function()
					if u.alive then
						G.heal(u, 4, u)
						S.say(u.model, "RICICLATO!", c, 0.7)
					end
				end, "disintegratore")
			end
		end, "disintegratore")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			scan(ps, item, w)
		end,
	}
end
