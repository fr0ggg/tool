-- PALO DEL BARBIERE (stella S, aura): le strisce che girano fanno venire sonno ai nemici vicini, come sempre.
-- In piu' le strisce SCAPPANO! Scivolano giu' dal palo, "DOVE ANDATE?!", corrono per terra fino al nemico
-- come nastri rossi, bianchi e blu e gli si alzano attorno: ora il palo del barbiere gigante e' lui, chiuso
-- dentro. Le strisce girano sempre piu' veloci (il cerchio e' l'avviso), "GIRA... GIRA...", e a lui gira la
-- testa. Poi il pomello in cima salta come un tappo, "POP!", e le strisce schizzano in cielo portandoselo
-- dietro. Tornano al loro palo una dopo l'altra: "SCUSATE IL RITARDO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local N = 6
	local RAD = 3.2
	local HGT = 7

	local function go(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cols = { item.colors[1] or Color3.fromRGB(220, 40, 40), item.colors[2] or Color3.fromRGB(250, 250, 250), item.colors[3] or Color3.fromRGB(40, 80, 220) }
		local c = G.fxColor(item.fx, cols[1])
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local B = S.ground(G.pos(u)) + side * 3
		local L = 3.4
		local pole = S.part({ shape = "Cylinder", size = Vector3.new(4, 0.9, 0.9), cf = CFrame.new(B + UP * 2) * CFrame.Angles(0, 0, math.pi / 2), color = Color3.fromRGB(250, 250, 250), life = L })
		local cap = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = Color3.fromRGB(200, 200, 210), mat = "Metal", life = L })
		local bars = {}
		for i = 1, N do
			bars[i] = S.part({ size = Vector3.new(0.9, 1, 0.3), color = cols[(i - 1) % 3 + 1], life = L })
		end
		-- mode: "run" = nastri a terra che corrono, "pole" = palo attorno al nemico, "home" = ritorno
		local st = { mode = "run", run = 0, up = 0, ang = 0, spd = 1.5, lift = 0, capY = 0 }
		S.loop(function(dt, t)
			if not cap.Parent then
				return false
			end
			st.ang = st.ang + st.spd * dt
			if st.mode == "home" then
				return true
			end
			if st.mode == "run" then
				for i = 1, N do
					local a = math.max(0, math.min(1, st.run * 1.3 - (i - 1) * 0.06))
					local p = B:Lerp(P, a) + side * math.sin(t * 10 + i) * 0.8 + UP * 0.2
					bars[i].Size = Vector3.new(0.9, 0.2, 3)
					bars[i].CFrame = S.face(p, d)
				end
				cap.CFrame = CFrame.new(B + UP * 4.5)
			else
				local hb = HGT * st.up
				for i = 1, N do
					local a = st.ang + (i - 1) * math.pi * 2 / N
					local rad = Vector3.new(math.cos(a), 0, math.sin(a))
					local p = P + rad * RAD + UP * (st.lift + hb / 2)
					local tan = Vector3.new(-math.sin(a), 0, math.cos(a))
					bars[i].Size = Vector3.new(0.9, math.max(0.2, hb * 1.15), 0.3)
					bars[i].CFrame = CFrame.fromMatrix(p, tan, UP) * CFrame.Angles(0, 0, 0.45)
				end
				cap.Size = Vector3.new(2.4, 2.4, 2.4)
				cap.CFrame = CFrame.new(P + UP * (st.lift + hb + 1 + st.capY))
			end
			return true
		end, L)
		S.say(pole, "DOVE ANDATE?!", cols[1], 0.8)
		S.anim(0.6, function(a)
			st.run = a
		end)
		S.warn(P, 4, 1.05, c)
		S.seq({
			{ 0.6, function()
				st.mode = "pole"
				S.anim(0.3, function(a)
					st.up = S.ease.back(a)
				end)
			end },
			{ 0.9, function()
				S.say(P + UP * (HGT + 3), "GIRA... GIRA...", cols[3], 0.8)
				S.anim(0.9, function(a)
					st.spd = 1.5 + 14 * a
				end)
			end },
			{ 1.05, function()
				if not u.alive then
					return
				end
				local _, list = S.hit(u, P, 4, 4 * k, { fx = item.fx, bag = bag })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "confuse", 1, 1, u)
				end
				S.warn(P, 4, 0.75, c)
			end },
			{ 1.8, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * (HGT + 4), { tx = "POP!", c = cols[2], size = 1.3 })
				S.anim(0.5, function(a)
					st.capY = 12 * S.ease.out(a)
					st.lift = 10 * a * a
				end)
				S.fx("geyser", { c = c, pos = P, r = 4 })
				S.hit(u, P, 4, 9 * k, { knock = 6, up = 26, fx = item.fx, bag = bag })
			end },
			{ 2.35, function()
				st.mode = "home"
				for i = 1, N do
					local b = bars[i]
					G.after(0.08 * i, function()
						if b.Parent then
							S.fly(b, b.Position, B + UP * (0.5 + i * 0.5), 0.45, 4, function()
								S.fade(b, 0.2)
							end)
						end
					end, "palo barbiere")
				end
				S.fade(cap, 0.4)
			end },
			{ 2.9, function()
				S.say(pole, "SCUSATE IL RITARDO!", cols[3], 0.6)
				S.fade(pole, 0.4)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				go(ps, item)
			end, "palo barbiere")
		end,
	}
end
