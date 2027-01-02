-- LOTTATORE DI SUMO (stella D, creatura): intorno a lui si disegna per terra un grande cerchio di
-- corda (l'avviso). Alza una gamba e batte il piede "DON!", poi l'altra "DON!": l'arena trema e chi e'
-- nel cerchio rallenta. Poi allarga le braccia e spinge con la pancia in avanti: chi viene buttato
-- FUORI DAL CERCHIO prende anche il colpo della sconfitta ("FUORI!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ROPE = Color3.fromRGB(235, 220, 170)
	local SAND = Color3.fromRGB(215, 190, 140)

	local function ring(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, ROPE)
		local R = 11 * math.clamp(item.size or 1, 1, 1.6)
		local center = S.ground(me.pos)
		S.hold(me, 3)
		me.facing = G.flatDir(me.pos, G.pos(t))
		-- il cerchio di corda e la sabbia
		local floor = S.part({ shape = "Cylinder", size = Vector3.new(0.2, R * 2, R * 2), cf = CFrame.new(center + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2), color = SAND, mat = "Sand", transp = 0.35, life = 3.4 })
		local rope = S.part({ shape = "Cylinder", size = Vector3.new(0.3, R * 2 + 1, R * 2 + 1), cf = CFrame.new(center + UP * 0.05) * CFrame.Angles(0, 0, math.pi / 2), color = c, neon = true, transp = 0.2, life = 3.4 })
		S.warn(center, R, 1.6, c)
		S.say(model, "PRONTI...!", c, 0.9)
		local function stomp(leg, at)
			S.seq({
				{ at, function()
					if model.Parent then
						S.pose(model, leg, CFrame.Angles(0, 0, leg == "LegL" and -0.9 or 0.9), 0.3)
					end
				end },
				{ at + 0.4, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					S.pose(model, leg, CFrame.new(), 0.08)
					S.fx("quake", { pos = S.ground(me.pos), r = R })
					S.show("label", me.pos + UP * 6, { tx = "DON!", c = c })
					S.hit(me, center, R, 3 * k, { knock = 0, slow = 1.2, fx = item.fx, bag = rec })
				end },
			})
		end
		stomp("LegL", 0.2)
		stomp("LegR", 0.8)
		-- spinta di pancia
		S.seq({
			{ 1.3, function()
				if not me.alive then
					return
				end
				S.pose(model, "ArmL", CFrame.Angles(-1.4, 0, 0), 0.3)
				S.pose(model, "ArmR", CFrame.Angles(-1.4, 0, 0), 0.3)
				S.warn(S.ground(me.pos + me.facing * 6), 6, 0.6, c)
			end },
			{ 1.9, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local a = me.pos
				local b = me.pos + me.facing * 12
				S.fx("dash", { model = model, c = c })
				S.say(model, "SPINTAAA!", c, 0.7)
				local pushed = {}
				for _, e in ipairs(G.targets(me.team, (a + b) / 2, 10)) do
					local o = e.u
					if G.hitDist(o, a, b) <= 4 + (o.radius or 1) then
						pushed[#pushed + 1] = o
						S.hitOne(me, o, 7 * k, { knock = 95, fx = item.fx, bag = rec })
					end
				end
				S.seq({
					{ 0.6, function()
						for i = 1, #pushed do
							local o = pushed[i]
							if o.alive and me.alive then
								local d = G.pos(o) - center
								if Vector3.new(d.X, 0, d.Z).Magnitude > R then
									S.hitOne(me, o, 5 * k, { knock = 10, bag = rec })
									S.show("label", G.pos(o) + UP * 4, { tx = "FUORI!", c = Color3.fromRGB(255, 80, 60) })
								end
							end
						end
					end },
				})
			end },
			{ 2.6, function()
				if model.Parent then
					S.pose(model, "ArmL", CFrame.new(), 0.3)
					S.pose(model, "ArmR", CFrame.new(), 0.3)
				end
				if floor.Parent then
					S.fade(floor, 0.5)
				end
				if rope.Parent then
					S.fade(rope, 0.5)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 16,
				pause = 3,
				fn = function(me, t)
					return ring(me, t, rec)
				end,
			}
		end,
	}
end
