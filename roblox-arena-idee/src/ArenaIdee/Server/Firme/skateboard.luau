-- SKATEBOARD (stella B): la tavola salta fuori e fa un trick in aria (doppio giro sul lungo, "FLIP!").
-- Davanti si costruisce, pezzo dopo pezzo, un corrimano rosa al neon puntato sul nemico (e' l'avviso):
-- la tavola ci grinda sopra tra le scintille travolgendo chi c'e' sotto, salta giu' alla fine e,
-- per chiudere, parte un calcio: lo skate vola girando come un proiettile sul nemico piu' vicino.
-- Velocissimo ma fa pochi danni (come la voce).
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 80, 200)
	local SPARK = Color3.fromRGB(255, 240, 150)
	local STEEL = Color3.fromRGB(190, 195, 205)

	local function okm(rec, m)
		return S.alive(rec) and m and m.Parent
	end

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, PINK)
		local board = S.model(item, { height = math.clamp(item.height * (item.size or 1), 1, 3) })
		rec.model = board
		local bh = math.clamp(S.height(board), 0.6, 3)
		local P0 = S.ground(spot)
		S.place(board, S.face(P0, dir))
		local extra = {}
		rec.extra = extra
		local rail, posts = nil, {}

		-- 1) trick in aria: doppio giro sul lungo
		S.say(board, "FLIP!", c, 0.8)
		S.anim(0.7, function(a)
			if board.Parent then
				local y = 5 * 4 * a * (1 - a)
				S.place(board, S.face(P0 + UP * y, dir) * CFrame.Angles(0, 0, S.ease.inOut(a) * math.pi * 4))
			end
		end, function()
			if board.Parent then
				S.place(board, S.face(P0, dir))
				S.fx("poof", { pos = P0, r = 2, c = c })
				S.show("sparkle", P0 + UP, { c = c, n = 10 })
			end
		end)

		local A, B, rd
		S.seq({
			-- 2) il corrimano si costruisce verso il nemico (avviso del passaggio)
			{ 0.8, function()
				if not okm(rec, board) then
					return
				end
				local e = S.enemy(u, 50)
				local goal = e and G.pos(e) or (P0 + dir * 20)
				rd = G.flatDir(P0, goal)
				if rd.Magnitude < 0.1 then
					rd = dir
				end
				local len = math.clamp((Vector3.new(goal.X, P0.Y, goal.Z) - P0).Magnitude + 6, 12, 30)
				A = P0 + rd * 1.5
				B = S.ground(P0 + rd * len)
				local railY = 2.6
				rail = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 0.45, 0.45), color = PINK, neon = true, life = 7 })
				extra[#extra + 1] = rail
				S.fx("line", { from = A + UP * 0.2, to = B + UP * 0.2, c = c, w = 3 })
				S.warn(S.ground((A + B) / 2), 4, 0.8, c)
				local placed = 0
				S.anim(0.7, function(a)
					local l = (B - A).Magnitude * a + 0.1
					if rail.Parent then
						rail.Size = Vector3.new(l, 0.45, 0.45)
						local mid = A + rd * (l * 0.5) + UP * railY
						rail.CFrame = CFrame.lookAt(mid, mid + rd) * CFrame.Angles(0, math.pi / 2, 0)
					end
					while placed < 4 and (placed + 0.5) / 4 <= a do
						placed = placed + 1
						local p = A + rd * ((placed - 0.5) / 4 * (B - A).Magnitude)
						local post = S.part({ size = Vector3.new(0.25, railY, 0.25), cf = CFrame.new(p + UP * (railY * 0.5)), color = STEEL, mat = "Metal", life = 7 })
						extra[#extra + 1] = post
						posts[#posts + 1] = post
						S.fx("poof", { pos = p, r = 1, c = STEEL })
					end
				end)
				S.say(A + UP * 5, "GRIND!", c, 0.9)
			end },
			-- 3) grind sul corrimano: scintille e chi e' vicino al corrimano viene travolto
			{ 1.6, function()
				if not (okm(rec, board) and A) then
					return
				end
				local seen = {}
				local last = A + UP * 3
				local spark = 0
				S.fx("dash", { model = board, c = c })
				S.anim(0.7, function(a)
					if not board.Parent then
						return
					end
					local p = A:Lerp(B, a) + UP * (2.6 + 0.25 + bh * 0.3)
					S.place(board, S.face(p, rd) * CFrame.Angles(0, math.rad(80), 0))
					S.sweep(u, last, p - UP * 1.5, 3, 7 * k, { knock = 40, fx = item.fx, bag = rec }, seen)
					last = p - UP * 1.5
					if a >= spark then
						spark = a + 0.1
						S.fx("muzzle", { pos = p - UP * 0.3, c = SPARK })
					end
				end, function()
					if not okm(rec, board) then
						return
					end
					-- salto giu' dal corrimano
					local land = S.ground(B + rd * 4)
					S.fly(board, S.cf(board).Position, land + UP * 0.2, 0.4, 3, function()
						if board.Parent then
							S.place(board, S.face(land, -rd))
							S.fx("poof", { pos = land, r = 2, c = c })
							S.show("label", land + UP * 4, { tx = "STYLE!", c = c })
						end
					end)
					if rail and rail.Parent then
						S.fade(rail, 0.8)
					end
					for i = 1, #posts do
						if posts[i].Parent then
							S.fade(posts[i], 0.8)
						end
					end
				end)
			end },
			-- 4) il calcio: la tavola parte come proiettile sul nemico
			{ 3.0, function()
				if not okm(rec, board) then
					return
				end
				local from = S.cf(board).Position + UP * 0.8
				local e = S.enemy(u, 40)
				local to = e and G.pos(e) or (from + (rd or dir) * 20)
				S.say(board, "CALCIO!", SPARK, 0.7)
				S.warn(S.ground(to), 4, 0.6, c)
				S.anim(0.6, function(a)
					if board.Parent then
						-- la tavola si impenna (il calcio sulla coda)
						S.place(board, S.face(from - UP * 0.8, G.flatDir(from, to)) * CFrame.Angles(math.rad(50) * math.sin(math.min(1, a * 1.5) * math.pi * 0.5), 0, 0))
					end
				end, function()
					if not okm(rec, board) then
						return
					end
					local seen = {}
					local last = from
					local d = G.flatDir(from, to)
					local target = to + d * 6
					S.anim(0.45, function(a)
						if not board.Parent then
							return
						end
						local p = from:Lerp(target, a) + UP * (1.5 * math.sin(a * math.pi))
						S.place(board, S.face(p, d) * CFrame.Angles(a * math.pi * 6, 0, 0))
						local hits = S.sweep(u, last, p, 2.5, 8 * k, { knock = 50, stun = 0.6, fx = item.fx, bag = rec }, seen)
						for i = 1, #hits do
							S.show("label", hits[i], { tx = "SBONK!", c = SPARK })
						end
						last = p
					end, function()
						if board.Parent then
							S.fx("poof", { pos = S.cf(board).Position, r = 2, c = c })
							S.fade(board, 0.4)
						end
					end)
				end)
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			rec.life = 5.5
			rec.expires = G.now() + 5.5
			run(rec, spot or S.front(u, 5), dir or S.dir(u))
		end,
		onEnd = function(rec)
			if rec.model and rec.model.Parent then
				S.fade(rec.model, 0.3)
			end
			for _, p in ipairs(rec.extra or {}) do
				S.remove(p)
			end
		end,
	}
end
