-- CIOCCOLATINO SUL CUSCINO (stella S, buff): il dolcetto della buonanotte che ti cura subito resta. In
-- piu' per il nemico arriva il MENU' DEI CUSCINI: tre cuscini gli fluttuano accanto in fila, ognuno col suo
-- cerchio d'avviso. Il primo, di legno, gli si stampa in faccia: "TOC! TROPPO DURO!". Il secondo, una
-- nuvola morbidissima, lo inghiotte: "TROPPO MORBIDO!" (rallentato). Il terzo, dorato col cioccolatino
-- sopra, e' quello giusto: "PERFETTO!", PUF! lo fa volare in alto addormentato. E tu: "BUONANOTTE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(150, 100, 60)
	local FLUFF = Color3.fromRGB(245, 245, 255)
	local GOLD = Color3.fromRGB(240, 195, 70)
	local CHOC = Color3.fromRGB(95, 55, 30)

	local function menu(ps, item)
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
		local cC = item.colors[1] or CHOC
		local cG = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, 1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.3
		local face = P + UP * 3.4 - d * 1.3
		local pil = {
			{ part = S.part({ size = Vector3.new(3, 1.2, 2.2), color = WOOD, mat = "WoodPlanks", life = L }), home = P - d * 3 + side * 4 + UP * 5 },
			{ part = S.part({ shape = "Ball", size = Vector3.new(3.2, 2.2, 3.2), color = FLUFF, mat = "Fabric", life = L }), home = P - d * 3 + UP * 6.5 },
			{ part = S.part({ size = Vector3.new(3.4, 1.3, 2.5), color = cG, mat = "Fabric", life = L }), home = P - d * 3 - side * 4 + UP * 5 },
		}
		local choc = S.part({ size = Vector3.new(1, 0.4, 1), color = cC, life = L })
		for i = 1, 3 do
			pil[i].pos = pil[i].home + UP * 12
		end
		S.loop(function(dt, t)
			if not choc.Parent then
				return false
			end
			for i = 1, 3 do
				local p = pil[i]
				if p.part.Parent then
					p.part.CFrame = CFrame.lookAt(p.pos, p.pos + d) * CFrame.Angles(0, 0, math.sin(t * 3 + i) * 0.12)
				end
			end
			if pil[3].part.Parent then
				choc.CFrame = pil[3].part.CFrame * CFrame.new(0, 0.85, 0) * CFrame.Angles(0, t * 2, 0)
			end
			return u.alive
		end, L)
		S.anim(0.35, function(a)
			for i = 1, 3 do
				pil[i].pos = pil[i].home + UP * 12 * (1 - S.ease.out(a))
			end
		end)
		S.say(P + UP * 9, "MENU' DEI CUSCINI!", cG, 0.8)
		-- un cuscino che si prova: va da "home" al punto "to", poi torna
		local function try(i, t0, to, dur, after)
			G.after(t0, function()
				local p = pil[i]
				S.anim(dur, function(a)
					p.pos = p.home:Lerp(to, S.ease.inOut(a))
				end, function()
					if u.alive then
						after(p)
					end
					G.after(0.35, function()
						S.anim(0.25, function(a)
							p.pos = to:Lerp(p.home, a)
						end)
					end, "cuscino torna")
				end)
			end, "cuscino prova")
		end
		S.warn(P, 3, 0.6, WOOD)
		try(1, 0.45, face, 0.15, function()
			S.show("label", P + UP * 6, { tx = "TOC! TROPPO DURO!", c = WOOD, size = 1 })
			S.hit(u, P, 3, 3 * k, { knock = 10, fx = item.fx, bag = bag })
		end)
		S.seq({ { 0.95, function()
			S.warn(P, 3, 0.6, FLUFF)
		end } })
		try(2, 1.25, P + UP * 3, 0.3, function(p)
			S.show("label", P + UP * 7, { tx = "TROPPO MORBIDO!", c = FLUFF, size = 1 })
			S.anim(0.2, function(a)
				p.part.Size = Vector3.new(3.2, 2.2, 3.2):Lerp(Vector3.new(5.5, 5, 5.5), a)
				p.part.Transparency = 0.35 * a
			end)
			S.hit(u, P, 3, 2 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = bag })
		end)
		S.seq({ { 1.75, function()
			S.warn(P, 3.8, 0.65, c)
		end } })
		try(3, 2.15, P + UP * 0.8, 0.25, function()
			S.show("label", P + UP * 7, { tx = "PERFETTO!", c = cG, size = 1.3 })
			S.show("glyphs", P + UP * 5, { tx = "ZZZ", c = FLUFF, n = 5 })
			S.show("props", P + UP, { mode = "ball", c = FLUFF, n = 6, size = 0.4 })
			local n, list = S.hit(u, P, 3.8, 8 * k, { knock = 4, up = 24, fx = item.fx, bag = bag })
			for j = 1, n do
				S.status(list[j].u, "sleep", 1)
			end
			S.say(u.model, "BUONANOTTE!", cC, 0.9)
		end)
		S.seq({ { 2.95, function()
			for i = 1, 3 do
				S.fade(pil[i].part, 0.3)
			end
			S.fade(choc, 0.3)
		end } })
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				menu(ps, item)
			end, "cioccolatino_cuscino")
		end,
	}
end
