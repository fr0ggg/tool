-- RENNA (stella E, cavalcatura): la renna carica come sempre, ma ogni tanto fa tre balzi verso il
-- nemico e a ogni atterraggio lascia due impronte luminose che restano accese. Al terzo balzo spicca
-- il volo in alto ("SU, SU!"): sotto di lei, dove scendera', un'ombra scura si allarga per un
-- secondo intero (l'avviso). Poi scende in picchiata coi palchi in avanti: SBAM, chi c'e' sotto vola
-- in aria tra le scintille e le impronte si spengono una dopo l'altra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLOW = Color3.fromRGB(255, 230, 140)
	local SHADOW = Color3.fromRGB(30, 25, 40)

	local function dive(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local k = S.mul(rec.item)
		local c = G.fxColor(rec.item.fx, GLOW)
		S.hold(me, 2.6)
		local start = me.pos
		local dir = G.flatDir(start, G.pos(t))
		local gap = Vector3.new(G.pos(t).X - start.X, 0, G.pos(t).Z - start.Z).Magnitude
		local hop = math.clamp((gap - 6) / 3, 1, 5)
		local prints = {}
		-- tre balzi con impronte
		for i = 1, 3 do
			S.seq({ { (i - 1) * 0.3, function()
				if not me.alive then
					return
				end
				local from = me.pos
				local to = S.ground(from + dir * hop)
				S.anim(0.28, function(a)
					if me.alive then
						me.pos = S.ground(from:Lerp(to, a))
						me.hover = 2.5 * 4 * a * (1 - a)
						me.facing = dir
					end
				end, function()
					local side = Vector3.new(-dir.Z, 0, dir.X)
					for s = -1, 1, 2 do
						prints[#prints + 1] = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 0.9, 0.9), cf = CFrame.new(to + side * s * 0.7 + UP * 0.06) * CFrame.Angles(0, 0, math.pi / 2), color = c, neon = true, life = 3.5 })
					end
				end)
			end } })
		end
		local goal
		local shadow
		S.seq({
			{ 0.9, function()
				if not (me.alive and model.Parent) then
					return
				end
				goal = t.alive and S.ground(G.pos(t)) or S.ground(me.pos + dir * 6)
				S.say(model, "SU, SU!", c, 0.8)
				S.warn(goal, 6, 1, c)
				shadow = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 1, 1), cf = CFrame.new(goal + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2), color = SHADOW, transp = 0.4, life = 1.2 })
				local from = me.pos
				S.anim(1, function(a)
					if shadow.Parent then
						shadow.Size = Vector3.new(0.1, 1 + 11 * a, 1 + 11 * a)
					end
					if not me.alive then
						return
					end
					if a < 0.55 then
						me.hover = 18 * S.ease.out(a / 0.55)
					else
						local b = (a - 0.55) / 0.45
						me.pos = S.ground(from:Lerp(goal, b * b))
						me.hover = 18 * (1 - b * b)
						me.facing = dir
					end
				end)
			end },
			{ 1.9, function()
				if shadow then
					S.remove(shadow)
				end
				if not (goal and me.alive) then
					return
				end
				me.hover = 0
				S.fx("quake", { pos = goal, r = 6 })
				S.show("sparkle", goal + UP * 2, { c = c, n = 14 })
				S.show("label", goal + UP * 4, { tx = "SBAM!", c = c })
				S.hit(me, goal, 6, 12 * k, { knock = 60, up = 45, fx = rec.item.fx, bag = rec })
				for i = 1, #prints do
					S.seq({ { i * 0.1, function()
						if prints[i].Parent then
							S.fade(prints[i], 0.3)
						end
					end } })
				end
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
					return dive(me, t, rec)
				end,
			}
		end,
	}
end
