-- ONDA (stella B): un'onda gigante si alza alle tue spalle, una tavola da surf ti spunta sotto
-- i piedi e la cavalchi in avanti travolgendo tutto (la scia d'avviso si vede prima). In fondo
-- l'onda si rovescia con uno spruzzo enorme; chi e' stato travolto resta fradicio e lento.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SEA = Color3.fromRGB(40, 140, 230)
	local FOAM = Color3.fromRGB(235, 250, 255)
	local BOARD = Color3.fromRGB(255, 120, 60)

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.7, 2)
		local H = 7 * sz
		local W = math.clamp(5 * math.sqrt(sz), 4, 9)
		local LEN = 30
		local c = G.fxColor(item.fx, SEA)
		local home = G.pos(u)
		local g0 = S.ground(home)
		local wave = S.model(item, { height = H })
		rec.model = wave
		local back = g0 - dir * 5
		S.place(wave, S.face(back - UP * H * 0.8, dir))
		S.fx("geyser", { pos = back, r = 4, c = c })
		S.anim(0.8, function(a)
			if wave.Parent then
				S.place(wave, S.face(back - UP * H * 0.8 * (1 - S.ease.back(a)), dir))
			end
		end)
		S.say(wave, "CAVALLONE IN ARRIVO!", FOAM, 1.2)
		-- tavola da surf con la striscia
		local board = S.part({ size = Vector3.new(1.6, 0.25, 5), color = item.colors[2] or FOAM, life = 7 })
		local stripe = S.part({ size = Vector3.new(0.4, 0.27, 4.6), color = BOARD, life = 7 })
		rec.bits = { board, stripe }
		local st = { boardCf = CFrame.new(g0 + UP * 0.3) * S.face(Vector3.new(), dir), free = false }
		S.loop(function()
			if not (S.alive(rec) and board.Parent) then
				S.remove(board)
				S.remove(stripe)
				return false
			end
			if not st.free and u.alive then
				local p = G.pos(u)
				st.boardCf = S.face(Vector3.new(p.X, S.ground(p).Y + 0.3, p.Z), st.dir or dir)
			end
			board.CFrame = st.boardCf
			stripe.CFrame = st.boardCf
			return true
		end, 7)

		-- 1) scia d'avviso lungo la strada dell'onda
		local road, finish
		S.seq({
			{ 0.6, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 40)
				road = e and G.flatDir(G.pos(u), G.pos(e)) or dir
				st.dir = road
				local start = S.ground(G.pos(u))
				finish = S.ground(start + road * LEN)
				S.fx("line", { from = start + UP * 0.3, to = finish + UP * 0.3, c = FOAM, w = W })
				for i = 1, 3 do
					S.warn(S.ground(start + road * (LEN * i / 4)), W, 0.8, c)
				end
				S.warn(finish, W + 3, 0.8 + 1.3, c)
				S.say(u.model, "SURFIAMO!", FOAM, 0.8)
			end },
			-- 2) la corsa: l'onda ti spinge sulla tavola
			{ 1.4, function()
				if not (S.alive(rec) and wave.Parent and road) then
					return
				end
				local from = S.ground(G.pos(u))
				local seen = {}
				local last = from
				local nextPush = 0
				S.anim(1.3, function(a)
					if not wave.Parent then
						return
					end
					local p = from:Lerp(finish, S.ease.inOut(a))
					S.place(wave, S.face(p - road * 3, road) * CFrame.Angles(math.sin(a * 20) * 0.03, 0, 0))
					local hit = S.sweep(u, last + UP, p + UP, W, 10 * k, { fx = item.fx, knock = 45, up = 20, slow = 3, bag = rec }, seen)
					for i = 1, #hit do
						local t = hit[i]
						S.show("glyphs", t, { tx = "~", c = SEA, mode = "rain", dur = 2.5 })
						if t.model then
							S.say(t.model, "FRADICIO!", SEA, 1)
						end
					end
					last = p
					if u.alive and a * 1.3 >= nextPush then
						nextPush = a * 1.3 + 0.1
						local want = from:Lerp(finish, S.ease.inOut(math.min(1, a + 0.1))) + UP * 3
						local v = (want - G.pos(u)) / 0.13
						if v.Magnitude > 90 then
							v = v.Unit * 90
						end
						G.motion(u, "dash", v, 0.15)
					end
				end, function()
					-- 3) l'onda si rovescia: spruzzo enorme, la tavola vola via
					if not (S.alive(rec) and wave.Parent) then
						return
					end
					S.fx("geyser", { pos = finish, r = W + 3, c = c })
					S.show("props", finish, { c = FOAM, c2 = SEA, mode = "ball", n = 8 })
					S.hit(u, finish + UP, W + 3, 7 * k, { fx = item.fx, knock = 40, slow = 2, bag = rec })
					S.show("label", finish + UP * 6, { tx = "SPLASH!", c = FOAM })
					S.shake(finish, 1.5)
					local base = S.cf(wave)
					S.anim(0.6, function(a)
						if wave.Parent then
							S.place(wave, base * CFrame.new(0, -H * 0.6 * a, -2 * a) * CFrame.Angles(-1.2 * a, 0, 0))
						end
					end, function()
						if wave.Parent then
							S.fade(wave, 0.4)
						end
					end)
					if u.alive then
						G.motion(u, "impulse", UP * 35 + road * 8)
					end
					st.free = true
					local b0 = st.boardCf
					S.anim(0.9, function(a)
						st.boardCf = b0 + UP * (8 * 4 * a * (1 - a)) + road * (6 * a)
						st.boardCf = st.boardCf * CFrame.Angles(a * math.pi * 4, 0, 0)
					end, function()
						S.fade(board, 0.4)
						S.fade(stripe, 0.4)
					end)
				end)
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 5.5
			rec.expires = G.now() + 5.5
			local u = S.owner(rec)
			dir = dir and Vector3.new(dir.X, 0, dir.Z) or S.dir(u)
			if dir.Magnitude < 0.01 then
				dir = S.dir(u)
			end
			run(rec, spot or S.front(u, 8), dir.Unit)
		end,
		onEnd = function(rec)
			for _, p in ipairs(rec.bits or {}) do
				S.remove(p)
			end
			if rec.model and rec.model.Parent then
				S.fade(rec.model, 0.4)
			end
		end,
	}
end
