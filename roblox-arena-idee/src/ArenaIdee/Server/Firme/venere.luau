-- VENERE (stella G, aura): le nuvole d'acido attorno a te restano. In piu' "EFFETTO SERRA!": attorno al
-- nemico piu' vicino scendono quattro vetrate e un tetto di vetro, come una serra. Accanto spunta un
-- termometro gigante che sale "100°... 300°... 460°!" mentre i vetri si appannano di giallo e dentro
-- scotta. Alla fine i vetri saltano in un'esplosione di vapore giallo che brucia chi e' rimasto dentro.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(200, 235, 255)
	local ACID = Color3.fromRGB(235, 210, 80)
	local HOT = Color3.fromRGB(230, 50, 30)
	local TEMPS = { "100°", "300°", "460°!" }

	local function greenhouse(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or ACID)
		local e = S.enemy(u, 40)
		local P = S.ground(e and G.pos(e) or S.front(u, 14, ps.aim))
		local d = G.flatDir(G.pos(u), P)
		local W, H = 9, 7
		local cf0 = S.face(P, d)
		local panes = {}
		local offs = {
			{ Vector3.new(W, H, 0.3), CFrame.new(0, H / 2, -W / 2) },
			{ Vector3.new(W, H, 0.3), CFrame.new(0, H / 2, W / 2) },
			{ Vector3.new(0.3, H, W), CFrame.new(-W / 2, H / 2, 0) },
			{ Vector3.new(0.3, H, W), CFrame.new(W / 2, H / 2, 0) },
			{ Vector3.new(W + 0.6, 0.3, W + 0.6), CFrame.new(0, H, 0) },
		}
		for i = 1, #offs do
			local goal = cf0 * offs[i][2]
			local p = S.part({ size = offs[i][1], cf = goal + UP * 25, color = GLASS, mat = "Glass", transp = 0.7, life = 3.6 })
			panes[i] = p
			S.fly(p, p.Position, goal.Position, 0.3 + i * 0.04, 0)
		end
		-- il termometro accanto alla serra
		local base = P - d * (W / 2 + 2) + Vector3.new(-d.Z, 0, d.X) * (W / 2 + 1)
		local tube = S.part({ shape = "Cylinder", size = Vector3.new(8, 1.2, 1.2), cf = CFrame.new(base + UP * 5) * CFrame.Angles(0, 0, math.pi / 2), color = Color3.new(1, 1, 1), mat = "Glass", transp = 0.5, life = 3.6 })
		local bulb = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), cf = CFrame.new(base + UP * 1), color = HOT, neon = true, life = 3.6 })
		local merc = S.part({ size = Vector3.new(0.6, 0.2, 0.6), cf = CFrame.new(base + UP * 1.5), color = HOT, neon = true, life = 3.6 })
		local all = { tube, bulb, merc }
		S.show("label", P + UP * (H + 3), { tx = "EFFETTO SERRA!", c = c, size = 1.3 })
		S.warn(P, W / 2 + 0.5, 2.5, c)
		S.anim(2.4, function(a)
			if merc.Parent then
				local h = 0.2 + 7 * a
				merc.Size = Vector3.new(0.6, h, 0.6)
				merc.CFrame = CFrame.new(base + UP * (1.5 + h / 2))
			end
			for i = 1, #panes do
				local p = panes[i]
				if p.Parent then
					p.Color = GLASS:Lerp(c, a)
					p.Transparency = 0.7 - 0.35 * a
				end
			end
		end)
		local function tick(i)
			if not (u.alive and tube.Parent) then
				return
			end
			S.say(tube, TEMPS[i], HOT, 0.7)
			if i < 3 then
				S.show("smoke", P + UP * 2, { c = c, n = 4, r = 3 })
				S.hit(u, P, W / 2, 3 * k, { knock = 0, fx = item.fx, bag = bag })
			end
		end
		S.seq({
			{ 0.8, function() tick(1) end },
			{ 1.5, function() tick(2) end },
			{ 2.2, function() tick(3) end },
			{ 2.55, function()
				if not u.alive then
					return
				end
				S.fx("boom", { c = c, pos = P + UP * 3, r = W / 2 + 2 })
				S.show("props", P + UP * 4, { mode = "wedge", c = GLASS, c2 = c, n = 12, size = 0.7 })
				S.show("label", P + UP * (H + 2), { tx = "PFFSSS!", c = HOT, size = 1.4 })
				S.hit(u, P, W / 2 + 0.5, 10 * k, { knock = 50, up = 15, burn = 2, fx = item.fx, bag = bag })
				for i = 1, #panes do
					local p = panes[i]
					if p.Parent then
						local out = (p.Position - P)
						out = Vector3.new(out.X, 0, out.Z)
						local goal = out.Magnitude > 0.1 and (P + out.Unit * (W + 4)) or (P + UP * 14)
						S.fly(p, p.Position, goal, 0.4, 4, function()
							S.remove(p)
						end)
					end
				end
				for i = 1, #all do
					S.fade(all[i], 0.4)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			greenhouse(ps, item)
		end,
	}
end
