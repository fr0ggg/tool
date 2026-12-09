-- SCOIATTOLO (stella D): lancia ghiande come sempre. Ogni tanto si ferma e si riempie le guance: due
-- palline marroni gli si gonfiano ai lati del muso ("MMMPF!") mentre sotto il nemico si accende il
-- cerchio. Poi le sputa a mitraglia "PTU PTU PTU!" e le guance si sgonfiano. L'ultima ghianda la
-- seppellisce saltellando sotto il nemico (cerchio verde): dalla terra spunta di colpo una quercia
-- che cresce in un attimo e sbalza in aria chi c'era sopra: "SBOING!"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local NUT = Color3.fromRGB(150, 95, 45)
	local CAP = Color3.fromRGB(95, 60, 30)
	local LEAF = Color3.fromRGB(70, 160, 60)

	local function acorn(pos)
		local a = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = NUT, cf = CFrame.new(pos), life = 3 })
		return a
	end

	local function volley(me, target, rec)
		local model = me.model
		if not (model and model.Parent and target and target.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		S.hold(me, 3.4)
		local h = math.clamp(me.height or 2, 1.5, 6)
		local spot = G.pos(target)
		me.facing = G.flatDir(me.pos, spot)
		local cheeks = {}
		for i = 1, 2 do
			cheeks[i] = S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = NUT, life = 1.6 })
		end
		local function mouth()
			return G.pos(me) + me.facing * (h * 0.45) + UP * (h * 0.25)
		end
		S.pose(model, "Tail", CFrame.Angles(math.rad(-35), 0, 0), 0.3)
		S.say(model, "MMMPF!", NUT, 0.8)
		S.warn(S.ground(spot), 3, 0.75, NUT)
		S.anim(1.5, function(a)
			if not me.alive then
				return
			end
			local side = Vector3.new(-me.facing.Z, 0, me.facing.X)
			local s = (a < 0.5) and (0.3 + a * 2 * h * 0.35) or (0.3 + (1 - a) * 2 * h * 0.35)
			for i = 1, 2 do
				local sg = (i == 1) and 1 or -1
				cheeks[i].Size = Vector3.new(s, s, s)
				cheeks[i].CFrame = CFrame.new(mouth() + side * (sg * h * 0.22) - me.facing * 0.2)
			end
		end, function()
			S.remove(cheeks[1])
			S.remove(cheeks[2])
		end)
		-- raffica
		for i = 1, 5 do
			G.after(0.75 + (i - 1) * 0.13, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				if i == 1 then
					S.show("label", G.pos(me) + UP * (h + 2), { tx = "PTU PTU PTU!", c = NUT })
				end
				local goal = spot + Vector3.new(math.random() * 2 - 1, 0, math.random() * 2 - 1)
				local nut = acorn(mouth())
				S.fly(nut, mouth(), goal, 0.25, 1, function()
					S.hit(me, goal, 2.6, 3 * k, { knock = 8, fx = item.fx, bag = rec })
					S.remove(nut)
				end)
			end, "firma scoiattolo")
		end
		-- l'ultima ghianda sottoterra e la quercia
		local seed
		G.after(1.6, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			seed = target.alive and S.ground(G.pos(target)) or S.ground(spot)
			local nut = acorn(mouth())
			S.fly(nut, mouth(), seed + UP * 0.3, 0.4, 3, function()
				S.fx("poof", { pos = seed, r = 1.5, c = CAP })
				S.remove(nut)
			end)
			S.warn(seed, 4, 0.8, LEAF)
			S.show("sparkle", seed, { c = LEAF, n = 6 })
		end, "firma scoiattolo")
		G.after(2.4, function()
			if model.Parent then
				S.pose(model, "Tail", CFrame.new(), 0.3)
			end
			if not (seed and me.alive and S.alive(rec)) then
				return
			end
			local tree = S.prop("tree", "oak", { CAP, LEAF }, 9 * math.clamp(item.size or 1, 0.8, 1.4))
			S.place(tree, CFrame.new(seed))
			S.grow(tree, 0.05, 1, 0.35)
			S.show("label", seed + UP * 7, { tx = "SBOING!", c = LEAF })
			S.shake(seed, 1)
			S.hit(me, seed, 4, 9 * k, { knock = 70, fx = item.fx, bag = rec })
			G.after(1.6, function()
				if tree.Parent then
					S.fade(tree, 0.6)
				end
			end, "firma scoiattolo")
			S.remove(tree, 3)
		end, "firma scoiattolo")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 26,
				pause = 1.2,
				fn = function(me, target, dist)
					return volley(me, target, rec)
				end,
			}
		end,
	}
end
