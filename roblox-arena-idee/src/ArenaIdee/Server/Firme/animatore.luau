-- ANIMATORE (stella K, summon): l'animatore del villaggio salta addosso ai nemici come sempre. Ogni tanto
-- si ferma, fischia col fischietto e attorno al nemico si accende una pista di pallini colorati: "BALLO DI
-- GRUPPO!". Detta i passi inventati e tutti devono farli: "MANI A PINNA!" (saltello in aria), "PASSO DEL
-- GRANCHIO!" (spinta di lato), e per finire "TUTTI IN ACQUA!": un secchio d'acqua si rovescia sulla pista.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(230, 50, 50)
	local WATER = Color3.fromRGB(90, 180, 255)
	local DOTS = {
		Color3.fromRGB(255, 80, 80), Color3.fromRGB(255, 200, 40), Color3.fromRGB(80, 220, 120),
		Color3.fromRGB(80, 160, 255), Color3.fromRGB(200, 100, 255), Color3.fromRGB(255, 140, 40),
	}

	local function dance(me, t, rec)
		local model = me.model
		if me.ballo or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cR = item.colors[1] or RED
		local c = G.fxColor(item.fx, cR)
		me.ballo = true
		S.hold(me, 3.3)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		me.facing = d
		local side = Vector3.new(-d.Z, 0, d.X)
		local R = 4.2
		-- la pista: sei pallini che girano attorno al nemico
		local dots = {}
		for i = 1, 6 do
			dots[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1.3, 1.3), color = DOTS[i], neon = true, life = 3.2 })
		end
		S.loop(function(dt, tt)
			if not dots[1].Parent then
				return false
			end
			for i = 1, 6 do
				local a = tt * 1.5 + i * math.pi / 3
				local q = P + Vector3.new(math.cos(a), 0, math.sin(a)) * R + UP * (0.1 + math.abs(math.sin(tt * 6 + i)) * 0.3)
				dots[i].CFrame = CFrame.new(q) * CFrame.Angles(0, 0, math.pi / 2)
			end
			return tt < 3.2
		end, 3.2)
		S.say(model, "PRIII! BALLO DI GRUPPO!", cR, 0.9)
		S.show("glyphs", P + UP * 4, { tx = "♪♫", c = cR, n = 8, mode = "spin", dur = 3 })
		S.pose(model, "ArmL", CFrame.Angles(0, 0, 2.6), 0.2)
		S.pose(model, "ArmR", CFrame.Angles(0, 0, -2.6), 0.2)
		S.warn(P, R, 0.9, c)
		S.seq({
			{ 0.9, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.say(model, "MANI A PINNA!", cR, 0.6)
				S.pose(model, "ArmL", CFrame.Angles(0, 0, 1.5), 0.15)
				S.pose(model, "ArmR", CFrame.Angles(0, 0, -1.5), 0.15)
				S.show("label", P + UP * 6, { tx = "FLAP FLAP!", c = DOTS[2], size = 0.9 })
				S.hit(me, P, R, 3 * k, { knock = 0, up = 14, fx = item.fx, bag = rec })
				S.warn(P, R, 0.6, c)
			end },
			{ 1.55, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.say(model, "PASSO DEL GRANCHIO!", cR, 0.6)
				S.pose(model, "ArmL", CFrame.Angles(0, 0, 0.4), 0.15)
				S.pose(model, "ArmR", CFrame.Angles(0, 0, -2.8), 0.15)
				S.show("label", P + UP * 6, { tx = "CIC CIAC!", c = DOTS[4], size = 0.9 })
				local _, list = S.hit(me, P - side * 3, R + 3, 3 * k, { knock = 26, fx = item.fx, bag = rec })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "confuse", 0.8)
				end
			end },
			-- il secchio d'acqua
			{ 1.65, function()
				if not S.alive(rec) then
					return
				end
				S.say(model, "E ORA... TUTTI IN ACQUA!", WATER, 0.8)
				S.warn(P, R, 0.75, WATER)
				local pail = S.part({ shape = "Cylinder", size = Vector3.new(2.2, 2.2, 2.2), color = cR, life = 1.6,
					cf = CFrame.new(P + UP * 13) * CFrame.Angles(0, 0, math.pi / 2) })
				local water = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 2, 2), color = WATER, transp = 0.2, life = 1.6 })
				S.anim(0.7, function(a)
					local y = 13 - 4 * S.ease.out(a)
					local tip = math.min(1, a * 1.4) * 2.4
					local cf = CFrame.new(P + UP * y) * CFrame.Angles(tip, 0, 0)
					pail.CFrame = cf * CFrame.Angles(0, 0, math.pi / 2)
					water.CFrame = cf * CFrame.new(0, 1.05, 0) * CFrame.Angles(0, 0, math.pi / 2)
				end, function()
					S.fade(pail, 0.4)
					S.remove(water)
				end)
			end },
			{ 2.4, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 6, { tx = "SPLAAASH!", c = WATER, size = 1.4 })
				S.show("props", P + UP * 2, { c = WATER, c2 = Color3.new(1, 1, 1), n = 12, mode = "ball" })
				S.fx("blast", { c = WATER, pos = P, r = R })
				S.hit(me, P, R, 7 * k, { knock = 22, up = 8, slow = 1.5, fx = item.fx, bag = rec })
			end },
			{ 2.9, function()
				if me.alive then
					S.say(model, "BRAVISSIMI! APPLAUSO!", cR, 0.7)
					S.show("confetti", P + UP * 3, { c = cR, c2 = DOTS[2], n = 14 })
					S.pose(model, "ArmL", CFrame.new(), 0.25)
					S.pose(model, "ArmR", CFrame.new(), 0.25)
				end
			end },
			{ 3.3, function()
				me.ballo = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 7, range = 30, pause = 3.1, next = G.now() + 0.4, fn = function(me, t)
				return dance(me, t, rec)
			end }
		end,
	}
end
