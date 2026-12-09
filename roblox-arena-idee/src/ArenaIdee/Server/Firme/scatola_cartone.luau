-- SCATOLA DI CARTONE (stella E, scudo): al posto della bolla ti chiudi in uno scatolone col nastro
-- adesivo che cammina a scatti, ondeggiando. Per qualche secondo i colpi lo
-- ammaccano ("TONK!", le pareti si storcono) invece di farti male. Quando si sfonda (o il tempo finisce)
-- sopra compare un "!" rosso, davanti si accende l'avviso e ne salti fuori "SORPRESA!": le pareti volano via e
-- chi e' davanti viene buttato all'aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CARD = Color3.fromRGB(190, 145, 90)
	local TAPE = Color3.fromRGB(220, 200, 150)

	local function hide(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = (item.colors or {})[1] or CARD
		local sh = u.shield
		if not sh then
			sh = { hp = 120, t = 0, mode = "bubble" }
			u.shield = sh
		end
		if sh.part then
			sh.part:Destroy()
			sh.part = nil
		end
		sh.t = G.now() + 1.9
		local walls, tilt = {}, {}
		local sz = { Vector3.new(4, 4.6, 0.2), Vector3.new(4, 4.6, 0.2), Vector3.new(0.2, 4.6, 4), Vector3.new(0.2, 4.6, 4), Vector3.new(4.2, 0.2, 4.2) }
		local off = { Vector3.new(0, 0, -2), Vector3.new(0, 0, 2), Vector3.new(-2, 0, 0), Vector3.new(2, 0, 0), Vector3.new(0, 2.3, 0) }
		for i = 1, 5 do
			walls[i] = S.part({ size = sz[i], color = c, mat = "Cardboard", life = 4 })
			tilt[i] = 0
		end
		local tape = S.part({ size = Vector3.new(4.25, 0.25, 0.8), color = TAPE, life = 4 })
		local done, lastHp, bursting = false, sh.hp, false
		local burst
		S.say(u.model, "...", TAPE, 0.6)
		S.loop(function(dt, t)
			if done then
				return false
			end
			if not (u.alive and u.root) then
				done = true
				for i = 1, 5 do
					S.remove(walls[i])
				end
				S.remove(tape)
				return false
			end
			-- cammina a scatti: saltella ogni 0,3 s
			local hop = math.abs(math.sin(t * math.pi / 0.3)) * 0.35
			local base = CFrame.new(u.root.Position + UP * (hop - 0.6)) * CFrame.Angles(0, math.floor(t * 3) % 2 == 0 and 0.06 or -0.06, 0)
			for i = 1, 5 do
				walls[i].CFrame = base * CFrame.new(off[i]) * CFrame.Angles(tilt[i] * 0.5, 0, tilt[i])
			end
			tape.CFrame = base * CFrame.new(0, 2.42, 0)
			if sh.hp < lastHp then
				lastHp = sh.hp
				local w = math.random(1, 4)
				tilt[w] = math.clamp(tilt[w] + 0.15, 0, 0.5)
				S.show("label", u.root.Position + UP * 4, { tx = "TONK!", c = c, size = 0.7 })
			end
			if (sh.hp <= 0 or G.now() > sh.t - 0.6) and not bursting then
				bursting = true
				burst()
			end
			return true
		end, 4)
		burst = function()
			local dir = S.dir(u, ps.aim)
			local from = G.pos(u)
			S.warn(S.ground(from + dir * 4), 4, 0.6, c)
			S.warn(S.ground(from + dir * 11), 3, 0.6, c)
			S.fx("line", { from = S.ground(from) + UP * 0.2, to = S.ground(from + dir * 16) + UP * 0.2, c = c, w = 2.5 })
			S.show("label", from + UP * 5, { tx = "!", c = Color3.fromRGB(255, 60, 40), size = 1.3 })
			G.after(0.6, function()
				done = true
				if u.shield == sh then
					u.shield = nil
				end
				if not (u.alive and u.root) then
					return
				end
				local p = u.root.Position
				for i = 2, 5 do
					local w = walls[i]
					if w.Parent then
						local out = Vector3.new(w.Position.X - p.X, 0, w.Position.Z - p.Z)
						out = out.Magnitude > 0.1 and out.Unit or -dir
						S.fly(w, w.Position, S.ground(p + out * 7), 0.6, 4, nil, 2)
						S.fade(w, 0.8)
					end
				end
				-- la parete davanti parte come uno slittino lungo la corsia
				local sled = walls[1]
				if sled.Parent then
					local A, B = S.ground(from) + UP, S.ground(from + dir * 16) + UP
					S.anim(0.35, function(a)
						if sled.Parent then
							sled.CFrame = S.face(A:Lerp(B, a), dir) * CFrame.Angles(math.rad(-80), 0, 0)
						end
					end, function()
						S.fade(sled, 0.5)
					end)
				end
				S.remove(tape)
				S.say(u.model, "SORPRESA!", TAPE, 0.9)
				local skip = {}
				local _, near = S.hit(u, from + dir * 3, 3.5, 6 * k, { knock = 40, up = 20, fx = item.fx, bag = bag })
				for i = 1, #near do
					skip[near[i].u] = true
				end
				S.sweep(u, from, from + dir * 16, 2.5, 6 * k, { knock = 50, up = 15, fx = item.fx, bag = bag }, skip)
				S.show("props", p + UP * 2, { mode = "cube", c = c, c2 = TAPE, n = 8, r = 5, size = 0.5 })
				S.fx("poof", { pos = p + UP, r = 4, c = c })
			end, "scatola")
		end
	end

	return {
		onUse = function(ps, item)
			hide(ps, item)
		end,
	}
end
