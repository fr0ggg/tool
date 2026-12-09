-- ROBOT BALLERINO (stella N, summon): salta addosso a tempo come sempre. Ogni tanto pero' parte il suo
-- programma di ballo: per terra fino al nemico si accendono le PIASTRELLE CON LE FRECCE e lui le segue a
-- scatti, "SINISTRA! DESTRA! SINISTRA!", con le braccia a robot. L'ultima piastrella, rossa, e' sotto il
-- nemico: salto finale e atterraggio in SPACCATA, "TA-DAAA!"... ma resta incastrato: "BZZT... AIUTO".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(255, 60, 60)
	local WORDS = { "SINISTRA!", "DESTRA!", "SINISTRA!" }

	local function dance(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cA = item.colors[2] or Color3.fromRGB(80, 160, 255)
		local cB = item.colors[1] or Color3.fromRGB(200, 205, 215)
		local c = G.fxColor(item.fx, RED)
		S.hold(me, 3.4)
		local h0 = me.hover or 0
		local A = me.pos
		local P = S.ground(G.pos(t))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.01 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		me.facing = d
		local side = Vector3.new(-d.Z, 0, d.X)
		local spots, tiles = {}, {}
		for i = 1, 4 do
			local f = i / 4
			local off = (i == 4) and 0 or ((i % 2 == 1) and -2.2 or 2.2)
			spots[i] = S.ground(A:Lerp(P, f)) + side * off
			local col = (i == 4) and c or ((i % 2 == 1) and cA or cB)
			local look = (i == 4) and d or (side * ((off < 0) and -1 or 1))
			local cf = S.face(spots[i] + UP * 0.08, look)
			tiles[i] = S.part({ size = Vector3.new(3, 0.15, 3), color = col, neon = true, transp = 0.35, life = 3.2, cf = cf })
			S.part({ shape = "Wedge", size = Vector3.new(0.3, 1.2, 1.6), color = Color3.new(1, 1, 1), neon = true, life = 3.2, cf = cf * CFrame.new(0, 0.2, 0) * CFrame.Angles(-math.pi / 2, 0, 0) })
		end
		S.say(model, "PROGRAMMA DI BALLO: AVVIO!", cA, 0.6)
		S.warn(P, 3.6, 0.6, c)
		for i = 1, 3 do
			G.after(0.45 + (i - 1) * 0.35, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local from = me.pos
				S.anim(0.12, function(a)
					if me.alive then
						me.pos = from:Lerp(spots[i], a)
					end
				end)
				local up = (i % 2 == 1) and "ArmL" or "ArmR"
				local down = (i % 2 == 1) and "ArmR" or "ArmL"
				S.pose(model, up, CFrame.Angles(0, 0, (up == "ArmL") and -1.6 or 1.6), 0.1)
				S.pose(model, down, CFrame.new(), 0.1)
				S.say(model, WORDS[i], cA, 0.35)
				S.fx("pulse", { c = tiles[i].Color, pos = spots[i], r = 2 })
				S.fade(tiles[i], 0.3)
			end, "ballerino passo")
		end
		G.after(1.15, function()
			if S.alive(rec) then
				S.warn(P, 3.8, 0.85, c)
				S.show("label", P + UP * 6, { tx = "SU!", c = c, size = 1 })
			end
		end, "ballerino avviso")
		G.after(1.5, function()
			if not (me.alive and S.alive(rec) and model.Parent) then
				return
			end
			local from = me.pos
			S.pose(model, "ArmL", CFrame.Angles(0, 0, -2.8), 0.2)
			S.pose(model, "ArmR", CFrame.Angles(0, 0, 2.8), 0.2)
			S.anim(0.4, function(a)
				if me.alive then
					me.pos = from:Lerp(P, a)
					me.hover = h0 + math.sin(a * math.pi) * 6
				end
			end, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				me.hover = h0
				S.pose(model, "LegL", CFrame.Angles(0, 0, -1.4), 0.08)
				S.pose(model, "LegR", CFrame.Angles(0, 0, 1.4), 0.08)
				S.show("label", P + UP * 6, { tx = "TA-DAAA!", c = cA, size = 1.3 })
				S.show("confetti", P + UP * 2, { c = cA, c2 = cB, n = 14 })
				S.shake(P, 0.4)
				S.fx("quake", { pos = P, r = 4 })
				S.hit(me, P, 4, 10 * k, { knock = 14, up = 10, fx = item.fx, bag = rec })
				S.fade(tiles[4], 0.4)
			end)
		end, "ballerino salto")
		G.after(2.4, function()
			if model.Parent then
				S.say(model, "BZZT... INCASTRATO. AIUTO.", cA, 0.7)
				S.show("glitch", model, { c = cA, dur = 0.6 })
			end
		end, "ballerino incastrato")
		G.after(3.2, function()
			if model.Parent then
				for _, j in ipairs({ "ArmL", "ArmR", "LegL", "LegR" }) do
					S.pose(model, j, CFrame.new(), 0.15)
				end
			end
		end, "ballerino riparte")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 30,
				pause = 3.4,
				fn = function(me, t)
					return dance(me, t, rec)
				end,
			}
		end,
	}
end
