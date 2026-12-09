-- MANDOLINO (stella I, sparo): la raffica di quattro note resta. Al primo tiro e poi ogni quinto, sopra il
-- nemico si tendono le quattro corde doppie del mandolino, due coppie che brillano. Un PLETTRO GIGANTE ci
-- corre sopra avanti e indietro velocissimo, "TRRRRRIN...": il tremolo pizzica chi sta sotto a ogni
-- passata. Poi il plettro si ferma, si alza e colpisce l'ultima nota, "DLIIIN!", che fa saltare in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STRING = Color3.fromRGB(255, 235, 170)
	local PICK = Color3.fromRGB(150, 80, 40)
	local OFF = { -1.3, -0.9, 0.9, 1.3 }

	local function tremolo(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or STRING)
		local wood = item.colors[2] or PICK
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.5 then
			d = Vector3.new(0, 0, -1)
		end
		local side = d:Cross(UP)
		local L = 12
		local Hs = 1.8
		local strings = {}
		for i = 1, 4 do
			strings[i] = S.part({ size = Vector3.new(0.15, 0.15, 0.2), color = c, neon = true, life = 2.8 })
		end
		local st = { len = 0.2, amp = 0, t = 0 }
		local function drawStrings()
			for i = 1, 4 do
				local wob = math.sin(st.t * 50 + i) * st.amp
				local m = P + d * OFF[i] + UP * (Hs + wob)
				strings[i].Size = Vector3.new(0.15, 0.15, st.len)
				strings[i].CFrame = CFrame.lookAt(m, m + side)
			end
		end
		drawStrings()
		S.say(u.model, "TRRRRRIN...", c, 0.9)
		S.warn(P, 4, 1.8, c)
		local pick = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 2.6, 2.6), color = wood, mat = "Marble", transp = 1, life = 2.8 })
		S.loop(function(dt, t)
			if not (pick.Parent and u.alive) then
				return false
			end
			st.t = t
			st.len = math.min(L, 0.2 + t * L * 3)
			st.amp = math.max(0, st.amp - dt * 1.5)
			drawStrings()
			if t > 0.4 and t < 1.7 then
				-- tremolo: il plettro scorre lungo le corde e trema avanti e indietro
				local f = (t - 0.4) / 1.3
				local p = P + side * ((f - 0.5) * L * 0.8) + d * (math.sin(t * 70) * 1.5) + UP * (Hs + 0.3)
				pick.Transparency = 0
				pick.CFrame = CFrame.lookAt(p, p + d) * CFrame.Angles(0, 0, math.rad(20))
				st.amp = 0.25
			end
			return t < 2.5
		end, 2.6)
		for n = 1, 3 do
			S.seq({ { 0.6 + n * 0.3, function()
				if u.alive then
					S.show("glyphs", P + UP * 2, { tx = "♪♫", c = c, n = 3, mode = "burst" })
					S.hit(u, P, 4, 1.5 * k, { knock = 0, fx = item.fx, bag = w })
				end
			end } })
		end
		S.seq({
			{ 1.7, function()
				if not (u.alive and pick.Parent) then
					return
				end
				local top = P + UP * (Hs + 5)
				S.fly(pick, pick.Position, top, 0.2, 0)
				S.warn(P, 3, 0.5, wood)
			end },
			{ 2.0, function()
				if not (u.alive and pick.Parent) then
					return
				end
				S.fly(pick, pick.Position, P + UP * Hs, 0.1, 0)
				st.amp = 0.8
				S.show("label", P + UP * 6, { tx = "DLIIIN!", c = c, size = 1.3 })
				S.show("ring", P + UP * Hs, { c = c, r = 6, dur = 0.5 })
				S.hit(u, P, 3.5, 8 * k, { knock = 12, up = 35, stun = 0.4, fx = item.fx, bag = w })
			end },
			{ 2.4, function()
				for i = 1, 4 do
					S.fade(strings[i], 0.3)
				end
				S.fade(pick, 0.3)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 or G.now() - (w.tremT or -10) < 3 then
				return
			end
			w.tremT = G.now()
			tremolo(ps, item, w)
		end,
	}
end
