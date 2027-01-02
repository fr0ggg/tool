-- ALLENATORE (stella K, buff): fischio e "forza, salta!": tutta la squadra salta come grilli, come sempre.
-- In piu' il mister guarda la lavagnetta, "PRRRIT!", e accanto al nemico si alza il TABELLONE DEI CAMBI
-- col numero rosso che lampeggia, mentre sotto i suoi piedi si disegna una X di gesso (l'avviso).
-- "CAMBIO!": una panchina sfreccia rasoterra e se lo carica di peso, "IN PANCHINA!", sbalzandolo via.
-- Il mister batte le mani: "BRAVI TUTTI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CHALK = Color3.fromRGB(245, 245, 240)
	local BOARD = Color3.fromRGB(30, 30, 36)
	local LED = Color3.fromRGB(255, 50, 40)
	local BENCH = Color3.fromRGB(40, 110, 200)

	local function sub(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or LED
		local cB = item.colors[2] or BENCH
		local c = G.fxColor(item.fx, cR)
		local A = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3
		-- lavagnetta del mister e X di gesso
		local clip = S.part({ size = Vector3.new(1.4, 1.9, 0.12), color = Color3.fromRGB(150, 110, 70), life = 1.6, cf = S.face(A + d * 2 + UP * 3, -d) * CFrame.Angles(-0.4, 0, 0) })
		local x1 = S.part({ size = Vector3.new(0.5, 0.08, 4.5), color = CHALK, life = 2, cf = CFrame.new(P + UP * 0.05) * CFrame.Angles(0, math.pi / 4, 0) })
		local x2 = S.part({ size = Vector3.new(0.5, 0.08, 4.5), color = CHALK, life = 2, cf = CFrame.new(P + UP * 0.05) * CFrame.Angles(0, -math.pi / 4, 0) })
		-- tabellone dei cambi
		local pole = S.part({ size = Vector3.new(0.3, 4, 0.3), color = BOARD, life = L })
		local board = S.part({ size = Vector3.new(3, 2, 0.3), color = BOARD, life = L })
		local num = S.part({ size = Vector3.new(2.2, 1.3, 0.1), color = cR, neon = true, life = L })
		-- panchina
		local seat = S.part({ size = Vector3.new(1.4, 0.35, 6), color = cB, life = L })
		local back = S.part({ size = Vector3.new(0.3, 1.3, 6), color = cB, life = L })
		local legA = S.part({ size = Vector3.new(1.2, 1, 0.35), color = BOARD, life = L })
		local legB = S.part({ size = Vector3.new(1.2, 1, 0.35), color = BOARD, life = L })
		local Q = P - side * 4 + d * 1
		local st = { by = -4, bp = P + side * 16 }
		S.loop(function(dt, t)
			if not board.Parent then
				return false
			end
			local bc = S.face(Q + UP * st.by, -d)
			pole.CFrame = bc * CFrame.new(0, 2, 0)
			board.CFrame = bc * CFrame.new(0, 4.6, 0)
			num.CFrame = bc * CFrame.new(0, 4.6, -0.2)
			num.Transparency = (math.floor(t * 6) % 2 == 0) and 0 or 0.7
			local sc = S.face(st.bp, d)
			seat.CFrame = sc * CFrame.new(0, 1.1, 0)
			back.CFrame = sc * CFrame.new(0.6, 1.9, 0)
			legA.CFrame = sc * CFrame.new(0, 0.5, 2.4)
			legB.CFrame = sc * CFrame.new(0, 0.5, -2.4)
			return true
		end, L)
		S.say(clip, "SCHEMA!", cB, 0.7)
		S.show("label", A + UP * 6, { tx = "PRRRIT!", c = CHALK, size = 0.9 })
		S.warn(P, 3, 1.4, c)
		S.anim(0.35, function(a)
			st.by = -4 + 4 * S.ease.back(a)
		end)
		S.say(num, "OUT", cR, 1.1)
		S.seq({
			{ 1.2, function()
				S.show("label", Q + UP * 7.5, { tx = "CAMBIO!", c = cR, size = 1.2 })
				local from, to = P + side * 16, P - side * 9
				local seen = {}
				local prev = from
				S.anim(0.45, function(a)
					st.bp = from:Lerp(to, a)
					if u.alive then
						S.sweep(u, prev + UP, st.bp + UP, 2.4, 9 * k, { knock = 26, up = 14, stun = 0.4, fx = item.fx, bag = bag }, seen)
					end
					prev = st.bp
				end)
				S.show("smoke", P + side * 6, { c = CHALK, r = 3 })
			end },
			{ 1.6, function()
				S.show("label", P + UP * 6, { tx = "IN PANCHINA!", c = cB, size = 1.1 })
				S.fade(x1, 0.3)
				S.fade(x2, 0.3)
			end },
			{ 1.9, function()
				if u.alive then
					S.say(u.model, "BRAVI TUTTI!", cB, 0.8)
				end
				S.anim(0.5, function(a)
					st.by = -4.5 * a
				end)
				for _, p in ipairs({ seat, back, legA, legB }) do
					S.fade(p, 0.6)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				sub(ps, item)
			end, "allenatore")
		end,
	}
end
