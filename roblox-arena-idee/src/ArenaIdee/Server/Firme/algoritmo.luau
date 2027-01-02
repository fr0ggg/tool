-- ALGORITMO (stella L, shoot): i tre colpi che cercano da soli il bersaglio restano. Al primo colpo e poi
-- ogni quattro un anello viola sale e scende sul nemico: "ANALISI...". Poi il verdetto, "TI PIACCIONO LE
-- BOTTE!", e attorno a lui si accendono tre schede luminose: "TI POTREBBE PIACERE!" (il cerchio e' l'avviso).
-- Le schede gli piombano addosso una dopo l'altra, e l'ultima lo spinge via: "NE VUOI ANCORA?".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local VIOLET = Color3.fromRGB(170, 80, 255)
	local WHITE = Color3.fromRGB(245, 240, 255)

	local function suggest(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		w.algoBusy = G.now() + 3
		local k = S.mul(item)
		local cV = item.colors[1] or VIOLET
		local cN = item.colors[2] or VIOLET
		local c = G.fxColor(item.fx, cN)
		local L = 2.8
		local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 6, 6), color = cN, neon = true, transp = 0.4, life = 1.1 })
		local st = { P = G.pos(e) }
		-- l'anello di scansione segue il nemico mentre "analizza"
		S.anim(0.9, function(a)
			if e.alive then
				st.P = G.pos(e)
			end
			local y = -2.5 + 5.5 * math.abs(math.sin(a * math.pi * 2))
			ring.CFrame = CFrame.new(st.P + UP * y) * CFrame.Angles(0, 0, math.pi / 2)
		end, function()
			S.fade(ring, 0.15)
		end)
		S.show("label", st.P + UP * 6, { tx = "ANALISI...", c = cV, size = 0.9 })
		G.after(0.9, function()
			if not u.alive then
				return
			end
			local P = S.ground(st.P)
			S.say(P + UP * 8, "TI PIACCIONO LE BOTTE!", cV, 1)
			S.warn(P, 4, 1.3, c)
			local tiles = {}
			for i = 1, 3 do
				local ang = (i - 1) * 2 * math.pi / 3
				local home = P + Vector3.new(math.cos(ang) * 9, 4.5, math.sin(ang) * 9)
				tiles[i] = {
					home = home,
					look = Vector3.new(-math.cos(ang), 0, -math.sin(ang)),
					pos = home + UP * 6,
					card = S.part({ size = Vector3.new(3.4, 2.4, 0.25), color = cN, neon = true, transp = 0.25, life = L }),
					pic = S.part({ size = Vector3.new(2.4, 1.3, 0.3), color = WHITE, life = L }),
					bar = S.part({ size = Vector3.new(2.4, 0.25, 0.3), color = cV, life = L }),
				}
			end
			local function draw(t)
				local tl = tiles[t]
				local cf = CFrame.lookAt(tl.pos, tl.pos + tl.look)
				tl.card.CFrame = cf
				tl.pic.CFrame = cf * CFrame.new(0, 0.3, -0.05)
				tl.bar.CFrame = cf * CFrame.new(0, -0.75, -0.05)
			end
			S.anim(0.35, function(a)
				for i = 1, 3 do
					tiles[i].pos = (tiles[i].home + UP * 6):Lerp(tiles[i].home, S.ease.back(a))
					draw(i)
				end
			end)
			S.show("label", P + UP * 10, { tx = "TI POTREBBE PIACERE!", c = cN, size = 1 })
			for i = 1, 3 do
				G.after(0.6 + (i - 1) * 0.25, function()
					if not u.alive then
						return
					end
					local tl = tiles[i]
					local from = tl.pos
					S.anim(0.2, function(a)
						tl.pos = from:Lerp(P + UP * 2.5, a * a)
						draw(i)
					end, function()
						if not u.alive then
							return
						end
						local last = i == 3
						S.show("sparkle", P + UP * 2.5, { c = cN, n = last and 10 or 4 })
						S.hit(u, P, 4, (last and 6 or 4) * k, { knock = last and 30 or 4, up = last and 8 or 0, fx = item.fx, bag = w })
						for _, p in pairs(tl) do
							if typeof(p) == "Instance" then
								S.fade(p, 0.25)
							end
						end
						if last then
							S.say(P + UP * 7, "NE VUOI ANCORA?", cV, 0.9)
						end
					end)
				end, "algoritmo scheda")
			end
		end, "algoritmo")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.algoBusy or 0) then
				return
			end
			suggest(ps, item, w)
		end,
	}
end
