-- FOLLA (stella G, evocazione): la gente travolge come sempre, ma ogni tanto dietro al nemico spunta la
-- vetrina di un negozio con il cartello "SALDI!". Tutta la folla si gira di colpo ("SALDIII!"), a terra
-- si accende il corridoio fino alla porta e parte la corsa: chi sta in mezzo viene travolto dalla calca.
-- Arrivati alla porta, la saracinesca si chiude in faccia a tutti: "CHIUSO!" e la folla sbuffa "UFFA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WALL = Color3.fromRGB(230, 220, 200)
	local SIGN = Color3.fromRGB(255, 60, 60)
	local SHUTTER = Color3.fromRGB(140, 145, 155)

	local function rush(me, t, rec)
		if (rec.saldiAt or 0) > G.now() or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		rec.saldiAt = G.now() + 8
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, SIGN)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(G.pos(me), P)
		local side = Vector3.new(-d.Z, 0, d.X)
		local D = S.ground(P + d * 9)
		-- la vetrina con la porta (guarda verso la folla)
		local face = S.face(D, -d)
		local wall = S.part({ size = Vector3.new(12, 7, 0.6), color = WALL, life = 3.4, cf = face * CFrame.new(0, 3.5, 0) })
		local sign = S.part({ size = Vector3.new(5, 1.4, 0.3), color = SIGN, neon = true, life = 3.4, cf = face * CFrame.new(0, 6.2, -0.5) })
		local shutter = S.part({ size = Vector3.new(4, 5, 0.3), color = SHUTTER, mat = "Metal", life = 3.4, cf = face * CFrame.new(0, 7.5, -0.4) })
		S.fx("build", { pos = D, r = 5, c = WALL })
		S.say(sign, "SALDI!", c, 2)
		-- tutta la folla si gira e si prepara
		local crowd = {}
		for i = 1, #rec.units do
			local o = rec.units[i]
			if o.alive and not o.busy and o.model and o.model.Parent then
				crowd[#crowd + 1] = o
				o.busy = true
				S.hold(o, 2.6)
				o.facing = G.flatDir(o.pos, D)
			end
		end
		S.say(me.model, "SALDIII!", c, 0.9)
		local L = (D - S.ground(me.pos)).Magnitude
		S.part({ size = Vector3.new(6, 0.1, L), color = c, neon = true, transp = 0.5, life = 0.9,
			cf = CFrame.lookAt((S.ground(me.pos) + D) / 2 + UP * 0.08, D + UP * 0.08) })
		-- la corsa
		G.after(0.9, function()
			if not S.alive(rec) then
				return
			end
			S.show("label", P + UP * 6, { tx = "CALCA!", c = c, size = 1 })
			for i = 1, #crowd do
				local o = crowd[i]
				local from = o.pos
				local goal = S.ground(D - d * 1.8 + side * ((i % 3) - 1) * 2.5)
				local last, seen = from, {}
				S.anim(0.7, function(a)
					if not o.alive then
						return
					end
					local p = from:Lerp(goal, a)
					o.pos = p
					o.facing = d
					S.sweep(o, last + UP * 2, p + UP * 2, 2.4, 3 * k, { knock = 30, fx = item.fx, bag = rec }, seen)
					last = p
				end)
			end
		end, "folla")
		-- la saracinesca si chiude
		G.after(1.7, function()
			if shutter.Parent then
				local cf0 = shutter.CFrame
				S.anim(0.2, function(a)
					if shutter.Parent then
						shutter.CFrame = cf0 * CFrame.new(0, -4.5 * a, 0)
					end
				end)
				S.show("label", D + UP * 9, { tx = "CHIUSO!", c = SHUTTER, size = 1.1 })
			end
			for i = 1, #crowd do
				if crowd[i].alive and crowd[i].model and i <= 2 then
					S.say(crowd[i].model, "UFFA!", WALL, 0.8)
				end
			end
		end, "folla")
		G.after(2.6, function()
			for i = 1, #crowd do
				crowd[i].busy = nil
			end
			S.fade(wall, 0.5)
			S.fade(sign, 0.5)
			S.fade(shutter, 0.5)
		end, "folla")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 30,
				pause = 0.6,
				next = G.now() + 0.8,
				fn = function(me, t)
					return rush(me, t, rec)
				end,
			}
		end,
	}
end
