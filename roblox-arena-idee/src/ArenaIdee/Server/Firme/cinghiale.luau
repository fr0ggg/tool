-- CINGHIALE (stella F, cavalcatura): il cinghiale carica come sempre. Ogni tanto si ferma a grufolare:
-- raspa la terra con le zampe, le zolle volano e salta fuori un TARTUFO! Se lo mangia in un boccone,
-- gli occhi diventano rossi e sbuffa vapore dal naso ("GRUNF GRUNF!"). La corsia si segna a terra,
-- poi parte a testa bassa e con le zanne lancia in aria chi trova sulla strada: "ZAC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DIRT = Color3.fromRGB(110, 75, 45)
	local TRUFFLE = Color3.fromRGB(55, 40, 32)
	local RED = Color3.fromRGB(255, 45, 35)

	local function truffle(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, RED)
		local h = me.height or 4
		local from = me.pos
		local dir = G.flatDir(from, G.pos(t))
		local dist = math.clamp((G.pos(t) - from).Magnitude + 6, 12, 28)
		S.hold(me, 2.6)
		me.facing = dir
		S.say(model, "SNIF SNIF...", DIRT, 0.7)
		-- raspa: le zampe davanti a turno, zolle che volano indietro
		for i = 0, 3 do
			S.seq({ { i * 0.15, function()
				if not model.Parent then
					return
				end
				local leg = (i % 2 == 0) and "LegFL" or "LegFR"
				local other = (i % 2 == 0) and "LegFR" or "LegFL"
				S.pose(model, leg, CFrame.Angles(math.rad(-45), 0, 0), 0.1)
				S.pose(model, other, CFrame.new(), 0.1)
				local snout = from + dir * (h * 0.6)
				local clod = S.part({ size = Vector3.new(0.6, 0.5, 0.6), color = DIRT, mat = "Ground", life = 1 })
				local side = Vector3.new(-dir.Z, 0, dir.X) * (i % 2 == 0 and 2 or -2)
				S.fly(clod, snout, S.ground(from - dir * 3 + side), 0.5, 3, nil, 1)
			end } })
		end
		local eyes = {}
		S.seq({
			{ 0.6, function()
				if not (model.Parent and S.alive(rec)) then
					return
				end
				local snout = S.ground(from + dir * (h * 0.7))
				S.fx("uproot", { pos = snout, r = 1.5 })
				local tr = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = TRUFFLE, mat = "Slate", life = 1 })
				S.show("label", snout + UP * 3, { tx = "TARTUFO!", c = Color3.fromRGB(240, 200, 120), size = 0.9 })
				S.fly(tr, snout, snout + UP * (h * 0.6), 0.35, 2, function()
					S.say(model, "GNAM!", DIRT, 0.5)
					S.remove(tr)
				end)
			end },
			{ 1.0, function()
				if not (model.Parent and S.alive(rec)) then
					return
				end
				S.pose(model, "LegFL", CFrame.new(), 0.15)
				S.pose(model, "LegFR", CFrame.new(), 0.15)
				S.say(model, "GRUNF GRUNF!", c, 0.8)
				for s = 1, 2 do
					eyes[s] = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = c, neon = true, life = 1.8 })
				end
				S.show("smoke", from + dir * (h * 0.8) + UP * (h * 0.4), { c = Color3.fromRGB(235, 235, 235), n = 5 })
				-- la corsia: tre cerchi in fila (avviso), la mira resta ferma
				for i = 1, 3 do
					S.warn(S.ground(from + dir * (dist * i / 3)), 3, 0.75, c)
				end
				S.anim(1.7, function()
					local f = me.facing or dir
					local sd = Vector3.new(-f.Z, 0, f.X)
					for s = 1, 2 do
						if eyes[s].Parent then
							eyes[s].CFrame = CFrame.new(me.pos + f * (h * 0.75) + sd * (s == 1 and 0.5 or -0.5) + UP * (h * 0.65))
						end
					end
				end)
			end },
			-- la carica a testa bassa
			{ 1.75, function()
				if not (me.alive and model.Parent and S.alive(rec)) then
					return
				end
				local start = me.pos
				local goal = S.ground(from + dir * dist)
				local seen, last = {}, start
				S.fx("dash", { model = model, c = c })
				S.anim(0.45, function(a)
					if not me.alive then
						return
					end
					local p = S.ground(start:Lerp(goal, a))
					me.pos = p
					me.facing = dir
					local hits = S.sweep(me, last + UP * 2, p + UP * 2, 2.5, 11 * k, { knock = 30, up = 40, fx = item.fx, bag = rec }, seen)
					for i = 1, #hits do
						S.show("label", G.pos(hits[i]) + UP * 4, { tx = "ZAC!", c = c })
					end
					last = p
				end)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 24,
				pause = 2.6,
				fn = function(me, t)
					return truffle(me, t, rec)
				end,
			}
		end,
	}
end
