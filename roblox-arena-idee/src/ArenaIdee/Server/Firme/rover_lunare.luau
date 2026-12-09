-- ROVER LUNARE (stella H, potenziamento): la gravita' lunare ti fa saltare altissimo come sempre. In piu'
-- accanto a te sbarca un piccolo rover con la parabola che gira: "BIP... CAMPIONE RILEVATO!". Corre verso
-- il nemico, si ferma e allunga il braccio robotico con la trivella sul cerchio d'avviso. "TRIVELLA!": la
-- punta gira, la polvere grigia sale e "CAMPIONE PRESO!": il nemico schizza in aria e fluttua piano piano
-- come sulla Luna. Il rover pianta una bandierina bianca e torna indietro.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(200, 205, 215)
	local GOLD = Color3.fromRGB(230, 180, 60)
	local DUST = Color3.fromRGB(170, 170, 175)

	local function run(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[3] or GOLD)
		local rover = S.model(item, { height = 2.5 })
		S.remove(rover, 4)
		local dish = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1.4, 1.4), color = item.colors[1] or SILVER, mat = "Metal", life = 4 })
		local arm = S.part({ size = Vector3.new(0.35, 0.35, 1), color = item.colors[2] or Color3.new(1, 1, 1), mat = "Metal", life = 4 })
		local drill = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 0.7, 0.7), color = c, mat = "Metal", life = 4 })
		local st = { pos = S.ground(G.pos(u) + S.dir(u, ps.aim) * 3), d = S.dir(u, ps.aim), reach = 0, spin = 0, t = 0 }
		local P
		local function put()
			if not rover.Parent then
				return false
			end
			local cf = S.face(st.pos, st.d)
			S.place(rover, cf)
			local top = cf * CFrame.new(0, 3, 0.6)
			dish.CFrame = top * CFrame.Angles(0, st.t * 4, 0) * CFrame.Angles(0, 0, math.rad(60))
			local base = (cf * CFrame.new(0, 1.8, -1.2)).Position
			local tipP = P and base:Lerp(P + UP * 1.2, st.reach) or base
			arm.Size = Vector3.new(0.35, 0.35, math.max(0.5, (tipP - base).Magnitude))
			arm.CFrame = CFrame.lookAt((base + tipP) / 2, tipP + Vector3.new(0.001, 0, 0.001))
			drill.CFrame = CFrame.new(tipP) * CFrame.Angles(0, st.spin, math.rad(90))
			return true
		end
		S.loop(function(dt, t)
			st.t = t
			return put() and t < 3.8
		end, 3.9)
		S.say(rover, "BIP... CAMPIONE RILEVATO!", c, 0.9)
		S.seq({
			{ 0.2, function()
				local e = S.enemy(u, 45)
				if not (e and u.alive) then
					return
				end
				local T = S.ground(G.pos(e))
				local from = st.pos
				st.d = G.flatDir(from, T)
				local stop = T - st.d * 5
				S.anim(0.4, function(a)
					st.pos = S.ground(from:Lerp(stop, S.ease.out(a)))
				end)
				P = T
			end },
			{ 0.7, function()
				if not (P and u.alive) then
					return
				end
				S.warn(P, 3.5, 0.8, c)
				S.anim(0.35, function(a)
					st.reach = S.ease.out(a)
				end)
				S.anim(0.8, function(a, dt)
					st.spin = st.spin + dt * 30 * a
				end)
			end },
			{ 1.1, function()
				if P then
					S.say(P + UP * 5, "TRIVELLA!", c, 0.5)
					S.show("smoke", P, { c = DUST, n = 6 })
				end
			end },
			{ 1.5, function()
				if not (P and u.alive) then
					return
				end
				S.show("label", P + UP * 6, { tx = "CAMPIONE PRESO!", c = c, size = 1.1 })
				S.fx("crater", { pos = P, r = 3 })
				S.fx("poof", { c = DUST, pos = P + UP, r = 4 })
				local _, list = S.hit(u, P, 3.5, 10 * k, { knock = 5, up = 45, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "lift", 1.2, 1, u)
				end
				S.anim(0.3, function(a)
					st.reach = 1 - a
				end)
			end },
			{ 2.0, function()
				if not (P and rover.Parent) then
					return
				end
				local pole = S.part({ size = Vector3.new(0.15, 3, 0.15), color = SILVER, mat = "Metal", life = 1.8, cf = CFrame.new(P + UP * 1.5) })
				S.part({ size = Vector3.new(1.4, 0.9, 0.05), color = Color3.new(1, 1, 1), life = 1.8, cf = CFrame.new(P + UP * 2.6) * CFrame.new(0.75, 0, 0) })
				S.fx("jump", { pos = pole.Position, c = c })
				S.say(rover, "BANDIERINA PIANTATA!", c, 0.7)
				local from = st.pos
				local back = S.ground(G.pos(u))
				st.d = G.flatDir(back, from)
				S.anim(1.2, function(a)
					st.pos = S.ground(from:Lerp(back, a * 0.7))
				end, function()
					S.fade(rover, 0.3)
					S.fade(dish, 0.3)
					S.fade(arm, 0.3)
					S.fade(drill, 0.3)
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			run(ps, item)
		end,
	}
end
