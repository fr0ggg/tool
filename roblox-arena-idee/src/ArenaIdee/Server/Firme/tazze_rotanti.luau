-- TAZZE ROTANTI (stella M, melee): i giri dentro la tazza che confondono restano. Al primo colpo e poi ogni
-- quinto attorno al nemico si posa un PIATTINO gigante con sopra una TAZZA da te' col manico, e lui ci
-- finisce dentro (il cerchio e' l'avviso). Un cucchiaino enorme scende a girare il te': "DLIN! DLIN! DLIN!"
-- contro il bordo, e la tazza gira sempre piu' forte. Poi si rovescia di lato, "SPLASH!", e lo versa fuori
-- tutto confuso in una pozza di te'.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TEA = Color3.fromRGB(150, 85, 40)
	local SPOON = Color3.fromRGB(200, 205, 215)
	local NW = 8
	local R = 3.6

	local function teacup(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 35)
		if not e then
			return
		end
		local k = S.mul(item)
		local cA = item.colors[1] or Color3.fromRGB(255, 150, 190)
		local cB = item.colors[2] or Color3.new(1, 1, 1)
		local c = G.fxColor(item.fx, Color3.fromRGB(200, 150, 255))
		local P = S.ground(G.pos(e))
		local pd = Vector3.new(-G.flatDir(G.pos(u), P).Z, 0, G.flatDir(G.pos(u), P).X)
		local T = 3.7
		local saucer = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 10, 10), color = cB, life = T, cf = CFrame.new(P + UP * 0.2) * CFrame.Angles(0, 0, math.pi / 2) })
		local walls = {}
		for i = 1, NW do
			walls[i] = S.part({ size = Vector3.new(0.4, 3, 2.9), color = (i % 2 == 0) and cA or cB, life = T })
		end
		local handle = S.part({ size = Vector3.new(0.5, 2.2, 1.5), color = cA, life = T })
		local tea = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 6.6, 6.6), color = TEA, transp = 0.2, life = T })
		local stick = S.part({ size = Vector3.new(0.4, 6, 0.4), color = SPOON, mat = "Metal", life = T })
		local bowl = S.part({ shape = "Ball", size = Vector3.new(1.6, 0.6, 2.2), color = SPOON, mat = "Metal", life = T })
		local st = { rot = 0, spd = 1, tilt = 0, grow = 0, sp = 0, spH = 12, spOn = true }
		S.loop(function(dt, t)
			if not saucer.Parent then
				return false
			end
			st.rot = st.rot + st.spd * dt
			st.sp = st.sp + dt * 7
			-- la tazza: perno sul bordo verso cui si rovescia
			local hinge = CFrame.lookAt(P + pd * R, P + pd * R + pd) * CFrame.Angles(-st.tilt, 0, 0) * CFrame.new(0, 0, R)
			local cup = hinge * CFrame.Angles(0, st.rot, 0)
			for i = 1, NW do
				local a = i * 2 * math.pi / NW
				walls[i].CFrame = cup * CFrame.Angles(0, a, 0) * CFrame.new(R, 1.9 * st.grow, 0)
			end
			handle.CFrame = cup * CFrame.new(R + 0.9, 2 * st.grow, 0)
			tea.CFrame = hinge * CFrame.new(0, 2.6 * st.grow, 0) * CFrame.Angles(0, 0, math.pi / 2)
			if st.spOn then
				local tip = P + Vector3.new(math.cos(st.sp) * 2.2, st.spH, math.sin(st.sp) * 2.2)
				bowl.CFrame = CFrame.new(tip)
				stick.CFrame = CFrame.new(tip + UP * 3.1) * CFrame.Angles(math.cos(st.sp) * 0.25, 0, math.sin(st.sp) * 0.25)
			end
			return t < T - 0.05
		end, T)
		S.anim(0.3, function(a)
			st.grow = S.ease.back(a)
		end)
		S.warn(P, R, 0.8, c)
		S.say(P + UP * 6, "TE' PER DUE?", cA, 0.7)
		S.anim(0.35, function(a)
			st.spH = 12 - 10.5 * a
		end)
		S.anim(2.2, function(a)
			st.spd = 1 + a * 9
		end)
		for i = 1, 3 do
			local t0 = 0.8 + (i - 1) * 0.45
			if i > 1 then
				G.after(t0 - 0.5, function()
					S.warn(P, R, 0.5, c)
				end, "tazze avviso")
			end
			G.after(t0, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * (4 + i * 0.5), { tx = "DLIN!", c = SPOON, size = 0.7 + i * 0.1 })
				S.show("ring", P + UP * 2, { c = c, r = R })
				S.hit(u, P, R, 2.5 * k, { knock = 0, fx = item.fx, bag = w })
			end, "tazze dlin")
		end
		S.seq({
			{ 1.95, function()
				st.spOn = false
				S.fly(bowl, bowl.Position, P + UP * 20, 0.4, 0)
				S.fly(stick, stick.Position, P + UP * 23, 0.4, 0)
				S.say(P + UP * 5, "OOPS...", cA, 0.6)
				S.warn(P, 4.5, 0.7, Color3.fromRGB(255, 110, 90))
			end },
			{ 2.3, function()
				S.anim(0.35, function(a)
					st.tilt = 1.7 * a * a
				end)
			end },
			{ 2.65, function()
				if not u.alive then
					return
				end
				S.show("label", P + pd * 4 + UP * 4, { tx = "SPLASH!", c = TEA, size = 1.4 })
				S.fx("geyser", { c = TEA, pos = P + pd * 3, r = 3 })
				local puddle = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 7, 7), color = TEA, transp = 0.3, life = 1.2, cf = CFrame.new(S.ground(P + pd * 5) + UP * 0.05) * CFrame.Angles(0, 0, math.pi / 2) })
				S.fade(puddle, 1.1)
				local _, list = S.hit(u, P - pd, 4.5, 7 * k, { knock = 30, up = 6, fx = item.fx, bag = w })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1.6, 1, u)
				end
			end },
			{ 3.1, function()
				for _, p in ipairs({ saucer, handle, tea, stick, bowl }) do
					if p.Parent then
						S.fade(p, 0.4)
					end
				end
				for i = 1, NW do
					S.fade(walls[i], 0.4)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 then
				return
			end
			teacup(ps, item, w)
		end,
	}
end
