-- SPARARETE (stella H, shoot): la rete appiccicosa parte come sempre. Al primo colpo e poi ogni tre dalla
-- canna parte un fagotto che sopra il nemico si apre di colpo in una RETE quadrata con le maglie gialle e
-- quattro pesi di piombo agli angoli. Mentre scende, a terra si vede la sua ombra quadrata (l'avviso):
-- chi resta sotto finisce nella rete, appiccicato ("PRESO!"). Poi i quattro pesi si alzano e si chiudono
-- sopra di lui come un sacco con la coulisse ("SACCO!"), lo sollevano e lo lasciano cadere: "PLOF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LEAD = Color3.fromRGB(70, 72, 80)

	local function net(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(255, 220, 60))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.5 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local H = 4.5 * math.clamp(item.size or 1, 0.8, 1.4)
		-- maglie: 3 corde per verso, e quattro pesi agli angoli
		local cords, weights = {}, {}
		for i = 1, 6 do
			cords[i] = S.part({ size = Vector3.new(0.12, 0.12, 1), color = c, mat = "Fabric", life = 2.6 })
		end
		for i = 1, 4 do
			weights[i] = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = LEAD, mat = "Metal", life = 2.6 })
		end
		local st = { center = G.pos(u) + UP * 2, half = 0.3, close = 0 }
		local function draw()
			local corner = {}
			for i = 1, 4 do
				local sx = (i == 1 or i == 4) and -1 or 1
				local sz = (i <= 2) and -1 or 1
				local sh = st.half * (1 - st.close * 0.85)
				corner[i] = st.center + side * sx * sh + d * sz * sh + UP * (st.close * H * 0.8)
				if weights[i].Parent then
					weights[i].CFrame = CFrame.new(corner[i])
				end
			end
			for i = 1, 3 do
				local f = (i - 2) / 2 + 0.5
				local pairsAB = { { corner[1]:Lerp(corner[4], f), corner[2]:Lerp(corner[3], f) }, { corner[1]:Lerp(corner[2], f), corner[4]:Lerp(corner[3], f) } }
				for j = 1, 2 do
					local cp = cords[(j - 1) * 3 + i]
					local a, b = pairsAB[j][1], pairsAB[j][2]
					local mid = (a + b) / 2 - UP * (0.6 * (1 - st.close) * (st.half / H))
					if cp.Parent and (b - a).Magnitude > 0.05 then
						cp.Size = Vector3.new(0.12, 0.12, (b - a).Magnitude)
						cp.CFrame = CFrame.lookAt(mid, b)
					end
				end
			end
		end
		S.say(u.model, "RETE IN ARRIVO!", c, 0.6)
		-- ombra quadrata a terra: l'avviso
		S.part({ size = Vector3.new(H * 2, 0.1, H * 2), color = Color3.fromRGB(30, 30, 40), transp = 0.5, life = 1,
			cf = S.face(P + UP * 0.08, d) })
		S.warn(P, H, 1, c)
		-- il fagotto vola sopra il nemico e si apre, poi cade
		local from = st.center
		S.anim(1, function(a)
			if a < 0.45 then
				local b = a / 0.45
				st.center = from:Lerp(P + UP * 9, b) + UP * (4 * b * (1 - b))
				st.half = 0.3
			else
				local b = (a - 0.45) / 0.55
				st.half = 0.3 + (H - 0.3) * math.min(1, b * 2.5)
				st.center = (P + UP * 9):Lerp(P + UP * 0.6, b * b)
			end
			draw()
		end, function()
			if not u.alive then
				return
			end
			local n, list = S.hit(u, P, H, 4 * k, { knock = 0, fx = item.fx, bag = w })
			for i = 1, #list do
				S.status(list[i].u, "glue", 1.6, 1, u)
			end
			S.show("label", P + UP * 4, { tx = n > 0 and "PRESO!" or "MANCATO...", c = c, size = 1 })
			-- i pesi si chiudono sopra come un sacco, lo sollevano e lo lasciano cadere
			S.anim(0.6, function(a)
				st.close = S.ease.inOut(a)
				draw()
			end, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "SACCO!", c = c, size = 1.1 })
				for i = 1, #list do
					S.hitOne(u, list[i].u, 4 * k, { knock = 8, up = 22, fx = item.fx, bag = w })
				end
				G.after(0.5, function()
					S.show("label", P + UP * 3, { tx = "PLOF!", c = LEAD, size = 0.9 })
					for i = 1, 6 do
						S.fade(cords[i], 0.3)
					end
					for i = 1, 4 do
						S.fade(weights[i], 0.3)
					end
				end, "spararete")
			end)
		end)
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			net(ps, item, w)
		end,
	}
end
