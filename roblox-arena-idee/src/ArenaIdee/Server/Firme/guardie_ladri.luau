-- GUARDIE E LADRI (stella M, summon): le guardie del gioco corrono ad acchiappare come sempre. Ogni tanto
-- una si ferma, alza il braccio e soffia nel fischietto, "FRIIIIT!": attorno al nemico spuntano quattro
-- birilli col nastro a strisce, la "PRIGIONE" del gioco, e lui resta incollato dentro mentre la guardia
-- conta "UNO... DUE...". Ma al "TRE" la guardia inciampa nel nastro, "OPS!", i birilli traballano (avviso)
-- e cadono tutti dentro sul prigioniero: "TOC! TOC! TOC! TOC!". La guardia: "VA BE', RIFACCIAMO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CONE = Color3.fromRGB(255, 140, 30)
	local WHISTLE = Color3.fromRGB(230, 200, 60)

	local function jail(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cA = item.colors[1] or Color3.fromRGB(40, 80, 200)
		local cB = item.colors[2] or Color3.new(1, 1, 1)
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 215, 70))
		local h = S.height(model)
		S.hold(me, 3.4)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, P)
		me.facing = d
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.6
		S.pose(model, "ArmR", CFrame.Angles(math.rad(-150), 0, 0), 0.2)
		local wh = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 0.45, 0.45), color = WHISTLE, mat = "Metal", life = 0.9, cf = S.cf(model) * CFrame.new(0.2, h * 0.82, -0.7) })
		S.say(model, "FRIIIIT!", WHISTLE, 0.8)
		S.show("glyphs", wh.Position, { tx = "♪", c = WHISTLE, n = 4 })
		S.warn(P, 4, 0.7, c)
		-- i quattro birilli agli angoli e il nastro fra uno e l'altro
		local corners = {}
		local cones = {}
		local tapes = {}
		for i = 1, 4 do
			local sx = (i == 1 or i == 4) and 1 or -1
			local sz = (i <= 2) and 1 or -1
			corners[i] = P + side * sx * 3 + d * sz * 3
			cones[i] = { p = S.part({ size = Vector3.new(1, 2.4, 1), color = CONE, life = L }), tip = 0 }
		end
		for i = 1, 4 do
			tapes[i] = S.part({ size = Vector3.new(0.12, 0.35, 6), color = (i % 2 == 0) and cA or cB, life = L })
		end
		local st = { up = 0, wob = 0, fall = 0 }
		S.loop(function(dt, tt)
			if not (cones[1].p.Parent and S.alive(rec)) then
				return false
			end
			local tops = {}
			for i = 1, 4 do
				local Q = corners[i]
				local inward = G.flatDir(Q, P)
				local axis = Vector3.new(-inward.Z, 0, inward.X)
				local ang = st.fall + math.sin(tt * 25 + i) * st.wob
				local base = CFrame.new(Q + UP * (2.4 * (st.up - 1))) * CFrame.fromAxisAngle(axis, -ang)
				cones[i].p.CFrame = base * CFrame.new(0, 1.2, 0)
				tops[i] = (base * CFrame.new(0, 2, 0)).Position
			end
			for i = 1, 4 do
				local a, b = tops[i], tops[(i % 4) + 1]
				tapes[i].CFrame = CFrame.lookAt((a + b) / 2, b)
				tapes[i].Size = Vector3.new(0.12, 0.35, (b - a).Magnitude)
			end
			return tt < L - 0.05
		end, L)
		S.anim(0.3, function(a)
			st.up = S.ease.back(a)
		end)
		S.seq({
			{ 0.7, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 5, { tx = "PRIGIONE!", c = cA, size = 1.2 })
				local _, list = S.hit(me, P, 3.5, 4 * k, { knock = 0, fx = item.fx, bag = rec })
				for i = 1, #list do
					S.status(list[i].u, "glue", 1.6, 1, me)
				end
			end },
			{ 1.0, function()
				S.say(model, "UNO...", cB, 0.4)
			end },
			{ 1.4, function()
				S.say(model, "DUE...", cB, 0.4)
				S.pose(model, "ArmR", CFrame.Angles(0, 0, 0), 0.2)
			end },
			{ 1.8, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.say(model, "TR... OPS!", c, 0.7)
				S.pose(model, "LegL", CFrame.Angles(math.rad(-50), 0, 0), 0.15)
				S.warn(P, 3.5, 0.65, Color3.fromRGB(255, 90, 60))
				S.anim(0.6, function(a)
					st.wob = 0.25 * a
				end)
			end },
			{ 2.45, function()
				st.wob = 0
				S.anim(0.25, function(a)
					st.fall = 1.25 * a * a
				end)
				S.pose(model, "LegL", CFrame.Angles(0, 0, 0), 0.3)
			end },
		})
		for i = 1, 4 do
			G.after(2.55 + i * 0.07, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * (3 + i * 0.6), { tx = "TOC!", c = CONE, size = 0.7 })
				S.hit(me, P, 3.5, 2.5 * k, { knock = (i == 4) and 20 or 2, up = (i == 4) and 10 or 0, stun = (i == 4) and 0.6 or nil, fx = item.fx, bag = rec })
			end, "guardie toc")
		end
		G.after(3.05, function()
			if model.Parent then
				S.say(model, "VA BE', RIFACCIAMO!", cA, 0.9)
			end
			for i = 1, 4 do
				S.fade(cones[i].p, 0.4)
				S.fade(tapes[i], 0.4)
			end
		end, "guardie fine")
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			u.special = {
				every = 7,
				range = 22,
				pause = 3.4,
				next = G.now() + 0.4,
				fn = function(me, t)
					return jail(me, t, rec)
				end,
			}
		end,
	}
end
