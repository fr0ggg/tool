-- GOLEM DI LAVA (stella C): arriva da una pozza che ribolle ("BLOB... BLOB..."). In battaglia fa
-- l'ERUZIONE: si piega in avanti, la schiena diventa incandescente e si stacca tre pezzi di roccia fusa
-- che spara in alto come un vulcano. Per terra si accendono tre cerchi; i pezzi ricadono come meteore
-- e dove cadono resta una pozzetta di lava che brucia chi ci passa (si accende dopo mezzo secondo).
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LAVA = Color3.fromRGB(255, 110, 20)
	local ROCK = Color3.fromRGB(50, 35, 30)

	local function eruption(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, LAVA)
		S.hold(me, 2.4)
		local h = math.clamp(me.height or 8, 4, 20)
		S.pose(model, "Head", CFrame.Angles(math.rad(30), 0, 0), 0.3)
		S.show("tint", model, { c = c, dur = 1.2 })
		S.say(model, "GRRRUUUM!", c, 0.8)
		local tp = G.pos(t)
		local puddles = {}
		for i = 1, 3 do
			local land = (i == 1) and S.ground(tp) or S.ground(tp + Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * 9)
			local top = me.pos + UP * (h + 14) + Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * 4
			S.warn(land, 4, 1.3 + i * 0.12, c)
			S.seq({
				{ 0.35 + i * 0.12, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					local rock = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = c, neon = true, life = 2 })
					local back = me.pos + UP * h * 0.8
					S.fly(rock, back, top, 0.45, 0, function()
						S.fly(rock, top, land + UP * 0.5, 0.5, 0, function()
							S.remove(rock)
							if not S.alive(rec) then
								return
							end
							S.boom(me, land + UP * 1.5, 4, 6 * k, { fx = item.fx, knock = 30, c = c, bag = rec })
							local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 3.4, 3.4), cf = CFrame.new(land + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2), color = ROCK, life = 3 })
							puddles[#puddles + 1] = { part = pool, pos = land, born = G.now(), hit = {} }
						end)
					end, 3)
				end },
			})
		end
		-- le pozzette: dopo 0,5 s si accendono e bruciano per 1,8 s (una volta a testa per pozzetta)
		S.loop(function(dt, tt)
			if not S.alive(rec) or tt > 4.5 then
				for i = 1, #puddles do
					S.remove(puddles[i].part)
				end
				return false
			end
			local now = G.now()
			for i = 1, #puddles do
				local pd = puddles[i]
				local age = now - pd.born
				if pd.part.Parent then
					if age >= 0.5 and age < 2.3 then
						pd.part.Color = c
						pd.part.Material = Enum.Material.Neon
						for _, e in ipairs(G.targets(me.team, pd.pos + UP * 1.5, 2)) do
							if not pd.hit[e.u] then
								pd.hit[e.u] = true
								S.hitOne(me, e.u, 2 * k, { knock = 10, burn = 2, fx = item.fx, bag = rec })
								S.say(G.pos(e.u) + UP * 3, "SCOTTA!", c, 0.6)
							end
						end
					elseif age >= 2.3 then
						S.fade(pd.part, 0.4)
					end
				end
			end
			return true
		end, 5)
		G.after(1, function()
			if model.Parent then
				S.pose(model, "Head", CFrame.new(), 0.3)
			end
		end, "eruzione")
		return true
	end

	return {
		onSpawn = function(rec)
			for _, me in ipairs(rec.units) do
				if me.alive then
					local g = S.ground(me.pos)
					local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1, 1), cf = CFrame.new(g + UP * 0.06) * CFrame.Angles(0, 0, math.pi / 2), color = LAVA, neon = true, life = 2.5 })
					S.anim(0.6, function(a)
						if pool.Parent then
							pool.Size = Vector3.new(0.2, 1 + 9 * a, 1 + 9 * a)
						end
					end, function()
						S.fade(pool, 1.6)
					end)
					S.say(g + UP * 3, "BLOB... BLOB...", LAVA, 1.2)
					S.show("smoke", g, { c = Color3.fromRGB(70, 60, 55), n = 8 })
				end
			end
		end,
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 32,
				pause = 2.2,
				fn = function(me, t)
					return eruption(me, t, rec)
				end,
			}
		end,
	}
end
