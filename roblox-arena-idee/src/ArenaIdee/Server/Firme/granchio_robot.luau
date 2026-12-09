-- GRANCHIO ROBOT (stella R, summon): il granchio di metallo che cammina di lato e pizzica resta. Ogni tanto
-- pero' grida "SU, PISTONI!": sotto la corazza escono quattro TRAMPOLI IDRAULICI, "PSSSH!", e lui sale in
-- alto come un tavolino a gambe lunghe. Cammina dondolando fin sopra il nemico (la sua ombra rossa a terra
-- e' l'avviso) e poi i pistoni si sgonfiano di colpo: "PRESSA!", e gli cade addosso di pancia. Per finire
-- schiocca le due chele idrauliche, "TAC! TAC!", e chi e' ancora li' vicino vola via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(170, 175, 185)
	local RED = Color3.fromRGB(220, 60, 50)

	local function stilts(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cR = item.colors[1] or RED
		local c = G.fxColor(item.fx, cR)
		S.hold(me, 3.2)
		local A = S.ground(me.pos)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local H = 8
		local w = math.max(S.height(model) * 0.6, 1.4)
		local legs = {}
		for i = 1, 4 do
			legs[i] = S.part({ shape = "Cylinder", size = Vector3.new(1, 0.5, 0.5), color = STEEL, mat = "Metal", life = 3 })
		end
		local st = { walk = 0 }
		S.loop(function(dt, tt)
			if not (model.Parent and me.alive and S.alive(rec)) or tt > 2.9 then
				for i = 1, 4 do
					S.fade(legs[i], 0.3)
				end
				return false
			end
			for i = 1, 4 do
				local sx = (i % 2 == 0) and 1 or -1
				local sz = (i > 2) and 1 or -1
				local top = me.pos + UP * (me.hover + 0.6) + side * sx * w + d * sz * w
				local foot = S.ground(top + side * sx * 0.8 + d * (sz * 0.6 + math.sin(st.walk + i * 1.6) * 0.8))
				local len = math.max((top - foot).Magnitude, 0.3)
				legs[i].Size = Vector3.new(len, 0.5, 0.5)
				legs[i].CFrame = CFrame.lookAt(top:Lerp(foot, 0.5), foot) * CFrame.Angles(0, math.pi / 2, 0)
			end
			return true
		end, 3)
		S.say(model, "SU, PISTONI!", cR, 0.6)
		S.show("smoke", A, { c = Color3.new(1, 1, 1), n = 4 })
		S.anim(0.45, function(a)
			me.hover = H * S.ease.back(a)
		end)
		S.seq({
			{ 0.5, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.warn(P, 4, 1.05, c)
				local from = me.pos
				S.anim(0.8, function(a, dt)
					if me.alive then
						me.pos = S.ground(from:Lerp(P, S.ease.inOut(a)))
						me.facing = side
						st.walk = st.walk + (dt or 0.03) * 14
					end
				end)
			end },
			{ 1.55, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.anim(0.12, function(a)
					me.hover = H * (1 - a)
				end, function()
					me.hover = 0
					if not (me.alive and S.alive(rec)) then
						return
					end
					S.show("label", P + UP * 6, { tx = "PRESSA!", c = cR, size = 1.3 })
					S.show("smoke", P, { c = Color3.new(1, 1, 1), n = 6 })
					S.shake(P, 1)
					S.hit(me, P, 4, 9 * k, { knock = 2, stun = 0.8, fx = item.fx, bag = rec })
					S.warn(P, 4.5, 0.6, c)
					S.say(model, "TAC! TAC!", cR, 0.6)
				end)
			end },
			{ 1.9, function()
				if model.Parent then
					S.pose(model, "ArmL", CFrame.Angles(0, 0.6, 0), 0.12)
					S.pose(model, "ArmR", CFrame.Angles(0, -0.6, 0), 0.12)
				end
			end },
			{ 2.3, function()
				if model.Parent then
					S.pose(model, "ArmL", CFrame.Angles(0, -0.3, 0), 0.08)
					S.pose(model, "ArmR", CFrame.Angles(0, 0.3, 0), 0.08)
				end
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 5, { tx = "TAC!", c = STEEL, size = 1 })
				S.hit(me, P, 4.5, 4 * k, { knock = 14, up = 6, fx = item.fx, bag = rec })
			end },
			{ 2.6, function()
				if model.Parent then
					S.pose(model, "ArmL", CFrame.new(), 0.2)
					S.pose(model, "ArmR", CFrame.new(), 0.2)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			u.special = { every = 7, range = 30, pause = 3.2, next = G.now() + 0.4, fn = function(me, t)
				return stilts(me, t, rec)
			end }
		end,
	}
end
