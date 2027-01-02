-- PUZZOLA (stella C): la puzzola annusa l'aria "SNIF... SNIF...", poi si gira e da' le spalle al
-- nemico: la coda a strisce si drizza e trema come una bandiera, a terra si allarga un cerchio viola
-- (avviso). "PRRRT!": esplode una nuvola viola di palle di puzza che gonfia e ondeggia. Chi c'e' dentro
-- sviene per un attimo con gli occhi a X ("X_X") e barcolla confuso; finche' resta nella nuvola
-- tossisce (due piccoli colpi di veleno). Alla fine la puzzola annusa soddisfatta: "CHE PROFUMO!"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local VIOLA = Color3.fromRGB(150, 70, 200)
	local VERDINO = Color3.fromRGB(170, 210, 90)

	local function stink(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, VIOLA)
		local R = math.clamp(6 * (item.size or 1), 5, 10)
		S.hold(me, 3)
		local home = me.pos
		local tp = S.ground(G.pos(t))
		local fwd = G.flatDir(home, tp)
		-- la nuvola esce dal sedere: centro fra la puzzola e il nemico
		local center = S.ground(home + fwd * math.min(R * 0.8, (tp - home).Magnitude))

		-- 1) annusa, poi si gira di spalle e alza la coda
		S.say(model, "SNIF... SNIF...", VERDINO, 0.8)
		G.after(0.35, function()
			if me.alive then
				me.facing = -fwd
			end
		end, "puzzola si gira")
		S.pose(model, "Tail", CFrame.Angles(math.rad(-55), 0, 0), 0.35)
		S.warn(center, R, 1, c)
		-- la coda trema come una bandiera
		for i = 1, 4 do
			G.after(0.35 + i * 0.13, function()
				if model.Parent then
					S.pose(model, "Tail", CFrame.Angles(math.rad(-60), math.rad((i % 2 == 0) and 20 or -20), 0), 0.12)
				end
			end, "coda trema")
		end

		S.seq({
			-- 2) PRRRT! la nuvola
			{ 1, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.say(model, "PRRRT!", c, 0.9)
				S.fx("cloud", { c = c, pos = center + UP * 2, r = R, time = 2.6 })
				local balls = {}
				for i = 1, 7 do
					local a = i / 7 * math.pi * 2
					local off = Vector3.new(math.cos(a), 0, math.sin(a)) * (R * 0.45)
					balls[i] = { S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), pos = center + UP * 1.5, color = (i % 2 == 0) and c or VERDINO, transp = 0.45, life = 3.2 }), off, math.random() * 6 }
				end
				S.anim(2.8, function(a)
					for i = 1, #balls do
						local b = balls[i]
						if b[1].Parent then
							local s = 2 + 3.5 * S.ease.out(math.min(1, a * 3)) * (item.size or 1)
							b[1].Size = Vector3.new(s, s, s)
							b[1].Position = center + b[2] * S.ease.out(math.min(1, a * 2)) + UP * (1.5 + math.sin(a * 8 + b[3]) * 0.6 + a * 1.5)
							b[1].Transparency = 0.45 + 0.55 * math.max(0, a - 0.7) / 0.3
						end
					end
				end)
				local n, list = S.hit(me, center, R, 5 * k, { fx = item.fx, knock = 4, bag = rec })
				for i = 1, #list do
					local o = list[i].u
					S.status(o, "stun", 0.7, 1, me)
					G.after(0.7, function()
						S.status(o, "confuse", 1.6, 1, me)
					end, "puzza confonde")
					S.show("label", G.pos(o) + UP * 4, { tx = "X_X", c = VERDINO })
				end
				if n > 0 then
					S.show("glyphs", center, { tx = "~", c = VERDINO, mode = "rise", n = 10, dur = 2 })
				end
			end },
			-- 3) chi resta nella nuvola tossisce
			{ 1.9, function()
				if S.alive(rec) and me.alive then
					local n, list = S.hit(me, center, R, 3 * k, { knock = 0, bag = rec })
					for i = 1, #list do
						S.say(G.pos(list[i].u) + UP * 3, "COF COF!", VERDINO, 0.8)
					end
				end
			end },
			{ 2.7, function()
				if S.alive(rec) and me.alive then
					S.hit(me, center, R, 3 * k, { knock = 0, bag = rec })
				end
			end },
			-- 4) finale: annusa soddisfatta
			{ 3, function()
				if me.alive and model.Parent then
					me.facing = fwd
					S.pose(model, "Tail", CFrame.new(), 0.4)
					S.say(model, "CHE PROFUMO!", c, 1.2)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6.5,
				range = 16,
				pause = 2.8,
				fn = function(me, t)
					return stink(me, t, rec)
				end,
			}
		end,
	}
end
