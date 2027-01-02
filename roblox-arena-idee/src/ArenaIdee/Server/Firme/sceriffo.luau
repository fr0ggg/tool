-- SCERIFFO (stella E, creatura): spara come sempre, ma ogni tanto si ferma e fa girare il lazo sopra la testa
-- ("FERMO LI'!"): sotto il nemico piu' vicino compare il cerchio. Il lazo vola, lo prende ("PRESO!") e lo
-- trascina verso lo sceriffo; dove si ferma spunta una piccola cella di legno che lo chiude per 2 s
-- ("IN CELLA!"). Le sbarre poi cadono e si ricomincia.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ROPE = Color3.fromRGB(205, 170, 105)
	local WOOD = Color3.fromRGB(120, 80, 45)
	local GOLD = Color3.fromRGB(255, 205, 70)
	local N = 8

	local function lasso(me, t, rec)
		local model = me.model
		if me.busy or not (model and model.Parent and t and t.alive) then
			return false
		end
		me.busy = true
		S.hold(me, 2.4)
		local k = S.mul(rec.item)
		local hand = me.pos + UP * (S.height(model) + 1)
		S.pose(model, "ArmR", CFrame.Angles(math.rad(-170), 0, 0), 0.2)
		S.say(model, "FERMO LI'!", GOLD, 0.9)
		local knots = {}
		for i = 1, N do
			knots[i] = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = ROPE, mat = "Fabric", life = 2.6 })
		end
		local line = S.part({ size = Vector3.new(0.12, 0.12, 0.2), color = ROPE, mat = "Fabric", life = 2.6 })
		local center, ringR, lock, caught = hand, 1.6, nil, nil
		S.loop(function(dt, tt)
			if tt > 2.5 or not (me.alive and model.Parent) then
				for i = 1, N do
					S.remove(knots[i])
				end
				S.remove(line)
				return false
			end
			if caught and caught.alive and tt < 1.6 then
				center = G.pos(caught) + UP * 0.5
				ringR = 1.1
			end
			for i = 1, N do
				local a = tt * 9 + i * (2 * math.pi / N)
				knots[i].CFrame = CFrame.new(center + Vector3.new(math.cos(a) * ringR, 0, math.sin(a) * ringR))
			end
			local h = me.pos + UP * (S.height(model) * 0.8)
			local d = (center - h).Magnitude
			if d > 0.3 then
				line.Size = Vector3.new(0.12, 0.12, d)
				line.CFrame = CFrame.lookAt((center + h) / 2, center)
			end
			return true
		end, 2.6)
		S.seq({
			{ 0.15, function()
				if t.alive then
					lock = S.ground(G.pos(t))
					S.warn(lock, 3.4, 0.7, ROPE)
				end
			end },
			{ 0.7, function()
				if not (lock and me.alive) then
					return
				end
				local from = center
				S.anim(0.25, function(a)
					center = from + (lock + UP - from) * a
				end)
			end },
			{ 0.95, function()
				if not (lock and me.alive and S.alive(rec)) then
					return
				end
				local list = S.targets(me.team, lock, 3.4)
				caught = list[1] and list[1].u
				if not caught then
					S.say(lock + UP * 2, "MANCATO...", ROPE, 0.7)
					return
				end
				S.hitOne(me, caught, 5 * k, { knock = 0, fx = rec.item.fx, bag = rec })
				S.show("label", caught, { tx = "PRESO!", c = GOLD })
				G.knock(caught, G.flatDir(G.pos(caught), me.pos) * 45 + UP * 12)
			end },
			{ 1.55, function()
				if not (caught and caught.alive and me.alive and S.alive(rec)) then
					return
				end
				-- la cella di legno: quattro pali e il tetto
				local p = S.ground(G.pos(caught))
				for i = 1, 4 do
					local a = i * math.pi / 2 + math.pi / 4
					local post = S.part({ size = Vector3.new(0.4, 5, 0.4), color = WOOD, mat = "Wood", life = 2.2,
						cf = CFrame.new(p + Vector3.new(math.cos(a) * 1.8, 2.5, math.sin(a) * 1.8)) })
					S.fly(post, post.Position + UP * 8, post.Position, 0.2, 0)
				end
				local roof = S.part({ size = Vector3.new(4.2, 0.4, 4.2), color = WOOD, mat = "Wood", life = 2.2, cf = CFrame.new(p + UP * 5.2) })
				S.fly(roof, roof.Position + UP * 8, roof.Position, 0.2, 0)
				S.status(caught, "stun", 2, 1, me)
				S.hitOne(me, caught, 3 * k, { knock = 0, bag = rec })
				S.show("label", p + UP * 6.5, { tx = "IN CELLA!", c = GOLD })
				S.fx("thud", { pos = p, r = 2.5 })
			end },
			{ 2.4, function()
				me.busy = nil
				if model.Parent then
					S.pose(model, "ArmR", CFrame.new(), 0.3)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 28,
				pause = 0.6,
				next = G.now() + 0.4,
				fn = function(me, t)
					return lasso(me, t, rec)
				end,
			}
		end,
	}
end
