-- BUGIA (stella G, summon): il finto te attira i colpi come sempre, ma racconta FROTTOLE, e per davvero.
-- Ogni tanto si mette la mano sul cuore e giura una frottola ("GIURO, SONO IO QUELLO VERO!"); attorno al
-- nemico si accendono cinque cerchietti e dal bugiardo schizzano cinque palle bianche e nere che
-- rimbalzano una volta e piombano li': "FROTTOLE!". Quando lo colpisci, lui si inventa subito una scusa.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local BLACK = Color3.fromRGB(30, 30, 35)
	local LIES = { "GIURO, SONO IO QUELLO VERO!", "HO GIA' VINTO, SAI?", "NON E' COLPA MIA!", "IO NON MENTO MAI!" }
	local EXCUSES = { "NON MI HAI PRESO!", "ERA UNA FINTA!", "MI SONO FATTO APPOSTA!", "NON CONTA!" }

	local function frottole(me, t, rec)
		if me.busy or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c1, c2 = item.colors[1] or WHITE, item.colors[2] or BLACK
		me.busy = true
		S.hold(me, 1.8)
		rec.lie = (rec.lie or 0) % #LIES + 1
		S.pose(me.model, "ArmR", CFrame.Angles(math.rad(-70), 0, math.rad(30)), 0.2)
		S.say(me.model, LIES[rec.lie], c1, 1.2)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, P)
		local side = Vector3.new(-d.Z, 0, d.X)
		local spots = { P, P + d * 3.5, P - d * 3.5, P + side * 3.5, P - side * 3.5 }
		for i = 1, 5 do
			S.warn(spots[i], 2.4, 0.9, i % 2 == 1 and c1 or c2)
		end
		G.after(0.35, function()
			if not (S.alive(rec) and me.alive) then
				return
			end
			S.pose(me.model, "ArmR", CFrame.Angles(math.rad(-150), 0, 0), 0.15)
			S.show("label", me.model, { tx = "FROTTOLE!", c = c1, size = 1.1 })
			local from = me.pos + UP * 3
			for i = 1, 5 do
				local B = S.ground(spots[i])
				local mid = S.ground(from:Lerp(B, 0.55))
				local ball = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = i % 2 == 1 and c1 or c2, mat = "SmoothPlastic", life = 1.6 })
				S.fly(ball, from, mid + UP * 0.6, 0.3, 4, function()
					S.fly(ball, mid + UP * 0.6, B + UP * 0.6, 0.25, 3, function()
						S.fx("pop", { c = ball.Color, pos = B, r = 1.6 })
						S.fade(ball, 0.4)
						if S.alive(rec) and me.alive then
							S.hit(me, B, 2.4, (i == 1 and 5 or 3) * k, { knock = 18, up = 12, fx = item.fx, bag = rec })
						end
					end)
				end)
			end
		end, "bugia")
		G.after(1.4, function()
			me.busy = nil
			if me.model and me.model.Parent then
				S.pose(me.model, "ArmR", CFrame.new(), 0.2)
			end
		end, "bugia")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 4.5,
				range = 32,
				pause = 0.9,
				next = G.now() + 0.3,
				fn = function(me, t)
					return frottole(me, t, rec)
				end,
			}
			-- quando lo colpiscono, si inventa una scusa (al massimo una al secondo)
			local quiet = 0
			S.onHurt(u, function()
				if u.alive and u.model and G.now() > quiet then
					quiet = G.now() + 1
					S.say(u.model, EXCUSES[math.random(1, #EXCUSES)], rec.item.colors[1] or WHITE, 0.8)
				end
			end, 12)
		end,
	}
end
