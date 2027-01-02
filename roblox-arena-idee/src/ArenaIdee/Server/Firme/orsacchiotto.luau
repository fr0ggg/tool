-- ORSACCHIOTTO (stella C, creatura): il peluche resta il solito "incassatore". Ogni tanto si ferma,
-- si gonfia fino a diventare enorme ("COCCOLA?"), gli spuntano due braccione morbide che si spalancano
-- e un cerchio rosa segna il punto dell'abbraccio (avviso). Le braccia si chiudono: chi e' dentro
-- resta stretto tra i cuori ("STRIZZ!"), poi l'orso lo lancia lontano come un cuscino ("BOING!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 150, 190)

	local function scaleOf(model)
		local s0 = 1
		pcall(function()
			s0 = model:GetScale()
		end)
		if type(s0) ~= "number" or s0 <= 0 then
			s0 = 1
		end
		return s0
	end

	local function hug(me, t, rec)
		local model = me.model
		if me.busy or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, PINK)
		local fur = item.colors[1] or Color3.fromRGB(150, 100, 60)
		local h = math.clamp(me.height or 3, 1.5, 8)
		local s0 = scaleOf(model)
		me.busy = true
		S.hold(me, 2.8)
		local fwd = G.flatDir(me.pos, G.pos(t))
		local spot = S.ground(me.pos + fwd * (h * 1.1 + 2))
		local R = 3.5 + h * 0.3

		-- 1) si gonfia: diventa enorme
		S.say(model, "COCCOLA?", c, 1)
		S.grow(model, s0, s0 * 1.8, 0.5)
		S.fx("pop", { pos = me.pos + UP * h, r = h, c = fur })
		S.show("glyphs", model, { tx = "♥", c = c, mode = "rise", n = 6 })

		-- 2) le braccione si spalancano (la zona dell'abbraccio e' l'avviso)
		local arms = {}
		for i = 1, 2 do
			arms[i] = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 4) * (h / 3), color = fur, mat = "Fabric", life = 3 })
		end
		local open = 1
		S.warn(spot, R, 0.8, c)
		S.loop(function(dt, tt)
			if not (me.alive and model.Parent and arms[1].Parent) or tt > 2.6 then
				S.remove(arms[1])
				S.remove(arms[2])
				return false
			end
			local base = S.face(me.pos + UP * h * 1.3, fwd)
			for i = 1, 2 do
				local side = i == 1 and -1 or 1
				local ang = side * (0.25 - open * 1.1)
				arms[i].CFrame = base * CFrame.new(side * h * 0.8, 0, 0) * CFrame.Angles(0, ang, 0) * CFrame.new(0, 0, -h * 0.9)
			end
			return true
		end, 3)
		S.anim(0.3, function(a)
			open = 1 + a * 0.3
		end)

		S.seq({
			-- 3) si chiudono: abbraccio stretto
			{ 0.8, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.anim(0.2, function(a)
					open = 1.3 * (1 - a)
				end)
				local _, list = S.hit(me, spot, R, 4 * k, { knock = 0, fx = item.fx, bag = rec })
				local held = {}
				for i = 1, #list do
					held[#held + 1] = list[i].u
					S.status(list[i].u, "grab", 1.1, 1, me)
				end
				me.hugged = held
				S.say(model, #held > 0 and "STRIZZ!" or "...NESSUNO?", c, 0.9)
				S.show("glyphs", spot + UP * 2, { tx = "♥", c = c, mode = "burst", n = 10 })
				S.fx("aura", { c = c, model = model, r = h, time = 1 })
			end },
			-- 4) lancio lontano
			{ 1.9, function()
				local held = me.hugged or {}
				me.hugged = nil
				if me.alive and S.alive(rec) then
					for i = 1, #held do
						local o = held[i]
						if o.alive then
							S.hitOne(me, o, 9 * k, { knock = 0, fx = item.fx, bag = rec })
							G.knock(o, fwd * 70 + UP * 55)
							S.show("label", o, { tx = "BOING!", c = c })
						end
					end
					S.anim(0.25, function(a)
						open = 1.4 * a
					end)
					S.say(model, "COCCOLA CONSEGNATA!", Color3.new(1, 1, 1), 0.8)
				end
			end },
			-- 5) torna piccolo
			{ 2.4, function()
				if model.Parent then
					S.grow(model, s0 * 1.8, s0, 0.3)
					S.fx("poof", { pos = me.pos + UP, r = h, c = fur })
				end
				me.busy = nil
				S.release(me)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 6, range = 14, pause = 2.6, fn = function(me, target)
				return hug(me, target, rec)
			end }
		end,
	}
end
