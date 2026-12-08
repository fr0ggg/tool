-- CAVALIERE (stella B): pianta lo stendardo accanto a se' ("IN GUARDIA!") e la bandiera sventola.
-- In battaglia la GIOSTRA: squilla la fanfara ("TA-TA-TAAA!"), gli compare sotto un destriero bardato
-- con i suoi colori, abbassa la lancia e alza lo scudo (para i colpi da davanti, come la vecchia firma).
-- Sulla corsia verso il nemico si accendono i cerchi; parte al galoppo e travolge tutta la fila con la
-- lancia. In fondo il cavallo sparisce in una nuvola e lui salta giu': cerchio attorno a se', poi un
-- fendente circolare pieno di scintille che spinge via tutti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(200, 205, 215)
	local GOLD = Color3.fromRGB(255, 205, 80)
	local SPARK = Color3.fromRGB(255, 230, 140)

	local function banner(me, rec)
		local c = rec.item.colors[3] or Color3.fromRGB(200, 40, 40)
		local at = S.ground(me.pos + Vector3.new(-me.facing.Z, 0, me.facing.X) * 3)
		local pole = S.part({ size = Vector3.new(0.25, 7, 0.25), cf = CFrame.new(at + UP * 3.5), color = Color3.fromRGB(110, 75, 40), mat = "Wood", life = 6 })
		local flag = S.part({ size = Vector3.new(0.1, 1.6, 2.4), color = c, mat = "Fabric", life = 6 })
		S.fx("thud", { pos = at, r = 2 })
		S.loop(function(dt, t)
			if not (flag.Parent and S.alive(rec)) or t > 5.5 then
				if flag.Parent then
					S.fade(flag, 0.4)
					S.fade(pole, 0.4)
				end
				return false
			end
			flag.CFrame = CFrame.new(at + UP * 6.1) * CFrame.Angles(0, math.sin(t * 5) * 0.35, 0) * CFrame.new(0, 0, -1.2) * CFrame.Angles(0, math.sin(t * 9) * 0.15, 0)
			return true
		end, 6)
	end

	local function joust(me, t, rec)
		local model = me.model
		local item = rec.item
		local k = S.mul(item)
		local c1 = item.colors[1] or STEEL
		local c3 = item.colors[3] or Color3.fromRGB(200, 40, 40)
		local h = math.clamp(me.height or 5, 3, 12)
		S.hold(me, 3.6)
		S.say(model, "TA-TA-TAAA!", GOLD, 0.8)
		S.show("glyphs", model, { tx = "!", c = GOLD, mode = "burst", n = 3 })
		-- il destriero e la lancia
		local horse = S.prop("quad", "horse", { c3, c1, GOLD }, h * 0.75)
		local rideH = h * 0.5
		local lance = S.part({ shape = "Cylinder", size = Vector3.new(8, 0.35, 0.35), color = STEEL, mat = "Metal", life = 3.4 })
		local guard = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = c3, mat = "Metal", life = 3.4 })
		local pennant = S.part({ size = Vector3.new(0.05, 0.7, 1.2), color = GOLD, mat = "Fabric", life = 3.4 })
		S.fx("poof", { pos = me.pos + UP, r = 4, c = Color3.new(1, 1, 1) })
		S.grow(horse, 0.3, 1, 0.3)
		me.shield = { t = G.now() + 3, hp = 25, mode = "front" }
		S.fx("status", { model = model, name = "shield", time = 3 })
		local st = { ride = true, lanceUp = 1 }
		local h0 = me.hover or 0
		S.anim(0.3, function(a)
			if me.alive then
				me.hover = h0 + rideH * a
			end
		end)
		S.loop(function(dt, tt)
			if not (me.alive and horse.Parent and st.ride) or tt > 3.3 then
				return false
			end
			local cf = S.face(me.pos, me.facing)
			local bob = math.abs(math.sin(tt * 14)) * (st.gallop and 0.5 or 0)
			S.place(horse, cf * CFrame.new(0, bob, 0))
			local hand = G.pos(me) + me.facing * 0.8 + Vector3.new(-me.facing.Z, 0, me.facing.X) * 0.9
			local pitch = st.lanceUp * 0.9
			local lcf = CFrame.lookAt(hand, hand + me.facing) * CFrame.Angles(pitch, 0, 0)
			lance.CFrame = lcf * CFrame.new(0, 0, -3) * CFrame.Angles(0, math.pi / 2, 0)
			guard.CFrame = lcf * CFrame.new(0, 0, -0.6)
			pennant.CFrame = lcf * CFrame.new(0, 0.4, -6) * CFrame.Angles(0, math.sin(tt * 20) * 0.3, 0)
			st.tip = (lcf * CFrame.new(0, 0, -7)).Position
			return true
		end, 3.4)
		-- corsia
		local start = me.pos
		local d = G.flatDir(start, G.pos(t))
		me.facing = d
		local len = math.clamp((G.pos(t) - start).Magnitude + 7, 14, 28)
		for i = 1, 4 do
			S.warn(S.ground(start + d * (len * i / 4)), 3, 0.8, c3)
		end
		S.anim(0.6, function(a)
			st.lanceUp = 1 - a
		end)
		S.seq({
			{ 0.8, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				st.gallop = true
				S.say(model, "CARICAAA!", GOLD, 0.7)
				local seen = {}
				local last = st.tip or G.pos(me)
				S.anim(0.75, function(a)
					if not me.alive then
						return
					end
					me.pos = S.ground(start + d * (len * a))
					me.facing = d
					local tip = st.tip or G.pos(me)
					local hits = S.sweep(me, last, tip, 2, 10 * k, { knock = 60, up = 15, fx = item.fx, bag = rec }, seen)
					for i = 1, #hits do
						S.show("label", G.pos(hits[i]) + UP * 4, { tx = "CLANG!", c = STEEL })
					end
					S.sweep(me, G.pos(me) - d * 2, G.pos(me) + d * 2, 1.5, 4 * k, { knock = 40, bag = rec }, seen)
					last = tip
				end, function()
					if not me.alive then
						return
					end
					-- smonta: il cavallo sparisce, lui salta giu'
					st.ride = false
					S.fx("poof", { pos = me.pos + UP * 2, r = 5, c = Color3.new(1, 1, 1) })
					S.remove(horse)
					S.remove(lance)
					S.remove(guard)
					S.remove(pennant)
					local hs = me.hover
					S.anim(0.4, function(a)
						if me.alive then
							me.hover = h0 + (hs - h0) * (1 - a) + 3 * math.sin(a * math.pi)
						end
					end, function()
						me.hover = h0
					end)
					S.warn(me.pos, 7, 0.65, SPARK)
					S.say(model, "IN GUARDIA!", STEEL, 0.6)
				end)
			end },
			-- fendente circolare con scintille
			{ 2.2, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local at = me.pos
				local f0 = math.atan2(me.facing.Z, me.facing.X)
				S.anim(0.35, function(a)
					if me.alive then
						local ang = f0 + a * math.pi * 2
						me.facing = Vector3.new(math.cos(ang), 0, math.sin(ang))
					end
				end)
				S.fx("swing", { model = model, c = SPARK, arc = 360, spin = true, reach = 7 })
				S.show("sparkle", at + UP * 2, { c = SPARK, n = 16 })
				S.show("ring", at, { c = SPARK, r = 7, n = 1 })
				for i = 1, 8 do
					local a = i * math.pi / 4
					local sp = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = SPARK, neon = true, life = 0.6 })
					local from = at + UP * 2
					S.fly(sp, from, from + Vector3.new(math.cos(a), 0, math.sin(a)) * 7, 0.4, 1.5)
				end
				S.hit(me, at, 7, 8 * k, { knock = 45, fx = item.fx, bag = rec })
			end },
		})
		return true
	end

	return {
		onSpawn = function(rec)
			for _, me in ipairs(rec.units) do
				if me.alive and me.model then
					banner(me, rec)
					S.say(me.model, "IN GUARDIA!", STEEL, 1.2)
					S.pose(me.model, "ArmR", CFrame.Angles(math.rad(150), 0, 0), 0.3)
					G.after(0.9, function()
						if me.model and me.model.Parent then
							S.pose(me.model, "ArmR", CFrame.new(), 0.3)
						end
					end, "saluto")
					break
				end
			end
		end,
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 30,
				pause = 3.3,
				next = G.now() + 1.6,
				fn = function(me, t)
					if not (me.model and me.model.Parent and t and t.alive) then
						return false
					end
					return joust(me, t, rec)
				end,
			}
		end,
	}
end
