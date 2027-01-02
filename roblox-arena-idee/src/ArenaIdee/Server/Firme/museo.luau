-- MUSEO (stella F, evocazione): lo scheletro di T-rex del museo si sveglia e morde come sempre. Ogni
-- tanto suona l'allarme ("NON SI TOCCA!"): sopra il nemico si accende un cerchio e dal soffitto che non
-- c'e' cade una TECA di vetro che lo chiude dentro, con la targhetta "REPERTO RARO". Lo scheletro
-- spalanca le fauci, prende la rincorsa e la sfonda a testate: "CRASH!", vetri ovunque e il reperto vola via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(190, 230, 255)
	local GOLD = Color3.fromRGB(230, 180, 60)
	local ALARM = Color3.fromRGB(255, 60, 60)

	local function exhibit(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local k = S.mul(rec.item)
		local c = G.fxColor(rec.item.fx, GLASS)
		S.hold(me, 3)
		local goal = S.ground(G.pos(t))
		S.say(model, "NON SI TOCCA!", ALARM, 0.9)
		S.show("spot", goal, { c = ALARM, dur = 0.8 })
		S.warn(goal, 3.5, 0.8, ALARM)
		-- 1) la teca cade dall'alto: vetro, base dorata, targhetta
		local glass = S.part({ size = Vector3.new(5, 7, 5), color = c, mat = "Glass", transp = 0.55, life = 3.2 })
		local base = S.part({ size = Vector3.new(5.6, 0.6, 5.6), color = GOLD, mat = "Metal", life = 3.2 })
		local plate = S.part({ size = Vector3.new(2, 0.6, 0.2), color = GOLD, mat = "Metal", life = 3.2 })
		local top = goal + UP * 18
		local function placeCase(p)
			glass.CFrame = CFrame.new(p + UP * 3.8)
			base.CFrame = CFrame.new(p + UP * 0.3)
			plate.CFrame = CFrame.new(p + UP * 0.6 + Vector3.new(0, 0, 2.95))
		end
		placeCase(top)
		S.anim(0.8, function(a)
			if glass.Parent then
				placeCase(top:Lerp(goal, a * a))
			end
		end, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			S.fx("thud", { pos = goal, r = 3.5 })
			S.say(plate, "REPERTO RARO", GOLD, 1.4)
			S.hit(me, goal, 3.5, 5 * k, { knock = 0, stun = 1.3, fx = rec.item.fx, bag = rec })
			-- 2) lo scheletro spalanca le fauci e prende la rincorsa
			me.facing = G.flatDir(me.pos, goal)
			S.pose(model, "Jaw", CFrame.Angles(math.rad(-40), 0, 0), 0.25)
			S.pose(model, "Head", CFrame.Angles(math.rad(-15), 0, 0), 0.25)
			S.say(model, "GRAAAH!", c, 0.7)
		end)
		S.seq({
			{ 1.5, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local from = me.pos
				local dir = G.flatDir(from, goal)
				local to = S.ground(goal - dir * 3)
				S.pose(model, "Head", CFrame.Angles(math.rad(20), 0, 0), 0.2)
				S.anim(0.3, function(a)
					if me.alive then
						me.pos = S.ground(from:Lerp(to, S.ease.inOut(a)))
						me.facing = dir
					end
				end)
			end },
			-- 3) testata: la teca esplode in schegge
			{ 1.85, function()
				S.pose(model, "Jaw", CFrame.new(), 0.2)
				S.pose(model, "Head", CFrame.new(), 0.3)
				if glass.Parent then
					S.remove(glass)
				end
				S.fade(base, 0.6)
				S.fade(plate, 0.6)
				S.show("props", goal + UP * 3, { c = c, n = 14, mode = "wedge" })
				S.show("label", goal + UP * 6, { tx = "CRASH!", c = c })
				S.shake(goal, 1)
				if me.alive and S.alive(rec) then
					S.hit(me, goal, 4, 10 * k, { knock = 55, up = 25, fx = rec.item.fx, bag = rec })
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 30,
				pause = 3,
				fn = function(me, t)
					return exhibit(me, t, rec)
				end,
			}
		end,
	}
end
