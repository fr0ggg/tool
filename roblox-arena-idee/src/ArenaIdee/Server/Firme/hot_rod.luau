-- HOT ROD (stella J, mount): il hot rod corre e lascia le fiamme come sempre. Ogni tanto inchioda e
-- sgasa "VROOM VROOM!": le FIAMME DIPINTE sulle fiancate si accendono, si scollano come adesivi ("SCOLLA!")
-- e scendono a terra. Poi strisciano come due serpenti di fuoco sulle corsie curve segnate a terra, una a
-- destra e una a sinistra, e si incontrano proprio sul nemico: "FIAMMATA!". "LE RIDIPINGO DOPO!"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FIRE = Color3.fromRGB(255, 120, 30)
	local N = 5

	local function bez(A, C, P, a)
		local b = 1 - a
		return A * (b * b) + C * (2 * b * a) + P * (a * a)
	end

	local function decals(me, t, rec)
		local model = me.model
		if me.adesivi or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or FIRE)
		me.adesivi = true
		me.dash = nil
		S.hold(me, 2.4)
		local O = S.ground(me.pos)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		me.facing = d
		local side = Vector3.new(-d.Z, 0, d.X)
		local snakes = {}
		for i = 1, 2 do
			local s = (i == 1) and 1 or -1
			local A = O + side * (3 * s)
			local C = (O + P) / 2 + side * (7 * s)
			snakes[i] = { s = s, A = A, C = C, seen = {},
				p = S.part({ shape = "Wedge", size = Vector3.new(0.3, 1.2, 3.2), color = c, neon = true, life = 2.6, cf = S.face(O + side * (1.7 * s) + UP * 1.6, d) }) }
		end
		S.say(model, "VROOM VROOM!", c, 0.7)
		S.show("smoke", O - d * 3, { c = Color3.fromRGB(60, 60, 60), n = 4 })
		-- la carrozzeria trema mentre sgasa
		S.anim(0.4, function(a)
			if me.alive then
				me.pos = S.ground(O + side * (math.sin(a * 60) * 0.15))
			end
		end)
		-- gli adesivi si scollano e cadono a terra
		G.after(0.4, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			S.say(model, "SCOLLA!", c, 0.5)
			S.warn(P, 3.6, 1.3, c)
			for i = 1, 2 do
				local q = snakes[i]
				local p0 = q.p.CFrame
				S.anim(0.3, function(a)
					if q.p.Parent then
						q.p.CFrame = p0:Lerp(S.face(q.A + UP * 0.4, d), a) * CFrame.Angles(0, 0, a * q.s * 1.4)
					end
				end)
				-- corsia curva a terra (l'avviso)
				for j = 1, N do
					local a = j / (N + 1)
					local p1, p2 = bez(q.A, q.C, P, a - 0.08), bez(q.A, q.C, P, a + 0.08)
					S.part({ size = Vector3.new(1.4, 0.1, (p2 - p1).Magnitude + 0.4), cf = CFrame.lookAt((p1 + p2) / 2 + UP * 0.08, (p1 + p2) / 2 + UP * 0.08 + (p2 - p1)), color = c, neon = true, transp = 0.5, life = 1.3 })
				end
			end
		end, "hot rod scolla")
		-- i serpenti di fuoco strisciano verso il nemico
		G.after(1, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			for i = 1, 2 do
				local q = snakes[i]
				local last = q.A
				S.anim(0.7, function(a)
					if not (q.p.Parent and me.alive) then
						return
					end
					local cur = bez(q.A, q.C, P, a)
					local nxt = bez(q.A, q.C, P, math.min(1, a + 0.05))
					local wig = Vector3.new(-(nxt - cur).Z, 0, (nxt - cur).X)
					if wig.Magnitude > 0.01 then
						wig = wig.Unit * math.sin(a * 30) * 0.5
					end
					q.p.CFrame = CFrame.lookAt(cur + wig + UP * 0.6, nxt + UP * 0.6)
					S.sweep(me, last + UP, cur + UP, 1.4, 2 * k, { knock = 6, burn = 1, fx = item.fx, bag = rec }, q.seen)
					last = cur
				end)
			end
		end, "hot rod serpenti")
		G.after(1.7, function()
			for i = 1, 2 do
				S.fade(snakes[i].p, 0.3)
			end
			if not (me.alive and S.alive(rec)) then
				return
			end
			S.show("label", P + UP * 6, { tx = "FIAMMATA!", c = c, size = 1.3 })
			S.show("spot", P, { c = c, r = 3 })
			S.boom(me, P, 3.6, 9 * k, { knock = 25, up = 10, burn = 2, fx = item.fx, bag = rec, c = c })
			S.say(model, "LE RIDIPINGO DOPO!", item.colors[1] or c, 0.8)
		end, "hot rod fiammata")
		G.after(2.4, function()
			me.adesivi = nil
		end, "hot rod fine")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 7, range = 32, pause = 2.2, next = G.now() + 0.4, fn = function(me, t)
				return decals(me, t, rec)
			end }
		end,
	}
end
