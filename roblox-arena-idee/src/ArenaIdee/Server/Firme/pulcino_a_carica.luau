-- PULCINO A CARICA (stella N, summon): i tre pulcini di latta saltellano addosso ai nemici come sempre.
-- Ogni tanto uno si accuccia: "PIO... POP!" e fa un UOVO DI LATTA con la sua chiavetta. L'uovo rotola fino
-- sotto il nemico e la chiavetta gira "TIC TIC TIC": gli trotterella dietro col cerchio giallo (l'avviso). Poi
-- "BOING!": il guscio salta via e una molla con un pulcinetto in cima lo spara in aria. "PIO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TIN = Color3.fromRGB(205, 210, 220)
	local YELLOW = Color3.fromRGB(255, 220, 40)
	local ORANGE = Color3.fromRGB(255, 140, 30)

	local function egg(me, t, rec)
		if rec.eggBusy or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		rec.eggBusy = true
		local item = rec.item
		local k = S.mul(item)
		local cY = item.colors[1] or YELLOW
		local cO = item.colors[2] or ORANGE
		local c = G.fxColor(item.fx, cY)
		local M = S.ground(G.pos(me))
		local P = S.ground(G.pos(t))
		local d = G.flatDir(M, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local L = 3.4
		S.hold(me, 0.8)
		S.say(me.model, "PIO... POP!", cY, 0.7)
		local shell = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.7, 1.3), color = TIN, mat = "Metal", life = L })
		local cap = S.part({ shape = "Ball", size = Vector3.new(1.1, 0.8, 1.1), color = cY, mat = "Metal", life = L })
		local key = S.part({ size = Vector3.new(0.15, 0.6, 0.6), color = cO, mat = "Metal", life = L })
		local st = { pos = M - d * 0.8, roll = 0, keySpd = 4, capUp = 0, wob = 0 }
		S.loop(function(dt, tt)
			if not shell.Parent then
				return false
			end
			local cf = S.face(st.pos + UP * 0.85, d) * CFrame.Angles(-st.roll, 0, math.sin(tt * 30) * st.wob)
			shell.CFrame = cf
			cap.CFrame = cf * CFrame.new(0, 0.6 + st.capUp, 0) * CFrame.Angles(st.capUp * 2, 0, 0)
			key.CFrame = cf * CFrame.new(0, 0, 0.75) * CFrame.Angles(0, 0, tt * st.keySpd)
			return true
		end, L)
		S.fx("pop", { c = cY, pos = st.pos + UP, r = 1.5 })
		G.after(0.35, function()
			if not S.alive(rec) then
				return
			end
			-- l'uovo rotola fino sotto il nemico: la scia per terra mostra la strada
			S.part({ size = Vector3.new(1.2, 0.1, (P - M).Magnitude), color = c, neon = true, transp = 0.6, life = 1, cf = CFrame.lookAt((M + P) / 2 + UP * 0.1, P + UP * 0.1) })
			local from = st.pos
			-- l'uovo insegue il nemico mentre rotola, poi si ferma: da li' il cerchio non si muove piu'
			S.anim(0.6, function(a)
				if t.alive then
					P = S.ground(G.pos(t))
				end
				st.pos = from:Lerp(P, S.ease.out(a))
				st.roll = a * 14
			end, function()
				P = st.pos
				st.roll = 0
				st.keySpd = 40
				st.wob = 0.12
				S.say(shell, "TIC TIC TIC", TIN, 0.7)
				-- ticchettando l'uovo gli trotterella dietro piano (9 studs/s: chi corre lo semina);
				-- il cerchio giallo lo accompagna, e l'ultimo resta fermo prima del BOING
				local nextW = 0
				S.anim(0.4, function(a, dt)
					if t.alive then
						local g = S.ground(G.pos(t)) - P
						local mv = math.min(g.Magnitude, 9 * dt)
						if mv > 0.01 then
							P = P + g.Unit * mv
						end
					end
					st.pos = P
					nextW = nextW - dt
					if nextW <= 0 then
						nextW = 0.2
						S.warn(P, 3.2, 0.25, c)
					end
				end, function()
					S.warn(P, 3.2, 0.55, c)
				end)
			end)
		end, "pulcino uovo")
		G.after(1.95, function()
			if not (S.alive(rec) and me.alive and shell.Parent) then
				return
			end
			st.wob = 0
			S.show("label", P + UP * 5, { tx = "BOING!", c = cY, size = 1.2 })
			S.hit(me, P, 3.2, 6 * k, { knock = 6, up = 14, fx = item.fx, bag = rec })
			S.anim(0.3, function(a)
				st.capUp = a * 3
			end)
			S.fade(cap, 0.6)
			-- la molla con il pulcinetto in cima
			local coils = {}
			for i = 1, 4 do
				coils[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 0.9, 0.9), color = TIN, mat = "Metal", life = 1.4 })
			end
			local head = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = cY, life = 1.4 })
			local beak = S.part({ shape = "Wedge", size = Vector3.new(0.3, 0.3, 0.4), color = cO, life = 1.4 })
			S.anim(0.25, function(a)
				local h = 3.5 * S.ease.back(a)
				for i = 1, 4 do
					coils[i].CFrame = CFrame.new(P + UP * (1.2 + h * i / 4)) * CFrame.Angles(0, 0, math.pi / 2)
				end
				head.CFrame = S.face(P + UP * (1.8 + h), -d)
				beak.CFrame = head.CFrame * CFrame.new(0, 0, -0.6)
			end, function()
				S.say(head, "PIO!", cY, 0.6)
				S.show("props", P + UP * 2, { mode = "ball", c = cY, c2 = TIN, n = 8, size = 0.4 })
			end)
			G.after(1, function()
				if shell.Parent then
					S.fade(shell, 0.3)
				end
				if key.Parent then
					S.fade(key, 0.3)
				end
			end, "pulcino via")
		end, "pulcino boing")
		G.after(4, function()
			rec.eggBusy = nil
		end, "pulcino fine")
		return true
	end

	return {
		onUnit = function(me, rec)
			me.special = {
				every = 6,
				range = 35,
				pause = 0.5,
				next = G.now() + 0.3,
				fn = function(m, t)
					return egg(m, t, rec)
				end,
			}
		end,
	}
end
