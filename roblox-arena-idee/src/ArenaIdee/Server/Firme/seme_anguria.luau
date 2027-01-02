-- SEME DI ANGURIA (stella Q, shoot): ptu ptu! i semini a raffica restano. Al primo tiro e poi ogni otto
-- parte la GARA DI SPUTO DEI SEMI dell'estate: per terra si srotola il metro giallo fino al nemico. Primo
-- semino: "4 METRI...". Secondo: "7 METRI!". Poi un respirone e "PTUUU!": il semone vola fino ai piedi del
-- nemico (il cerchio e' l'avviso), "NUOVO RECORD!". Ma il seme e' ancora buono: in un attimo germoglia,
-- un'ANGURIA cresce sotto di lui e lo solleva, "CRESCE CRESCE!", poi si spacca: "CRAC! FETTE PER TUTTI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(30, 25, 20)
	local TAPE = Color3.fromRGB(250, 210, 40)
	local RIND = Color3.fromRGB(40, 130, 50)
	local PULP = Color3.fromRGB(240, 70, 80)

	local function contest(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not (e and u.root) then
			return
		end
		w.semeT = G.now() + 3.4
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or BLACK
		local c = G.fxColor(item.fx, PULP)
		local P = S.ground(G.pos(e))
		local A = S.ground(G.pos(u))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local dist = math.max(6, Vector3.new(P.X - A.X, 0, P.Z - A.Z).Magnitude)
		local L = 3.3
		local tape = S.part({ size = Vector3.new(0.9, 0.08, 0.1), color = TAPE, life = L })
		local melon = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = RIND, transp = 1, life = L })
		local stripe = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 0.42, 0.42), color = Color3.fromRGB(25, 85, 35), transp = 1, life = L })
		local st = { len = 0.1, m = 0.4, lift = 0 }
		S.loop(function(dt, t)
			if not tape.Parent then
				return false
			end
			local mid = A + d * (1 + st.len / 2) + UP * 0.08
			tape.Size = Vector3.new(0.9, 0.08, st.len)
			tape.CFrame = CFrame.lookAt(mid, mid + d)
			local s = st.m
			melon.Size = Vector3.new(s, s * 0.85, s)
			melon.CFrame = CFrame.new(P + UP * (s * 0.42 - 0.2 + st.lift))
			stripe.Size = Vector3.new(s * 0.3, s * 0.88, s * 0.88)
			stripe.CFrame = melon.CFrame * CFrame.Angles(0, 0, math.pi / 2)
			return u.alive
		end, L)
		S.say(G.pos(u) + UP * 5, "GARA DI SPUTO!", TAPE, 0.6)
		S.anim(0.4, function(a)
			st.len = 0.1 + (dist + 1) * S.ease.out(a)
		end)
		local function spit(frac, size, time, txt, big)
			local from = G.pos(u) + UP * 2 + d
			local to = (frac >= 1) and (P + UP * 0.3) or S.ground(A + d * (dist * frac)) + UP * 0.3
			local seed = S.part({ shape = "Ball", size = Vector3.new(size * 0.6, size * 0.4, size), color = cS, cf = CFrame.new(from), life = time + 0.8 })
			S.fly(seed, from, to, time, big and 7 or 3, function()
				S.show("label", to + UP * 3, { tx = txt, c = big and PULP or TAPE, size = big and 1.2 or 0.8 })
				S.fx("poof", { c = Color3.fromRGB(200, 180, 140), pos = to, r = big and 2 or 1 })
				if big then
					S.remove(seed, 0.1)
				end
			end)
		end
		S.seq({
			{ 0.45, function()
				S.say(G.pos(u) + UP * 5, "PTU!", cS, 0.3)
				spit(0.4, 0.6, 0.35, "4 METRI...")
			end },
			{ 0.95, function()
				S.say(G.pos(u) + UP * 5, "PTU!", cS, 0.3)
				spit(0.7, 0.6, 0.35, "7 METRI!")
				S.warn(P, 3.5, 1.35, c)
			end },
			{ 1.3, function()
				S.say(G.pos(u) + UP * 5, "PTUUU!", PULP, 0.5)
				spit(1, 1.2, 0.5, "NUOVO RECORD!", true)
			end },
			{ 1.8, function()
				if not u.alive then
					return
				end
				S.hit(u, P, 3.5, 4 * k, { stun = 0.4, fx = item.fx, bag = bag })
				melon.Transparency = 0
				stripe.Transparency = 0
				S.say(P + UP * 6, "CRESCE CRESCE!", RIND, 0.5)
				S.anim(0.45, function(a)
					st.m = 0.4 + 4.6 * S.ease.back(a)
				end)
			end },
			{ 2.2, function()
				if not u.alive then
					return
				end
				S.anim(0.3, function(a)
					st.lift = 2.5 * math.sin(a * math.pi)
				end)
				S.hit(u, P, 3.5, 7 * k, { up = 26, knock = 6, fx = item.fx, bag = bag })
			end },
			{ 2.7, function()
				S.show("label", P + UP * 6, { tx = "CRAC! FETTE PER TUTTI!", c = PULP, size = 1 })
				S.show("confetti", P + UP * 3, { c = PULP, c2 = RIND, n = 12 })
				melon.Color = PULP
				S.fade(melon, 0.4)
				S.fade(stripe, 0.3)
				S.fade(tape, 0.4)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 8 ~= 1 or G.now() < (w.semeT or 0) then
				return
			end
			contest(ps, item, w)
		end,
	}
end
