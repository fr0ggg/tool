-- ROBOT ESPLORATORE (stella S, summon): il robot a cingoli testardo che non si ferma mai resta. Ogni tanto
-- pero' si gira, fa "RETROMARCIA..." e finisce in una pozzanghera: "IMPANTANATO!". I cingoli girano a vuoto
-- come matti e sparano all'indietro una raffica di zolle di fango dritte sul nemico (il cerchio e' l'avviso),
-- che resta sempre piu' lento. Il robot non molla: "TESTARDO!", da' l'ultima sgasata e si libera con un
-- "SPLOOSH!" che manda un'onda di fango addosso a chi c'e' dietro. Poi riparte come niente fosse: "AVANTI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MUD = Color3.fromRGB(110, 75, 45)
	local DARK = Color3.fromRGB(40, 40, 45)
	local ORANGE = Color3.fromRGB(255, 130, 40)

	local function stuck(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cO = item.colors[2] or ORANGE
		local c = G.fxColor(item.fx, MUD)
		S.hold(me, 3.2)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		me.facing = -d
		local sd = Vector3.new(-d.Z, 0, d.X)
		local rad = math.clamp(me.radius or 2, 1.5, 4)
		local L = 3.2
		local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.15, rad * 3, rad * 3), color = MUD, mat = "Mud", cf = CFrame.new(S.ground(me.pos) + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2), life = L })
		local wheels = {}
		for i = 1, 2 do
			wheels[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 1.4, 1.4), color = DARK, mat = "Rubber", life = L })
		end
		local st = { spin = 0, v = 0 }
		S.loop(function(dt)
			if not (pool.Parent and me.alive) then
				return false
			end
			st.spin = st.spin + dt * st.v
			for i = 1, 2 do
				local s = (i == 1) and -1 or 1
				local pos = S.ground(me.pos) + UP * 0.7 + sd * s * (rad + 0.4) + d * rad * 0.5
				wheels[i].CFrame = CFrame.lookAt(pos, pos + sd) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(st.spin, 0, 0)
			end
			return true
		end, L)
		S.say(model, "RETROMARCIA...", cO, 0.6)
		S.seq({
			{ 0.4, function()
				st.v = 30
				S.show("holo", model, { tx = "IMPANTANATO!", c = cO, dur = 1 })
				S.warn(P, 4, 1.4, c)
			end },
		})
		for i = 1, 6 do
			G.after(0.55 + i * 0.18, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local from = S.ground(me.pos) + UP * 1 + d * (rad + 0.5)
				local to = S.ground(P + Vector3.new(math.random(-10, 10) / 10, 0, math.random(-10, 10) / 10)) + UP * 0.5
				local clod = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = MUD, mat = "Mud", life = 1.2 })
				S.fly(clod, from, to, 0.5, 6, function()
					S.fx("poof", { c = MUD, pos = to, r = 1 })
					S.hit(me, to, 3, 1.2 * k, { knock = 2, slow = 1, fx = item.fx, bag = rec })
					S.fade(clod, 0.2)
				end, 1)
			end, "esploratore zolla")
		end
		S.seq({
			{ 1.9, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.say(model, "TESTARDO! ULTIMA SGASATA!", cO, 0.7)
				S.warn(P, 4.5, 0.7, cO)
				st.v = 60
			end },
			{ 2.6, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				st.v = 0
				local dist = (P - me.pos).Magnitude
				S.show("label", me.pos + UP * 5, { tx = "SPLOOSH!", c = c, size = 1.3 })
				S.fx("cone", { c = MUD, dir = d, from = me.pos, range = dist + 4 })
				S.cone(me, me.pos, d, dist + 5, 30, 6 * k, { knock = 22, slow = 2, fx = item.fx, bag = rec })
				S.fade(pool, 0.4)
				for i = 1, 2 do
					S.fade(wheels[i], 0.3)
				end
			end },
			{ 2.95, function()
				if me.alive then
					me.facing = d
					S.say(model, "AVANTI!", cO, 0.5)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 28,
				pause = 3.2,
				fn = function(me, t)
					return stuck(me, t, rec)
				end,
			}
		end,
	}
end
