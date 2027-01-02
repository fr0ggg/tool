-- CILINDRO (stella L, summon): dal cilindro saltano fuori i conigli e mordicchiano come sempre. Ogni tanto
-- un coniglio si ferma, ai suoi piedi spunta un cilindretto e lui ne tira fuori la catena di fazzoletti
-- colorati, che vola sotto il nemico e gira come un tappetino magico: "LEVITAZIONE!", il nemico si stacca da
-- terra e resta sospeso. Il coniglio fa passare un CERCHIO d'oro tutto attorno ("NESSUN TRUCCO!")... "OPLA'!", giu'.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(30, 30, 35)
	local GOLD = Color3.fromRGB(255, 210, 70)
	local N, NH = 8, 10
	local HANKY = {
		Color3.fromRGB(255, 70, 70), Color3.fromRGB(255, 170, 40), Color3.fromRGB(255, 230, 60), Color3.fromRGB(90, 210, 100),
		Color3.fromRGB(70, 160, 255), Color3.fromRGB(170, 100, 255), Color3.fromRGB(255, 110, 190), Color3.fromRGB(240, 240, 240),
	}

	local function trick(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		if G.now() < (rec.fazzT or 0) then
			return false
		end
		rec.fazzT = G.now() + 3.4
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or HANKY[7])
		S.hold(me, 3)
		local M = S.ground(G.pos(me))
		local P = S.ground(G.pos(t))
		local d = G.flatDir(M, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		me.facing = d
		local side = Vector3.new(-d.Z, 0, d.X)
		local Hp = M + side * 1.8 + d * 0.5
		local hat = S.part({ shape = "Cylinder", size = Vector3.new(1.8, 1.6, 1.6), color = BLACK, life = 3.2, cf = CFrame.new(Hp + UP * 0.9) * CFrame.Angles(0, 0, math.pi / 2) })
		local brim = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 2.6, 2.6), color = BLACK, life = 3.2, cf = CFrame.new(Hp + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2) })
		local topP = Hp + UP * 1.9
		local hk, hoop = {}, {}
		for i = 1, N do
			hk[i] = S.part({ size = Vector3.new(1.2, 0.1, 1.2), color = HANKY[i], mat = "Fabric", life = 3.2, transp = 1 })
		end
		for i = 1, NH do
			hoop[i] = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = GOLD, neon = true, life = 3.2, transp = 1 })
		end
		-- s = volo dei fazzoletti (arco dal cappello, poi tappeto che gira), lift = quota del tappeto, hy = quota del cerchio
		local st = { s = 0, lift = 0.3, spin = 0, hy = -1 }
		S.loop(function(dt, tt)
			if not hk[1].Parent then
				return false
			end
			st.spin = st.spin + dt * 2.5
			for i = 1, N do
				local a = st.spin + i * math.pi * 2 / N
				local ring = P + Vector3.new(math.cos(a), 0, math.sin(a)) * 1.6 + UP * st.lift
				local s = math.clamp(st.s * 1.6 - (i - 1) * 0.08, 0, 1)
				if s <= 0 then
					hk[i].Transparency = 1
				else
					hk[i].Transparency = 0
					local p = topP:Lerp(ring, s) + UP * (6 * 4 * s * (1 - s))
					hk[i].CFrame = CFrame.new(p) * CFrame.Angles(math.sin(tt * 10 + i) * 0.3, a, 0)
				end
			end
			for i = 1, NH do
				local a = i * math.pi * 2 / NH
				hoop[i].Transparency = st.hy < 0 and 1 or 0
				hoop[i].CFrame = CFrame.new(P + Vector3.new(math.cos(a), 0, math.sin(a)) * 2.8 + UP * st.hy)
			end
			return S.alive(rec)
		end, 3.2)
		S.say(model, "LEVITAZIONE!", c, 0.9)
		S.show("sparkle", topP, { c = c, n = 8 })
		S.warn(P, 3.5, 1.3, c)
		S.anim(0.8, function(a)
			st.s = a
		end)
		S.seq({
			{ 1.3, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.anim(0.3, function(a)
					st.lift = 0.3 + 2 * a
				end)
				S.show("label", P + UP * 6, { tx = "SI ALZA...", c = c, size = 0.9 })
				local _, list = S.hit(me, P, 3.5, 4 * k, { knock = 0, up = 16, fx = item.fx, bag = rec })
				for i = 1, #list do
					S.status(list[i].u, "lift", 1.2, 1, me)
				end
			end },
			{ 1.6, function()
				S.say(model, "NESSUN TRUCCO!", GOLD, 0.8)
				S.warn(P, 3.5, 0.75, GOLD)
				S.anim(0.6, function(a)
					st.hy = 10 - 9.5 * math.sin(a * math.pi)
				end, function()
					st.hy = -1
				end)
			end },
			{ 2.35, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 8, { tx = "OPLA'! TA-DAAAN!", c = GOLD, size = 1.3 })
				S.show("confetti", P + UP * 5, { c = HANKY[1], c2 = HANKY[5], n = 16 })
				st.lift = 0.2
				S.fx("thud", { pos = P, r = 3 })
				S.hit(me, P, 3.5, 7 * k, { knock = 10, stun = 0.8, fx = item.fx, bag = rec })
			end },
			{ 2.6, function()
				for i = 1, N do
					S.fade(hk[i], 0.5)
				end
				for i = 1, NH do
					S.remove(hoop[i])
				end
				S.fade(hat, 0.4)
				S.fade(brim, 0.4)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 8, range = 30, pause = 2.8, next = G.now() + 0.5, fn = function(me, t)
				return trick(me, t, rec)
			end }
		end,
	}
end
