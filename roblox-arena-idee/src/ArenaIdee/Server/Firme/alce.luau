-- ALCE (stella F, evocazione): l'alce carica come sempre. Ogni tanto si pianta, scuote la testa
-- ("SCROLL SCROLL!") e i suoi due palchi enormi si staccano: volano come boomerang larghi, uno a destra
-- e uno a sinistra, e si incrociano sul nemico ("CRAC!", cerchio d'avviso). Poi tornano indietro dal
-- lato opposto e si rimettono sulla testa dell'alce, che bramisce tutta fiera: "RICRESCIUTI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BONE = Color3.fromRGB(225, 205, 160)

	-- un palco: una pala piatta e due punte (posizionate rispetto a un CFrame)
	local function makeAntler(c)
		return {
			S.part({ size = Vector3.new(2.4, 0.35, 1.5), color = c, mat = "Slate", life = 4 }),
			S.part({ size = Vector3.new(0.35, 1.4, 0.35), color = c, mat = "Slate", life = 4 }),
			S.part({ size = Vector3.new(0.35, 1.1, 0.35), color = c, mat = "Slate", life = 4 }),
		}
	end
	local function placeAntler(a, cf)
		if a[1].Parent then
			a[1].CFrame = cf
			a[2].CFrame = cf * CFrame.new(0.8, 0.7, 0)
			a[3].CFrame = cf * CFrame.new(-0.3, 0.55, 0.4)
		end
	end

	local function shed(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local k = S.mul(rec.item)
		local c = G.fxColor(rec.item.fx, BONE)
		S.hold(me, 2.8)
		local goal = S.ground(G.pos(t))
		local h = (me.height or 5) * 0.95
		local antlers = { makeAntler(c), makeAntler(c) }
		local function head(s, wob)
			local cf = S.cf(model)
			return cf * CFrame.new(s * 1.3, h, -(me.radius or 1.5) * 0.6) * CFrame.Angles(0, 0, s * (0.5 + wob))
		end
		S.say(model, "SCROLL SCROLL!", c, 0.9)
		S.warn(goal, 4, 1, c)
		-- 1) scuote la testa: i palchi tremano ancora attaccati
		S.anim(0.9, function(a)
			for i = 1, 2 do
				local s = (i == 1) and 1 or -1
				placeAntler(antlers[i], head(s, math.sin(a * 30) * 0.25))
			end
		end, function()
			if not (me.alive and model.Parent and S.alive(rec)) then
				return
			end
			-- 2) volano come boomerang: andata incrociata sul nemico, ritorno dal lato opposto
			local from = head(1, 0).Position
			local fwd = goal + UP * 2 - from
			local dir = G.flatDir(from, goal)
			local side = Vector3.new(-dir.Z, 0, dir.X)
			local W = math.clamp(fwd.Magnitude * 0.35, 3, 7)
			local seenGo, seenBack = { {}, {} }, { {}, {} }
			local prev = { from, from }
			local crossed = false
			S.anim(1.5, function(a)
				for i = 1, 2 do
					local s = (i == 1) and 1 or -1
					local p = from + fwd * math.sin(math.pi * a) + side * s * W * math.sin(2 * math.pi * a)
					placeAntler(antlers[i], CFrame.new(p) * CFrame.Angles(0, a * 40 * s, 0))
					if me.alive then
						local seen = (a < 0.5) and seenGo[i] or seenBack[i]
						S.sweep(me, prev[i], p, 2.2, 4 * k, { knock = 25, fx = rec.item.fx, bag = rec }, seen)
					end
					prev[i] = p
				end
				if a >= 0.5 and not crossed then
					crossed = true
					S.show("label", goal + UP * 4, { tx = "CRAC!", c = c })
					S.fx("thud", { pos = goal, r = 4 })
					if me.alive then
						S.hit(me, goal, 4, 8 * k, { knock = 40, up = 25, stun = 0.8, fx = rec.item.fx, bag = rec })
					end
				end
			end, function()
				-- 3) di nuovo in testa: ricrescono con un lampo
				if not (me.alive and model.Parent) then
					return
				end
				S.say(model, "RICRESCIUTI!", c, 1)
				S.show("sparkle", model, { c = c, n = 10 })
				S.anim(0.6, function(b)
					for i = 1, 2 do
						local s = (i == 1) and 1 or -1
						placeAntler(antlers[i], head(s, -0.2 * (1 - b)))
					end
				end, function()
					for i = 1, 2 do
						for j = 1, 3 do
							S.fade(antlers[i][j], 0.3)
						end
					end
				end)
			end)
		end)
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 28,
				pause = 2.8,
				fn = function(me, t)
					return shed(me, t, rec)
				end,
			}
		end,
	}
end
