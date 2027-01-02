-- HUSKY (stella E, cavalcatura): l'husky carica come sempre, ma si tira dietro una slitta di legno
-- legata con due corde luminose. Chi si fa toccare dalle corde resta agganciato ("SI VA IN SLITTA!") e
-- viene trascinato dietro la slitta per un tratto come un sacco. Quando arriva addosso al nemico il
-- cane si ferma, ulula "AUUUU!" (cerchio di neve a terra, l'avviso) e si scrolla tutto: una
-- nuvola di neve investe chi c'e' intorno, lo spinge via e lo lascia intirizzito e lento.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SNOW = Color3.fromRGB(240, 248, 255)
	local WOOD = Color3.fromRGB(140, 90, 50)
	local ROPE = Color3.fromRGB(120, 210, 255)

	local function sled(me, rec)
		local k = S.mul(rec.item)
		local board = S.part({ size = Vector3.new(3, 0.4, 4.5), color = WOOD, life = 40 })
		local rail = S.part({ size = Vector3.new(3, 1.6, 0.3), color = WOOD, life = 40 })
		local runL = S.part({ size = Vector3.new(0.2, 0.3, 5.2), color = SNOW, mat = "Metal", life = 40 })
		local runR = S.part({ size = Vector3.new(0.2, 0.3, 5.2), color = SNOW, mat = "Metal", life = 40 })
		local ropes = { S.part({ size = Vector3.new(0.15, 0.15, 1), color = ROPE, neon = true, life = 40 }), S.part({ size = Vector3.new(0.15, 0.15, 1), color = ROPE, neon = true, life = 40 }) }
		local all = { board, rail, runL, runR, ropes[1], ropes[2] }
		local seen, reset, drag = {}, 0, {}
		S.loop(function(dt, t)
			if not (me.alive and S.alive(rec) and me.model and me.model.Parent) then
				for i = 1, #all do
					S.remove(all[i])
				end
				return false
			end
			local f = me.facing or Vector3.new(0, 0, -1)
			local side = Vector3.new(-f.Z, 0, f.X)
			local back = S.ground(me.pos - f * (me.radius + 5))
			local cf = S.face(back + UP * 0.7, f)
			board.CFrame = cf
			rail.CFrame = cf * CFrame.new(0, 0.9, 2.1)
			runL.CFrame = cf * CFrame.new(-1.3, -0.4, 0)
			runR.CFrame = cf * CFrame.new(1.3, -0.4, 0)
			for i = 1, 2 do
				local s = i == 1 and -1 or 1
				local a = me.pos + side * s * 0.8 + UP * 1.4
				local b = back + side * s * 1.2 + f * 2.2 + UP * 0.9
				ropes[i].Size = Vector3.new(0.15, 0.15, (b - a).Magnitude)
				ropes[i].CFrame = CFrame.lookAt((a + b) / 2, b)
			end
			-- le corde agganciano (di nuovo dopo 3 s)
			if t - reset > 3 then
				reset = t
				seen = {}
			end
			if t > 0.5 then
				local hit = S.sweep(me, me.pos + UP * 1.2, back + UP * 1.2, 1.4, 3 * k, { knock = 0, fx = rec.item.fx, bag = rec }, seen)
				for i = 1, #hit do
					drag[hit[i]] = t + 1.3
					S.show("label", hit[i], { tx = "SI VA IN SLITTA!", c = ROPE })
				end
			end
			for o, untilT in pairs(drag) do
				if t > untilT or not o.alive then
					drag[o] = nil
				else
					local goal = back - f * 3
					local d = goal - G.pos(o)
					G.pull(o, Vector3.new(d.X, 0, d.Z) * math.min(1, dt * 6))
				end
			end
			return true
		end, 40)
	end

	local function shake(me, rec)
		local model = me.model
		if not (model and model.Parent and S.alive(rec)) then
			return false
		end
		local k = S.mul(rec.item)
		local c = G.fxColor(rec.item.fx, SNOW)
		local at = me.pos
		S.hold(me, 1.6)
		S.say(model, "AUUUU!", ROPE, 1)
		S.warn(at, 8, 0.7, c)
		S.pose(model, "Tail", CFrame.Angles(math.rad(-50), 0, 0), 0.2)
		S.seq({ { 0.7, function()
			if not (me.alive and model.Parent) then
				return
			end
			local f0 = me.facing
			S.anim(0.5, function(a)
				if me.alive then
					local w = math.sin(a * math.pi * 8) * 0.6
					me.facing = (f0 * math.cos(w) + Vector3.new(-f0.Z, 0, f0.X) * math.sin(w)).Unit
				end
			end, function()
				if me.alive then
					me.facing = f0
				end
			end)
			S.pose(model, "Tail", CFrame.new(), 0.3)
			S.show("glyphs", model, { tx = "*", c = SNOW, n = 12, mode = "burst" })
			S.fx("cloud", { c = SNOW, pos = at, r = 8, time = 1 })
			S.show("label", at + UP * 5, { tx = "SCROLL!", c = SNOW })
			local _, list = S.hit(me, at, 8, 8 * k, { knock = 45, slow = 1.5, fx = rec.item.fx, bag = rec })
			for i = 1, #list do
				S.status(list[i].u, "freeze", 0.4, 1, me)
			end
		end } })
		return true
	end

	return {
		onUnit = function(u, rec)
			sled(u, rec)
			u.special = {
				every = 6,
				range = 9,
				pause = 1.6,
				fn = function(me)
					return shake(me, rec)
				end,
			}
		end,
	}
end
