-- VICHINGO (stella C): entra suonando il corno da guerra ("UUUOOOH!", anelli che si allargano).
-- In battaglia di nuovo il corno (fa da avviso), poi lancia lo scudo rotondo come un sasso sull'acqua:
-- per terra si accendono tre cerchi in fila, uno dopo l'altro, e lo scudo piatto che gira rimbalza
-- tre volte proprio li' ("TUNK!" "TUNK!" "TUNNNK!"), sempre piu' forte. Poi torna indietro ad arco
-- e il vichingo lo riprende al volo sul braccio: "AH-HA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local IVORY = Color3.fromRGB(235, 220, 185)
	local WOOD = Color3.fromRGB(120, 80, 45)
	local IRON = Color3.fromRGB(150, 150, 160)
	local SEA = Color3.fromRGB(120, 200, 230)

	-- il corno vicino alla testa per "secs" secondi
	local function horn(me, secs)
		local model = me.model
		local h = math.clamp(me.height or 5, 3, 10)
		local tube = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 0.45, 0.45), color = IVORY, life = secs })
		local bell = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 0.8, 0.8), color = IRON, mat = "Metal", life = secs })
		S.pose(model, "ArmL", CFrame.Angles(math.rad(150), 0, math.rad(-15)), 0.25)
		S.pose(model, "Head", CFrame.Angles(math.rad(20), 0, 0), 0.25)
		S.loop(function()
			if not (tube.Parent and me.alive) then
				S.remove(tube)
				S.remove(bell)
				return false
			end
			local base = CFrame.lookAt(me.pos + UP * h * 0.85 + me.facing * 0.6, me.pos + UP * (h * 0.85 + 1.2) + me.facing * 2)
			tube.CFrame = base * CFrame.new(0, 0, -0.8) * CFrame.Angles(0, math.rad(90), 0)
			bell.CFrame = base * CFrame.new(0, 0, -1.7) * CFrame.Angles(0, math.rad(90), 0)
			return true
		end, secs)
		S.say(model, "UUUOOOH!", IVORY, secs)
		S.show("ring", me.pos, { c = IVORY, r = 12, n = 3 })
		S.shake(me.pos, 1)
		G.after(secs, function()
			if model and model.Parent then
				S.pose(model, "ArmL", CFrame.new(), 0.25)
				S.pose(model, "Head", CFrame.new(), 0.25)
			end
		end, "vichingo corno")
	end

	local function skipShield(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.7, 2)
		local c = G.fxColor(item.fx, item.colors[3] or SEA)
		S.hold(me, 3)
		local dir = G.flatDir(me.pos, G.pos(t))
		me.facing = dir
		horn(me, 0.8)

		-- lo scudo: disco di legno dipinto + borchia di ferro
		local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 3 * sz, 3 * sz), color = item.colors[3] or WOOD, mat = "Wood", life = 3.2 })
		local boss = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9) * sz, color = IRON, mat = "Metal", life = 3.2 })
		local st = { mode = "arm", pos = me.pos, spin = 0 }
		S.loop(function(dt)
			if not (disc.Parent and me.alive) then
				S.remove(disc)
				S.remove(boss)
				return false
			end
			local h = math.clamp(me.height or 5, 3, 10)
			local side = Vector3.new(-me.facing.Z, 0, me.facing.X)
			if st.mode == "arm" then
				local p = me.pos + UP * h * 0.45 + side * 1.4 + me.facing * 0.4
				local cf = S.face(p, me.facing) * CFrame.Angles(0, math.rad(90), 0)
				disc.CFrame = cf
				boss.CFrame = cf * CFrame.new(0.3, 0, 0)
			else
				st.spin = st.spin + dt * 20
				local cf = CFrame.new(st.pos) * CFrame.Angles(0, st.spin, math.rad(90))
				disc.CFrame = cf
				boss.CFrame = cf * CFrame.new(0.3, 0, 0)
			end
			return true
		end, 3.2)

		-- tre punti di rimbalzo in fila verso il nemico, avvisati tutti subito (0,6 / 0,85 / 1,1 s)
		local hops = {}
		local function aimHops()
			local tp = t.alive and G.pos(t) or (me.pos + dir * 10)
			dir = G.flatDir(me.pos, tp)
			me.facing = dir
			local dist = math.clamp((tp - me.pos).Magnitude, 3, 24)
			hops[1] = S.ground(me.pos + dir * dist * 0.5)
			hops[2] = S.ground(me.pos + dir * dist)
			hops[3] = S.ground(me.pos + dir * (dist + 7))
		end
		aimHops()
		local arcs = { 4, 2.5, 1.5 }
		local dmg = { 5, 6, 9 }
		local words = { "TUNK!", "TUNK!", "TUNNNK!" }

		local function flyTo(i, from)
			if i > #hops then
				-- ritorno ad arco fino al braccio
				S.anim(0.5, function(a)
					if me.alive then
						local to = me.pos + UP * 2.5
						st.pos = from:Lerp(to, a) + UP * (5 * 4 * a * (1 - a))
					end
				end, function()
					st.mode = "arm"
					if model.Parent then
						S.say(model, "AH-HA!", IVORY, 1)
						S.pose(model, "ArmR", CFrame.new(), 0.25)
					end
				end)
				return
			end
			local to = hops[i] + UP * 0.6
			S.anim(i == 1 and 0.3 or 0.25, function(a)
				st.pos = from:Lerp(to, a) + UP * (arcs[i] * 4 * a * (1 - a))
			end, function()
				if not (me.alive and S.alive(rec)) then
					st.mode = "arm"
					return
				end
				S.fx("pulse", { pos = hops[i], r = 3.5, c = c })
				S.show("label", hops[i] + UP * 3, { tx = words[i], c = c })
				local up = (i == 3) and 35 or 15
				S.hit(me, hops[i], 3.5, dmg[i] * k, { knock = 18 + i * 8, up = up, fx = item.fx, bag = rec })
				if i == 3 then
					S.shake(hops[i], 1.5)
				end
				flyTo(i + 1, to)
			end)
		end

		S.seq({
			{ 0.8, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				aimHops() -- la mira si blocca qui, quando si accendono i cerchi
				S.warn(hops[1], 3.5, 0.6, c)
				S.warn(hops[2], 3.5, 0.85, c)
				S.warn(hops[3], 3.5, 1.1, c)
				S.pose(model, "ArmR", CFrame.Angles(math.rad(60), math.rad(-60), 0), 0.25)
			end },
			{ 1.1, function()
				if not (me.alive and S.alive(rec) and disc.Parent) then
					return
				end
				S.pose(model, "ArmR", CFrame.Angles(math.rad(80), math.rad(50), 0), 0.12)
				local h = math.clamp(me.height or 5, 3, 10)
				st.pos = me.pos + UP * h * 0.45
				st.mode = "fly"
				flyTo(1, st.pos)
			end },
		})
		return true
	end

	return {
		onSpawn = function(rec)
			for _, me in ipairs(rec.units) do
				if me.alive and me.model then
					horn(me, 1)
				end
			end
		end,
		onUnit = function(u, rec)
			u.special = {
				every = 6.5,
				range = 24,
				pause = 2.6,
				next = G.now() + 1.5,
				fn = function(me, t)
					return skipShield(me, t, rec)
				end,
			}
		end,
	}
end
