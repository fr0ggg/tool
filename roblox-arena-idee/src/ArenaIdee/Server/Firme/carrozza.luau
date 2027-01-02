-- CARROZZA (stella G, cavalcatura): la carrozza carica come sempre, ma ogni tanto il cocchiere tira le
-- redini: "OOOH, FERMI!". La carrozza inchioda di colpo e i bagagli legati sul tetto (un baule e due
-- cappelliere) partono in avanti ad arco verso il nemico: dove cadranno si accendono tre cerchi.
-- "OCCHIO AI BAGAGLI!": il baule si schianta e si spalanca, le cappelliere rimbalzano e stordiscono.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(110, 70, 40)
	local DUST = Color3.fromRGB(205, 180, 135)

	local function brake(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local gold = item.colors[1] or Color3.fromRGB(230, 190, 70)
		local cream = item.colors[2] or Color3.fromRGB(240, 235, 225)
		local red = item.colors[3] or Color3.fromRGB(120, 25, 45)
		local fxc = G.fxColor(item.fx, gold)
		me.dash = nil
		S.hold(me, 2.4)
		local home = me.pos
		local tp = S.ground(G.pos(t))
		local d = G.flatDir(home, tp)
		local side = Vector3.new(-d.Z, 0, d.X)
		me.facing = d
		local roof = home + UP * (S.height(model) + 0.9)
		-- i bagagli sul tetto
		local trunk = S.part({ size = Vector3.new(2.6, 1.5, 1.6), color = WOOD, mat = "Wood", life = 3.2, cf = S.face(roof, d) })
		local lid = S.lid(trunk, { size = Vector3.new(2.7, 0.35, 1.7), pos = Vector3.new(0, 0.9, 0), hinge = Vector3.new(0, 0, 0.85), color = red, mat = "Fabric" })
		local boxes = {}
		for i = 1, 2 do
			local s = (i == 1) and -1 or 1
			boxes[i] = S.part({ shape = "Cylinder", size = Vector3.new(1.1, 1.5, 1.5), color = (i == 1) and cream or gold, life = 3.2,
				cf = CFrame.new(roof + side * (1.9 * s) + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2) })
		end
		-- dove cade ogni bagaglio (mira bloccata adesso)
		local spots = { tp, S.ground(tp + side * 3.5 + d * 1.5), S.ground(tp - side * 3.5 + d * 1.5) }
		S.say(model, "OOOH, FERMI!", fxc, 0.8)
		S.fx("poof", { pos = home + d * 2, r = 2.5, c = DUST })
		S.show("smoke", home, { c = DUST, n = 6, r = 3 })
		S.warn(spots[1], 3.4, 0.95, fxc)
		S.warn(spots[2], 2.6, 1.1, fxc)
		S.warn(spots[3], 2.6, 1.1, fxc)
		-- piccolo sobbalzo in avanti della frenata
		S.anim(0.25, function(a)
			if me.alive then
				me.pos = S.ground(home + d * (0.8 * math.sin(a * math.pi)))
			end
		end)
		local seen = {}
		G.after(0.3, function()
			if not (me.alive and S.alive(rec)) then
				S.remove(trunk)
				S.remove(boxes[1])
				S.remove(boxes[2])
				return
			end
			S.show("bubble", spots[1] + UP * 7, { tx = "OCCHIO AI BAGAGLI!", c = gold })
			-- il baule
			S.fly(trunk, trunk.Position, spots[1] + UP * 0.8, 0.65, 7, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				lid:open(0.15, 125)
				S.show("label", spots[1] + UP * 5, { tx = "SBRANG!", c = gold, size = 1.3 })
				S.show("props", spots[1] + UP * 1.5, { mode = "cube", c = cream, c2 = red, n = 10, size = 0.5 })
				S.shake(spots[1], 1.2)
				local _, list = S.hit(me, spots[1], 3.4, 10 * k, { knock = 35, up = 10, fx = item.fx, bag = rec })
				for i = 1, #(list or {}) do
					seen[list[i].u] = true
				end
				S.fade(trunk, 0.8)
			end, 1)
			-- le cappelliere: atterrano e rimbalzano via
			for i = 1, 2 do
				local b, s = boxes[i], spots[i + 1]
				S.fly(b, b.Position, s + UP * 0.6, 0.75, 6, function()
					if not (me.alive and S.alive(rec) and b.Parent) then
						return
					end
					S.say(s + UP * 3, "BOING!", cream, 0.5)
					S.hit(me, s, 2.6, 4 * k, { knock = 20, stun = 0.8, fx = item.fx, bag = rec, skip = seen })
					S.fly(b, b.Position, S.ground(s + d * 4) + UP * 0.6, 0.45, 3, function()
						S.fade(b, 0.4)
					end, 1)
				end, 2)
			end
		end, "carrozza bagagli")
		G.after(1.7, function()
			if me.alive and model.Parent then
				S.say(model, "SCUSATE, SI RIPARTE!", gold, 0.8)
			end
		end, "carrozza")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 7, range = 30, pause = 2, next = G.now() + 0.3, fn = function(me, t)
				return brake(me, t, rec)
			end }
		end,
	}
end
