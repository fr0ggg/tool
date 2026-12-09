-- DOSSO (stella K, trappola): i dossi che rallentano restano per terra come sempre. In piu' accanto al
-- nemico spunta un DOSSO a strisce gialle e nere con due occhietti, che avanza come un bruco: si inarca,
-- si allunga, "UP... UP...". Arrivato sotto di lui (il cerchio e' l'avviso) si inarca altissimo di colpo,
-- "BUMP!", e lo sbalza in aria; poi si stende tutto soddisfatto: "RALLENTARE, PREGO."
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YEL = Color3.fromRGB(255, 205, 40)
	local BLK = Color3.fromRGB(35, 35, 40)
	local WHITE = Color3.fromRGB(250, 250, 250)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.4)
			local cA = item.colors[1] or YEL
			local cB = item.colors[2] or BLK
			local c = G.fxColor(item.fx, cA)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = S.dir(u)
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local from = S.ground(P + side * 9)
				local m = G.flatDir(from, P)
				local N = 6
				local segs = {}
				for i = 1, N do
					segs[i] = S.part({ shape = "Ball", size = Vector3.new(1.6 * sz, 1.2 * sz, 2.6 * sz), color = (i % 2 == 0) and cB or cA, life = 3.6 })
				end
				local eyes = {}
				for i = 1, 2 do
					eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = WHITE, life = 3.6 })
				end
				-- st.c = centro del dosso, st.A = quanto si inarca
				local st = { c = from, A = 0 }
				S.loop(function()
					if not segs[1].Parent then
						return false
					end
					local Lh = 3.4 * sz * (1 - 0.35 * math.min(st.A, 2) / 2)
					for i = 1, N do
						local s = (i - 1) / (N - 1)
						local p = st.c + m * (s - 0.5) * 2 * Lh + UP * (0.5 + st.A * math.sin(s * math.pi))
						segs[i].CFrame = CFrame.lookAt(p, p + side)
					end
					local head = segs[N].Position
					eyes[1].CFrame = CFrame.new(head + UP * 0.6 + side * 0.4 + m * 0.3)
					eyes[2].CFrame = CFrame.new(head + UP * 0.6 - side * 0.4 + m * 0.3)
					return S.alive(rec)
				end, 3.6)
				S.say(segs[N], "UP...", cA, 0.5)
				S.warn(P, 3.2 * sz, 1.4, c)
				-- tre passi da bruco fino sotto al nemico
				for j = 1, 3 do
					G.after((j - 1) * 0.4, function()
						local a0 = st.c
						local a1 = from:Lerp(P, j / 3)
						S.anim(0.38, function(a)
							st.A = 1.6 * math.sin(a * math.pi)
							st.c = a0:Lerp(a1, S.ease.inOut(a))
						end)
						S.show("label", a1 + UP * 3.5, { tx = "UP!", c = cA, size = 0.6 })
					end, "dosso passo")
				end
				S.seq({
					{ 1.4, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.15, function(a)
							st.A = 5 * S.ease.back(a)
						end)
						S.show("label", P + UP * 7, { tx = "BUMP!", c = cA, size = 1.4 })
						S.fx("jump", { c = cA, pos = P })
						S.hit(u, P, 3.2 * sz, 7 * k, { knock = 6, up = 36, slow = 2, fx = item.fx, bag = rec })
					end },
					{ 1.9, function()
						S.anim(0.4, function(a)
							st.A = 5 * (1 - S.ease.out(a))
						end)
						S.say(P + UP * 3, "RALLENTARE, PREGO.", cA, 0.9)
					end },
					{ 3, function()
						for i = 1, N do
							S.fade(segs[i], 0.5)
						end
						S.fade(eyes[1], 0.5)
						S.fade(eyes[2], 0.5)
					end },
				})
			end, "dosso")
		end,
	}
end
