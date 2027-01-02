-- TROLL DI INTERNET (stella G, evocazione): il troll salta addosso e confonde come sempre. Ogni tanto pero'
-- vuole a tutti i costi essere il PRIMO: sotto il nemico si accende un cerchio dorato con un grosso "1" che
-- lampeggia (l'avviso), poi dal terreno schizza su un gradino da podio che lo sbalza in aria. Il troll ci
-- salta sopra, alza le braccia e strilla "PRIMO! PRIMO!" tra i coriandoli; chi e' caduto resta confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 205, 60)
	local GREEN = Color3.fromRGB(110, 170, 90)

	local function first(rec, me, t)
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, GOLD)
		local P = S.ground(G.pos(t))
		local R = 3.6 * math.clamp(item.size or 1, 0.8, 1.5)
		me.busy = true
		S.hold(me, 2.6)
		S.say(me.model, "PRIMO!", item.colors[1] or GREEN, 0.6)
		S.warn(P, R, 0.8, c)
		S.show("glyphs", P + UP * 2, { tx = "1", c = c, n = 6, mode = "rise" })
		local step = S.part({ size = Vector3.new(R * 1.6, 3, R * 1.6), color = c, mat = "Metal", life = 2.6, cf = CFrame.new(P - UP * 1.6) })
		local stripe = S.part({ size = Vector3.new(R * 1.62, 0.5, R * 1.62), color = Color3.new(1, 1, 1), neon = true, life = 2.6, cf = CFrame.new(P - UP * 1.6) })
		local lift = 0
		S.loop(function(dt, tt)
			if not step.Parent then
				return false
			end
			local y = -1.6 + lift * 3.1
			step.CFrame = CFrame.new(P + UP * y)
			stripe.CFrame = CFrame.new(P + UP * (y + 0.6))
			return tt < 2.5
		end, 2.6)
		local start = me.pos
		S.seq({
			{ 0.8, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.anim(0.15, function(a) lift = S.ease.back(a) end)
				S.say(step, "1", Color3.new(1, 1, 1), 1.6)
				S.show("label", P + UP * 6, { tx = "PRIMO!", c = c })
				S.shake(P, 1)
				local _, list = S.hit(me, P, R, 8 * k, { knock = 12, up = 32, fx = item.fx, bag = rec })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1.5, 1, me)
				end
			end },
			{ 1.0, function()
				if not me.alive then
					return
				end
				S.anim(0.5, function(a)
					if me.alive then
						me.pos = S.ground(start:Lerp(P, a))
						me.hover = 3 + math.sin(a * math.pi) * 4
					end
				end)
			end },
			{ 1.55, function()
				if not me.alive then
					return
				end
				S.pose(me.model, "ArmL", CFrame.Angles(0, 0, math.rad(150)), 0.2)
				S.pose(me.model, "ArmR", CFrame.Angles(0, 0, math.rad(-150)), 0.2)
				S.say(me.model, "PRIMO! PRIMO!", c, 0.8)
				S.show("confetti", P + UP * 6, { c = c, c2 = item.colors[1] or GREEN, n = 18 })
			end },
			{ 2.3, function()
				S.pose(me.model, "ArmL", CFrame.new(), 0.2)
				S.pose(me.model, "ArmR", CFrame.new(), 0.2)
				me.hover = 0
				me.busy = nil
				S.release(me)
				S.fade(step, 0.3)
				S.fade(stripe, 0.3)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 26,
				pause = 2.6,
				next = G.now() + 0.4,
				fn = function(me, t)
					if me.busy or not (t and t.alive) then
						return false
					end
					return first(rec, me, t)
				end,
			}
		end,
	}
end
