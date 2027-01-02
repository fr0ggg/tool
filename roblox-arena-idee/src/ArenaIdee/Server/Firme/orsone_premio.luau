-- ORSONE DI PELUCHE (stella M, summon): il premio piu' grande del luna park para i colpi come sempre, con la
-- sua coccarda "PRIMO PREMIO" sul pancione. Ogni tanto alza le braccia, "PREMIO SPECIALE!", fa un salto enorme
-- e ricade di pancia sul nemico: "PANCIATA!" (il cerchio rosa e' l'avviso), tra sbuffi di imbottitura.
-- Poi ci resta seduto sopra un momento, "COMODO!", e ogni volta che si aggiusta lo schiaccia: "SCHIAC!".
-- Infine rotola giu' e fa l'inchino: "UN APPLAUSO ALL'ORSO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 140, 190)
	local GOLD = Color3.fromRGB(250, 205, 60)
	local WHITE = Color3.fromRGB(255, 250, 245)

	local function flop(me, t, rec)
		local u = S.owner(rec)
		local model = me.model
		if not (S.alive(rec) and u and u.alive and me.alive and model) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cP = item.colors[1] or PINK
		local c = G.fxColor(item.fx, cP)
		local P = S.ground(G.pos(t))
		local O = S.ground(me.pos)
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		me.facing = d
		local h0 = me.hover or 0
		local H = me.height or 6
		S.hold(me, 3.2)
		-- la coccarda sul pancione
		local rose = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.8, 1.8), color = GOLD, neon = true, life = 3.2 })
		local tail = S.part({ size = Vector3.new(0.6, 1.4, 0.15), color = item.colors[2] or WHITE, life = 3.2 })
		S.loop(function()
			if not (rose.Parent and me.alive) then
				return false
			end
			local cf = CFrame.lookAt(me.pos, me.pos + (me.facing or d)) * CFrame.new(0, (me.hover or 0) + H * 0.5, -(me.radius or 1.5) - 0.3)
			rose.CFrame = cf * CFrame.Angles(0, math.pi / 2, 0)
			tail.CFrame = cf * CFrame.new(0, -1.2, 0.05)
			return true
		end, 3.2)
		S.say(model, "PREMIO SPECIALE!", GOLD, 0.8)
		S.pose(model, "ArmL", CFrame.Angles(0, 0, math.rad(-150)), 0.3)
		S.pose(model, "ArmR", CFrame.Angles(0, 0, math.rad(150)), 0.3)
		S.warn(P, 5, 1.0, c)
		local land = P - d * 0.5
		S.anim(0.95, function(a)
			if me.alive then
				me.pos = O:Lerp(land, a)
				me.hover = h0 + 14 * 4 * a * (1 - a)
			end
		end, function()
			if not (S.alive(rec) and u.alive and me.alive) then
				return
			end
			S.show("label", P + UP * (H + 3), { tx = "PANCIATA!", c = cP, size = 1.5 })
			S.fx("quake", { pos = P, r = 5 })
			S.show("props", P + UP * 2, { c = WHITE, n = 10, mode = "ball" })
			S.hit(me, P, 5, 7 * k, { knock = 8, stun = 1.2, fx = item.fx, bag = rec })
			S.pose(model, "ArmL", CFrame.Angles(0, 0, math.rad(-60)), 0.2)
			S.pose(model, "ArmR", CFrame.Angles(0, 0, math.rad(60)), 0.2)
			S.say(model, "COMODO!", cP, 0.7)
			S.warn(P, 4, 1.25, c)
		end)
		local function wiggle(at)
			G.after(at, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.anim(0.25, function(a)
					me.hover = h0 + 1.5 * math.sin(a * math.pi)
				end, function()
					if not (S.alive(rec) and me.alive) then
						return
					end
					S.show("label", P + UP * (H + 2), { tx = "SCHIAC!", c = WHITE, size = 0.9 })
					S.hit(me, P, 4, 2 * k, { knock = 0, stun = 0.5, fx = item.fx, bag = rec })
				end)
			end, "orsone schiac")
		end
		wiggle(1.55)
		wiggle(2.0)
		G.after(2.4, function()
			if not me.alive then
				return
			end
			local from = me.pos
			local to = S.ground(P + Vector3.new(-d.Z, 0, d.X) * 5)
			S.anim(0.4, function(a)
				if me.alive then
					me.pos = from:Lerp(to, a)
					me.hover = h0
				end
			end, function()
				if me.alive and me.model then
					S.say(me.model, "UN APPLAUSO ALL'ORSO!", GOLD, 0.8)
					S.pose(me.model, "Head", CFrame.Angles(math.rad(35), 0, 0), 0.2)
					S.pose(me.model, "ArmL", CFrame.new(), 0.3)
					S.pose(me.model, "ArmR", CFrame.new(), 0.3)
					G.after(0.4, function()
						if me.alive and me.model then
							S.pose(me.model, "Head", CFrame.new(), 0.2)
						end
					end, "orsone inchino")
				end
			end)
		end, "orsone rotola")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 32,
				pause = 3.2,
				next = G.now() + 0.4,
				fn = function(me, t)
					return flop(me, t, rec)
				end,
			}
		end,
	}
end
