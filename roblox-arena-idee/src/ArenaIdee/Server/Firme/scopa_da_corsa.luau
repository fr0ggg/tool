-- SCOPA DA CORSA (stella L, mount): la scopa piu' veloce del mondo carica bruciando l'aria come sempre.
-- Ogni tanto inchioda, "GUARDATE CHE NUMERO!", e fa il GIRO DELLA RUOTA sopra il nemico: un looping in
-- verticale che passa radente sulla sua testa (cerchio d'avviso) e lascia nel cielo un anello di fiamme
-- arancioni ritto in piedi. "CERCHIO DI FUOCO!": l'anello traballa e cade disteso attorno a lui, "WHOOSH!",
-- con una vampata che lo fa saltare. La scopa atterra di lato e si inchina: "APPLAUSI, PREGO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FIRE = Color3.fromRGB(255, 130, 30)
	local GOLD = Color3.fromRGB(255, 210, 70)
	local N = 10
	local R = 5

	local function looping(me, t, rec)
		local model = me.model
		if me.looping or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cF = item.colors[3] or FIRE
		local c = G.fxColor(item.fx, cF)
		me.looping = true
		S.hold(me, 3.4)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		me.facing = d
		local h0 = me.hover or 0
		local C = P + UP * (R + 0.6)
		local flames = {}
		for i = 1, N do
			flames[i] = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = (i % 2 == 0) and GOLD or c, neon = true, transp = 1, life = 3.2 })
		end
		local st = { tip = 0, lit = {} }
		local side = Vector3.new(-d.Z, 0, d.X)
		-- punto i dell'anello: ritto sopra il nemico (looping), poi disteso per terra attorno a lui
		local function ringPoint(i)
			local th = (i / N) * math.pi * 2
			local up = C + d * (math.sin(th) * R) - UP * (math.cos(th) * R)
			local flat = P + (d * math.sin(th) + side * math.cos(th)) * R + UP * 0.4
			return up:Lerp(flat, st.tip)
		end
		S.loop(function(dt, tt)
			if not flames[1].Parent then
				return false
			end
			for i = 1, N do
				local f = flames[i]
				if st.lit[i] then
					f.Transparency = 0.1
					local s = 1.1 + 0.3 * math.sin(tt * 16 + i)
					f.Size = Vector3.new(s, s, s)
					f.CFrame = CFrame.new(ringPoint(i) + UP * 0.3)
				end
			end
			return true
		end, 3.2)
		S.say(model, "GUARDATE CHE NUMERO!", GOLD, 0.8)
		local start = S.ground(P - d * R)
		local p0 = S.ground(me.pos)
		S.anim(0.45, function(a)
			if me.alive then
				me.pos = p0:Lerp(start, a)
				me.hover = h0 + (R + 0.6 - h0) * a
			end
		end)
		S.warn(P, 3.5, 0.85, c)
		S.seq({
			{ 0.45, function()
				S.anim(1.2, function(a)
					if not me.alive then
						return
					end
					local th = -math.pi / 2 + a * math.pi * 2
					local q = C + d * (math.sin(th) * R) - UP * (math.cos(th) * R)
					me.pos = S.ground(q)
					me.hover = math.max(0.4, q.Y - me.pos.Y)
					local i = math.floor(((th / (math.pi * 2)) % 1) * N + 0.5)
					st.lit[(i == 0) and N or i] = true
				end, function()
					for i = 1, N do
						st.lit[i] = true
					end
				end)
			end },
			{ 0.85, function()
				if me.alive and S.alive(rec) then
					S.show("label", P + UP * 6, { tx = "ZIUUUM!", c = GOLD, size = 0.9 })
					S.hit(me, P, 3.5, 4 * k, { knock = 10, burn = 1, fx = item.fx, bag = rec })
				end
			end },
			{ 1.65, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.say(P + UP * 13, "CERCHIO DI FUOCO!", c, 0.8)
				S.warn(P, R + 1, 0.8, c)
				local from = S.ground(me.pos)
				local to = S.ground(P - d * (R + 3))
				local hh = me.hover or 0
				S.anim(0.4, function(a)
					if me.alive then
						me.pos = from:Lerp(to, a)
						me.hover = hh + (h0 - hh) * a
					end
				end)
			end },
			{ 2.05, function()
				S.anim(0.4, function(a)
					st.tip = a * a
				end)
			end },
			{ 2.45, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 7, { tx = "WHOOSH!", c = c, size = 1.4 })
				S.fx("blast", { c = c, pos = P, r = R + 1 })
				S.hit(me, P, R + 1, 7 * k, { knock = 12, up = 14, burn = 1.5, fx = item.fx, bag = rec })
			end },
			{ 2.8, function()
				for i = 1, N do
					S.fade(flames[i], 0.35)
				end
				if me.alive then
					S.say(model, "APPLAUSI, PREGO!", GOLD, 0.6)
				end
			end },
			{ 3.4, function()
				me.hover = h0
				me.looping = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 7, range = 32, pause = 3.2, next = G.now() + 0.4, fn = function(me, t)
				return looping(me, t, rec)
			end }
		end,
	}
end
