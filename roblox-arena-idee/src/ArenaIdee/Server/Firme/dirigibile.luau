-- DIRIGIBILE (stella F, cavalcatura): il dirigibile avanza piano come sempre. Ogni tanto si mette sopra
-- un nemico e dalla cabina srotola una scaletta di corda ("SCALETTA GIU'!") col cerchio d'avviso sotto.
-- Poi la scaletta dondola come un pendolo: passa rasoterra avanti e indietro e chi viene preso vola via
-- ("SWOOSH!"). Alla fine la scaletta si riarrotola e dalla cabina si sente "SCALETTA RITIRATA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ROPE = Color3.fromRGB(170, 130, 80)
	local SWING = math.rad(65)

	local function ladder(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[3] or Color3.fromRGB(220, 50, 50))
		local at = S.ground(G.pos(t))
		local start = me.pos
		local dir = G.flatDir(start, at)
		S.hold(me, 3.3)
		S.say(model, "SCALETTA GIU'!", c, 1)
		S.warn(at, 3.5, 1.3, c)
		-- scivola sopra il nemico (0,5 s)
		S.anim(0.5, function(a)
			if me.alive then
				me.pos = S.ground(start:Lerp(at, S.ease.inOut(a)))
				me.facing = dir
			end
		end)
		-- la scaletta: due corde e quattro pioli, appesa sotto la cabina
		local rails, rungs = {}, {}
		for s = 1, 2 do
			rails[s] = S.part({ size = Vector3.new(0.15, 1, 0.15), color = ROPE, mat = "Fabric", life = 3.4 })
		end
		for j = 1, 4 do
			rungs[j] = S.part({ size = Vector3.new(1.4, 0.15, 0.2), color = item.colors[1] or ROPE, mat = "Wood", transp = 1, life = 3.4 })
		end
		local state = { len = 0.1, ang = 0 }
		local function hook()
			if not model.Parent then
				return nil
			end
			return S.cf(model).Position
		end
		local function fullLen(h)
			return math.clamp(h.Y - S.ground(h).Y - 0.3, 3, 16)
		end
		local function bottom(h)
			return h + dir * (math.sin(state.ang) * state.len) - UP * (math.cos(state.ang) * state.len)
		end
		S.loop(function(dt, tt)
			local h = hook()
			if not h or tt > 3.3 then
				for s = 1, 2 do
					S.remove(rails[s])
				end
				for j = 1, 4 do
					S.remove(rungs[j])
				end
				return false
			end
			local cf = CFrame.lookAt(h, h + dir) * CFrame.Angles(state.ang, 0, 0)
			for s = 1, 2 do
				rails[s].Size = Vector3.new(0.15, state.len, 0.15)
				rails[s].CFrame = cf * CFrame.new((s == 1) and -0.65 or 0.65, -state.len / 2, 0)
			end
			for j = 1, 4 do
				local d = fullLen(h) * j / 4.5
				rungs[j].Transparency = (d <= state.len) and 0 or 1
				rungs[j].CFrame = cf * CFrame.new(0, -math.min(d, state.len), 0)
			end
			return true
		end, 3.5)
		S.seq({
			-- si srotola (0,5 s), poi si tira indietro per prendere lo slancio
			{ 0.5, function()
				local h = hook()
				if not h then
					return
				end
				local L = fullLen(h)
				S.anim(0.4, function(a)
					state.len = 0.1 + (L - 0.1) * a
				end)
			end },
			{ 0.9, function()
				S.anim(0.4, function(a)
					state.ang = -SWING * S.ease.out(a)
				end)
			end },
			-- due passaggi rasoterra: avanti e indietro
			{ 1.3, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.say(model, "SWOOSH!", Color3.new(1, 1, 1), 0.8)
				local seen1, seen2 = {}, {}
				local h0 = hook()
				local last = h0 and bottom(h0)
				S.anim(1.3, function(a)
					state.ang = -SWING * math.cos(a * math.pi * 2)
					local h = hook()
					if not (h and last and me.alive) then
						return
					end
					local b = bottom(h)
					local hits = S.sweep(me, last, b, 2.2, 8 * k, { knock = 45, up = 12, fx = item.fx, bag = rec }, (a < 0.5) and seen1 or seen2)
					for i = 1, #hits do
						S.show("label", G.pos(hits[i]) + UP * 4, { tx = "SWOOSH!", c = c, size = 0.9 })
					end
					last = b
				end, function()
					S.anim(0.4, function(a)
						state.ang = -SWING * (1 - a)
						state.len = math.max(0.1, state.len * (1 - a))
					end)
					if model.Parent then
						S.say(model, "SCALETTA RITIRATA!", c, 1)
					end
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
				pause = 3.3,
				fn = function(me, t)
					return ladder(me, t, rec)
				end,
			}
		end,
	}
end
