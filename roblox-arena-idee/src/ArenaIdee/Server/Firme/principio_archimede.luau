-- PRINCIPIO DI ARCHIMEDE (stella O, buff): la spinta verso l'alto che fa saltare lontanissimo te e gli amici
-- resta. In piu' attorno al nemico cala un bicchiere gigante: "QUANTO PESI?". L'acqua sale, sale, con una
-- paperella di gomma che galleggia sopra e tante bollicine; il nemico ci sta dentro fino al collo e
-- l'acqua spostata trabocca, "SPLASH!" (il cerchio e' l'avviso). Poi la spinta dell'acqua lo sputa in alto
-- come un tappo di sughero: "SPINTA!", e la paperella fa "QUA!" mentre il bicchiere si rovescia.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(70, 160, 255)
	local GLASS = Color3.fromRGB(215, 240, 255)
	local DUCK = Color3.fromRGB(255, 220, 40)

	local function glass(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or WATER
		local cG = item.colors[2] or GLASS
		local c = G.fxColor(item.fx, cW)
		local P = S.ground(G.pos(e))
		local R, H = 4, 8
		local L = 3
		local wall = S.part({ shape = "Cylinder", size = Vector3.new(H, R * 2 + 0.4, R * 2 + 0.4), color = cG, mat = "Glass", transp = 0.75, life = L })
		local water = S.part({ shape = "Cylinder", size = Vector3.new(0.1, R * 2, R * 2), color = cW, transp = 0.45, life = L })
		local body = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.2, 1.4), color = DUCK, life = L })
		local head = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = DUCK, life = L })
		local beak = S.part({ size = Vector3.new(0.5, 0.2, 0.4), color = Color3.fromRGB(255, 140, 30), life = L })
		local st = { gy = 12, lvl = 0, tip = 0 }
		S.loop(function(dt, t)
			if not wall.Parent then
				return false
			end
			local base = CFrame.new(P) * CFrame.Angles(st.tip, 0, 0)
			wall.CFrame = base * CFrame.new(0, st.gy + H / 2, 0) * CFrame.Angles(0, 0, math.pi / 2)
			local wl = math.max(0.1, st.lvl)
			water.Size = Vector3.new(wl, R * 2, R * 2)
			water.CFrame = base * CFrame.new(0, wl / 2, 0) * CFrame.Angles(0, 0, math.pi / 2)
			local dp = (base * CFrame.new(1.6, wl + 0.4 + math.sin(t * 5) * 0.15, 0)).Position
			local dc = CFrame.new(dp) * CFrame.Angles(0, t * 0.8, math.sin(t * 4) * 0.15)
			body.CFrame = dc
			head.CFrame = dc * CFrame.new(0.5, 0.7, 0)
			beak.CFrame = dc * CFrame.new(1, 0.6, 0)
			return u.alive
		end, L)
		S.say(P + UP * 13, "QUANTO PESI?", cW, 0.7)
		S.anim(0.3, function(a)
			st.gy = 12 * (1 - a * a)
		end, function()
			S.fx("thud", { pos = P, r = R })
		end)
		S.warn(P, R, 1.5, c)
		G.after(0.35, function()
			S.anim(1, function(a)
				st.lvl = a * (H - 0.5)
			end)
			S.show("props", P + UP * 1, { mode = "ball", c = cG, n = 8, size = 0.3 })
		end, "archimede acqua")
		G.after(1.2, function()
			S.show("label", P + UP * (H + 2), { tx = "SPLASH!", c = cW, size = 1 })
			S.fx("geyser", { c = cW, pos = P + UP * H, r = 2 })
		end, "archimede trabocca")
		G.after(1.6, function()
			if not u.alive then
				return
			end
			S.show("label", P + UP * (H + 4), { tx = "SPINTA!", c = c, size = 1.4 })
			S.fx("geyser", { c = cW, pos = P, r = R })
			S.hit(u, P, R, 9 * k, { knock = 4, up = 34, fx = item.fx, bag = bag })
			S.say(head, "QUA!", DUCK, 0.5)
			local l0 = st.lvl
			S.anim(0.5, function(a)
				st.lvl = l0 * (1 - a)
				st.tip = S.ease.out(a) * 1.5
				st.gy = a * 1
			end, function()
				S.show("props", P + UP * 1, { mode = "ball", c = cW, n = 10, size = 0.4 })
			end)
		end, "archimede spinta")
		G.after(2.5, function()
			S.fade(wall, 0.3)
			S.fade(water, 0.3)
			S.fade(body, 0.3)
			S.fade(head, 0.3)
			S.fade(beak, 0.3)
		end, "archimede via")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.1, function()
				glass(ps, item)
			end, "principio di archimede")
		end,
	}
end
