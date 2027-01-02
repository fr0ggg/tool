-- FORCONE (stella I, melee): i due colpi di punta restano. Al primo colpo e poi ogni quattro sul nemico
-- spunta di colpo un pagliaio che lo nasconde: "PAGLIAIO!". Sopra compare un forcone gigante che ci fruga
-- dentro tre volte, "PUNF! PUNF! PUNF!", cercando l'ago... e al terzo lo trova: il pagliaio scoppia in
-- una nuvola di paglia, "L'AGO NEL PAGLIAIO!", l'ago luccica in cielo e il nemico vola via come fieno.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local HAY = Color3.fromRGB(230, 195, 90)
	local WOOD = Color3.fromRGB(130, 90, 50)
	local IRON = Color3.fromRGB(170, 175, 185)

	local function stack(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or IRON)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.5 then
			d = S.dir(u)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local mound = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = HAY, mat = "Grass", life = 2.6, cf = CFrame.new(P) })
		local top = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = HAY, mat = "Grass", life = 2.6, cf = CFrame.new(P) })
		S.anim(0.3, function(a)
			local s = S.ease.back(a)
			if mound.Parent then
				mound.Size = Vector3.new(7, 5, 7) * math.max(0.1, s)
				mound.CFrame = CFrame.new(P + UP * 1.5 * s)
				top.Size = Vector3.new(4, 3.5, 4) * math.max(0.1, s)
				top.CFrame = CFrame.new(P + UP * 4 * s)
			end
		end)
		S.fx("uproot", { pos = P, r = 3 })
		S.say(P + UP * 7, "PAGLIAIO!", HAY, 0.8)
		S.warn(P, 3.5, 1.9, c)
		-- il forcone gigante (manico, traversa, tre punte)
		local fork = {
			{ S.part({ shape = "Cylinder", size = Vector3.new(7, 0.5, 0.5), color = WOOD, mat = "Wood", life = 2.6 }), CFrame.new(0, 6, 0) * CFrame.Angles(0, 0, math.pi / 2) },
			{ S.part({ size = Vector3.new(0.35, 0.35, 2.2), color = c, mat = "Metal", life = 2.6 }), CFrame.new(0, 2.4, 0) },
		}
		for i = -1, 1 do
			fork[#fork + 1] = { S.part({ size = Vector3.new(0.25, 2.4, 0.25), color = c, mat = "Metal", life = 2.6 }), CFrame.new(0, 1.2, i * 0.95) }
		end
		local function putFork(tip)
			local cf = CFrame.lookAt(tip, tip + side)
			for i = 1, #fork do
				local p = fork[i][1]
				if p.Parent then
					p.CFrame = cf * fork[i][2]
				end
			end
		end
		local offs = { side * 1.5, -side * 1.5, Vector3.new() }
		putFork(P + UP * 9)
		for n = 1, 3 do
			G.after(0.75 + (n - 1) * 0.4, function()
				if not u.alive then
					return
				end
				local Q = P + offs[n]
				S.anim(0.12, function(a)
					putFork(Q + UP * (7 - 6 * a))
				end, function()
					S.show("label", Q + UP * 5, { tx = "PUNF!", c = HAY, size = 0.8 })
					S.show("props", Q + UP * 2, { c = HAY, n = 5, mode = "cyl" })
					S.hit(u, Q, 3, 3 * k, { knock = 4, fx = item.fx, bag = w })
					S.anim(0.2, function(a)
						putFork(Q + UP * (1 + 6 * a))
					end)
				end)
			end, "forcone")
		end
		-- trovato l'ago: il pagliaio scoppia
		G.after(1.95, function()
			if not u.alive then
				return
			end
			S.show("label", P + UP * 7, { tx = "L'AGO NEL PAGLIAIO!", c = HAY, size = 1.2 })
			S.show("props", P + UP * 2, { c = HAY, n = 16, mode = "cyl" })
			S.show("smoke", P, { c = HAY, n = 6, r = 4 })
			S.hit(u, P, 4.5, 7 * k, { knock = 35, up = 25, fx = item.fx, bag = w })
			local needle = S.part({ size = Vector3.new(0.15, 1.6, 0.15), color = IRON, neon = true, life = 1.2, cf = CFrame.new(P + UP * 3) })
			S.fly(needle, P + UP * 3, P + UP * 12, 0.5, 0, function()
				S.show("sparkle", P + UP * 12, { c = Color3.new(1, 1, 1), n = 8 })
				S.fade(needle, 0.4)
			end)
			S.remove(mound)
			S.remove(top)
			for i = 1, #fork do
				S.fade(fork[i][1], 0.4)
			end
		end, "forcone")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.hayBusy or 0) then
				return
			end
			w.hayBusy = G.now() + 2.4
			stack(ps, item, w)
		end,
	}
end
