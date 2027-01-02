-- CAVALLO A DONDOLO (stella G, evocazione): il cavallino prende a testate come sempre. Ogni tanto si
-- ferma e sulla groppa gli salta un ORSETTO DI PEZZA. Il cavallo dondola sempre piu' forte, "CRIC... CROC...",
-- mentre sotto il nemico si accende il cerchio. All'ultima dondolata l'orsetto viene catapultato in aria
-- e atterra di pancia sul nemico: "PUF!" in una nuvola di imbottitura. Poi torna in sella e saluta.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FUR = Color3.fromRGB(170, 115, 70)
	local SNOUT = Color3.fromRGB(235, 205, 165)
	local WOOD = Color3.fromRGB(150, 90, 45)

	local function catapult(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(200, 40, 40))
		local h = S.height(model)
		S.hold(me, 2.6)
		local d = G.flatDir(me.pos, G.pos(t))
		me.facing = d
		-- l'orsetto: pancia, testa, due orecchie, muso
		local body = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = FUR, mat = "Fabric", life = 3 })
		local head = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = FUR, mat = "Fabric", life = 3 })
		local earL = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = FUR, mat = "Fabric", life = 3 })
		local earR = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = FUR, mat = "Fabric", life = 3 })
		local snout = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.4, 0.45), color = SNOUT, mat = "Fabric", life = 3 })
		-- l'asse a dondolo sotto gli zoccoli (il modello non si puo' inclinare: dondola l'asse)
		local rocker = S.part({ size = Vector3.new(0.5, 0.3, h * 1.4), color = WOOD, mat = "Wood", life = 3 })
		local amp, rock, fly = 0, 0, nil
		S.loop(function(dt, tt)
			if not (body.Parent and model.Parent) then
				S.remove(rocker)
				return false
			end
			rock = math.sin(tt * 9) * amp
			local base = S.face(me.pos + UP * 0.2, d)
			rocker.CFrame = base * CFrame.Angles(rock * 0.5, 0, 0)
			local cf = fly or (S.cf(model) * CFrame.new(0, h * 0.75 + math.abs(rock) * 1.5, 0.2) * CFrame.Angles(rock, 0, 0))
			body.CFrame = cf
			head.CFrame = cf * CFrame.new(0, 1.1, -0.1)
			earL.CFrame = head.CFrame * CFrame.new(-0.45, 0.45, 0)
			earR.CFrame = head.CFrame * CFrame.new(0.45, 0.45, 0)
			snout.CFrame = head.CFrame * CFrame.new(0, -0.1, -0.5)
			return tt < 2.8
		end, 3)
		S.say(body, "HOP, IN SELLA!", SNOUT, 0.7)
		S.anim(1.1, function(a)
			amp = 0.15 + a * 0.35
		end)
		for i = 0, 3 do
			G.after(i * 0.28, function()
				if me.alive and model.Parent then
					local s = (i % 2 == 0) and 1 or -1
					S.pose(model, "LegFL", CFrame.Angles(math.rad(25 * s), 0, 0), 0.14)
					S.pose(model, "LegFR", CFrame.Angles(math.rad(25 * s), 0, 0), 0.14)
					S.pose(model, "LegBL", CFrame.Angles(math.rad(-25 * s), 0, 0), 0.14)
					S.pose(model, "LegBR", CFrame.Angles(math.rad(-25 * s), 0, 0), 0.14)
					S.show("label", me.pos + UP * (h + 2), { tx = (i % 2 == 0) and "CRIC..." or "CROC...", c = WOOD, size = 0.5 })
				end
			end, "dondolo")
		end
		local P = S.ground(G.pos(t))
		S.warn(P, 4, 1.4, c)
		S.seq({
			{ 1.15, function()
				if not (me.alive and body.Parent and S.alive(rec)) then
					return
				end
				amp = 0
				S.say(body, "WIIII!", SNOUT, 0.6)
				local a0 = body.Position
				S.anim(0.45, function(a)
					local p = a0:Lerp(P + UP * 1.2, a) + UP * (8 * 4 * a * (1 - a))
					fly = CFrame.new(p) * CFrame.Angles(a * 6, 0, 0)
				end)
			end },
			{ 1.6, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 4, { tx = "PUF!", c = SNOUT, size = 1.2 })
				S.show("props", P + UP, { c = Color3.new(1, 1, 1), n = 10, mode = "ball", size = 0.35 })
				S.fx("poof", { c = SNOUT, pos = P, r = 4 })
				S.hit(me, P, 4, 10 * k, { knock = 25, stun = 0.7, fx = item.fx, bag = rec })
				for _, n in ipairs({ "LegFL", "LegFR", "LegBL", "LegBR" }) do
					S.pose(model, n, CFrame.new(), 0.2)
				end
			end },
			{ 2.0, function()
				-- l'orsetto rimbalza indietro verso la sella
				local a0 = body.Position
				S.anim(0.45, function(a)
					if model.Parent then
						local seat = S.cf(model).Position + UP * (h * 0.75)
						fly = CFrame.new(a0:Lerp(seat, a) + UP * (5 * 4 * a * (1 - a)))
					end
				end, function()
					fly = nil
					S.say(body, "IN SELLA, SI RIPARTE!", SNOUT, 0.5)
				end)
			end },
			{ 2.75, function()
				S.fade(body, 0.2)
				S.fade(head, 0.2)
				S.remove(earL)
				S.remove(earR)
				S.remove(snout)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 30,
				pause = 2.6,
				fn = function(me, t)
					return catapult(me, t, rec)
				end,
			}
		end,
	}
end
