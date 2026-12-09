-- MILLEPIEDI (stella H, mount): il millepiedi gigante carica come sempre, ma ogni tanto si impenna: la meta'
-- davanti si alza dritta come una torre, con tutte le zampette che si agitano a onda ("TIC TIC TIC...").
-- A terra si accende la fila di cerchi dove cadra'. Poi crolla in avanti come una frusta: i segmenti
-- sbattono per terra uno dopo l'altro, "TA-TA-TA-TA", fino alla testa che arriva sul nemico con un "TUM!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(150, 30, 30)
	local BLACK = Color3.fromRGB(25, 20, 20)
	local N = 9

	local function rear(me, t, rec)
		local model = me.model
		if me.torre or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c1 = item.colors[1] or RED
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 90, 60))
		local sz = math.clamp((item.size or 1) / 3, 0.8, 1.4)
		me.torre = true
		S.hold(me, 3)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		me.facing = d
		local B, sp
		-- la fila punta il nemico: ricalcolata al momento dell'avviso, poi resta ferma
		local function aimAt(Q)
			local nd = G.flatDir(me.pos, Q)
			if nd.Magnitude > 0.1 then
				d = nd
			end
			me.facing = d
			B = S.ground(me.pos + d * 2)
			local dist = (Vector3.new(Q.X - B.X, 0, Q.Z - B.Z)).Magnitude
			sp = math.clamp(dist / N, 0.9, 2.6)
		end
		aimAt(P)
		print("DBGMP start", G.now(), me.pos, P)
		local segs, legs = {}, {}
		for i = 1, N do
			segs[i] = S.part({ shape = "Ball", size = Vector3.new(1.7, 1.5, 1.7) * sz, color = (i % 2 == 0) and BLACK or c1, life = 3.1 })
			legs[i] = S.part({ size = Vector3.new(3, 0.2, 0.25) * sz, color = item.colors[2] or BLACK, life = 3.1 })
		end
		-- st.th[i] = angolo del segmento i (0 = dritto in su, 1 = a terra in avanti)
		local st = { rise = 0, th = {}, wave = 0 }
		for i = 1, N do
			st.th[i] = 0
		end
		local function put()
			local p = B + UP * 0.7 * sz
			for i = 1, N do
				if not segs[i].Parent then
					return
				end
				local a = st.th[i] * math.pi / 2
				p = p + (UP * math.cos(a) + d * math.sin(a)) * sp * st.rise
				segs[i].CFrame = CFrame.new(p)
				legs[i].CFrame = CFrame.lookAt(p, p + d) * CFrame.Angles(0, 0, math.sin(st.wave + i) * 0.6)
			end
		end
		S.anim(0.5, function(a)
			st.rise = S.ease.back(a)
			put()
		end)
		S.loop(function(dt, tt)
			if not segs[1].Parent or tt > 3 then
				return false
			end
			st.wave = st.wave + dt * 18
			put()
			return true
		end, 3.1)
		S.say(B + UP * (N * sp + 2), "TIC TIC TIC...", c, 0.9)
		-- fila di cerchi dove cadra'
		S.seq({ { 0.3, function()
			if not (S.alive(rec) and me.alive) then
				return
			end
			if t.alive then
				aimAt(S.ground(G.pos(t)))
			end
			for j = 1, 4 do
				S.warn(B + d * (N * sp * j / 4), 2.2, 0.9, c)
			end
			S.fx("line", { c = c, from = B + UP * 0.2, to = B + d * N * sp + UP * 0.2, w = 1.2 })
		end }, { 1.2, function()
			if not (S.alive(rec) and me.alive) then
				return
			end
			-- crolla come una frusta: prima la base, poi via via fino alla testa
			local seen, landed = {}, {}
			S.anim(0.55, function(a)
				for i = 1, N do
					st.th[i] = math.clamp(a * 1.7 - (i - 1) / N * 0.7, 0, 1)
					if st.th[i] >= 1 and not landed[i] then
						landed[i] = true
						local q = S.ground(segs[i].Position)
						if i % 2 == 1 and i < N then
							S.show("label", q + UP * 3, { tx = "TA!", c = c1, size = 0.6 })
						end
						if i < N then
							local _, list = S.hit(me, q, 1.8 * sz, 4 * k, { knock = 6, fx = item.fx, bag = rec, skip = seen })
							for j = 1, #(list or {}) do
								seen[list[j].u] = true
							end
						end
					end
				end
				put()
			end, function()
				if not (S.alive(rec) and segs[N].Parent) then
					return
				end
				local q = S.ground(segs[N].Position)
				print("DBGMP tip", q, "t", G.pos(t), "alive", t.alive, "me", me.pos, "B", B, "sp", sp)
				S.show("label", q + UP * 5, { tx = "TUM!", c = c, size = 1.3 })
				S.fx("quake", { pos = q, r = 4 })
				S.hit(me, q, 3.5, 6 * k, { knock = 25, up = 20, stun = 0.5, fx = item.fx, bag = rec })
			end)
		end }, { 2.4, function()
			for i = 1, N do
				if segs[i].Parent then
					S.fade(segs[i], 0.5)
					S.fade(legs[i], 0.5)
				end
			end
			me.torre = nil
		end } })
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 20,
				pause = 2.6,
				next = G.now() + 0.5,
				fn = function(me, t)
					return rear(me, t, rec)
				end,
			}
		end,
	}
end
