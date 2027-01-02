-- SOLDATINI (stella G, evocazione): i soldatini sparano i loro pallini come sempre. Ogni tanto il primo
-- alza il braccio e chiama alla radio: "RINFORZI DALL'ALTO!". Quattro soldatini di plastica scendono col
-- paracadute tutto attorno al nemico (un cerchietto dove atterra ognuno), si inginocchiano e sparano
-- insieme verso il centro: "PAM! PAM! PAM! PAM!". Poi si sciolgono in uno sbuffo verde.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(70, 120, 50)
	local CHUTE = Color3.fromRGB(240, 240, 235)

	local function drop(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = item.colors[1] or GREEN
		local cf = G.fxColor(item.fx, Color3.fromRGB(255, 220, 90))
		S.hold(me, 1.2)
		S.pose(model, "ArmR", CFrame.Angles(math.rad(-160), 0, 0), 0.2)
		S.say(model, "RINFORZI DALL'ALTO!", c, 1)
		local P = S.ground(G.pos(t))
		local troops = {}
		for i = 1, 4 do
			local a = (i - 0.5) * math.pi / 2
			local q = P + Vector3.new(math.cos(a), 0, math.sin(a)) * 7
			S.warn(q, 1.6, 1.2, c)
			local tr = {
				q = q,
				body = S.part({ size = Vector3.new(1, 1.8, 0.7), color = c, life = 3 }),
				head = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = c, life = 3 }),
				gun = S.part({ size = Vector3.new(0.25, 0.25, 1.4), color = c, life = 3 }),
				chute = S.part({ shape = "Ball", size = Vector3.new(4, 1.6, 4), color = CHUTE, life = 3 }),
			}
			troops[i] = tr
		end
		local function place(tr, p, sway, kneel)
			local face = S.face(p, P - p)
			local h = kneel and 0.6 or 0.9
			tr.body.CFrame = face * CFrame.new(0, h, 0) * CFrame.Angles(0, 0, sway)
			tr.head.CFrame = face * CFrame.new(0, h * 2 + 0.5, 0)
			tr.gun.CFrame = face * CFrame.new(0.5, h + 0.3, -0.7)
			if tr.chute.Parent then
				tr.chute.CFrame = face * CFrame.new(0, h + 4.5, 0) * CFrame.Angles(0, 0, sway * 0.5)
			end
		end
		-- la discesa col paracadute
		S.anim(1.2, function(a)
			for i = 1, 4 do
				local tr = troops[i]
				if tr.body.Parent then
					place(tr, tr.q + UP * (24 * (1 - a)), math.sin(a * 12 + i) * 0.25, false)
				end
			end
		end, function()
			if model.Parent then
				S.pose(model, "ArmR", CFrame.new(), 0.25)
			end
			for i = 1, 4 do
				local tr = troops[i]
				S.fade(tr.chute, 0.3)
				if tr.body.Parent then
					place(tr, tr.q, 0, true)
					S.fx("poof", { pos = tr.q, r = 1, c = CHUTE })
				end
			end
			if S.alive(rec) then
				S.warn(P, 3.5, 0.7, cf)
				S.say(P + UP * 6, "PRONTI...", c, 0.6)
			end
		end)
		-- fuoco incrociato verso il centro
		for i = 1, 4 do
			G.after(1.95 + (i - 1) * 0.09, function()
				local tr = troops[i]
				if not (tr.body.Parent and S.alive(rec) and me.alive) then
					return
				end
				local from = tr.q + UP * 1
				S.fx("line", { c = cf, from = from, to = P + UP * 1.5, w = 0.25 })
				S.fx("muzzle", { c = cf, pos = from })
				S.show("label", tr.q + UP * 4, { tx = "PAM!", c = cf, size = 0.8 })
				S.hit(me, P, 3.5, 3 * k, { knock = 12, fx = item.fx, bag = rec })
			end, "soldatini fuoco")
		end
		G.after(2.6, function()
			for i = 1, 4 do
				local tr = troops[i]
				if tr.body.Parent then
					S.fx("poof", { pos = tr.q + UP, r = 1.2, c = c })
				end
				S.remove(tr.body)
				S.remove(tr.head)
				S.remove(tr.gun)
			end
		end, "soldatini via")
		return true
	end

	return {
		onUnit = function(u, rec)
			-- solo il primo della fila e' il caposquadra con la radio
			if #rec.units ~= 1 then
				return
			end
			u.special = { every = 9, range = 40, pause = 1.2, fn = function(me, t)
				return drop(me, t, rec)
			end }
		end,
	}
end
