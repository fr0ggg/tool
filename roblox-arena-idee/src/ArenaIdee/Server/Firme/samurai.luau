-- SAMURAI (stella C): il samurai si ferma, china la testa e medita ("..."). Attorno a lui girano
-- piano i petali di ciliegio e il cerchio a terra segna fin dove arriva la lama. Dall'alto scende un
-- solo grande petalo, dondolando: e' il conto alla rovescia. Quando tocca terra: "ORA!", un unico
-- taglio circolare velocissimo. I petali esplodono verso l'esterno e chi era nel cerchio viene colpito
-- e sbalzato via. Poi il samurai rinfodera con calma e fa un piccolo inchino.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 170, 200)
	local PINK2 = Color3.fromRGB(255, 225, 235)
	local STEEL = Color3.fromRGB(225, 230, 240)

	local function meditate(me, t, rec, R)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, PINK)
		local h = math.clamp(me.height or 5, 3, 10)
		S.hold(me, 3)
		me.facing = G.flatDir(me.pos, G.pos(t))
		local center = S.ground(me.pos)
		local WAIT = 1.4

		-- posa della meditazione
		S.pose(model, "Head", CFrame.Angles(math.rad(-25), 0, 0), 0.4)
		S.pose(model, "ArmL", CFrame.Angles(math.rad(40), 0, math.rad(25)), 0.4)
		S.pose(model, "ArmR", CFrame.Angles(math.rad(40), 0, math.rad(-25)), 0.4)
		S.say(model, "...", PINK2, 1.2)
		S.warn(center, R, WAIT, c)

		-- anello di petali che gira piano
		local petals = {}
		for i = 1, 8 do
			petals[i] = S.part({ size = Vector3.new(0.7, 0.08, 0.45), color = (i % 2 == 0) and PINK or PINK2, life = WAIT + 1.2 })
		end
		local st = { r = R * 0.9, out = 0 }
		S.loop(function(dt, tt)
			if not (petals[1].Parent and me.alive) then
				for i = 1, #petals do
					S.remove(petals[i])
				end
				return false
			end
			for i = 1, #petals do
				local a = tt * 0.8 + i * math.pi / 4
				local r = st.r + st.out * R * 0.8
				local p = center + Vector3.new(math.cos(a) * r, 1.5 + math.sin(tt * 2 + i) * 0.5 + st.out * 2, math.sin(a) * r)
				petals[i].CFrame = CFrame.new(p) * CFrame.Angles(tt * 2 + i, a, tt + i)
			end
			return true
		end, WAIT + 1.2)

		-- il grande petalo che scende dondolando (il conto alla rovescia)
		local big = S.part({ size = Vector3.new(1.4, 0.1, 0.9), color = PINK, neon = true, life = WAIT + 0.2 })
		local top = center + me.facing * 2 + UP * (h + 6)
		S.anim(WAIT, function(a)
			if big.Parent then
				local sway = math.sin(a * math.pi * 4) * 1.5
				local side = Vector3.new(-me.facing.Z, 0, me.facing.X)
				local p = top:Lerp(center + me.facing * 2 + UP * 0.1, a) + side * sway * (1 - a)
				big.CFrame = CFrame.new(p) * CFrame.Angles(0, a * 3, math.sin(a * math.pi * 4) * 0.5)
			end
		end, function()
			S.remove(big)
			if not (me.alive and S.alive(rec) and model.Parent) then
				return
			end
			-- il taglio
			S.say(model, "ORA!", STEEL, 0.8)
			S.pose(model, "Head", CFrame.new(), 0.08)
			S.pose(model, "ArmR", CFrame.Angles(math.rad(90), math.rad(-80), 0), 0.08)
			S.pose(model, "ArmL", CFrame.new(), 0.08)
			S.fx("swing", { arc = 360, c = STEEL, model = model, n = 1, reach = R, spin = true })
			S.fx("pulse", { pos = center, r = R, c = c })
			S.show("ring", center, { c = PINK, r = R, n = 1 })
			S.anim(0.4, function(a)
				st.out = S.ease.out(a)
			end)
			local n, list = S.hit(me, center, R, 10 * k, { knock = 35, fx = item.fx, bag = rec })
			for i = 1, math.min(#list, 4) do
				local o = list[i].u
				S.show("glyphs", o, { tx = "*", c = PINK, mode = "burst", n = 6, dur = 0.8 })
			end
			if n > 0 then
				S.show("label", center + UP * (h + 1), { tx = "SWISH!", c = STEEL })
			end
			-- rinfodera e piccolo inchino
			S.seq({
				{ 0.7, function()
					if model.Parent then
						S.pose(model, "ArmR", CFrame.new(), 0.4)
						S.pose(model, "Head", CFrame.Angles(math.rad(-30), 0, 0), 0.3)
						S.show("sparkle", model, { c = PINK2, n = 5 })
					end
				end },
				{ 1.3, function()
					if model.Parent then
						S.pose(model, "Head", CFrame.new(), 0.3)
					end
				end },
			})
		end)
		return true
	end

	return {
		onUnit = function(u, rec)
			local R = math.clamp(10 * math.sqrt(math.clamp(rec.item.size or 1, 0.6, 3)), 8, 16)
			u.special = {
				every = 6.5,
				range = R - 2,
				pause = 2.8,
				next = G.now() + 1,
				fn = function(me, t)
					return meditate(me, t, rec, R)
				end,
			}
		end,
	}
end
