-- MULTIGIOCATORE (stella O, summon): il giocatore due entra e combatte al tuo fianco, come sempre. Ogni tanto
-- pero' alza le braccia e grida "SCHERMO DIVISO!": sopra di lui compare "P2" e per terra si accende una
-- lunga riga fino al nemico (e' l'avviso). Dal cielo cala la LINEA DI LUCE che divide lo schermo in due e
-- taglia la corsia: "ZAC!". Poi le due meta' dello schermo si richiudono sul nemico da destra e da sinistra
-- (il cerchio avvisa): "SCHERMO UNITO!", e lui resta stordito in mezzo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 245, 255)

	local function split(me, t, rec)
		local u = S.owner(rec)
		local model = me.model
		if not (S.alive(rec) and u and u.alive and model and model.Parent and t and t.alive) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cB = item.colors[1] or Color3.fromRGB(50, 110, 255)
		local cR = item.colors[2] or Color3.fromRGB(235, 50, 60)
		local c = G.fxColor(item.fx, WHITE)
		S.hold(me, 2.4)
		local A = S.ground(me.pos)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		me.facing = d
		local reach = (P - A).Magnitude + 6
		local mid = A + d * (reach / 2)
		local L = 2.5
		local lane = S.part({ size = Vector3.new(1.6, 0.08, reach), color = c, neon = true, transp = 0.5, cf = S.face(mid + UP * 0.06, d), life = 1.0 })
		local sheet = S.part({ size = Vector3.new(0.3, 9, reach), color = c, neon = true, transp = 0.35, life = L })
		local halves = {}
		for i = 1, 2 do
			halves[i] = S.part({ size = Vector3.new(0.4, 6, 5), color = (i == 1) and cB or cR, neon = true, transp = 0.3, life = L })
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local st = { y = 22, gap = 9, Q = P, cl = false }
		S.loop(function()
			if not (sheet.Parent and S.alive(rec)) then
				return false
			end
			sheet.CFrame = S.face(mid + UP * (4.5 + st.y), d)
			for i = 1, 2 do
				local s = (i == 1) and 1 or -1
				halves[i].CFrame = S.face(st.Q + side * s * st.gap + UP * (st.cl and 3 or 40), d)
			end
			return true
		end, L)
		S.pose(model, "ArmL", CFrame.Angles(0, 0, -2.6), 0.2)
		S.pose(model, "ArmR", CFrame.Angles(0, 0, 2.6), 0.2)
		S.say(model, "SCHERMO DIVISO!", cB, 0.7)
		S.show("holo", model, { tx = "P2", c = cR })
		S.warn(P, 2.2, 0.8, c)
		S.seq({
			{ 0.6, function()
				S.anim(0.2, function(a)
					st.y = 22 * (1 - a * a)
				end)
			end },
			{ 0.8, function()
				if not (S.alive(rec) and u.alive and me.alive) then
					return
				end
				S.show("label", P + UP * 7, { tx = "ZAC!", c = c, size = 1.3 })
				S.shake(P, 0.4)
				S.line(me, A, A + d * reach, 1.8, 8 * k, { knock = 18, fx = item.fx, bag = rec })
				S.pose(model, "ArmL", CFrame.new(), 0.3)
				S.pose(model, "ArmR", CFrame.new(), 0.3)
			end },
			{ 1.1, function()
				S.fade(sheet, 0.25)
				if not (S.alive(rec) and t.alive) then
					return
				end
				st.Q = S.ground(G.pos(t))
				st.cl = true
				S.warn(st.Q, 3, 0.7, c)
				S.anim(0.7, function(a)
					st.gap = 9 - 8.3 * a * a
				end)
			end },
			{ 1.8, function()
				if not (S.alive(rec) and u.alive and me.alive) then
					return
				end
				S.show("label", st.Q + UP * 7, { tx = "SCHERMO UNITO!", c = cB, size = 1.1 })
				S.show("flash", st.Q, { c = WHITE, r = 10 })
				S.hit(me, st.Q, 3, 6 * k, { knock = 6, stun = 0.6, fx = item.fx, bag = rec })
			end },
			{ 2.0, function()
				S.fade(halves[1], 0.3)
				S.fade(halves[2], 0.3)
				if lane.Parent then
					S.remove(lane)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			u.special = {
				every = 7,
				range = 34,
				pause = 2.4,
				next = G.now() + 0.4,
				fn = function(me, t)
					return split(me, t, rec)
				end,
			}
		end,
	}
end
