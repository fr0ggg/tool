-- GRANCHIO (stella C): il granchio alza le chele e le fa schioccare "CLIC CLAC!", poi corre DI LATO
-- velocissimo a zig-zag attorno al nemico lasciando una fila di orme nella sabbia. Sotto le caviglie
-- del nemico compare un cerchietto rosso: PIZZICO! Chi viene pizzicato saltella su un piede gridando
-- "AHIA! AHIA!" (tre saltelli, piu' lento). Poi il granchio torna indietro di lato, fiero.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(240, 70, 50)
	local SAND = Color3.fromRGB(230, 205, 140)

	local function pinch(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, RED)
		S.hold(me, 2.4)
		local home = me.pos
		local tp = S.ground(G.pos(t))
		local fwd = G.flatDir(home, tp)
		local side = Vector3.new(-fwd.Z, 0, fwd.X)
		-- il granchio guarda di lato rispetto a dove corre
		me.facing = side

		-- 1) chele in alto e schiocco
		S.pose(model, "ArmL", CFrame.Angles(math.rad(-50), 0, math.rad(20)), 0.2)
		S.pose(model, "ArmR", CFrame.Angles(math.rad(-50), 0, math.rad(-20)), 0.2)
		S.say(model, "CLIC CLAC!", c, 0.7)
		S.warn(tp, 2.5, 0.9, c)

		-- 2) corsa laterale a zig-zag con le orme
		local pts = {}
		local n = 4
		for i = 1, n do
			local a = i / n
			pts[i] = S.ground(home:Lerp(tp - fwd * 1.5, a) + side * ((i % 2 == 0) and 2.5 or -2.5) * (1 - a))
		end
		local leg = 0.9 / n
		for i = 1, n do
			G.after((i - 1) * leg, function()
				if not me.alive then
					return
				end
				local from = me.pos
				local to = pts[i]
				S.anim(leg, function(a)
					if me.alive then
						me.pos = S.ground(from:Lerp(to, a))
						me.hover = math.abs(math.sin(a * math.pi * 2)) * 0.4
					end
				end)
				S.part({ size = Vector3.new(0.5, 0.08, 0.5), cf = CFrame.new(to + UP * 0.05), color = SAND, transp = 0.2, life = 1.6 })
				S.pose(model, (i % 2 == 0) and "ArmL" or "ArmR", CFrame.Angles(math.rad(-20), 0, 0), leg * 0.8)
			end, "corsa di lato")
		end

		S.seq({
			-- 3) pizzico
			{ 0.9, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.pose(model, "ArmL", CFrame.Angles(math.rad(-10), math.rad(25), 0), 0.08)
				S.pose(model, "ArmR", CFrame.Angles(math.rad(-10), math.rad(-25), 0), 0.08)
				S.fx("bite", { model = model, pos = tp })
				local hitN, list = S.hit(me, tp, 2.8, 6 * k, { knock = 5, slow = 1.8, fx = item.fx, bag = rec })
				for i = 1, #list do
					local o = list[i].u
					S.say(G.pos(o) + UP * 3, "AHIA! AHIA!", c, 1.2)
					-- saltella su un piede
					for j = 0, 2 do
						G.after(j * 0.35, function()
							if o.alive then
								G.knock(o, UP * 28 + Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * 8)
							end
						end, "saltelli")
					end
				end
				if hitN > 0 then
					S.show("label", tp + UP * 4, { tx = "PIZZICO!", c = c })
				end
			end },
			-- 4) torna indietro di lato
			{ 1.3, function()
				if not me.alive then
					return
				end
				local from = me.pos
				S.anim(0.8, function(a)
					if me.alive then
						me.pos = S.ground(from:Lerp(home, a))
					end
				end)
				if model.Parent then
					S.pose(model, "ArmL", CFrame.new(), 0.3)
					S.pose(model, "ArmR", CFrame.new(), 0.3)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 5,
				range = 20,
				pause = 2.2,
				fn = function(me, t)
					return pinch(me, t, rec)
				end,
			}
		end,
	}
end
