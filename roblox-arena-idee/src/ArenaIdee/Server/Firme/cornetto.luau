-- CORNETTO (stella G, potere): la cura della colazione resta. In piu' davanti a te un cornetto gigante si
-- sdraia a pancia in su e diventa una RAMPA A U. Una ZOLLETTA DI ZUCCHERO su uno skateboard minuscolo ci
-- scende dentro e va su e giu', "SU!", "GIU'!", "SUUU!", sempre piu' in alto. All'ultima salita schizza fuori
-- dalla punta, fa una piroetta in aria, "OLLIE!", e atterra sul nemico (il cerchio dice dove): "ZUCCHERATO!",
-- tra una nuvola di zucchero che lo lascia appiccicoso e lento.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DOUGH = Color3.fromRGB(225, 165, 80)
	local CREAM = Color3.fromRGB(255, 235, 170)
	local SUGAR = Color3.fromRGB(250, 250, 255)
	local NB = 7
	local R = 4

	local function ramp(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = item.colors[1] or DOUGH
		local c2 = item.colors[2] or CREAM
		local fxc = G.fxColor(item.fx, c2)
		local e = S.enemy(u, 40)
		local P = S.ground(e and G.pos(e) or S.front(u, 14, ps.aim))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local L = 3.2
		local M = S.ground(G.pos(u)) + d * 4
		local function arc(phi, r)
			return M + d * (r * math.sin(phi)) + UP * (R - r * math.cos(phi))
		end
		-- il cornetto sdraiato: palle di pasta lungo l'arco, piu' grosse al centro
		local balls = {}
		for i = 1, NB do
			local phi = -1.25 + 2.5 * (i - 1) / (NB - 1)
			local w = 2.6 - math.abs(phi) * 0.9
			balls[i] = { phi = phi, p = S.part({ shape = "Ball", size = Vector3.new(w * 1.6, w, w), color = (i % 2 == 0) and c2 or c, mat = "Sand", life = L }) }
		end
		local cube = S.part({ size = Vector3.new(1, 1, 1), color = SUGAR, mat = "Sand", life = L })
		local board = S.part({ size = Vector3.new(0.9, 0.15, 1.8), color = Color3.fromRGB(230, 60, 90), life = L })
		local st = { grow = 0, phi = -0.6, free = nil, flip = 0 }
		S.loop(function()
			if not cube.Parent then
				return false
			end
			for i = 1, NB do
				local b = balls[i]
				if b.p.Parent then
					b.p.CFrame = S.face(arc(b.phi, R) - UP * (1 - st.grow) * 4, d) * CFrame.Angles(b.phi, 0, 0)
				end
			end
			local pos, tilt
			if st.free then
				pos = st.free
				tilt = st.flip
			else
				pos = arc(st.phi, R - 1.3)
				tilt = st.phi
			end
			local cf = S.face(pos, d) * CFrame.Angles(tilt, 0, 0)
			board.CFrame = cf
			cube.CFrame = cf * CFrame.new(0, 0.6, 0)
			return u.alive
		end, L)
		S.anim(0.25, function(a)
			st.grow = S.ease.back(a)
		end)
		S.say(M + UP * 6, "CHE CURVA!", c, 0.6)
		local function swing(a0, a1, word)
			S.say(cube, word, SUGAR, 0.3)
			S.anim(0.4, function(a)
				st.phi = a0 + (a1 - a0) * S.ease.inOut(a)
			end)
		end
		S.seq({
			{ 0.3, function()
				swing(-0.6, 0.8, "SU!")
			end },
			{ 0.7, function()
				swing(0.8, -1, "GIU'!")
			end },
			{ 1.1, function()
				swing(-1, 1.25, "SUUU!")
				if e and e.alive then
					P = S.ground(G.pos(e))
				end
				S.warn(P, 4, 1, fxc)
			end },
			{ 1.5, function()
				local from = arc(1.25, R - 1.3)
				st.free = from
				S.show("label", from + UP * 4, { tx = "OLLIE!", c = c2, size = 1 })
				S.anim(0.6, function(a)
					st.free = from:Lerp(P + UP * 0.6, a) + UP * math.sin(a * math.pi) * 6
					st.flip = 1.25 + a * math.pi * 2
				end)
			end },
			{ 2.1, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "ZUCCHERATO!", c = c2, size = 1.3 })
				S.show("props", P + UP, { mode = "cube", c = SUGAR, c2 = c2, n = 12, size = 0.4 })
				S.fx("poof", { c = SUGAR, pos = P + UP * 1.5, r = 4 })
				S.hit(u, P, 4, 9 * k, { knock = 14, up = 8, stun = 0.4, fx = item.fx, bag = bag })
				S.warn(P, 5, 0.55, fxc)
			end },
			{ 2.65, function()
				for i = 1, NB do
					S.fade(balls[i].p, 0.3)
				end
				S.fade(cube, 0.3)
				S.fade(board, 0.3)
				if not u.alive then
					return
				end
				S.show("smoke", P + UP, { c = SUGAR, n = 5 })
				local _, list = S.hit(u, P, 5, 3 * k, { knock = 4, fx = item.fx, bag = bag })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "slow", 1.5, 1, u)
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
			-- breve attesa: il tempo di trovare il nemico davanti
			G.after(0.2, function()
				ramp(ps, item)
			end, "cornetto")
		end,
	}
end
