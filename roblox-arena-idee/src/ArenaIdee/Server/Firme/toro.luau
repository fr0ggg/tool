-- TORO (stella C): sopra il nemico compare un drappo rosso che sventola e lo segue ovunque (sotto di
-- lui il cerchio rosso). Il toro lo vede: diventa rosso di rabbia, sbuffa fumo dalle narici e raspa
-- con la zampa ("GRRR..."). Poi parte a testa bassa e INSEGUE il drappo curvando (ma curva male: chi
-- scarta di lato all'ultimo lo schiva). Se lo prende, le corna lanciano il nemico in aria ("HOPLA'!")
-- e il drappo vola via strappato in coriandoli rossi. In fondo il toro sgomma e sbuffa: "BRRUMF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(220, 25, 35)
	local GOLD = Color3.fromRGB(240, 190, 60)
	local SMOKE = Color3.fromRGB(200, 200, 200)

	local function cape(t, life)
		local cloth = S.part({ size = Vector3.new(2.6, 1.8, 0.12), color = RED, mat = "Fabric", life = life })
		local pole = S.part({ size = Vector3.new(3, 0.18, 0.18), shape = "Cylinder", color = GOLD, life = life })
		local alive = true
		S.loop(function(dt, tt)
			if not (alive and cloth.Parent and t.alive) then
				return false
			end
			local p = G.pos(t) + UP * 4.2
			local wave = math.sin(tt * 9) * 0.35
			local cf = CFrame.new(p) * CFrame.Angles(0, tt * 1.5, 0)
			pole.CFrame = cf * CFrame.new(0, 0.9, 0)
			cloth.CFrame = cf * CFrame.Angles(wave, 0, math.sin(tt * 5) * 0.12)
			return true
		end, life)
		return {
			cloth = cloth,
			pole = pole,
			stop = function()
				alive = false
			end,
		}
	end

	local function charge(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, RED)
		local spd = 34 * math.clamp(item.speedMul or 1, 0.7, 1.6)
		S.hold(me, 3.6)
		me.facing = G.flatDir(me.pos, G.pos(t))

		-- 1) il drappo sul nemico, il toro si arrabbia
		local cp = cape(t, 3.2)
		S.warn(S.ground(G.pos(t)), 3, 0.7, c)
		S.show("tint", model, { c = RED, dur = 1.2 })
		S.show("smoke", model, { c = SMOKE, n = 6 })
		S.say(model, "GRRR...", RED, 0.8)
		for i = 1, 2 do
			S.seq({
				{ (i - 1) * 0.4, function()
					if not (me.alive and model.Parent) then
						return
					end
					if t.alive then
						me.facing = G.flatDir(me.pos, G.pos(t))
					end
					S.pose(model, "LegFL", CFrame.Angles(math.rad(-45), 0, 0), 0.12)
					S.pose(model, "Tail", CFrame.Angles(math.rad(-40), 0, 0), 0.12)
					G.after(0.18, function()
						if model.Parent then
							S.pose(model, "LegFL", CFrame.Angles(math.rad(30), 0, 0), 0.12)
							S.pose(model, "Tail", CFrame.new(), 0.2)
						end
					end, "toro raspa")
					S.fx("thud", { pos = me.pos + me.facing * 1.5, r = 2 })
				end },
			})
		end

		-- 2) la carica che insegue (curva al massimo 1,6 rad/s)
		S.seq({
			{ 0.9, function()
				if not (me.alive and S.alive(rec)) then
					cp.stop()
					return
				end
				S.say(model, "TUTUM TUTUM!", RED, 0.6)
				S.pose(model, "LegFL", CFrame.new(), 0.1)
				local dir = me.facing
				local last = me.pos
				local seen = {}
				local caught = false
				local flying = false
				local nextWarn = 0
				local dustAt = 0
				S.loop(function(dt, tt)
					if not (me.alive and S.alive(rec)) or tt > 1.4 or caught then
						if me.alive then
							S.fx("uproot", { pos = me.pos + dir * 2, r = 2.5 })
							S.show("smoke", model, { c = SMOKE, n = 5 })
							S.say(model, caught and "BRRUMF!" or "SKRRR!", SMOKE, 0.8)
						end
						if not flying then
							cp.stop()
							S.fade(cp.cloth, 0.5)
							S.fade(cp.pole, 0.5)
						end
						return false
					end
					if t.alive then
						local want = G.flatDir(me.pos, G.pos(t))
						local ang = math.acos(math.clamp(dir:Dot(want), -1, 1))
						local maxA = 1.6 * dt
						if ang > maxA then
							local cross = dir.X * want.Z - dir.Z * want.X
							local r = (cross > 0) and maxA or -maxA
							local cs, sn = math.cos(r), math.sin(r)
							dir = Vector3.new(dir.X * cs - dir.Z * sn, 0, dir.X * sn + dir.Z * cs).Unit
						else
							dir = want
						end
						-- il cerchio rosso segue il nemico
						if tt >= nextWarn then
							nextWarn = tt + 0.45
							S.warn(S.ground(G.pos(t)), 3, 0.5, c)
						end
					end
					local p = S.ground(me.pos + dir * spd * dt)
					me.pos = p
					me.facing = dir
					if tt >= dustAt then
						dustAt = tt + 0.15
						S.fx("thud", { pos = p, r = 1.6 })
					end
					local hits = S.sweep(me, last + UP, p + UP, 2.2, 9 * k, { knock = 20, up = 90, fx = item.fx, bag = rec }, seen)
					last = p
					for i = 1, #hits do
						caught = true
						S.show("label", G.pos(hits[i]) + UP * 4, { tx = "HOPLA'!", c = GOLD })
						S.shake(p, 0.7)
						-- il drappo vola via strappato
						if hits[i] == t and not flying then
							flying = true
							cp.stop()
							local from = cp.cloth.Position
							S.fly(cp.cloth, from, from + UP * 10 + dir * 4, 0.6, 2, function()
								S.show("confetti", cp.cloth.Position, { c = RED, c2 = GOLD, n = 14 })
								S.remove(cp.cloth)
							end, 2)
							S.fade(cp.pole, 0.4)
						end
					end
					return true
				end, 1.6)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 28,
				pause = 3,
				next = G.now() + 1.2,
				fn = function(me, t)
					return charge(me, t, rec)
				end,
			}
		end,
	}
end
