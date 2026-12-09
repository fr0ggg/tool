-- STELLA BINARIA (stella L, summon): le due stelline gemelle che sparano luce restano. Ogni tanto pero'
-- gridano "PING-PONG STELLARE!": due stelline con la racchetta volano ai lati del nemico, a terra si
-- accende la riga del tavolo (l'avviso) e si passano una pallina di luce sempre piu' veloce, "PING!",
-- "PONG!", "PING!", che lo colpisce a ogni passaggio. Poi la pallina sale in alto (cerchio d'avviso) e
-- "SCHIACCIATA!": piomba su di lui. Le gemelle festeggiano ballando una attorno all'altra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YEL = Color3.fromRGB(255, 220, 70)
	local SKY = Color3.fromRGB(110, 200, 255)
	local PAD = Color3.fromRGB(230, 60, 60)

	local function rally(me, target, rec)
		local u = S.owner(rec)
		if not (S.alive(rec) and u and u.alive and me.alive and me.model and target) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cA = item.colors[1] or YEL
		local cB = item.colors[2] or SKY
		local c = G.fxColor(item.fx, Color3.new(1, 1, 1))
		local P = S.ground(G.pos(target))
		local d = G.flatDir(me.pos, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local A = P + side * 7 + UP * 2.5
		local B = P - side * 7 + UP * 2.5
		local L = 3.3
		S.hold(me, 3)
		S.say(me.model, "PING-PONG STELLARE!", cA, 0.9)
		local stars = {
			S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = cA, neon = true, life = L }),
			S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = cB, neon = true, life = L }),
		}
		local pads = {
			S.part({ shape = "Cylinder", size = Vector3.new(0.25, 2.2, 2.2), color = item.colors[3] or PAD, life = L }),
			S.part({ shape = "Cylinder", size = Vector3.new(0.25, 2.2, 2.2), color = item.colors[3] or PAD, life = L }),
		}
		local ball = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = c, neon = true, transp = 1, life = L })
		local st = { p = { me.pos + UP * 3, me.pos + UP * 3 }, b = A, spin = 0 }
		S.loop(function()
			if not ball.Parent then
				return false
			end
			for i = 1, 2 do
				stars[i].CFrame = CFrame.new(st.p[i])
				local toward = (i == 1) and -side or side
				pads[i].CFrame = CFrame.lookAt(st.p[i] + toward * 1.1, st.p[i] + toward * 2) * CFrame.Angles(0, math.pi / 2, 0)
			end
			ball.CFrame = CFrame.new(st.b)
			return S.alive(rec)
		end, L)
		local fromA, fromB = st.p[1], st.p[2]
		S.anim(0.4, function(a)
			st.p[1] = fromA:Lerp(A, a) + UP * 3 * math.sin(a * math.pi)
			st.p[2] = fromB:Lerp(B, a) + UP * 3 * math.sin(a * math.pi)
		end, function()
			ball.Transparency = 0
		end)
		S.part({ size = Vector3.new(1.4, 0.06, 14), color = c, neon = true, transp = 0.55, life = 1.8, cf = S.face(P + UP * 0.06, side) })
		S.warn(P, 2.5, 1.2, c)
		-- tre passaggi sempre piu' veloci
		local legs = { { A, B, 0.5, "PING!" }, { B, A, 0.36, "PONG!" }, { A, B, 0.28, "PING!" } }
		local t0 = 0.6
		for n = 1, 3 do
			local leg = legs[n]
			G.after(t0, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local seen, last = {}, leg[1]
				S.show("label", leg[1] + UP * 2.5, { tx = leg[4], c = (n == 2) and cB or cA, size = 0.9 })
				S.anim(leg[3], function(a)
					st.b = leg[1]:Lerp(leg[2], a) + UP * 1.2 * math.sin(a * math.pi)
					if u.alive and S.alive(rec) then
						S.sweep(u, last, st.b, 1.8, 3 * k, { knock = 6, fx = item.fx, bag = rec }, seen)
					end
					last = st.b
				end)
			end, "stella_binaria")
			t0 = t0 + leg[3]
		end
		-- la schiacciata
		G.after(t0, function()
			if not (S.alive(rec) and u.alive) then
				return
			end
			S.warn(P, 3.5, 0.7, cA)
			S.say(P + UP * 9, "SCHIACCIATA!", cB, 0.8)
			local from = st.b
			S.anim(0.35, function(a)
				st.b = from:Lerp(P + UP * 12, a)
			end, function()
				S.anim(0.3, function(a)
					st.b = (P + UP * 12):Lerp(P + UP * 0.6, a * a)
				end, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 5, { tx = "SMASH!", c = c, size = 1.3 })
					S.show("sparkle", P + UP, { c = cA, c2 = cB, n = 12 })
					S.hit(u, P, 3.5, 9 * k, { knock = 14, up = 14, stun = 0.5, fx = item.fx, bag = rec })
					S.remove(ball)
					-- le gemelle ballano una attorno all'altra
					local mid = P + UP * 6
					S.anim(0.7, function(a)
						local ang = a * math.pi * 4
						local off = Vector3.new(math.cos(ang), 0, math.sin(ang)) * 1.6
						st.p[1] = mid + off
						st.p[2] = mid - off
					end, function()
						for i = 1, 2 do
							S.fade(stars[i], 0.3)
							S.fade(pads[i], 0.3)
						end
					end)
				end)
			end)
		end, "stella_binaria")
		return true
	end

	return {
		onUnit = function(u, rec)
			rec.sbN = (rec.sbN or 0) + 1
			if rec.sbN ~= 1 then
				return
			end
			u.special = {
				every = 7,
				range = 40,
				pause = 3,
				next = G.now() + 0.5,
				fn = function(me, t)
					return rally(me, t, rec)
				end,
			}
		end,
	}
end
