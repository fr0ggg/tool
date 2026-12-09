-- SCIVOLO (stella F, movimento): fai la tua scivolata normale lontano dai guai, ma dove arrivi spunta da
-- terra uno scivolo del parco giochi girato verso il nemico. Una corsia colorata si disegna a terra
-- ("TUTTI GIU'!") e dalla cima dello scivolo rotola giu' una valanga di palline colorate da piscina di
-- palline: rimbalzano lungo la corsia, travolgono chi ci sta e lo rallentano. Alla fine fanno "POP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BALLS = { Color3.fromRGB(255, 60, 60), Color3.fromRGB(60, 140, 255), Color3.fromRGB(255, 220, 40), Color3.fromRGB(70, 210, 90), Color3.fromRGB(240, 120, 230) }

	local function slide(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or Color3.fromRGB(255, 210, 40)
		local c2 = item.colors[2] or Color3.fromRGB(90, 190, 255)
		local base = S.ground(G.pos(u))
		local e = S.enemy(u, 60)
		local dir = e and G.flatDir(base, G.pos(e)) or S.dir(u, ps.aim)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local H, L = 7, 10
		local top = base + UP * H
		local bottom = base + dir * L + UP * 0.6
		-- lo scivolo: scaletta (due montanti), piattaforma e scivolo inclinato
		local pieces = {
			{ Vector3.new(0.4, H, 0.4), CFrame.new(base + side * 1.2 - dir * 1 + UP * H / 2), c2 },
			{ Vector3.new(0.4, H, 0.4), CFrame.new(base - side * 1.2 - dir * 1 + UP * H / 2), c2 },
			{ Vector3.new(3, 0.4, 2.2), S.face(top, dir), c2 },
			{ Vector3.new(2.6, 0.35, (bottom - top).Magnitude), CFrame.lookAt((top + bottom) / 2, bottom), c1 },
		}
		local parts = {}
		for i = 1, #pieces do
			local pc = pieces[i]
			local p = S.part({ size = pc[1], cf = pc[2] - UP * (H + 2), color = pc[3], life = 4.2 })
			parts[i] = { p = p, cf = pc[2] }
		end
		S.anim(0.45, function(a)
			for i = 1, #parts do
				parts[i].p.CFrame = parts[i].cf - UP * (H + 2) * (1 - S.ease.back(a))
			end
		end)
		S.fx("uproot", { pos = base, r = 4 })
		S.say(top + UP * 1.5, "TUTTI GIU'!", c1, 1)
		-- la corsia (avviso) e' fissa da adesso
		local laneEnd = S.ground(bottom + dir * 24)
		S.seq({ { 0.3, function()
			S.fx("line", { from = bottom - UP * 0.4, to = laneEnd + UP * 0.2, c = c1, w = 3 })
			S.warn(laneEnd, 3, 0.8, c1)
		end } })
		-- le palline: giu' dallo scivolo, poi rimbalzi lungo la corsia
		for i = 1, 7 do
			S.seq({ { 1.0 + i * 0.1, function()
				if not u.alive then
					return
				end
				local col = BALLS[(i % #BALLS) + 1]
				local off = side * ((i % 3) - 1) * 0.9
				local b = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = col, life = 1.6 })
				local seen, prev = {}, top + off + UP
				S.anim(1.1, function(a)
					if not b.Parent then
						return
					end
					local p
					if a < 0.3 then
						p = (top + off + UP):Lerp(bottom + off + UP * 0.4, a / 0.3)
					else
						local s = (a - 0.3) / 0.7
						p = (bottom + off):Lerp(laneEnd + off, s) + UP * (0.7 + math.abs(math.sin(s * math.pi * 3)) * 2.2 * (1 - s * 0.6))
					end
					b.CFrame = CFrame.new(p)
					if a >= 0.3 then
						S.sweep(u, prev, p, 1.5, 3 * k, { knock = 22, slow = 1.2, fx = item.fx, bag = bag }, seen)
					end
					prev = p
				end, function()
					S.fx("pop", { pos = b.Position, r = 1.4, c = col })
					S.remove(b)
				end)
			end } })
		end
		S.seq({
			{ 2.3, function()
				S.show("label", laneEnd + UP * 4, { tx = "POP!", c = c2 })
				S.show("confetti", laneEnd + UP * 2, { c = c1, c2 = c2, n = 14 })
			end },
			{ 3.6, function()
				for i = 1, #parts do
					S.fade(parts[i].p, 0.5)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item)
			G.after(0.45, function()
				slide(ps, item)
			end, "firma scivolo")
		end,
	}
end
