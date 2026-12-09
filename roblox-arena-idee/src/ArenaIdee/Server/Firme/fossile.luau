-- FOSSILE (stella E, creatura): lo scheletro esce dal terreno osso per osso ("CLACK! CLACK!") e poi
-- carica come sempre. Ogni volta che prende un colpo perde un osso, che cade a terra e resta li' come
-- ostacolo. Ogni tanto si strappa una costola e la tira al nemico (cerchio d'avviso). Alla terza costola,
-- o quando e' quasi a pezzi, traballa ("SCRICCHIOLO...") e CROLLA in un mucchio d'ossa su chi ha vicino.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BONE = Color3.fromRGB(235, 225, 200)
	local DUST = Color3.fromRGB(170, 150, 120)

	local function bone(pos, c, life, solid)
		return S.part({ size = Vector3.new(0.5, 0.5, 2.2), cf = CFrame.new(pos) * CFrame.Angles(0, math.random() * 6, 0), color = c, mat = "Slate", life = life, solid = solid })
	end

	local function collapse(me, rec)
		if me.fossilDown then
			return
		end
		me.fossilDown = true
		local item = rec.item
		local k = S.mul(item)
		local cb = item.colors[1] or BONE
		local ce = G.fxColor(item.fx, DUST)
		local P = S.ground(me.pos)
		local R = 6 * math.clamp(item.size or 1, 0.8, 1.5)
		S.hold(me, 2)
		S.say(me.model, "SCRICCHIOLO...", cb, 0.8)
		S.warn(P, R, 0.8, ce)
		local model = me.model
		local base = model and model.Parent and S.cf(model)
		S.anim(0.8, function(a)
			if base and model.Parent then
				S.place(model, base * CFrame.Angles(math.sin(a * 30) * 0.08, 0, math.sin(a * 23) * 0.08))
			end
		end, function()
			if not (S.alive(rec) and me.alive) then
				return
			end
			S.show("label", P + UP * 5, { tx = "CROLLO!", c = cb })
			S.fx("quake", { pos = P, r = R })
			S.show("smoke", P, { c = ce, n = 10, r = R })
			for i = 1, 8 do
				local b = bone(P + UP * 5, cb, 3, false)
				local ang = i * math.pi / 4
				S.fly(b, P + UP * 5, S.ground(P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * (1 + math.random() * (R - 1))) + UP * 0.3, 0.4, 2, nil, 1)
			end
			G.report("DBG collapse", tostring(G.getHp(me)) .. " " .. tostring(G.now()))
			S.hit(me, P, R, 12 * k, { knock = 25, stun = 0.8, fx = item.fx, bag = rec })
			if G.dismissNpc then
				G.dismissNpc(me)
			end
		end)
	end

	local function rib(me, t, rec)
		local item = rec.item
		if not (S.alive(rec) and me.alive and t and t.alive) or me.fossilDown then
			return false
		end
		local k = S.mul(item)
		local cb = item.colors[1] or BONE
		local ce = G.fxColor(item.fx, cb)
		G.report("DBG ribstart", tostring(G.now()))
		me.fossilRibs = (me.fossilRibs or 0) + 1
		S.hold(me, 1.1)
		local P = S.ground(G.pos(t))
		S.say(me.model, "CRAC! UNA COSTOLA!", cb, 0.7)
		S.warn(P, 3, 0.7, ce)
		local b = bone(me.pos + UP * 4, cb, 4, false)
		S.fly(b, me.pos + UP * 4, P + UP * 0.4, 0.7, 6, function()
			if not (S.alive(rec) and me.alive) then
				return
			end
			S.fx("thud", { pos = P, r = 3 })
			S.show("label", P + UP * 3, { tx = "TONK!", c = cb })
			local nn = S.hit(me, P, 3, 6 * k, { knock = 20, fx = item.fx, bag = rec })
			G.report("DBG rib", tostring(nn) .. " " .. tostring(t.alive) .. " " .. tostring((G.pos(t) - P).Magnitude) .. " " .. tostring(G.now()))
			if b.Parent then
				b.CanCollide = true
				b.CanQuery = true
			end
		end, 2)
		if me.fossilRibs >= 3 then
			G.after(1.2, function()
				if S.alive(rec) and me.alive then
					collapse(me, rec)
				end
			end, "firma")
		end
		return true
	end

	return {
		onSpawn = function(rec)
			local item = rec.item
			local cb = item.colors[1] or BONE
			for i = 1, #rec.units do
				local me = rec.units[i]
				if me.model and me.model.Parent then
					S.hold(me, 1.3)
					local P = S.ground(me.pos)
					S.fx("uproot", { pos = P, r = 4 })
					local okS, sc0 = pcall(function()
						return me.model:GetScale()
					end)
					local sc = (okS and type(sc0) == "number") and sc0 or 1
					S.grow(me.model, sc * 0.3, sc, 1.2)
					for j = 1, 4 do
						G.after(j * 0.25, function()
							if me.alive and S.alive(rec) then
								local b = bone(P + UP * 0.5, cb, 0.6, false)
								S.fly(b, P, P + UP * (1 + j), 0.3, 0, function()
									S.remove(b)
								end, 1)
								S.say(P + UP * (2 + j), "CLACK!", cb, 0.3)
							end
						end, "firma")
					end
				end
			end
		end,
		onUnit = function(me, rec)
			local item = rec.item
			local cb = item.colors[1] or BONE
			local hp0 = G.getHp(me)
			G.report("DBG onUnit", tostring(G.now()) .. " " .. tostring(hp0))
			-- ogni colpo preso: un osso a terra come ostacolo
			S.loop(function(dt, t)
				if not (S.alive(rec) and me.alive) or me.fossilDown then
					return false
				end
				local hp, mx = G.getHp(me)
				if hp < hp0 - 1 then
					local lost = (me.fossilLost or 0) + 1
					me.fossilLost = lost
					if lost <= 8 then
						local side = Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * 4
						local b = bone(me.pos + UP * 3, cb, 6, false)
						S.fly(b, me.pos + UP * 3, S.ground(me.pos + side) + UP * 0.3, 0.35, 2, function()
							if b.Parent then
								b.CanCollide = true
								b.CanQuery = true
							end
						end, 1)
						S.say(me.model, "CLACK!", cb, 0.4)
					end
					if hp < (mx or 1) * 0.35 then
						collapse(me, rec)
						return false
					end
				end
				hp0 = hp
				return true
			end, 18)
			me.special = { every = 3.5, range = 30, pause = 1, next = G.now() + 1.4, fn = function(u, t)
				return rib(u, t, rec)
			end }
		end,
	}
end
