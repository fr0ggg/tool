-- ROBOT PORTIERE (stella N, shield): lo scudo che rimanda indietro i colpi resta. In piu' alle tue spalle
-- si pianta una PORTA da calcio e davanti a te il robot portiere coi guantoni: "PARO TUTTO!". Afferra al
-- volo i proiettili nemici che arrivano ("PRESA!") e si tuffa su un pallone: "PARATA!". Poi lo sistema per
-- terra, la corsia verso il nemico si accende e "RINVIO!": un calcio esagerato che lo travolge (piu' forte
-- per ogni colpo preso). Il portiere esulta battendo i guantoni: "CHE PARATA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.new(1, 1, 1)

	local function keeper(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or Color3.fromRGB(60, 180, 80)
		local cK = item.colors[2] or Color3.fromRGB(30, 30, 35)
		local c = G.fxColor(item.fx, cG)
		local O = S.ground(G.pos(u))
		local e = S.enemy(u, 45)
		local d = e and G.flatDir(O, S.ground(G.pos(e))) or S.dir(u)
		if d.Magnitude < 0.1 then
			d = S.dir(u)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.4
		local G0 = O - d * 2.5
		for i = 1, 2 do
			S.part({ shape = "Cylinder", size = Vector3.new(5, 0.35, 0.35), color = WHITE, life = L, cf = CFrame.new(G0 + side * ((i == 1) and -4 or 4) + UP * 2.5) * CFrame.Angles(0, 0, math.pi / 2) })
		end
		S.part({ size = Vector3.new(8.3, 0.35, 0.35), color = WHITE, life = L, cf = S.face(G0 + UP * 5, d) })
		S.part({ size = Vector3.new(8, 5, 0.1), color = WHITE, transp = 0.75, mat = "Fabric", life = L, cf = S.face(G0 + UP * 2.5 - d * 1.2, d) })
		local body = S.part({ size = Vector3.new(1.8, 2.2, 1.2), color = cG, life = L })
		local head = S.part({ size = Vector3.new(1.3, 1.1, 1.1), color = cK, mat = "Metal", life = L })
		local gl = {}
		for i = 1, 2 do
			gl[i] = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = WHITE, life = L })
		end
		local ball = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = WHITE, life = L, cf = CFrame.new(O + d * 25 + UP * 0.7) })
		local K = O + d * 3
		local st = { off = 0, tilt = 0, arms = 0.6, caught = 0, catch = true }
		S.loop(function(dt, t)
			if not (body.Parent and u.alive) then
				return false
			end
			local sway = st.catch and math.sin(t * 6) * 0.8 or 0
			local f = S.face(K + side * (st.off + sway), d) * CFrame.Angles(0, 0, st.tilt)
			body.CFrame = f * CFrame.new(0, 1.9, 0)
			head.CFrame = f * CFrame.new(0, 3.6, 0)
			for i = 1, 2 do
				local s = (i == 1) and -1 or 1
				gl[i].CFrame = f * CFrame.new(s * (1.3 + st.arms * 0.4), 2.6 + st.arms * 1.4, -0.4)
			end
			if st.catch then
				local list = S.projectiles(u, K + UP * 2, 7)
				for i = 1, #list do
					if st.caught < 3 then
						S.absorb(list[i])
						st.caught = st.caught + 1
						S.show("label", K + UP * 5, { tx = "PRESA!", c = cG, size = 0.9 })
					end
				end
			end
			return true
		end, L)
		S.say(head, "PARO TUTTO!", cG, 0.7)
		-- il tiro e il tuffo
		local from = ball.Position
		local dive = K + side * 2.6 + UP * 2
		S.anim(0.45, function(a)
			if ball.Parent then
				ball.CFrame = CFrame.new(from:Lerp(dive, a)) * CFrame.Angles(a * 12, 0, 0)
			end
		end)
		G.after(0.25, function()
			st.catch = false
			S.anim(0.2, function(a)
				st.off = 2 * a
				st.tilt = -0.9 * a
				st.arms = 0.6 + 0.4 * a
			end)
		end, "portiere tuffo")
		local P, A, E
		G.after(0.5, function()
			S.show("label", K + UP * 6, { tx = "PARATA!", c = cG, size = 1.2 })
			S.anim(0.25, function(a)
				st.off = 2 * (1 - a)
				st.tilt = -0.9 * (1 - a)
				st.arms = 1 - a
			end)
			if not (e and e.alive and u.alive) then
				return
			end
			P = S.ground(G.pos(e))
			local dd = G.flatDir(K, P)
			if dd.Magnitude > 0.1 then
				d = dd
			end
			A = K + d * 1.2 + UP * 0.7
			E = P + d * 8 + UP * 0.7
			if ball.Parent then
				ball.CFrame = CFrame.new(A)
			end
			local len = (E - A).Magnitude
			S.part({ size = Vector3.new(3.6, 0.1, len), color = c, neon = true, transp = 0.6, life = 1, cf = CFrame.lookAt((A + E) / 2 - UP * 0.64, E - UP * 0.64) })
			S.warn(P, 3.2, 0.75, c)
		end, "portiere sistema")
		G.after(1.3, function()
			if not (A and u.alive and ball.Parent) then
				return
			end
			S.say(head, "RINVIO!", cG, 0.5)
			S.anim(0.1, function(a)
				st.off = 0
				st.tilt = 0.4 * a
			end)
			local dmg = (8 + 3 * st.caught) * k
			local seen, last = {}, A
			S.anim(0.35, function(a)
				local p = A:Lerp(E, a) + UP * math.sin(a * math.pi) * 1.5
				ball.CFrame = CFrame.new(p) * CFrame.Angles(-a * 20, 0, 0)
				local hits = S.sweep(u, last, p, 2.8, dmg, { knock = 22, up = 16, fx = item.fx, bag = bag }, seen)
				for i = 1, #hits do
					S.show("label", G.pos(hits[i]) + UP * 4, { tx = "FUORI AREA!", c = cG, size = 1.1 })
				end
				last = p
			end, function()
				S.fx("pop", { c = WHITE, pos = E, r = 2 })
				S.fade(ball, 0.4)
			end)
		end, "portiere rinvio")
		G.after(2.0, function()
			st.tilt = 0
			st.arms = 1.2
			S.say(head, "CHE PARATA!", cG, 0.7)
			S.show("confetti", K + UP * 3, { c = cG, c2 = WHITE, n = 10 })
		end, "portiere esulta")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				keeper(ps, item)
			end, "robot portiere")
		end,
	}
end
