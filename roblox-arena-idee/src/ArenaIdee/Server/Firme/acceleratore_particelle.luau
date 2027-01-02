-- ACCELERATORE DI PARTICELLE (stella O, beam): il raggio dritto delle particelle resta. Al primo colpo e
-- poi ogni tre, ai due lati del nemico si accendono due ANELLI d'acciaio uno di fronte all'altro: dentro
-- ognuno una particella (una rossa, una blu) gira sempre piu' veloce, "GIRO 10... GIRO 50... GIRO 100!"
-- (il cerchio e' l'avviso). Poi partono tutte e due insieme e si scontrano proprio sul nemico: "SCONTRO!".
-- Dal botto escono le scie a ricciolo delle particelle nuove, che girano come molle e pizzicano chi c'e'.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(175, 185, 200)
	local REDP = Color3.fromRGB(255, 70, 70)
	local NSEG = 8
	local NTR = 6

	local function collide(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 55)
		if not e then
			return
		end
		w.accT = G.now() + 2.8
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or STEEL
		local cB = item.colors[2] or Color3.fromRGB(60, 160, 255)
		local c = G.fxColor(item.fx, cB)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 2.7
		local H = P + UP * 3.5
		local gates = {}
		for g = 1, 2 do
			local s = (g == 1) and 1 or -1
			local C = H + side * s * 9
			local gate = { base = CFrame.lookAt(C, C + side), seg = {} }
			for i = 1, NSEG do
				gate.seg[i] = S.part({ size = Vector3.new(1.8, 0.5, 0.6), color = cS, mat = "Metal", life = L })
			end
			gate.ball = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = (g == 1) and REDP or c, neon = true, life = L })
			gates[g] = gate
		end
		local st = { R = 0.1, ang = 0, spd = 2, shot = false }
		S.loop(function(dt)
			if not gates[1].ball.Parent then
				return false
			end
			st.ang = st.ang + dt * st.spd
			for g = 1, 2 do
				local gate = gates[g]
				for i = 1, NSEG do
					gate.seg[i].CFrame = gate.base * CFrame.Angles(0, 0, i * math.pi * 2 / NSEG) * CFrame.new(0, st.R, 0)
				end
				if not st.shot then
					local dirA = (g == 1) and 1 or -1
					gate.ball.CFrame = gate.base * CFrame.Angles(0, 0, st.ang * dirA) * CFrame.new(0, st.R * 0.75, 0)
				end
			end
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.R = 0.1 + 2.1 * S.ease.back(a)
		end)
		S.anim(1.3, function(a)
			st.spd = 2 + 40 * a * a
		end)
		S.say(H + UP * 3, "ACCELERATORE: ON", c, 0.6)
		local laps = { { 0.4, "GIRO 10" }, { 0.8, "GIRO 50" }, { 1.15, "GIRO 100!" } }
		for i = 1, 3 do
			G.after(laps[i][1], function()
				S.show("label", H + UP * (3 + i), { tx = laps[i][2], c = c, size = 0.6 + i * 0.2 })
			end, "acceleratore giri")
		end
		S.seq({
			{ 0.5, function()
				S.warn(P, 5, 1, c)
			end },
			{ 1.35, function()
				st.shot = true
				for g = 1, 2 do
					local b = gates[g].ball
					local from = b.Position
					S.anim(0.15, function(a)
						if b.Parent then
							b.CFrame = CFrame.new(from:Lerp(H, a))
						end
					end)
				end
			end },
			{ 1.5, function()
				for g = 1, 2 do
					gates[g].ball.Transparency = 1
				end
				if not u.alive then
					return
				end
				S.show("label", H + UP * 4, { tx = "SCONTRO!", c = Color3.new(1, 1, 1), size = 1.4 })
				S.flash(H, Color3.new(1, 1, 1), 7)
				S.boom(u, P + UP, 3.6, 8 * k, { knock = 14, up = 10, c = c, fx = item.fx, bag = bag })
				-- scie a ricciolo delle particelle nuove
				local seen = {}
				local cols = { REDP, c, Color3.fromRGB(255, 230, 80) }
				for j = 1, NTR do
					local tr = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = cols[(j % 3) + 1], neon = true, life = 0.9 })
					local th = j * math.pi * 2 / NTR
					local curl = (j % 2 == 0) and 1 or -1
					local prev = H
					S.anim(0.6, function(a)
						if not tr.Parent then
							return
						end
						local r = 5.5 * a
						local an = th + curl * a * 7
						local p = H + Vector3.new(math.cos(an) * r, -2.5 * a, math.sin(an) * r)
						tr.CFrame = CFrame.new(p)
						if u.alive then
							S.sweep(u, prev, p, 1.2, 3 * k, { knock = 6, fx = item.fx, bag = bag }, seen)
						end
						prev = p
					end, function()
						S.fade(tr, 0.2)
					end)
				end
			end },
			{ 2.15, function()
				S.say(H + UP * 2, "PARTICELLA NUOVA!", c, 0.6)
				S.show("sparkle", H, { c = c, n = 10 })
				for g = 1, 2 do
					for i = 1, NSEG do
						S.fade(gates[g].seg[i], 0.4)
					end
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.accT or 0) then
				return
			end
			collide(ps, item, w)
		end,
	}
end
