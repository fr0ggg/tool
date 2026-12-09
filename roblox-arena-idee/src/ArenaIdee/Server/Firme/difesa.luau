-- DIFESA (stella T, shield): alzi la guardia e i colpi da davanti non passano, come sempre. In piu' davanti a te
-- spuntano due paletti dorati col CORDONE di velluto rosso e una cartellina che chiede "NOME?": ogni proiettile
-- che arriva viene fermato al cordone, "NON SEI IN LISTA!". Poi i due paletti scivolano fino al nemico e gli si
-- piazzano davanti (il cerchio e' l'avviso), il cordone si tende all'indietro come un elastico... "FUORI!": lo
-- spedisce lontano. "SERATA ESCLUSIVA!"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(245, 200, 70)
	local VELVET = Color3.fromRGB(190, 20, 45)
	local PAPER = Color3.fromRGB(245, 245, 235)
	local SEG = 4

	local function rope(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] and VELVET:Lerp(item.colors[1], 0.3) or VELVET
		local c = G.fxColor(item.fx, GOLD)
		local L = 3.2
		local posts, knobs, segs = {}, {}, {}
		for i = 1, 2 do
			posts[i] = S.part({ shape = "Cylinder", size = Vector3.new(3.2, 0.5, 0.5), color = GOLD, mat = "Metal", life = L })
			knobs[i] = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = GOLD, mat = "Metal", life = L })
		end
		for i = 1, SEG do
			segs[i] = S.part({ shape = "Cylinder", size = Vector3.new(1, 0.3, 0.3), color = cR, mat = "Fabric", life = L })
		end
		local clip = S.part({ size = Vector3.new(1.2, 1.6, 0.15), color = PAPER, life = 1.4 })
		-- st.base/st.dir: dove stanno i paletti; st.bulge: quanto il cordone si tende in avanti
		local st = { follow = true, base = G.pos(u), dir = S.dir(u, ps.aim), bulge = 0, sag = 0.6 }
		S.loop(function(dt, t)
			if not (posts[1].Parent and u.alive) then
				return false
			end
			if st.follow then
				st.dir = S.dir(u, ps.aim)
				st.base = S.ground(G.pos(u) + st.dir * 3.5)
			end
			local side = Vector3.new(-st.dir.Z, 0, st.dir.X)
			local ends = { st.base - side * 3, st.base + side * 3 }
			for i = 1, 2 do
				posts[i].CFrame = CFrame.new(ends[i] + UP * 1.6) * CFrame.Angles(0, 0, math.pi / 2)
				knobs[i].CFrame = CFrame.new(ends[i] + UP * 3.3)
			end
			local function at(x)
				local m = 4 * x * (1 - x)
				return ends[1]:Lerp(ends[2], x) + UP * (3 - st.sag * m) + st.dir * st.bulge * m
			end
			for i = 1, SEG do
				local a, b = at((i - 1) / SEG), at(i / SEG)
				segs[i].Size = Vector3.new((b - a).Magnitude + 0.1, 0.3, 0.3)
				segs[i].CFrame = CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.pi / 2, 0)
			end
			if clip.Parent then
				clip.CFrame = CFrame.lookAt(ends[2] + UP * 4.6 + side * 0.8, ends[2] + UP * 4.6 + side * 0.8 - st.dir) * CFrame.Angles(0.2, 0, 0)
			end
			-- i proiettili nemici si fermano al cordone
			if st.follow then
				local list = S.projectiles(u, st.base + UP * 2.5, 5)
				for i = 1, #list do
					S.absorb(list[i])
					S.show("label", st.base + UP * 5, { tx = "NON SEI IN LISTA!", c = cR, size = 0.8 })
				end
			end
			return true
		end, L)
		S.say(clip, "NOME?", Color3.fromRGB(40, 40, 40), 0.8)
		S.seq({
			{ 0.9, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 45)
				if not e then
					S.say(u.model, "NESSUNO IN FILA.", GOLD, 0.7)
					return
				end
				-- i paletti scivolano davanti al nemico
				local P = S.ground(G.pos(e))
				local d = G.flatDir(G.pos(u), P)
				local from = st.base
				local to = P - d * 1.6
				st.follow = false
				st.dir = d
				st.P = P
				S.warn(P, 3.8, 1, c)
				S.say(G.pos(u) + UP * 5, "NON SEI IN LISTA!", cR, 0.8)
				S.anim(0.4, function(a)
					st.base = from:Lerp(to, S.ease.out(a))
				end)
			end },
			{ 1.35, function()
				-- il cordone si tende all'indietro come un elastico
				S.anim(0.5, function(a)
					st.bulge = -2.5 * a
					st.sag = 0.6 * (1 - a)
				end)
			end },
			{ 1.9, function()
				if not (u.alive and st.P) then
					return
				end
				S.anim(0.12, function(a)
					st.bulge = -2.5 + 6 * a
				end)
				S.show("label", st.P + UP * 7, { tx = "FUORI!", c = c, size = 1.4 })
				S.fx("pop", { c = cR, pos = st.P + UP * 2, r = 3 })
				S.hit(u, st.P - st.dir * 2, 4.5, 8 * k, { knock = 50, up = 10, fx = item.fx, bag = bag })
			end },
			{ 2.3, function()
				if st.P then
					S.say(st.base + UP * 5, "SERATA ESCLUSIVA!", GOLD, 0.8)
				end
			end },
			{ 2.7, function()
				for i = 1, 2 do
					S.fade(posts[i], 0.4)
					S.fade(knobs[i], 0.4)
				end
				for i = 1, SEG do
					S.fade(segs[i], 0.4)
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
			rope(ps, item)
		end,
	}
end
