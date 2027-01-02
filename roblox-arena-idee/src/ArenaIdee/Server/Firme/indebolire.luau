-- INDEBOLIRE (stella T, beam): il raggio che rimpicciolisce e rallenta resta. Al primo colpo e poi ogni tre,
-- dal petto del nemico salta fuori la sua FORZA in persona: un omino lilla tutto muscoli con la valigia.
-- "BASTA, VADO IN FERIE!": balza fuori dandogli una spinta, "BOING!". Poi si gira e gli rilancia il suo
-- manubrio, "TIENI, NON MI SERVE!" (il cerchio avvisa dove cade): "TUNK!". E se ne va a passo di marcia
-- verso di te: "ARRIVO, CAPO!". Lui resta lento e mogio.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREY = Color3.fromRGB(165, 165, 175)
	local LILAC = Color3.fromRGB(190, 150, 230)
	local IRON = Color3.fromRGB(55, 55, 65)
	local CASE = Color3.fromRGB(170, 110, 60)

	local function leave(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cA = item.colors[2] or LILAC
		local cB = item.colors[1] or GREY
		local c = G.fxColor(item.fx, cA)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local L = 3
		local body = S.part({ size = Vector3.new(1.4, 1.2, 0.7), color = cA, neon = true, life = L })
		local head = S.part({ shape = "Ball", size = Vector3.new(0.75, 0.75, 0.75), color = cA, life = L })
		local armL = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = cA, life = L })
		local armR = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = cA, life = L })
		local case = S.part({ size = Vector3.new(0.9, 0.7, 0.3), color = CASE, mat = "Fabric", life = L })
		local bar = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 0.18, 0.18), color = IRON, mat = "Metal", life = L })
		local w1 = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = IRON, mat = "Metal", life = L })
		local w2 = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = IRON, mat = "Metal", life = L })
		-- pos: piedi dell'omino; face: dove guarda; bell: dove sta il manubrio (nil = in mano)
		local st = { pos = G.pos(e), face = -d, bell = nil, hop = 0 }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local bob = st.hop * math.abs(math.sin(t * 12)) * 0.5
			local cf = CFrame.lookAt(st.pos + UP * (0.9 + bob), st.pos + UP * (0.9 + bob) + st.face)
			body.CFrame = cf
			head.CFrame = cf * CFrame.new(0, 1, 0)
			armL.CFrame = cf * CFrame.new(-0.95, 0.35, 0)
			armR.CFrame = cf * CFrame.new(0.95, 0.35, 0)
			case.CFrame = cf * CFrame.new(-1.1, -0.4, 0)
			local bc = st.bell or (cf * CFrame.new(1.1, 0.9, 0))
			bar.CFrame = bc
			w1.CFrame = bc * CFrame.new(-0.8, 0, 0)
			w2.CFrame = bc * CFrame.new(0.8, 0, 0)
			return true
		end, L)
		local out = S.ground(P - d * 2.5)
		S.warn(P, 3, 0.6, c)
		S.say(body, "BASTA, VADO IN FERIE!", cA, 0.8)
		local p0 = st.pos
		S.anim(0.6, function(a)
			st.pos = p0:Lerp(out, a) + UP * 3 * 4 * a * (1 - a)
		end)
		local T
		S.seq({
			{ 0.6, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "BOING!", c = cA, size = 1 })
				S.hit(u, P, 3, 3 * k, { knock = 10, slow = 1.5, fx = item.fx, bag = w })
				st.face = d
			end },
			{ 1.0, function()
				if not u.alive then
					return
				end
				T = S.ground(e.alive and G.pos(e) or P)
				S.say(body, "TIENI, NON MI SERVE!", cB, 0.7)
				S.warn(T, 2.8, 0.6, c)
				local from = (CFrame.lookAt(st.pos, st.pos + st.face) * CFrame.new(1.1, 1.8, 0)).Position
				S.anim(0.6, function(a)
					st.bell = CFrame.new(from:Lerp(T + UP * 0.4, a) + UP * 4 * 4 * a * (1 - a)) * CFrame.Angles(0, a * 3, a * 5)
				end)
			end },
			{ 1.6, function()
				if not (T and u.alive) then
					return
				end
				S.show("label", T + UP * 5, { tx = "TUNK!", c = cA, size = 1.2 })
				S.fx("thud", { pos = T, r = 2.5 })
				S.hit(u, T, 2.8, 6 * k, { knock = 6, stun = 0.5, slow = 1.5, fx = item.fx, bag = w })
				if e.alive then
					S.status(e, "slow", 2, 0.5, u)
				end
				S.fade(bar, 0.5)
				S.fade(w1, 0.5)
				S.fade(w2, 0.5)
			end },
			{ 1.75, function()
				-- a passo di marcia verso di te
				st.hop = 1
				local a0 = st.pos
				S.anim(0.9, function(a)
					local home = u.alive and S.ground(G.pos(u) + d * 1.5) or a0
					local dv = Vector3.new(home.X - a0.X, 0, home.Z - a0.Z)
					if dv.Magnitude > 0.1 then
						st.face = dv.Unit
					end
					st.pos = a0:Lerp(home, a)
				end, function()
					st.hop = 0
					if u.alive then
						S.say(body, "ARRIVO, CAPO!", cA, 0.6)
						S.show("sparkle", G.pos(u), { c = cA, n = 8 })
					end
				end)
			end },
			{ 2.75, function()
				S.fade(body, 0.25)
				S.fade(head, 0.25)
				S.fade(armL, 0.25)
				S.fade(armR, 0.25)
				S.fade(case, 0.25)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() - (w.debT or -10) < 3 then
				return
			end
			w.debT = G.now()
			leave(ps, item, w)
		end,
	}
end
