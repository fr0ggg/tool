-- MANICHINO (stella Q, summon): il manichino da vetrina, allegro e un po' goffo, che si prende le botte al
-- posto tuo arriva come sempre. Ogni tanto pero' vuole fare la SFILATA: da lui fino al nemico si accende una
-- fila di lucine da passerella (sono l'avviso), "TUTTI A GUARDARE ME!", e parte impettito a passo di modello,
-- una mano sul fianco e poi l'altra. In fondo tenta la piroetta finale, "E... GIRAVOLTA!", ma inciampa sul
-- suo piedistallo e rovina addosso al nemico: "BADABUM!". Si rialza tutto contento: "OPS! SCUSATE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BULB = Color3.fromRGB(255, 235, 150)
	local PINK = Color3.fromRGB(255, 140, 190)
	local NB = 6

	local function catwalk(me, t, rec)
		if not (t and t.alive and me.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, PINK)
		local start = me.pos
		local P = S.ground(G.pos(t))
		local d = G.flatDir(start, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, 1)
		end
		local dist = math.max(0, (Vector3.new(P.X, 0, P.Z) - Vector3.new(start.X, 0, start.Z)).Magnitude - 3.5)
		local stop = start + d * dist
		S.hold(me, 2.7)
		S.say(me.model, "TUTTI A GUARDARE ME!", PINK, 0.8)
		S.warn(P, 3.6, 2.0, c)
		local bulbs = {}
		for i = 1, NB do
			local bp = S.ground(start:Lerp(P, (i - 0.5) / NB)) + UP * 0.3
			bulbs[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = Color3.fromRGB(120, 110, 90), pos = bp, life = 2.6 })
			G.after(0.05 * i, function()
				if bulbs[i].Parent then
					bulbs[i].Color = BULB
					bulbs[i].Material = Enum.Material.Neon
				end
			end, "manichino")
		end
		local function arm(name, ang)
			if me.model and me.model.Parent then
				S.pose(me.model, name, CFrame.Angles(0, 0, ang), 0.15)
			end
		end
		-- passo di modello: avanti con le mani sul fianco alternate
		S.anim(1.1, function(a)
			if not me.alive then
				return
			end
			me.pos = S.ground(start:Lerp(stop, a))
			me.facing = d
			me.hover = math.abs(math.sin(a * math.pi * 4)) * 0.5
		end)
		for i = 0, 3 do
			G.after(0.3 + i * 0.27, function()
				arm((i % 2 == 0) and "ArmL" or "ArmR", (i % 2 == 0) and 0.9 or -0.9)
				arm((i % 2 == 0) and "ArmR" or "ArmL", 0)
			end, "manichino")
		end
		S.seq({
			{ 1.15, function()
				if not me.alive then
					return
				end
				S.say(me.model, "E... GIRAVOLTA!", PINK, 0.6)
				arm("ArmL", 2.6)
				arm("ArmR", -2.6)
				S.anim(0.45, function(a)
					if me.alive then
						local th = a * math.pi * 2
						me.facing = d * math.cos(th) + Vector3.new(-d.Z, 0, d.X) * math.sin(th)
					end
				end)
			end },
			{ 1.6, function()
				if not me.alive then
					return
				end
				S.show("label", stop + UP * 6, { tx = "OPS!", c = BULB, size = 0.9 })
				local from = me.pos
				S.anim(0.4, function(a)
					if me.alive then
						me.pos = S.ground(from:Lerp(P, a))
						me.facing = d
						me.hover = math.sin(a * math.pi) * 2.5
					end
				end, function()
					me.hover = 0
					if not (me.alive and S.alive(rec)) then
						return
					end
					S.show("label", P + UP * 6, { tx = "BADABUM!", c = c, size = 1.3 })
					S.fx("thud", { pos = P, r = 3.6 })
					S.show("confetti", P + UP * 3, { c = PINK, c2 = BULB, n = 10 })
					S.hit(me, P, 3.6, 9 * k, { knock = 14, up = 8, stun = 0.6, fx = item.fx, bag = rec })
				end)
			end },
			{ 2.3, function()
				arm("ArmL", 0)
				arm("ArmR", 0)
				if me.model and me.model.Parent then
					S.say(me.model, "OPS! SCUSATE!", PINK, 0.6)
				end
				for i = 1, NB do
					S.fade(bulbs[i], 0.3)
				end
			end },
			{ 2.7, function()
				S.release(me)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 32,
				pause = 2.7,
				fn = function(me, t)
					return catwalk(me, t, rec)
				end,
			}
		end,
	}
end
