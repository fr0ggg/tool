-- DRUIDO (stella H, summon): il saggio del bosco tira spine come sempre. Ogni tanto pianta il bastone
-- ("BOSCO, ASCOLTA!") e una talpa di radici corre sottoterra verso il nemico: si vedono le zolle che si
-- sollevano una dopo l'altra fino al cerchio verde. Li' due radici enormi escono ai lati e si chiudono
-- sopra di lui come una tenaglia: "STRETTA DEL BOSCO!", resta incollato e lento. Poi le radici
-- appassiscono e al loro posto spunta un ciuffo di fiorellini.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BARK = Color3.fromRGB(110, 75, 40)
	local LEAF = Color3.fromRGB(90, 190, 70)
	local DIRT = Color3.fromRGB(120, 90, 55)

	local function seg(p, a, b, w)
		if p.Parent then
			local len = math.max(0.2, (b - a).Magnitude)
			p.Size = Vector3.new(len, w, w)
			p.CFrame = CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.pi / 2, 0)
		end
	end

	local function pincer(me, t, rec)
		if me.rooting or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local bark = item.colors[2] or BARK
		local c = G.fxColor(item.fx, item.colors[1] or LEAF)
		me.rooting = true
		S.hold(me, 2)
		local A = S.ground(G.pos(me))
		local P = S.ground(G.pos(t))
		local d = G.flatDir(A, P)
		local perp = Vector3.new(-d.Z, 0, d.X)
		local R = 4
		S.say(me.model, "BOSCO, ASCOLTA!", c, 0.9)
		S.pose(me.model, "ArmR", CFrame.Angles(math.rad(-150), 0, 0), 0.2)
		G.after(0.3, function()
			if me.model and me.model.Parent then
				S.pose(me.model, "ArmR", CFrame.new(), 0.15)
				S.fx("thud", { pos = A + d * 2, r = 2 })
			end
		end, "druido")
		S.warn(P, R, 1.2, c)
		-- la talpa di radici: zolle che si alzano in fila
		local dist = (Vector3.new(P.X - A.X, 0, P.Z - A.Z)).Magnitude
		for i = 1, 6 do
			G.after(0.3 + i * 0.12, function()
				if S.alive(rec) then
					local q = A + d * (dist * i / 7)
					S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), cf = CFrame.new(q), color = DIRT, mat = "Ground", life = 0.6 })
				end
			end, "druido")
		end
		-- due radici a tenaglia (4 pezzi ciascuna)
		local roots = {}
		for s = 1, 2 do
			roots[s] = {}
			for j = 1, 4 do
				roots[s][j] = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1, 1), color = bark, mat = "Wood", life = 2.6 })
			end
		end
		local function shape(phi)
			for s = 1, 2 do
				local side = (s == 1) and 1 or -1
				local prev = P + perp * side * R + UP * -0.5
				for j = 1, 4 do
					local th = phi * j / 4
					local q = P + perp * side * R * math.cos(th) + UP * (R * 1.2 * math.sin(th) - 0.5)
					seg(roots[s][j], prev, q, 1.3 - j * 0.2)
					prev = q
				end
			end
		end
		S.anim(0.35, function(a)
			shape(math.rad(25) * a)
		end)
		G.after(1.2, function()
			if not (S.alive(rec) and me.alive) then
				return
			end
			S.anim(0.18, function(a)
				shape(math.rad(25 + 60 * a))
			end, function()
				if not S.alive(rec) then
					return
				end
				S.show("label", P + UP * 6, { tx = "STRETTA DEL BOSCO!", c = c, size = 1.1 })
				S.shake(P, 0.6)
				local _, list = S.hit(me, P, R + 0.5, 9 * k, { knock = 5, slow = 2, fx = item.fx, bag = rec })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "glue", 1.3, 1, me)
				end
			end)
		end, "druido")
		G.after(2.1, function()
			for s = 1, 2 do
				for j = 1, 4 do
					S.fade(roots[s][j], 0.4)
				end
			end
			if S.alive(rec) then
				S.show("sparkle", P + UP * 1, { c = Color3.fromRGB(255, 200, 230), n = 8 })
				S.fx("spawn", { c = LEAF, pos = P, r = 2 })
			end
			me.rooting = nil
		end, "druido")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 7, range = 34, pause = 1.2, next = G.now() + 0.6, fn = function(me, t)
				return pincer(me, t, rec)
			end }
		end,
	}
end
