-- MACCHININA RADIOCOMANDATA (stella E, evocazione): invece di correre dritta a scoppiare, la macchinina
-- spunta un'antenna con una lucina che lampeggia sempre piu' veloce e sfreccia a zig-zag verso il nemico
-- ("NYEEEEOWN!"). Arrivata, un cerchio a terra si accende attorno a lui e la macchinina gli gira intorno
-- due volte srotolando un filo che gli lega le caviglie ("LEGATO!"). Poi la lucina diventa fissa e
-- "PATAPUM!": un piccolo botto, e della macchinina restano solo le ruote che rotolano via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(255, 50, 40)
	local WIRE = Color3.fromRGB(30, 30, 30)

	local function stunt(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, (item.colors or {})[2] or Color3.fromRGB(255, 220, 40))
		S.hold(me, 4)
		local light = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = RED, neon = true, life = 4 })
		local rod = S.part({ size = Vector3.new(0.08, 1.6, 0.08), color = WIRE, life = 4 })
		local blink = 0
		S.anim(3.6, function(a, dt)
			if not model.Parent then
				return
			end
			local cf = S.cf(model)
			rod.CFrame = cf * CFrame.new(0.3, S.height(model) * 0.5 + 0.8, 0.4)
			light.CFrame = cf * CFrame.new(0.3, S.height(model) * 0.5 + 1.7, 0.4)
			blink = blink + dt * (3 + a * 22)
			light.Transparency = (math.floor(blink) % 2 == 0) and 0 or 0.85
		end, function()
			S.remove(light)
			S.remove(rod)
		end)
		S.say(model, "NYEEEEOWN!", c, 0.9)
		-- 1) zig-zag fino al nemico (1,1 s)
		local from = me.pos
		local tp0 = S.ground(G.pos(t))
		local d = G.flatDir(from, tp0)
		local side = Vector3.new(-d.Z, 0, d.X)
		local dist = math.max(4, (tp0 - from).Magnitude - 3.5)
		local prev = from
		S.anim(1.1, function(a)
			if me.alive then
				local p = S.ground(from + d * dist * a + side * math.sin(a * math.pi * 5) * 3 * (1 - a))
				local f = G.flatDir(prev, p)
				if f.Magnitude > 0.01 then
					me.facing = f
				end
				me.pos = p
				prev = p
			end
		end)
		-- 2) giri attorno al nemico col filo (cerchio fermo dove sta adesso)
		G.after(1.1, function()
			if not (me.alive and S.alive(rec) and model.Parent) then
				return
			end
			local tp = t.alive and S.ground(G.pos(t)) or tp0
			S.warn(tp, 3.5, 1.1, c)
			local r = 3.5
			local a0 = math.atan2(me.pos.X - tp.X, me.pos.Z - tp.Z)
			local nWire = 0
			S.anim(1.1, function(a, dt)
				if me.alive then
					local ang = a0 + a * math.pi * 4
					local p = tp + Vector3.new(math.sin(ang), 0, math.cos(ang)) * r
					me.facing = Vector3.new(math.cos(ang), 0, -math.sin(ang))
					me.pos = S.ground(p)
					if a * 10 > nWire and nWire < 10 then
						nWire = nWire + 1
						S.part({ size = Vector3.new(0.12, 0.12, 2.3), color = WIRE, cf = CFrame.lookAt(p + UP * 0.5, p + UP * 0.5 + me.facing), life = 2.4 - a })
					end
				end
			end, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local _, list = S.hit(me, tp, 3.5, 6 * k, { knock = 0, fx = item.fx, bag = rec })
				for j = 1, #(list or {}) do
					S.status(list[j].u, "glue", 1.4, 1, me)
					S.show("label", G.pos(list[j].u) + UP * 3, { tx = "LEGATO!", c = c })
				end
				-- 3) lucina fissa e piccolo botto
				light.Transparency = 0
				S.warn(me.pos, 4, 0.6, RED)
				G.after(0.6, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					local p = me.pos
					S.show("label", p + UP * 3, { tx = "PATAPUM!", c = RED, size = 1.3 })
					S.boom(me, p, 4.5, 8 * k, { knock = 50, up = 20, fx = item.fx, bag = rec, c = c })
					for w = 1, 2 do
						local wheel = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 1, 1), color = WIRE, cf = CFrame.new(p + UP), life = 1.2 })
						S.fly(wheel, p + UP, S.ground(p + side * ((w == 1) and 5 or -5) + d * 3) + UP * 0.5, 0.8, 3, nil, 2)
					end
					G.kill(me, nil)
				end, "firma macchinina")
			end)
		end, "firma macchinina")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 99,
				range = 40,
				pause = 4,
				fn = function(me, t)
					return stunt(me, t, rec)
				end,
			}
		end,
	}
end
