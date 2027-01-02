-- ARBITRO (stella G, summon): l'arbitro corre e fischia come sempre, ma ogni tanto concede la PUNIZIONE.
-- Fischio "FRRT!", mette il pallone per terra e con la bomboletta traccia una riga di schiuma bianca
-- fino al nemico (l'avviso). Conta "UNO... DUE... TRE!" alzando la mano, poi calcia: il pallone corre
-- lungo la riga e travolge chi c'e' sopra. Se colpisce: "REGOLARE!" e coriandoli bianchi e neri.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FOAM = Color3.fromRGB(250, 250, 250)
	local GREEN = Color3.fromRGB(60, 200, 90)

	local function freeKick(me, t, rec)
		if me.kicking or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(255, 220, 40))
		me.kicking = true
		S.hold(me, 2.4)
		local A = S.ground(G.pos(me))
		local T = S.ground(G.pos(t))
		local d = G.flatDir(A, T)
		local LEN = math.min(40, (Vector3.new(T.X - A.X, 0, T.Z - A.Z)).Magnitude + 10)
		me.facing = d
		S.say(me.model, "FRRT! PUNIZIONE!", c, 0.9)
		S.show("ring", me, { c = FOAM, r = 3 })
		local B = A + d * 2.5 + UP * 1
		local ball = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), color = FOAM, mat = "SmoothPlastic", life = 3, cf = CFrame.new(B) })
		local patch = S.part({ shape = "Ball", size = Vector3.new(2.05, 0.9, 0.9), color = Color3.fromRGB(20, 20, 20), life = 3, cf = CFrame.new(B) })
		-- la riga di schiuma si allunga davanti al pallone
		local foam = S.part({ size = Vector3.new(1.6, 0.12, 0.1), color = FOAM, mat = "SmoothPlastic", life = 2 })
		S.anim(0.6, function(a)
			local len = LEN * a
			if foam.Parent and len > 0.1 then
				foam.Size = Vector3.new(1.6, 0.12, len)
				foam.CFrame = S.face(A + d * (2.5 + len / 2) + UP * 0.08, d)
			end
		end)
		S.say(A + d * 6 + UP * 2, "PSSSST", FOAM, 0.6)
		S.pose(me.model, "ArmR", CFrame.Angles(math.rad(-160), 0, 0), 0.2)
		local words = { "UNO...", "DUE...", "TRE!" }
		for i = 1, 3 do
			G.after(0.25 + i * 0.25, function()
				if me.model and me.model.Parent then
					S.say(me.model, words[i], c, 0.3)
				end
			end, "arbitro")
		end
		-- il calcio
		G.after(1.15, function()
			if me.model and me.model.Parent then
				S.pose(me.model, "ArmR", CFrame.new(), 0.2)
				S.pose(me.model, "LegR", CFrame.Angles(math.rad(-70), 0, 0), 0.1)
				G.after(0.25, function()
					if me.model and me.model.Parent then
						S.pose(me.model, "LegR", CFrame.new(), 0.2)
					end
				end, "arbitro")
			end
			if not (S.alive(rec) and me.alive) then
				S.fade(ball, 0.3)
				S.fade(patch, 0.3)
				return
			end
			S.fade(foam, 0.6)
			local pos, gone, seen, spin = B, 0, {}, 0
			local hitAny = false
			S.loop(function(dt)
				if not (S.alive(rec) and ball.Parent) then
					return false
				end
				local step = 80 * dt
				local nxt = pos + d * step
				gone = gone + step
				spin = spin + dt * 20
				local list = S.sweep(me, pos, nxt, 1.8, 8 * k, { knock = 40, up = 15, stun = 0.6, fx = item.fx, bag = rec }, seen)
				if list[1] then
					hitAny = true
				end
				pos = nxt
				ball.CFrame = CFrame.new(pos) * CFrame.Angles(spin, 0, 0)
				patch.CFrame = ball.CFrame
				if gone >= LEN then
					if hitAny then
						S.show("label", pos + UP * 4, { tx = "REGOLARE!", c = GREEN, size = 1.2 })
						S.show("confetti", pos + UP * 3, { c = FOAM, c2 = Color3.fromRGB(20, 20, 20), n = 20 })
					else
						S.say(pos + UP * 3, "FUORI!", c, 0.7)
					end
					S.fade(ball, 0.4)
					S.fade(patch, 0.4)
					return false
				end
				return true
			end, 1.5)
		end, "arbitro")
		G.after(2.2, function()
			me.kicking = nil
		end, "arbitro")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 32,
				pause = 1,
				next = G.now() + 0.5,
				fn = function(me, t)
					return freeKick(me, t, rec)
				end,
			}
		end,
	}
end
