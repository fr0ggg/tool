-- BAMBU' (stella F, arma): le bastonate normali restano. Al primo colpo e poi ogni 4 pianti la canna per
-- terra: sotto il nemico si accende un cerchio verde e il terreno si crepa. Poi una canna di bambu'
-- schizza su a scatti, un nodo dopo l'altro ("TOC TOC TOC!"), e lo solleva in alto; in cima la canna si
-- piega all'indietro come una molla e poi scatta in avanti scagliandolo lontano ("FIUUU!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(130, 200, 80)
	local NODE = Color3.fromRGB(90, 140, 50)
	local DIRT = Color3.fromRGB(120, 90, 55)
	local N = 5
	local H = 1.7

	local function sprout(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or GREEN)
		local e = S.enemy(u, 24)
		local p = e and S.ground(G.pos(e)) or S.front(u, 10, ps.aim)
		local dir = G.flatDir(G.pos(u), p)
		if dir.Magnitude < 0.1 then
			dir = S.dir(u, ps.aim)
		end
		-- la canna piantata: crepa e cerchio
		S.warn(p, 3.5, 0.6, c)
		S.show("props", p, { c = DIRT, n = 6, mode = "wedge", size = 0.4 })
		S.say(u.model, "CRESCI!", c, 0.7)
		local base = S.face(p, dir)
		local segs, nodes = {}, {}
		local shown = 0
		local bend = 0
		local function put()
			for i = 1, shown do
				local cf = base * CFrame.Angles(bend * (0.4 + i * 0.12), 0, 0)
				segs[i].CFrame = cf * CFrame.new(0, (i - 0.5) * H, 0) * CFrame.Angles(0, 0, math.pi / 2)
				nodes[i].CFrame = cf * CFrame.new(0, i * H, 0) * CFrame.Angles(0, 0, math.pi / 2)
			end
		end
		for i = 1, N do
			segs[i] = S.part({ shape = "Cylinder", size = Vector3.new(H, 0.9, 0.9), color = c, mat = "Wood", transp = 1, life = 3 })
			nodes[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 1.1, 1.1), color = NODE, transp = 1, life = 3 })
		end
		local list = {}
		-- cresce a scatti: il primo scatto solleva
		for i = 1, N do
			G.after(0.6 + (i - 1) * 0.1, function()
				segs[i].Transparency = 0
				nodes[i].Transparency = 0
				shown = i
				put()
				if i == 1 then
					local _, l = S.hit(u, p, 3.5, 6 * k, { knock = 0, up = 60, fx = item.fx, bag = w })
					list = l or {}
					S.show("label", p + UP * 4, { tx = "TOC TOC TOC!", c = c })
				end
			end, "bambu cresce")
		end
		-- si piega indietro, poi scatta in avanti e scaglia
		G.after(1.2, function()
			S.anim(0.35, function(a)
				bend = 0.6 * S.ease.out(a)
				put()
			end, function()
				S.anim(0.12, function(a)
					bend = 0.6 - 1.4 * a
					put()
				end, function()
					S.say(p + UP * 9, "FIUUU!", c, 0.9)
					for j = 1, #list do
						local o = list[j].u
						if o.alive and u.alive then
							S.hitOne(u, o, 4 * k, { knock = 95, up = 30, fx = item.fx, bag = w })
						end
					end
					S.anim(0.5, function(a)
						bend = -0.8 * (1 - S.ease.elastic(a))
						put()
					end, function()
						for i = 1, N do
							S.fade(segs[i], 0.4)
							S.fade(nodes[i], 0.4)
						end
					end)
				end)
			end)
		end, "bambu molla")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			sprout(ps, item, w)
		end,
	}
end
