-- ALLIGATORE (stella E, creatura): l'alligatore morde come sempre. Ogni tanto si immerge in una pozza
-- di fango che scivola verso il nemico: fuori restano solo due occhi gialli e le narici, con le bolle.
-- Quando la pozza e' sotto il nemico si ferma e ribolle (avviso), poi due grandi fauci verdi escono
-- spalancate e si chiudono "SNAP!": lo afferrano, lo fanno rotolare in un vortice di fango e lo sputano
-- lontano ("PTUI!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MUD = Color3.fromRGB(95, 70, 40)
	local EYE = Color3.fromRGB(255, 215, 40)
	local TOOTH = Color3.fromRGB(245, 240, 220)

	local function lurk(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local skin = item.colors[1] or Color3.fromRGB(50, 90, 40)
		local c = G.fxColor(item.fx, MUD)
		local hgt = S.height(model)
		S.hold(me, 3.4)
		S.say(model, "BLUB...", c, 0.8)
		local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 7, 7), color = c, mat = "Mud", life = 3.6 })
		local eyes, nose = {}, {}
		for i = 1, 2 do
			eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = EYE, neon = true, life = 3.6 })
			nose[i] = S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = skin, life = 3.6 })
		end
		local from = me.pos
		local lock
		local function put(p, d)
			pool.CFrame = CFrame.new(p + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2)
			local cf = S.face(p, d)
			for i = 1, 2 do
				eyes[i].CFrame = cf * CFrame.new((i - 1.5) * 0.9, 0.3, 0)
				nose[i].CFrame = cf * CFrame.new((i - 1.5) * 0.35, 0.15, -1.8)
			end
		end
		-- si immerge e scivola verso il nemico (0,9 s)
		S.anim(0.9, function(a)
			if not (me.alive and t.alive) then
				return
			end
			me.hover = -hgt * 1.5 * math.min(1, a * 4)
			local goal = lock or S.ground(G.pos(t))
			local p = S.ground(from:Lerp(goal, S.ease.inOut(a)))
			me.pos = p
			put(p, G.flatDir(p, goal))
			if a > 0.7 and not lock then
				lock = goal
			end
		end, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			lock = lock or me.pos
			me.pos = lock
			put(lock, me.facing)
			S.warn(lock, 3.5, 0.7, EYE)
			S.show("smoke", lock, { c = c, n = 6 })
			S.show("props", lock, { c = c, n = 5, mode = "ball", size = 0.4 })
			-- fauci che emergono spalancate
			local up = S.part({ size = Vector3.new(2.4, 0.6, 4), color = skin, life = 2.5 })
			local low = S.part({ size = Vector3.new(2.4, 0.6, 4), color = skin, life = 2.5 })
			local teeth = S.part({ size = Vector3.new(2.2, 0.35, 3.6), color = TOOTH, life = 2.5 })
			local d = me.facing
			local hinge = S.face(lock - d * 2, d)
			local function jaws(open, rise)
				local base = hinge + UP * rise
				up.CFrame = base * CFrame.Angles(open, 0, 0) * CFrame.new(0, 0.3, -2)
				low.CFrame = base * CFrame.Angles(-open * 0.5, 0, 0) * CFrame.new(0, -0.3, -2)
				teeth.CFrame = up.CFrame * CFrame.new(0, -0.45, 0)
			end
			S.anim(0.7, function(a)
				jaws(1.1 * a, -1 + a * 1.8)
			end, function()
				if not (me.alive and S.alive(rec)) then
					S.remove(up)
					S.remove(low)
					S.remove(teeth)
					return
				end
				jaws(0, 0.8)
				S.show("label", lock + UP * 5, { tx = "SNAP!", c = TOOTH })
				local _, list = S.hit(me, lock, 3.5, 9 * k, { knock = 0, stun = 0.8, fx = item.fx, bag = rec })
				S.fx("vortex", { c = c, pos = lock, r = 4, time = 0.8 })
				-- il rotolone: le fauci girano, poi sputano lontano
				S.anim(0.8, function(a)
					if up.Parent then
						up.CFrame = up.CFrame * CFrame.Angles(0, 0, 0.5)
						low.CFrame = low.CFrame * CFrame.Angles(0, 0, 0.5)
						teeth.CFrame = up.CFrame * CFrame.new(0, -0.45, 0)
					end
				end, function()
					S.fade(up, 0.4)
					S.fade(low, 0.4)
					S.fade(teeth, 0.4)
					me.hover = 0
					if not (me.alive and S.alive(rec)) then
						return
					end
					S.say(model, "PTUI!", TOOTH, 0.8)
					for i = 1, #list do
						local o = list[i].u
						if o.alive then
							S.hitOne(me, o, 5 * k, { knock = 90, up = 40, fx = item.fx, bag = rec })
						end
					end
				end)
			end)
		end)
		S.seq({ { 3.1, function()
			S.fade(pool, 0.4)
			for i = 1, 2 do
				S.remove(eyes[i])
				S.remove(nose[i])
			end
			if me.alive then
				me.hover = 0
			end
		end } })
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 9,
				range = 30,
				pause = 3.4,
				fn = function(me, t)
					return lurk(me, t, rec)
				end,
			}
		end,
	}
end
