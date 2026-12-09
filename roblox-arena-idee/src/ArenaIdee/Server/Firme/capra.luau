-- CAPRA (stella D): la capra combatte con le sue testate. In piu' bela "MEEEH!" a tutto volume, raspa
-- il terreno con la zampa (la corsia si accende) e parte a testa bassa: la cornata fa volare il nemico.
-- Poi gli salta in cima come su una roccia (cerchio = avviso), si piazza sulla sua testa e gli mastica
-- il cappello ("CHOMP!"): il cappello si sbriciola in pezzetti. Poi salta giu' tutta soddisfatta.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 245, 235)
	local HAT = Color3.fromRGB(60, 50, 80)

	local function near(o, p, r)
		local q = G.pos(o)
		return Vector3.new(q.X - p.X, 0, q.Z - p.Z).Magnitude <= r + (o.radius or 1)
	end

	local function ram(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, WHITE)
		S.hold(me, 3.6)
		local from = me.pos
		local dir = G.flatDir(from, G.pos(t))
		me.facing = dir
		local goal = S.ground(G.pos(t) + dir * 5)
		local len = (Vector3.new(goal.X, from.Y, goal.Z) - from).Magnitude
		S.say(model, "MEEEH!", c, 0.9)
		S.show("label", model, { tx = "MEEEEEEH!", c = c })
		for i = 1, 3 do
			S.warn(S.ground(from:Lerp(goal, i / 3)), 2.6, 0.8, c)
		end
		-- raspa il terreno tre volte
		for i = 0, 2 do
			S.seq({
				{ i * 0.26, function()
					S.pose(model, "LegFR", CFrame.Angles(math.rad(-50), 0, 0), 0.12)
					S.fx("poof", { pos = from + dir * 1.5, r = 1, c = Color3.fromRGB(150, 120, 80) })
				end },
				{ i * 0.26 + 0.13, function()
					S.pose(model, "LegFR", CFrame.Angles(math.rad(30), 0, 0), 0.12)
				end },
			})
		end
		local victim
		S.seq({ { 0.8, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			S.pose(model, "LegFR", CFrame.new(), 0.1)
			S.fx("dash", { model = model, c = c })
			local seen = {}
			local last = from
			S.anim(0.35, function(a)
				if not me.alive then
					return
				end
				local p = from + dir * (len * a)
				me.pos = p
				me.facing = dir
				local got = S.sweep(me, last + UP, p + UP, 2.4, 9 * k, { knock = 35, up = 55, fx = item.fx, bag = rec }, seen)
				if got[1] and not victim then
					victim = got[1]
					S.show("label", victim, { tx = "BOING!", c = c })
				end
				last = p
			end, function()
				if not (victim and victim.alive and me.alive and S.alive(rec)) then
					return
				end
				-- in cima al nemico: avviso e cappello che spunta
				S.seq({ { 0.6, function()
					if not (victim.alive and me.alive) then
						return
					end
					local spot = S.ground(G.pos(victim))
					S.warn(spot, 3, 0.6, c)
					local hat = S.prop("hat", "top", { HAT, Color3.fromRGB(200, 40, 40) }, 1.2)
					S.remove(hat, 3)
					S.anim(1.8, function()
						if hat.Parent and victim.alive then
							S.place(hat, CFrame.new(G.pos(victim) + UP * 3))
						end
					end)
					local a0 = me.pos
					S.anim(0.6, function(a)
						if me.alive then
							me.pos = a0:Lerp(spot, a)
							me.hover = 6 * math.sin(a * math.pi) + 5 * a
						end
					end, function()
						if not (me.alive and S.alive(rec)) then
							return
						end
						if victim.alive and near(victim, spot, 3) then
							S.hitOne(me, victim, 5 * k, { knock = 0, stun = 0.5, fx = item.fx, bag = rec })
							S.show("label", victim, { tx = "CHOMP!", c = c })
							S.say(model, "GNAM GNAM", c, 0.8)
							if hat.Parent then
								S.show("props", hat, { c = HAT, n = 6, mode = "box" })
								S.fade(hat, 0.6)
							end
						else
							S.say(model, "MEH?", c, 0.6)
						end
						-- salto giu'
						S.seq({ { 0.8, function()
							if me.alive then
								local b = me.pos
								local land = S.ground(b - dir * 4)
								S.anim(0.4, function(a)
									if me.alive then
										me.pos = b:Lerp(land, a)
										me.hover = 5 * (1 - a) * (1 - a) + 3 * math.sin(a * math.pi)
									end
								end, function()
									S.release(me)
									S.fx("poof", { pos = land, r = 2, c = c })
								end)
							end
						end } })
					end)
				end } })
			end)
		end } })
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 24,
				pause = 3.4,
				next = G.now() + 0.8,
				fn = function(me, t)
					return ram(me, t, rec)
				end,
			}
		end,
	}
end
