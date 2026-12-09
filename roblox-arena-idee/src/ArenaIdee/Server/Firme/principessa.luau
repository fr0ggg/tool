-- PRINCIPESSA (stella C, potere): la bolla rosa normale resta. In piu' fa una giravolta ("GIRAVOLTA!")
-- e la gonna si allarga in tre balze che girano come una campana-scudo: chi si avvicina viene
-- respinto da un soffio di petali. Poi la gonna si richiude, la principessa si toglie la tiara e per
-- terra si disegna un grande cuore di lucine che passa sul nemico: "AL VOLO!", la tiara parte e vola
-- lungo tutto il cuore (colpisce e incanta chi incontra) e torna in testa con uno scintillio.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 140, 200)

	-- punto del cuore: s va da 0 a 1 (parte dalla punta, passa dall'incavo a meta', torna alla punta)
	local function heart(s, base, f, side, sc)
		local t = math.pi - s * 2 * math.pi
		local x = 16 * math.sin(t) ^ 3
		local y = 13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t)
		return base + side * (x * sc) + f * ((y + 17) * sc)
	end

	local function twirl(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or PINK)
		local gold = item.colors[2] or Color3.fromRGB(255, 210, 80)

		-- 1) la gonna a balze che gira (3 anelli)
		S.say(u.model, "GIRAVOLTA!", c, 1)
		local rings = {}
		for i = 1, 3 do
			rings[i] = S.part({ size = Vector3.new(0.6, 1, 1), shape = "Cylinder", color = i == 2 and gold or c, mat = "Fabric", transp = 0.25, life = 3 })
		end
		local pushed = {}
		S.anim(2.2, function(a, dt)
			if not (u.alive and u.root) then
				return
			end
			local open = math.sin(math.min(1, a * 1.25) * math.pi)
			local p = G.pos(u)
			for i = 1, 3 do
				local r = (1.5 + i * 1.4) * (0.4 + open)
				local rp = rings[i]
				if rp.Parent then
					rp.Size = Vector3.new(0.6, r * 2, r * 2)
					rp.CFrame = CFrame.new(p + UP * (1.6 - i * 0.9)) * CFrame.Angles(0, a * 30 * (i % 2 == 0 and -1 or 1), math.pi / 2)
				end
			end
			-- soffio di petali: respinge chi entra nella campana (niente danni)
			if open > 0.6 then
				local list = G.targets(u.team, p, 7)
				for i = 1, #list do
					local o = list[i].u
					if not pushed[o] then
						pushed[o] = true
						G.knock(o, G.flatDir(p, G.pos(o)) * 50 + UP * 15)
						S.show("sparkle", G.pos(o), { c = c })
					end
				end
			end
		end, function()
			for i = 1, 3 do
				S.remove(rings[i])
			end
		end)

		-- 2) il cuore per terra, poi la tiara boomerang
		S.seq({
			{ 2.2, function()
				if not (u.alive and u.root) then
					return
				end
				local t = S.enemy(u, 40)
				local base = S.ground(G.pos(u))
				local f = t and G.flatDir(base, G.pos(t)) or S.dir(u, ps.aim)
				if f.Magnitude < 0.1 then
					f = S.dir(u)
				end
				local side = Vector3.new(-f.Z, 0, f.X)
				local dist = t and math.clamp((G.pos(t) - base).Magnitude, 8, 30) or 16
				local sc = dist / 22
				for i = 1, 14 do
					local d = S.part({ size = Vector3.new(0.7, 0.15, 0.7), cf = CFrame.new(S.ground(heart(i / 15, base, f, side, sc)) + UP * 0.1), color = c, neon = true, life = 2 })
					S.fade(d, 1.9)
				end
				S.warn(S.ground(heart(0.5, base, f, side, sc)), 3, 0.8, c)
				S.say(u.model, "AL VOLO!", gold, 1)
				local tiara = S.prop("crown", "tiara", { gold, c }, 1.4)
				local seen = {}
				local last = nil
				S.seq({ { 0.8, function()
					S.anim(1.6, function(a)
						if not (tiara.Parent and u.alive and u.root) then
							return
						end
						-- la punta del cuore segue la principessa, cosi' torna da lei
						local p = heart(a, S.ground(G.pos(u)), f, side, sc) + UP * 2.5
						S.place(tiara, CFrame.new(p) * CFrame.Angles(0, a * 40, 0.3))
						if last then
							local hits = S.sweep(u, last, p, 2.2, 12 * k, { knock = 20, fx = item.fx, bag = bag }, seen)
							for i = 1, #hits do
								S.status(hits[i], "charm", 1.5, 1, u)
								S.show("label", G.pos(hits[i]) + UP * 4, { tx = "<3", c = c })
							end
						end
						last = p
					end, function()
						if tiara.Parent then
							S.fx("pop", { pos = S.cf(tiara).Position, r = 2, c = gold })
							S.remove(tiara)
						end
						if u.alive and u.model then
							S.show("sparkle", u, { c = gold })
							S.say(u.model, "PRESA!", gold, 0.8)
						end
					end)
				end } })
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			twirl(ps, item)
		end,
	}
end
