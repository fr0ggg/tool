-- SLIME (stella B): gli slime saltellano. A turno uno si raccoglie ("BLOP!"), fa un balzo enorme sul
-- cerchio segnato e ci ricade sopra inglobando chi c'e': il nemico resta dentro una bolla di gelatina
-- verde (si vede dentro, rallentato e appiccicato) che lo segue. Poi la bolla scoppia, lo slime si
-- rimpicciolisce e si divide in tre slimini che schizzano in tre direzioni (cerchio dove cadono) e
-- appiccicano chi trovano; alla fine gli slimini tornano saltellando e lo slime ritorna grande.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOO = Color3.fromRGB(120, 230, 90)

	local function getScale(model)
		local ok, s = pcall(function()
			return model:GetScale()
		end)
		if ok and type(s) == "number" and s > 0 then
			return s
		end
		return nil
	end

	local function attack(me, t, rec)
		local model = me.model
		if me.busy or not (model and model.Parent and t and t.alive) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local h = math.clamp(me.height or 2.5, 1.5, 8)
		local c = item.colors[1] or GOO
		me.busy = true
		me.dash = nil
		S.hold(me, 4.2)
		local base = getScale(model)
		local function done()
			me.busy = nil
			S.release(me)
		end
		-- 1) si raccoglie e balza (cerchio dove ricade)
		local from = me.pos
		local at = S.ground(G.pos(t))
		S.warn(at, 3.2, 0.75, c)
		S.say(model, "BLOP!", c, 0.6)
		S.show("tint", model, { c = Color3.new(1, 1, 1), dur = 0.3 })
		S.anim(0.75, function(a)
			if me.alive then
				me.pos = S.ground(from:Lerp(at, a))
				me.hover = 9 * 4 * a * (1 - a)
			end
		end, function()
			if not (me.alive and S.alive(rec)) then
				done()
				return
			end
			me.hover = 0
			-- 2) ricade e ingloba
			S.fx("pop", { pos = at, r = 3.5, c = c })
			S.say(model, "GLORP!", c, 0.7)
			local _, list = S.hit(me, at, 3.2, 7 * k, { knock = 0, slow = 2, fx = item.fx, bag = rec })
			local prey = list[1] and list[1].u or nil
			local bubble = nil
			if prey then
				S.status(prey, "sticky", 2, 1, me)
				bubble = S.part({ shape = "Ball", size = Vector3.new(5.5, 5.5, 5.5), color = c, mat = "Glass", transp = 0.55, life = 1.9 })
				S.show("sparkle", prey, { c = c, n = 6, dur = 1.4 })
			end
			S.anim(1.4, function(a)
				if prey and prey.alive and bubble and bubble.Parent then
					local p = G.pos(prey)
					local wob = 1 + math.sin(a * 20) * 0.06
					bubble.Size = Vector3.new(5.5 * wob, 5.5 / wob, 5.5 * wob)
					bubble.CFrame = CFrame.new(p + UP * 0.8)
					if me.alive then
						me.pos = S.ground(p)
						me.hover = 2.5
					end
				end
			end, function()
				if not (me.alive and S.alive(rec)) then
					if bubble then
						S.remove(bubble)
					end
					done()
					return
				end
				me.hover = 0
				local center = S.ground(me.pos)
				-- 3) la bolla scoppia e lo slime si divide in tre
				if bubble then
					S.fx("pop", { pos = bubble.Position, r = 4, c = c })
					S.remove(bubble)
				end
				if prey and prey.alive then
					S.hitOne(me, prey, 4 * k, { knock = 35, bag = rec })
				end
				if base then
					S.grow(model, base, base * 0.5, 0.25)
				end
				S.say(model, "SPLIT!", c, 0.7)
				local minis = {}
				local f = me.facing or Vector3.new(0, 0, -1)
				for i = 1, 3 do
					local ang = i * math.pi * 2 / 3
					local d = Vector3.new(f.X * math.cos(ang) - f.Z * math.sin(ang), 0, f.X * math.sin(ang) + f.Z * math.cos(ang))
					local land = S.ground(center + d * 8)
					S.warn(land, 2.6, 0.6, c)
					local m = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.3, 1.6), color = c, mat = "Glass", transp = 0.15, life = 3 })
					local eye = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = Color3.new(0, 0, 0), life = 3 })
					minis[i] = { m = m, eye = eye, land = land }
					S.fly(m, center + UP * 1, land + UP * 0.6, 0.6, 5, function()
						if not S.alive(rec) then
							return
						end
						S.fx("poof", { pos = land, r = 2, c = c })
						local _, l2 = S.hit(me, land, 2.6, 3 * k, { knock = 10, bag = rec })
						for j = 1, #l2 do
							S.status(l2[j].u, "sticky", 1.5, 1, me)
							S.say(G.pos(l2[j].u) + UP * 3, "SPLAT!", c, 0.6)
						end
					end, 2)
					S.anim(0.6, function()
						if eye.Parent and m.Parent then
							eye.CFrame = m.CFrame * CFrame.new(0, 0.3, -0.7)
						end
					end)
				end
				-- 4) gli slimini tornano saltellando e lo slime ritorna grande
				S.seq({ { 1.1, function()
					for i = 1, #minis do
						local mi = minis[i]
						if mi.m.Parent and me.alive then
							S.remove(mi.eye)
							S.fly(mi.m, mi.m.Position, S.ground(me.pos) + UP * 1, 0.45, 3, function()
								S.remove(mi.m)
							end)
						else
							S.remove(mi.m)
							S.remove(mi.eye)
						end
					end
				end }, { 1.6, function()
					if me.alive and model.Parent then
						if base then
							S.grow(model, base * 0.5, base, 0.35)
						end
						S.say(model, "BLOB BLOB!", c, 0.6)
					end
					done()
				end } })
			end)
		end)
		return true
	end

	return {
		onUnit = function(u, rec)
			local n = #rec.units
			u.special = {
				every = 6.5,
				range = 20,
				pause = 4,
				next = G.now() + 1 + (n - 1) * 1.8,
				fn = function(me, t)
					return attack(me, t, rec)
				end,
			}
		end,
	}
end
