-- ISTRICE (stella F, sparo): l'istrice si ferma, fa "BRRR!" e drizza una corona di aculei sulla schiena.
-- A terra si accende un grande cerchio: la corona comincia a girare come un irrigatore da giardino e spara
-- gli aculei tutto intorno, a spirale, che si piantano per terra. Resta tutto spelacchiato ("PELATO!")...
-- poi il cerchio si riaccende e gli aculei piantati tornano di corsa a casa, punzecchiando chi sta in mezzo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 140, 170)
	local N = 20

	local function sprinkler(me, rec)
		local model = me.model
		if not (model and model.Parent and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cq = item.colors[2] or Color3.fromRGB(235, 225, 200)
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 170, 60))
		local R = 17 * math.clamp(item.size or 1, 0.85, 1.4)
		S.hold(me, 3.4)
		local center = me.pos
		local g = S.ground(center)
		local h = S.height(model)
		local crown = {}
		for i = 1, 8 do
			crown[i] = S.part({ size = Vector3.new(0.25, 0.25, 1.8), color = cq, life = 3.5 })
		end
		local quills = {}
		local fired = 0
		local spin = 0
		local back = false
		S.say(model, "BRRR!", c, 0.8)
		S.warn(g, R, 0.9, c)
		S.loop(function(dt, t)
			if not (model.Parent and S.alive(rec)) or t > 3.4 then
				for i = 1, #quills do
					S.remove(quills[i].p)
				end
				return false
			end
			-- la corona: sale, poi gira sempre piu' veloce mentre spara
			local up = math.min(1, t / 0.6)
			if t > 0.9 then
				spin = spin + dt * 11
			end
			local top = S.cf(model).Position + UP * (h * 0.3 + up * 0.6)
			for i = 1, 8 do
				local a = spin + i * math.pi / 4
				crown[i].CFrame = CFrame.lookAt(top, top + Vector3.new(math.cos(a), 0.9 * up, math.sin(a))) * CFrame.new(0, 0, -0.9)
				crown[i].Transparency = (fired >= N - (8 - i) * 2) and 1 or 0
			end
			-- spara un aculeo ogni 0,06 s (due giri, il secondo sfalsato)
			while t > 0.9 + fired * 0.06 and fired < N do
				fired = fired + 1
				local a = fired * math.pi * 2 / 10 + ((fired > 10) and math.pi / 10 or 0)
				local d = Vector3.new(math.cos(a), 0, math.sin(a))
				local p = S.part({ size = Vector3.new(0.3, 0.3, 2), color = cq, life = 3.4 })
				quills[#quills + 1] = { p = p, from = top, to = S.ground(g + d * R) + UP * 0.6, a = 0, seen = {}, prev = top, out = true }
			end
			if t > 2.5 and not back then
				back = true
				S.say(model, "RICRESCONO!", c, 0.8)
				local backSeen = {} -- al ritorno ogni nemico viene punto una volta sola
				for i = 1, #quills do
					local q = quills[i]
					q.from, q.to, q.a, q.prev, q.out, q.seen = q.to, center + UP * 1.5, 0, q.to, false, backSeen
				end
			end
			for i = 1, #quills do
				local q = quills[i]
				if q.a < 1 then
					q.a = math.min(1, q.a + dt / (q.out and 0.25 or 0.35))
					local pos = q.from:Lerp(q.to, q.a) + UP * math.sin(q.a * math.pi) * 1.5
					q.p.CFrame = CFrame.lookAt(pos, pos + (q.to - q.from))
					local dmg = q.out and 4 or 3
					S.sweep(me, q.prev, pos, 1.6, dmg * k, { knock = q.out and 18 or 10, fx = item.fx, bag = rec }, q.seen)
					q.prev = pos
					if q.a >= 1 and not q.out then
						S.remove(q.p)
					end
				end
			end
			return true
		end, 3.6)
		S.seq({
			{ 2.0, function()
				if model.Parent and S.alive(rec) then
					S.say(model, "PELATO!", PINK, 0.6)
					S.warn(g, R, 0.5, c)
				end
			end },
			{ 3.0, function()
				if model.Parent and S.alive(rec) then
					S.show("sparkle", model, { c = cq, n = 10 })
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 30,
				pause = 3.4,
				fn = function(me)
					return sprinkler(me, rec)
				end,
			}
		end,
	}
end
