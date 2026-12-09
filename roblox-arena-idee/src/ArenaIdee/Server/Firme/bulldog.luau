-- BULLDOG (stella F, evocazione): il bulldog si prende i colpi come sempre. Ogni tanto pianta le zampe,
-- gonfia il petto e ringhia "GRRR... TIRA PURE!": il collare borchiato si accende e per un attimo i
-- proiettili nemici vicini curvano verso di lui e se li mangia ("GNAM!"), mentre chi gli sta attorno
-- viene trascinato un passo piu' vicino. Poi davanti a lui si accende il cerchio e "WOOF!": un abbaio
-- enorme a ventaglio che spinge via. Piu' colpi ha mangiato, piu' l'abbaio fa male.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LEATHER = Color3.fromRGB(60, 30, 25)
	local STUD = Color3.fromRGB(255, 210, 80)

	local function bark(me, rec)
		local model = me.model
		if not (model and model.Parent and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, STUD)
		local h = me.height or 4
		local eaten = 0
		S.hold(me, 2.3)
		S.pose(model, "LegFL", CFrame.Angles(math.rad(-25), 0, math.rad(-12)), 0.25)
		S.pose(model, "LegFR", CFrame.Angles(math.rad(-25), 0, math.rad(12)), 0.25)
		S.pose(model, "Tail", CFrame.Angles(math.rad(-40), 0, 0), 0.25)
		S.say(model, "GRRR... TIRA PURE!", c, 1.2)
		local collar = S.part({ shape = "Cylinder", size = Vector3.new(0.5, h * 0.55, h * 0.55), color = LEATHER, mat = "Fabric", life = 2.3 })
		local studs = {}
		for i = 1, 4 do
			studs[i] = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = c, neon = true, life = 2.3 })
		end
		local function neck()
			return me.pos + me.facing * (h * 0.45) + UP * (h * 0.15)
		end
		S.loop(function(dt, t)
			if not (me.alive and collar.Parent) then
				return false
			end
			local n = neck()
			local cf = S.face(n, me.facing)
			collar.CFrame = cf * CFrame.Angles(0, math.pi / 2, 0)
			for i = 1, 4 do
				local a = i / 4 * math.pi * 2 + t * 2
				studs[i].CFrame = cf * CFrame.new(math.cos(a) * h * 0.3, math.sin(a) * h * 0.3, 0)
			end
			if t < 1.5 then
				local list = S.projectiles(me, n, 18)
				for i = 1, #list do
					local p = list[i]
					local to = n - p.pos
					if to.Magnitude < 3 then
						S.absorb(p)
						eaten = eaten + 1
						S.show("label", n + UP * 2, { tx = "GNAM!", c = c })
					elseif p.vel then
						p.vel = to.Unit * math.max(40, p.vel.Magnitude)
					end
				end
			end
			return t < 2.3
		end, 2.4)
		local f0 = me.facing
		local front
		S.seq({
			{ 0.5, function()
				if not me.alive then
					return
				end
				local list = S.targets(me.team, me.pos, 12)
				for i = 1, #list do
					G.knock(list[i].u, G.flatDir(G.pos(list[i].u), me.pos) * 28 + UP * 6)
				end
				S.show("ring", me.pos, { c = c, r = 12 })
			end },
			{ 1.0, function()
				if not me.alive then
					return
				end
				f0 = me.facing
				front = me.pos + f0 * 6.5
				S.warn(S.ground(front), 6.5, 0.6, c)
			end },
			{ 1.6, function()
				if not (me.alive and front and S.alive(rec)) then
					return
				end
				S.pose(model, "LegFL", CFrame.new(), 0.2)
				S.pose(model, "LegFR", CFrame.new(), 0.2)
				S.pose(model, "Tail", CFrame.Angles(math.rad(30), 0, 0), 0.2)
				S.show("label", neck() + UP * 3, { tx = "WOOF!", c = c, size = 1 + eaten * 0.15 })
				S.fx("cone", { c = c, dir = f0, from = me.pos, range = 13 })
				S.shake(me.pos, 1)
				S.cone(me, me.pos, f0, 13, 80, (7 + 3 * math.min(eaten, 5)) * k, { knock = 70, up = 10, fx = item.fx, bag = rec })
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 14,
				pause = 2.3,
				fn = function(me)
					return bark(me, rec)
				end,
			}
		end,
	}
end
