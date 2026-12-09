-- CINEMA (stella F, potere): si spengono le luci in sala come sempre. In piu' sopra di te si accende un
-- vecchio proiettore con le bobine che girano: il fascio di luce inquadra il nemico e sopra di lui parte
-- il conto della pellicola "3... 2... 1...". Al via, ai suoi piedi c'e' un CIAK gigante a strisce
-- bianche e nere che si chiude di scatto su di lui ("CIAK! BUONA LA PRIMA!") e piovono popcorn.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DARK = Color3.fromRGB(30, 30, 35)
	local WHITE = Color3.fromRGB(240, 240, 235)
	local BEAM = Color3.fromRGB(255, 245, 190)
	local CORN = Color3.fromRGB(255, 235, 150)

	local function show(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or Color3.fromRGB(120, 20, 30)
		local box = S.part({ size = Vector3.new(1.6, 1.2, 2), color = c1, life = 3.4 })
		local reels = {}
		for i = 1, 2 do
			reels[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.4, 1.4), color = DARK, life = 3.4 })
		end
		local beam = S.part({ size = Vector3.new(0.6, 0.6, 1), color = BEAM, neon = true, transp = 0.7, life = 3.4 })
		local target, lock
		-- il proiettore ti segue, le bobine girano, il fascio va sul nemico
		S.loop(function(dt, t)
			if t > 3.2 or not (u.alive and u.root and box.Parent) then
				return false
			end
			local cf = u.root.CFrame * CFrame.new(0, 4.5, 0.5)
			box.CFrame = cf
			for i = 1, 2 do
				reels[i].CFrame = cf * CFrame.new(0, 1.1, (i - 1.5) * 1.5) * CFrame.Angles(t * 8, 0, 0)
			end
			local goal = lock or (target and target.alive and G.pos(target))
			if goal then
				local a = cf.Position + cf.LookVector * 1
				local d = (goal - a).Magnitude
				beam.Size = Vector3.new(0.6 + d * 0.08, 0.6 + d * 0.08, d)
				beam.CFrame = CFrame.lookAt((a + goal) / 2, goal)
			end
			return true
		end, 3.3)
		S.say(box, "SILENZIO IN SALA!", BEAM, 0.9)

		S.seq({
			{ 0.2, function()
				if u.alive then
					target = S.enemy(u, 35)
				end
			end },
			{ 0.3, function()
				if not (u.alive and target and target.alive) then
					return
				end
				lock = S.ground(G.pos(target))
				S.warn(lock, 4.5, 1.1, BEAM)
				S.show("spot", lock, { c = BEAM, r = 4, dur = 1.4 })
				for i = 1, 3 do
					G.after((i - 1) * 0.35, function()
						S.say(lock + UP * 6, tostring(4 - i) .. "...", WHITE, 0.35)
					end, "cinema conto")
				end
				-- il ciak: asta di sotto a terra, asta di sopra aperta che si chiude
				local d = G.flatDir(G.pos(u), lock)
				local side = Vector3.new(-d.Z, 0, d.X)
				local base = CFrame.lookAt(lock - side * 4 + UP * 0.3, lock - side * 4 + UP * 0.3 + side)
				local low = S.part({ size = Vector3.new(1.6, 0.6, 8), color = WHITE, life = 2.4 })
				local top = S.part({ size = Vector3.new(1.6, 0.6, 8), color = WHITE, life = 2.4 })
				local stripes = {}
				for j = 1, 6 do
					stripes[j] = S.part({ size = Vector3.new(1.65, 0.65, 0.9), color = DARK, life = 2.4 })
				end
				local function put(ang)
					low.CFrame = base * CFrame.new(0, 0, -4)
					top.CFrame = base * CFrame.Angles(ang, 0, 0) * CFrame.new(0, 0.6, -4)
					for j = 1, 6 do
						local host = (j <= 3) and low or top
						stripes[j].CFrame = host.CFrame * CFrame.new(0, 0, -3 + ((j - 1) % 3) * 3)
					end
				end
				S.anim(0.4, function(a)
					put(1.1 * S.ease.back(a))
				end)
				G.after(1.1, function()
					if not u.alive then
						return
					end
					S.anim(0.1, function(a)
						put(1.1 * (1 - a))
					end, function()
						S.show("label", lock + UP * 5, { tx = "CIAK!", c = WHITE, size = 1.4 })
						S.shake(lock, 1.2)
						S.hit(u, lock, 4.5, 10 * k, { knock = 15, stun = 1, fx = item.fx, bag = bag })
						S.say(lock + UP * 3, "BUONA LA PRIMA!", BEAM, 1.2)
						S.show("props", lock + UP * 6, { c = CORN, n = 14, mode = "ball", size = 0.5 })
						G.after(0.6, function()
							S.fade(low, 0.5)
							S.fade(top, 0.5)
							for j = 1, 6 do
								S.fade(stripes[j], 0.5)
							end
						end, "cinema ciak")
					end)
				end, "cinema chiude")
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			show(ps, item)
		end,
	}
end
