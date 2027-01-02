-- ROBOT ARBITRO (stella N, aura): il cartellino rosso a tutti resta. In piu' accanto a te il robot arbitro
-- controlla il FUORIGIOCO: "MOVIOLA..." e per terra disegna una riga laser verde. Pero' e' starato: la prima
-- riga finisce dietro al nemico ("RICALIBRO..."), la seconda davanti ("RICALIBRO..."), la terza gli si ferma
-- proprio sui piedi (il cerchio avvisa) e poi "FUORIGIOCO!": la riga corre in avanti come un muro di luce e
-- lo spinge via. Per finire vola il cartellino: "E NON SI DISCUTE!"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LASER = Color3.fromRGB(80, 255, 120)
	local RED = Color3.fromRGB(230, 40, 40)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local INK = Color3.fromRGB(25, 25, 30)

	local function offside(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or INK
		local c = G.fxColor(item.fx, LASER)
		local e = S.enemy(u, 45)
		local P = S.ground(e and G.pos(e) or S.front(u, 14, ps.aim))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local R = S.ground(G.pos(u) + side * 4)
		local L = 3.6
		local bot = S.prop("biped", "robot", { cB, WHITE, Color3.fromRGB(180, 185, 195) }, 4.4)
		S.place(bot, S.face(R + UP * 2.2, d))
		S.remove(bot, L)
		local wall = S.part({ size = Vector3.new(16, 5, 0.25), color = c, neon = true, transp = 0.45, life = L })
		local line = S.part({ size = Vector3.new(16, 0.2, 0.6), color = c, neon = true, life = L })
		local st = { off = 5, h = 0 }
		local Q = P + d * 7
		S.loop(function()
			if not wall.Parent then
				return false
			end
			local cf = S.face(P + d * st.off, d)
			line.CFrame = cf * CFrame.new(0, 0.15, 0)
			wall.Size = Vector3.new(16, math.max(0.1, 5 * st.h), 0.25)
			wall.CFrame = cf * CFrame.new(0, 2.5 * st.h, 0)
			return true
		end, L)
		S.show("screen", bot, { tx = "MOVIOLA_FUORIGIOCO", c = c, dur = 1.2 })
		S.say(bot, "MOVIOLA...", WHITE, 0.6)
		S.pose(bot, "ArmR", CFrame.Angles(math.rad(-90), 0, 0), 0.2)
		S.seq({
			{ 0.5, function()
				st.off = -4
				S.say(bot, "RICALIBRO...", c, 0.4)
				S.show("glitch", bot, { c = c, dur = 0.3 })
			end },
			{ 0.95, function()
				st.off = -1.5
				S.say(bot, "TROVATO!", c, 0.5)
				S.warn(P, 4.5, 0.65, c)
				S.anim(0.3, function(a)
					st.h = S.ease.back(a)
				end)
			end },
			{ 1.6, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "FUORIGIOCO!", c = c, size = 1.2 })
				S.anim(0.35, function(a)
					st.off = -1.5 + 9 * a
				end)
				local list = S.targets(u.team, P, 4.5)
				for i = 1, #list do
					S.hitOne(u, list[i].u, 10 * k, { knock = 45, up = 8, fx = item.fx, bag = bag })
				end
			end },
			{ 2.0, function()
				S.fade(wall, 0.3)
				S.fade(line, 0.3)
				S.pose(bot, "ArmR", CFrame.Angles(math.rad(-160), 0, 0), 0.15)
				S.say(bot, "E NON SI DISCUTE!", RED, 0.8)
				if e and e.alive then
					Q = S.ground(G.pos(e))
				end
				S.warn(Q, 3.5, 0.55, RED)
				local card = S.part({ size = Vector3.new(1.4, 2, 0.15), color = RED, life = 1 })
				S.fly(card, R + UP * 5, Q + UP * 3, 0.5, 4, nil, 2)
			end },
			{ 2.5, function()
				if not u.alive then
					return
				end
				S.show("label", Q + UP * 6, { tx = "ROSSO!", c = RED })
				S.hit(u, Q, 3.5, 4 * k, { knock = 8, stun = 1, fx = item.fx, bag = bag })
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			offside(ps, item)
		end,
	}
end
