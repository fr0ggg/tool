-- TAVOLETTA DI CIOCCOLATO (stella C, potere): lo scudo normale resta. In piu' una tavoletta enorme
-- fatta a quadretti si mette in piedi accanto a te. "CRACK!": sul nemico si accende il cerchio d'avviso
-- e la tavoletta si spezza, un quadretto alla volta: ognuno vola girando come un frisbee e cade dentro
-- il cerchio. I quadretti per terra si sciolgono ("SI SCIOGLIE...") in una pozza marrone che si allarga
-- e incolla i piedi a chi ci sta dentro. L'ultimo quadretto non lo tiri: lo mangi tu ("GNAM!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CHOCO = Color3.fromRGB(105, 60, 30)
	local DARK = Color3.fromRGB(70, 38, 20)
	local ROWS, COLS = 4, 2

	local function run(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local choco = G.fxColor(item.fx, item.colors[1] or CHOCO)
		local dark = item.colors[2] or DARK
		local dir = S.dir(u, ps.aim)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local q = 1.1 * math.clamp(item.size or 1, 0.8, 1.8)

		-- la tavoletta: 8 quadretti in piedi alla tua destra, rivolti verso il nemico
		local squares = {}
		for r = 1, ROWS do
			for c = 1, COLS do
				squares[#squares + 1] = { p = S.part({ size = Vector3.new(q * 0.92, q * 0.92, q * 0.4), color = ((r + c) % 2 == 0) and choco or dark, life = 7 }), r = r, c = c, on = true }
			end
		end
		local function slotPos(sq)
			local center = u.root.Position + side * 3.2 + UP * 1.5
			return center + side * ((sq.c - 1.5) * q) + UP * ((sq.r - 2.5) * q)
		end
		local shake = 0
		S.loop(function(dt, t)
			if not (u.alive and u.root) then
				for i = 1, #squares do
					if squares[i].on then
						S.remove(squares[i].p)
					end
				end
				return false
			end
			local any = false
			for i = 1, #squares do
				local sq = squares[i]
				if sq.on and sq.p.Parent then
					any = true
					local j = Vector3.new(math.sin(t * 60 + i), math.cos(t * 50 + i), 0) * shake
					sq.p.CFrame = CFrame.lookAt(slotPos(sq) + j, slotPos(sq) + j + dir)
				end
			end
			return any
		end, 7)
		S.say(u.model, "CRACK!", choco, 0.9)

		-- il bersaglio: un cerchio che resta acceso per tutta la raffica
		local e = S.enemy(u, 35)
		local target = e and S.ground(G.pos(e)) or S.ground(G.pos(u) + dir * 16)
		S.warn(target, 4, 0.7, choco)
		S.warn(target, 4, 2.2, dark)
		S.anim(0.6, function(a)
			shake = 0.12 * a
		end)

		-- un quadretto alla volta, dall'alto in basso; l'ultimo resta per te
		local landed = {}
		local order = {}
		for r = ROWS, 1, -1 do
			for c = 1, COLS do
				order[#order + 1] = (r - 1) * COLS + c
			end
		end
		for n = 1, #order - 1 do
			G.after(0.7 + (n - 1) * 0.2, function()
				local sq = squares[order[n]]
				if not (u.alive and sq.on and sq.p.Parent) then
					return
				end
				sq.on = false
				local ang = n * 2.4
				local to = target + Vector3.new(math.cos(ang), 0, math.sin(ang)) * (1 + (n % 3) * 1.1)
				S.fly(sq.p, sq.p.Position, to + UP * 0.25, 0.35, 3, function()
					if not sq.p.Parent then
						return
					end
					sq.p.CFrame = CFrame.new(to + UP * 0.25) * CFrame.Angles(math.pi / 2, n, 0)
					S.fx("pop", { pos = to, r = 1.2, c = choco })
					landed[#landed + 1] = sq.p
					if u.alive then
						S.hit(u, to + UP * 1.5, 2.2, 3 * k, { knock = 8, fx = item.fx, bag = bag })
					end
				end, 2)
			end, "cioccolato")
		end

		-- l'ultimo quadretto: lo mangi
		G.after(2.2, function()
			local sq = squares[order[#order]]
			if not (u.alive and sq.on and sq.p.Parent) then
				return
			end
			sq.on = false
			S.fly(sq.p, sq.p.Position, u.root.Position + UP * 2.2, 0.3, 1, function()
				S.remove(sq.p)
				S.say(u.model, "GNAM!", choco, 0.8)
				S.show("glyphs", u, { tx = "♥", c = Color3.fromRGB(255, 120, 160), n = 5 })
			end)
		end, "cioccolato")

		-- la pozza: si allarga mentre i quadretti si sciolgono
		G.after(2.3, function()
			if not u.alive then
				return
			end
			S.say(target + UP * 3, "SI SCIOGLIE...", choco, 1.2)
			local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1, 1), color = choco, mat = "Glass",
				cf = CFrame.new(target + UP * 0.06) * CFrame.Angles(0, 0, math.pi / 2), life = 4.5 })
			for i = 1, #landed do
				S.fade(landed[i], 0.8)
			end
			S.anim(0.8, function(a)
				local d = 1 + 9 * S.ease.out(a)
				pool.Size = Vector3.new(0.15, d, d)
			end)
			-- ogni mezzo secondo chi ci sta dentro resta incollato (avviso: la pozza si vede gia')
			local ticks = 0
			S.loop(function(dt, t)
				if not (pool.Parent and u.alive) or t > 3 then
					if pool.Parent then
						S.fade(pool, 0.6)
					end
					return false
				end
				if t >= 0.6 + ticks * 0.6 then
					ticks = ticks + 1
					local list = G.targets(u.team, target + UP * 1.5, 4.5)
					for j = 1, #list do
						S.status(list[j].u, "sticky", 0.7, 1, u)
						S.show("glyphs", list[j].u, { tx = "~", c = choco, n = 3 })
					end
				end
				return true
			end, 4)
		end, "cioccolato")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			run(ps, item)
		end,
	}
end
