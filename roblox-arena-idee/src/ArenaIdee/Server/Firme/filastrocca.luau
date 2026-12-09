-- FILASTROCCA (stella I, summon): le tre civette sparano note come sempre. Ogni tanto pero' fanno la
-- CONTA: attorno al nemico si accendono quattro caselle e una lucina saltella dall'una all'altra mentre le
-- civette cantano una sillaba a testa, "AM... BA... RA... BA'... CIC... CI... COC...". Sull'ultima,
-- "CO'!", la lucina salta proprio sul nemico: "TOCCA A TE!" e tutte le civette gli sparano una raffica di note.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CREAM = Color3.fromRGB(255, 235, 170)
	local SYL = { "AM", "BA", "RA", "BA'", "CIC", "CI", "COC", "CO'!" }

	local function conta(me, t, rec)
		G.report("DBG try", tostring(t and t.alive) .. tostring(me.model and me.model.Parent ~= nil) .. tostring(S.alive(rec)))
		if G.now() < (rec.contaBusy or 0) or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		rec.contaBusy = G.now() + 3.2
		G.report("DBG conta", tostring(G.now()))
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or CREAM)
		local P = S.ground(G.pos(t))
		local R = 4.5
		local spots, pads = {}, {}
		for i = 1, 4 do
			local a = i * math.pi / 2 + 0.6
			spots[i] = P + Vector3.new(math.cos(a), 0, math.sin(a)) * R
			pads[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 2.2, 2.2), color = c, neon = true, transp = 0.4, life = 2.8,
				cf = CFrame.new(spots[i] + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2) })
		end
		spots[5] = P
		local bulb = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = c, neon = true, life = 2.8, cf = CFrame.new(spots[1] + UP) })
		S.warn(P, R + 1.2, 2.1, c)
		S.say(me.model, "FACCIAMO LA CONTA!", c, 0.7)
		local last = spots[1]
		for n = 1, #SYL do
			G.after(0.15 + (n - 1) * 0.25, function()
				if not (S.alive(rec) and bulb.Parent) then
					return
				end
				local to = (n == #SYL) and spots[5] or spots[(n % 4) + 1]
				S.fly(bulb, last + UP, to + UP, 0.2, 1.8)
				last = to
				-- canta una civetta a turno
				local owls = {}
				for i = 1, #rec.units do
					if rec.units[i].alive and rec.units[i].model then
						owls[#owls + 1] = rec.units[i]
					end
				end
				local who = owls[((n - 1) % math.max(1, #owls)) + 1]
				if who then
					S.say(who.model, SYL[n], c, 0.3)
				end
				if n == #SYL then
					S.warn(P, 3.5, 0.55, c)
				end
			end, "filastrocca")
		end
		G.after(0.15 + #SYL * 0.25 + 0.3, function()
			for i = 1, 4 do
				S.fade(pads[i], 0.3)
			end
			S.fade(bulb, 0.3)
			G.report("DBG fine", tostring(S.alive(rec)) .. tostring(me.alive))
			if not (S.alive(rec) and me.alive) then
				return
			end
			S.show("label", P + UP * 6, { tx = "TOCCA A TE!", c = c, size = 1.2 })
			for i = 1, #rec.units do
				local o = rec.units[i]
				if o.alive and o.root then
					S.fx("line", { c = c, from = o.root.Position, to = P + UP, w = 0.4 })
				end
			end
			S.show("glyphs", P + UP * 2, { tx = "♪♫♪", c = c, n = 12, mode = "burst", dur = 0.8 })
			S.hit(me, P, 3.5, 9 * k, { knock = 14, up = 10, fx = item.fx, bag = rec })
		end, "filastrocca")
		return true
	end

	return {
		onUnit = function(u, rec)
			rec.fiN = (rec.fiN or 0) + 1
			u.special = {
				every = 8,
				range = 40,
				pause = 0.6,
				next = G.now() + 0.4 + (rec.fiN - 1) * 0.2,
				fn = function(me, t)
					return conta(me, t, rec)
				end,
			}
		end,
	}
end
