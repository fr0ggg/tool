-- MUMMIA DI CARTA IGIENICA (stella E): la mummietta cammina e si SROTOLA, lasciando dietro di se' una
-- scia di strisce di carta. Quando arriva vicino a un nemico apre le braccia ("ABBRACCIO!", cerchio
-- d'avviso) e lo avvolge tutto in giri di carta che girano attorno a lui (rallentato, incartato). Ma
-- ogni abbraccio la fa diventare piu' MAGRA. Al secondo abbraccio la carta finisce: "FINITA!", della
-- mummia resta solo il rotolo di cartone, che rotola via veloce contro un nemico (riga d'avviso).
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(250, 248, 240)
	local CARD = Color3.fromRGB(190, 150, 100)

	local function wrap(target, c, secs)
		local rings = {}
		for i = 1, 3 do
			rings[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 3, 3), color = c, mat = "Fabric", life = secs + 0.2 })
		end
		S.anim(secs, function(a)
			if not target.alive then
				return
			end
			local p = G.pos(target)
			for i = 1, 3 do
				local grow = math.min(1, a * 3)
				rings[i].CFrame = CFrame.new(p + UP * (i - 2) * 1.3 * grow) * CFrame.Angles(0, a * 14 * (i % 2 == 0 and -1 or 1), math.pi / 2)
			end
		end, function()
			for i = 1, 3 do
				S.fade(rings[i], 0.3)
			end
		end)
	end

	-- il rotolo vuoto rotola via contro il nemico piu' vicino
	local function roll(me, rec, from)
		local k = S.mul(rec.item)
		local tube = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 1.4, 1.4), cf = CFrame.new(from + UP * 0.7), color = CARD, mat = "Cardboard", life = 2.5 })
		local e = G.nearestEnemy(me.team, from, 30)
		local to = S.ground(e and G.pos(e) or from + (me.facing or Vector3.new(0, 0, -1)) * 14)
		local d = G.flatDir(from, to)
		to = to + d * 4
		for i = 1, 4 do
			S.warn(S.ground(from:Lerp(to, i / 4)), 1.8, 0.6, CARD)
		end
		S.say(tube, "ROTOLA!", CARD, 0.6)
		local seen = {}
		local last = from
		G.after(0.6, function()
			if not S.alive(rec) then
				S.remove(tube)
				return
			end
			S.anim(0.7, function(a)
				local p = S.ground(from:Lerp(to, a))
				if tube.Parent then
					tube.CFrame = S.face(p + UP * 0.7, d) * CFrame.Angles(-a * 20, 0, 0) * CFrame.Angles(0, math.pi / 2, 0)
				end
				if S.alive(rec) then
					S.sweep(me, last + UP * 2, p + UP * 2, 1.8, 6 * k, { knock = 40, fx = rec.item.fx, bag = rec }, seen)
				end
				last = p
			end, function()
				S.fade(tube, 0.5)
			end)
		end, "mummia rotolo")
	end

	local function hug(me, target, rec)
		local model = me.model
		if not (model and model.Parent and target and target.alive and S.alive(rec)) then
			return false
		end
		if (rec.paper or 2) <= 0 then
			return false
		end
		local k = S.mul(rec.item)
		local c = rec.item.colors[1] or PAPER
		local p = S.ground(G.pos(target))
		S.hold(me, 1.4)
		S.pose(model, "ArmL", CFrame.Angles(math.rad(-90), 0, math.rad(25)), 0.3)
		S.pose(model, "ArmR", CFrame.Angles(math.rad(-90), 0, math.rad(-25)), 0.3)
		S.say(model, "ABBRACCIO!", c, 0.7)
		S.warn(p, 3.5, 0.6, c)
		-- corre verso di lui a braccia aperte
		S.anim(0.5, function()
			if me.alive then
				local mp = G.pos(me)
				local gap = Vector3.new(p.X - mp.X, 0, p.Z - mp.Z)
				if gap.Magnitude > 2.5 then
					G.pull(me, gap * 0.12)
				end
			end
		end)
		G.after(0.6, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			S.pose(model, "ArmL", CFrame.Angles(math.rad(-90), 0, math.rad(-20)), 0.12)
			S.pose(model, "ArmR", CFrame.Angles(math.rad(-90), 0, math.rad(20)), 0.12)
			local _, list = S.hit(me, p, 3.5, 8 * k, { knock = 0, slow = 2, fx = rec.item.fx, bag = rec })
			for i = 1, #list do
				S.status(list[i].u, "glue", 1.2, 1, me)
				wrap(list[i].u, c, 1.6)
				S.show("label", G.pos(list[i].u) + UP * 4, { tx = "INCARTATO!", c = c })
			end
			-- piu' magra a ogni abbraccio
			rec.paper = (rec.paper or 2) - 1
			local okS, s0 = pcall(function()
				return model:GetScale()
			end)
			if not (okS and type(s0) == "number") then
				s0 = 1
			end
			S.grow(model, s0, s0 * 0.78, 0.4)
			G.after(0.5, function()
				if model.Parent then
					S.pose(model, "ArmL", CFrame.new(), 0.3)
					S.pose(model, "ArmR", CFrame.new(), 0.3)
				end
			end, "mummia braccia")
			if rec.paper <= 0 then
				G.after(0.8, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					local at = S.ground(G.pos(me))
					S.say(at + UP * 4, "FINITA!", c, 0.8)
					S.fx("poof", { c = c, pos = at + UP * 2, r = 3 })
					S.show("props", at + UP * 2, { c = c, n = 8, mode = "cube" })
					G.dismissNpc(me)
					roll(me, rec, at)
				end, "mummia finita")
			end
		end, "mummia abbraccio")
		return true
	end

	return {
		onUnit = function(u, rec)
			rec.paper = 2
			-- la scia di carta srotolata
			local last = G.pos(u)
			local acc = 0
			S.loop(function(dt)
				if not (u.alive and S.alive(rec)) then
					return false
				end
				acc = acc + dt
				if acc < 0.35 then
					return true
				end
				acc = 0
				local p = G.pos(u)
				local mv = Vector3.new(p.X - last.X, 0, p.Z - last.Z)
				if mv.Magnitude > 1.2 then
					local g = S.ground(p - mv.Unit * 1)
					S.part({ size = Vector3.new(0.9, 0.06, mv.Magnitude + 0.3), cf = CFrame.lookAt(g + UP * 0.05 - mv / 2, g + UP * 0.05) * CFrame.Angles(0, (math.random() - 0.5) * 0.3, 0), color = rec.item.colors[1] or PAPER, mat = "Fabric", life = 2.2 })
					last = p
				end
				return true
			end, 25)
			u.special = {
				every = 4,
				range = 15,
				pause = 1.4,
				fn = function(me, t)
					return hug(me, t, rec)
				end,
			}
		end,
	}
end
