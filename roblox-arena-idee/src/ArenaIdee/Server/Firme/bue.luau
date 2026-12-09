-- BUE (stella H, mount): il bue carica lento e inarrestabile come sempre, ma ogni tanto si ferma e gira
-- la MACINA: davanti a lui spunta un palo di legno con una stanga e una grossa ruota di pietra. Il bue
-- ci si aggioga ("MUUU... GIRA!") e cammina in tondo sempre piu' veloce: la mola rotola sul cerchio e
-- passa due volte dove sta il nemico (cerchio rosso = avviso), schiacciandolo e spingendolo via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(125, 85, 50)
	local STONE = Color3.fromRGB(150, 145, 135)
	local DUST = Color3.fromRGB(210, 190, 150)

	local function mill(me, t, rec)
		local model = me.model
		if me.milling or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 80, 60))
		me.milling = true
		S.hold(me, 3.6)
		local O = S.ground(me.pos)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(O, P)
		local D = Vector3.new(P.X - O.X, 0, P.Z - O.Z).Magnitude
		local R = math.clamp((D - 3) / 2, 3, 9)
		local C = O + d * (R + 3)
		local Pr = C + d * R -- dove la mola passa davanti al nemico
		me.facing = d
		local post = S.part({ shape = "Cylinder", size = Vector3.new(4, 0.8, 0.8), color = WOOD, mat = "Wood", life = 3.8,
			cf = CFrame.new(C - UP * 2) * CFrame.Angles(0, 0, math.pi / 2) })
		local beam = S.part({ size = Vector3.new(0.5, 0.5, R + 3), color = item.colors[1] or WOOD, mat = "Wood", life = 3.8, transp = 1 })
		local stone = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 3.4, 3.4), color = STONE, mat = "Slate", life = 3.8, transp = 1 })
		S.anim(0.4, function(a)
			if post.Parent then
				post.CFrame = CFrame.new(C + UP * (4 * a - 2)) * CFrame.Angles(0, 0, math.pi / 2)
			end
		end)
		S.say(model, "MUUU... GIRA!", Color3.fromRGB(255, 240, 210), 0.9)
		S.warn(Pr, 2.8, 1.5, c)
		S.show("ring", C, { c = DUST, r = R, dur = 0.6 })
		local function placeAll(theta, roll)
			local v = CFrame.Angles(0, theta, 0):VectorToWorldSpace(-d)
			local tan = Vector3.new(-v.Z, 0, v.X)
			if beam.Parent then
				beam.CFrame = CFrame.lookAt(C + v * (R + 3) / 2 + UP * 2.6, C + v * (R + 3) + UP * 2.6)
				local sp = C + v * R + UP * 1.7
				stone.CFrame = CFrame.lookAt(sp, sp + tan) * CFrame.Angles(roll, 0, 0)
			end
			if me.alive then
				me.pos = S.ground(C + v * (R + 3))
				me.facing = tan
			end
			return C + v * R + UP * 2.5
		end
		local seen, last, lap = {}, nil, 0
		G.after(0.6, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			beam.Transparency = 0
			stone.Transparency = 0
			S.anim(2.6, function(a)
				if not (me.alive and S.alive(rec)) then
					return
				end
				local theta = 4 * math.pi * S.ease.inOut(a)
				local p = placeAll(theta, -theta * (R / 1.7))
				local nl = math.floor(theta / (2 * math.pi))
				if nl ~= lap then
					lap = nl
					seen = {}
				end
				if last then
					S.sweep(me, last, p, 1.9, 7 * k, { knock = 35, fx = item.fx, bag = rec }, seen)
				end
				last = p
				if math.floor(a * 10) ~= math.floor((a - 0.02) * 10) then
					S.show("smoke", p - UP * 2, { c = DUST, n = 1 })
				end
			end, function()
				S.fade(beam, 0.4)
				S.fade(post, 0.4)
				S.fly(stone, stone.Position, stone.Position + d * 3 - UP * 1.5, 0.4, 0)
				S.fade(stone, 0.5)
				me.milling = nil
			end)
		end, "bue macina")
		G.after(1.6, function()
			if me.alive and S.alive(rec) then
				S.warn(Pr, 2.8, 0.7, c)
				S.say(model, "MUUUUU!", Color3.fromRGB(255, 240, 210), 0.6)
				S.show("label", Pr + UP * 5, { tx = "CRUNCH!", c = STONE, size = 1 })
			end
		end, "bue secondo giro")
		G.after(3.5, function()
			me.milling = nil
		end, "bue fine")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 30,
				pause = 3.4,
				next = G.now() + 0.6,
				fn = function(me, t)
					return mill(me, t, rec)
				end,
			}
		end,
	}
end
