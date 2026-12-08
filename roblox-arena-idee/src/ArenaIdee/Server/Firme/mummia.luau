-- MUMMIA (stella B): la mummia alza il braccio e le sue bende si srotolano come una frusta verso il
-- nemico (si vedono arrivare). Chi viene legato e' trascinato davanti a lei, le bende gli girano attorno
-- a spirale e lo chiudono in un bozzolo; intanto dal terreno salgono le due meta' di un sarcofago dorato
-- che si chiudono su di lui con un "TONF!". Poi il sarcofago si apre, cade e si sbriciola in sabbia.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CLOTH = Color3.fromRGB(225, 210, 170)
	local GOLD = Color3.fromRGB(230, 180, 50)
	local SAND = Color3.fromRGB(220, 190, 120)

	local function attack(me, t, rec)
		local model = me.model
		if me.busy or not (model and model.Parent and t and t.alive) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local h = math.clamp(me.height or 5, 3, 12)
		local cloth = item.colors[1] or CLOTH
		me.busy = true
		me.dash = nil
		S.hold(me, 4.2)
		local parts = {}
		local function keep(p)
			parts[#parts + 1] = p
			return p
		end
		local function done()
			me.busy = nil
			S.release(me)
			for i = 1, #parts do
				S.remove(parts[i])
			end
			if model.Parent then
				S.pose(model, "ArmR", CFrame.new(), 0.3)
				S.pose(model, "ArmL", CFrame.new(), 0.3)
			end
		end
		local f = G.flatDir(me.pos, G.pos(t))
		me.facing = f
		local side = Vector3.new(-f.Z, 0, f.X)
		local hand = function()
			return me.pos + UP * (h * 0.7) + side * (h * 0.2) + me.facing * (h * 0.2)
		end
		-- 1) frusta di bende: si srotola verso il nemico (avviso)
		local at = S.ground(G.pos(t))
		S.warn(at, 3.5, 0.65, SAND)
		S.pose(model, "ArmR", CFrame.Angles(math.rad(120), 0, 0), 0.25)
		S.say(model, "SSSHHH...", SAND, 0.8)
		local band = keep(S.part({ size = Vector3.new(0.6, 0.12, 1), color = cloth, mat = "Fabric", life = 4.5 }))
		local st = { tip = hand(), held = nil, len = 0 }
		S.loop(function(dt, tm)
			if not (band.Parent and me.alive and S.alive(rec)) then
				return false
			end
			local a = hand()
			local b = st.tip
			if st.held and st.held.alive then
				b = G.pos(st.held) + UP * 1
			end
			local len = math.max(0.3, (b - a).Magnitude)
			local wav = math.sin(tm * 25) * 0.25
			band.Size = Vector3.new(0.6 + wav * 0.2, 0.12, len)
			band.CFrame = CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, 0, wav)
			return true
		end, 4.5)
		S.anim(0.6, function(a)
			st.tip = hand():Lerp(at + UP * 1, S.ease.out(a)) + UP * math.sin(a * math.pi) * 2
		end)
		S.seq({
			-- 2) legato!
			{ 0.65, function()
				if not (me.alive and S.alive(rec)) then
					done()
					return
				end
				S.pose(model, "ArmR", CFrame.Angles(math.rad(60), 0, 0), 0.15)
				if t.alive and (S.ground(G.pos(t)) - at).Magnitude <= 4 then
					st.held = t
					S.hitOne(me, t, 5 * k, { knock = 0, fx = item.fx, bag = rec })
					S.status(t, "glue", 1.6, 1, me)
					S.say(G.pos(t) + UP * 3, "LEGATO!", cloth, 0.8)
					S.fx("grab", { model = model, target = t.model })
				else
					S.say(model, "Hmmm...", SAND, 0.6)
					S.anim(0.3, function(a)
						st.tip = st.tip:Lerp(hand(), a)
					end)
				end
			end },
			-- 3) trascinato davanti alla mummia
			{ 0.7, function()
				local o = st.held
				if not o then
					return
				end
				S.anim(0.7, function(a, dt)
					if o.alive and me.alive then
						local goal = me.pos + me.facing * (h * 0.5 + 3)
						local d = goal - G.pos(o)
						G.pull(o, Vector3.new(d.X, 0, d.Z) * math.min(1, dt * 7))
					end
				end)
			end },
			-- 4) bozzolo: le bende girano attorno, il sarcofago sale (avviso)
			{ 1.45, function()
				local o = st.held
				if not (o and o.alive and me.alive and S.alive(rec)) then
					if not o then
						done()
					end
					return
				end
				S.remove(band)
				S.say(model, "DORMI...", SAND, 0.8)
				local rings = {}
				for i = 1, 3 do
					rings[i] = keep(S.part({ shape = "Cylinder", size = Vector3.new(0.5, 3.2, 3.2), color = cloth, mat = "Fabric", life = 2.6 }))
				end
				S.anim(1.5, function(a)
					if not o.alive then
						return
					end
					local g = S.ground(G.pos(o))
					for i = 1, #rings do
						local y = 0.6 + ((a * 3 + i / 3) % 1) * 4.4
						if rings[i].Parent then
							rings[i].CFrame = CFrame.new(g + UP * y) * CFrame.Angles(0, a * 20 + i, math.pi / 2 + math.sin(a * 12 + i) * 0.25)
						end
					end
				end)
				-- due meta' di sarcofago salgono ai lati
				local g = S.ground(G.pos(o))
				local L = keep(S.part({ size = Vector3.new(1.2, 7, 3.6), color = GOLD, mat = "Metal", life = 3 }))
				local R = keep(S.part({ size = Vector3.new(1.2, 7, 3.6), color = GOLD, mat = "Metal", life = 3 }))
				local face = keep(S.part({ size = Vector3.new(0.2, 1.4, 1.2), color = Color3.fromRGB(40, 90, 170), neon = true, life = 3 }))
				S.warn(g, 3.2, 0.7, GOLD)
				local sd = side
				S.anim(0.6, function(a)
					local up = S.ease.back(a)
					local gg = o.alive and S.ground(G.pos(o)) or g
					L.CFrame = CFrame.lookAt(gg + sd * 3.4 + UP * (3.5 * up - 3.5 + 3.5), gg + sd * 3.4 + UP * 3.5 + me.facing)
					R.CFrame = CFrame.lookAt(gg - sd * 3.4 + UP * (3.5 * up), gg - sd * 3.4 + UP * 3.5 + me.facing)
					face.CFrame = L.CFrame * CFrame.new(-0.7, 2, 0)
				end)
				S.seq({
					{ 0.7, function()
						if not (me.alive and S.alive(rec)) then
							done()
							return
						end
						local gg = o.alive and S.ground(G.pos(o)) or g
						S.anim(0.12, function(a)
							if L.Parent then
								L.CFrame = CFrame.lookAt(gg + sd * (3.4 - 2.7 * a) + UP * 3.5, gg + sd * (3.4 - 2.7 * a) + UP * 3.5 + me.facing)
								R.CFrame = CFrame.lookAt(gg - sd * (3.4 - 2.7 * a) + UP * 3.5, gg - sd * (3.4 - 2.7 * a) + UP * 3.5 + me.facing)
								face.CFrame = L.CFrame * CFrame.new(-0.7, 2, 0)
							end
						end, function()
							S.show("label", gg + UP * 8, { tx = "TONF!", c = GOLD })
							S.fx("thud", { pos = gg, r = 4 })
							S.shake(gg, 1.2)
							local skip = {}
							if o.alive and (S.ground(G.pos(o)) - gg).Magnitude <= 6 then
								skip[o] = true
								S.hitOne(me, o, 11 * k, { knock = 0, stun = 1, bag = rec })
							end
							S.hit(me, gg, 3.2, 11 * k, { knock = 0, stun = 1, skip = skip, bag = rec })
						end)
					end },
					-- 5) il sarcofago si apre, cade e si sbriciola
					{ 1.6, function()
						for _, p in ipairs({ L, R, face }) do
							if p.Parent then
								local cf = p.CFrame
								S.anim(0.4, function(a)
									if p.Parent then
										p.CFrame = cf * CFrame.new(0, -a * 2, 0) * CFrame.Angles(0, 0, (p == R and 1 or -1) * a * 1.2)
									end
								end, function()
									S.fx("poof", { pos = p.Position, r = 3, c = SAND })
									S.remove(p)
								end)
							end
						end
						S.show("props", g + UP * 2, { c = SAND, n = 10, mode = "cube" })
					end },
					{ 2.2, done },
				})
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 22,
				pause = 4,
				next = G.now() + 1,
				fn = function(me, t)
					return attack(me, t, rec)
				end,
			}
		end,
	}
end
