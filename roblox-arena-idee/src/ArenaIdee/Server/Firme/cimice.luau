-- CIMICE (stella R, aura): la nuvola che resta li' a lungo resta, come sempre. In piu' la cimice mostra a tutti
-- perche' si chiama anche "insetto scudo": "SCUDETTO PRONTO!", si mette in piedi sul bordo del suo guscio
-- piatto e ROTOLA come una ruota fino al nemico, "TUNK!". Poi gli gira attorno ai piedi come un piattino che
-- balla, sempre piu' basso e sempre piu' veloce, "trr... TRRRR... TRRRRRRR!" (il cerchio e' l'avviso),
-- finche' si posa di colpo, "TAC!", e l'onda lo fa saltare. Si rimette sulle zampe e fa l'inchino: "TA-DA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(90, 160, 70)
	local BROWN = Color3.fromRGB(120, 85, 50)
	local DARK = Color3.fromRGB(40, 50, 35)

	local function roll(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or GREEN
		local cB = item.colors[2] or BROWN
		local c = G.fxColor(item.fx, cG)
		local L = 3.6
		local O = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local R = 1.7
		local shell = S.part({ shape = "Cylinder", size = Vector3.new(0.5, R * 2, R * 2), color = cG, life = L })
		local belly = S.part({ shape = "Cylinder", size = Vector3.new(0.2, R * 1.8, R * 1.8), color = cB, life = L })
		local stripe = S.part({ size = Vector3.new(0.1, R * 1.9, 0.3), color = DARK, life = L })
		local head = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = DARK, life = L })
		local legs = {}
		for i = 1, 4 do
			legs[i] = S.part({ size = Vector3.new(0.9, 0.12, 0.12), color = DARK, life = L })
		end
		-- pos = centro, al = inclinazione (pi/2 = sul bordo, 0 = piatta), ph = giro del ballo, rot = rotolamento
		local st = { pos = O + side * 3 + UP * 0.4, al = 0, hd = side, rot = 0, bow = 0 }
		S.loop(function(dt, t)
			if not (shell.Parent and u.alive) then
				return false
			end
			local n = UP * math.cos(st.al) + st.hd * math.sin(st.al)
			local tv = UP:Cross(n)
			if tv.Magnitude < 0.05 then
				tv = d
			end
			local base = CFrame.fromMatrix(st.pos, n, tv.Unit) * CFrame.Angles(st.rot, 0, 0)
			shell.CFrame = base
			belly.CFrame = base * CFrame.new(-0.3, 0, 0)
			stripe.CFrame = base * CFrame.new(0.27, 0, 0)
			head.CFrame = base * CFrame.new(0.1 - st.bow * 0.3, R * 0.95, 0)
			for i = 1, 4 do
				local y = (i <= 2) and 0.7 or -0.7
				local z = (i % 2 == 0) and 0.8 or -0.8
				legs[i].CFrame = base * CFrame.new(-0.7, y, z) * CFrame.Angles(0, math.sin(t * 16 + i) * 0.5, 0)
			end
			return true
		end, L)
		S.say(shell, "SCUDETTO PRONTO!", cG, 0.6)
		-- in piedi sul bordo
		S.anim(0.3, function(a)
			st.al = (math.pi / 2) * a
			st.pos = O + side * 3 + UP * (0.4 + (R - 0.4) * a)
		end)
		local A = O + side * 3 + UP * R
		local B = P - d * 1.5 + UP * R
		G.after(0.35, function()
			if u.alive then
				S.warn(P, 3, 0.75, c)
				S.say(shell, "ROTOLOOO!", cG, 0.5)
			end
		end, "cimice avviso")
		G.after(0.4, function()
			st.hd = side
			local dist = (B - A).Magnitude
			S.anim(0.7, function(a)
				st.pos = A:Lerp(B, a)
				st.rot = -dist * a / R
			end, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "TUNK!", c = cG, size = 1 })
				S.hit(u, P, 3, 5 * k, { knock = 10, fx = item.fx, bag = bag })
			end)
		end, "cimice rotola")
		-- il piattino che balla attorno ai suoi piedi
		local words = { "trr...", "TRRRR...", "TRRRRRRR!" }
		G.after(1.15, function()
			if not u.alive then
				return
			end
			local from = st.pos
			local ph0 = math.atan2(side.Z, side.X)
			local flat = Vector3.new(from.X, P.Y, from.Z)
			local last = 0
			S.anim(1.15, function(a)
				local e2 = a * a
				local ph = ph0 + a * 10 + e2 * 22
				st.hd = Vector3.new(math.cos(ph), 0, math.sin(ph))
				st.al = (math.pi / 2) * (1 - e2 * 0.92)
				st.pos = flat:Lerp(P, math.min(1, a * 3)) + UP * (R * math.sin(st.al) + 0.15)
				local step = math.floor(a * 3)
				if step > last and step < 3 then
					last = step
					S.show("label", P + UP * (3.5 + step * 0.6), { tx = words[step + 1], c = cG, size = 0.6 + step * 0.2 })
				end
			end)
			S.show("label", P + UP * 3.5, { tx = words[1], c = cG, size = 0.5 })
		end, "cimice balla")
		local lock
		G.after(1.65, function()
			if not u.alive then
				return
			end
			lock = P
			S.warn(lock, 4, 0.7, c)
		end, "cimice avviso2")
		G.after(2.35, function()
			if not (u.alive and lock) then
				return
			end
			st.al = 0
			st.pos = P + UP * 0.3
			S.show("label", lock + UP * 5, { tx = "TAC!", c = cG, size = 1.3 })
			S.show("ring", lock + UP * 0.5, { c = cG, r = 4 })
			S.shake(lock, 0.3)
			S.hit(u, lock, 4, 7 * k, { knock = 18, up = 8, stun = 0.6, fx = item.fx, bag = bag })
		end, "cimice tac")
		G.after(2.75, function()
			S.anim(0.4, function(a)
				st.bow = math.sin(a * math.pi)
			end)
			S.say(shell, "TA-DA!", cG, 0.6)
		end, "cimice inchino")
		G.after(3.2, function()
			for _, p in ipairs({ shell, belly, stripe, head, legs[1], legs[2], legs[3], legs[4] }) do
				S.fade(p, 0.3)
			end
		end, "cimice via")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				roll(ps, item)
			end, "cimice")
		end,
	}
end
