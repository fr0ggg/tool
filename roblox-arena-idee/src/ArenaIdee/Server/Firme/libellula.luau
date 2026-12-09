-- LIBELLULA (stella F, evocazione): le due libellule volano come sempre. Ogni tanto una schizza attorno
-- al nemico a zig zag ad angolo retto ("ZIG ZAG!") e a ogni scatto lascia una riga di luce: in un
-- attimo gli ha disegnato un RECINTO quadrato attorno (l'avviso). Poi "CHIUDO!": i quattro lati
-- scivolano verso il centro e pungono chi e' rimasto dentro. Le due libellule fanno quadrati storti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLOW = Color3.fromRGB(80, 230, 220)

	local function stretch(p, a, b)
		if p.Parent then
			local len = math.max(0.1, (b - a).Magnitude)
			p.Size = Vector3.new(0.3, 0.3, len)
			p.CFrame = CFrame.lookAt((a + b) / 2, b)
		end
	end

	local function fence(me, t, rec, tilt)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local k = S.mul(rec.item)
		local c = G.fxColor(rec.item.fx, rec.item.colors[1] or GLOW)
		S.hold(me, 2.2)
		local goal = S.ground(G.pos(t))
		local half = 5.5 * math.clamp(rec.item.size or 1, 0.9, 1.3)
		local corners = {}
		for i = 1, 4 do
			local ang = tilt + (i - 0.5) * math.pi / 2
			corners[i] = goal + Vector3.new(math.cos(ang), 0, math.sin(ang)) * half * 1.414 + UP * 1.2
		end
		local sides = {}
		S.say(model, "ZIG ZAG!", c, 0.8)
		S.warn(goal, half, 1.05, c)
		-- 1) quattro scatti ad angolo retto, ognuno lascia un lato del recinto
		for i = 1, 4 do
			S.seq({ { (i - 1) * 0.16, function()
				if not me.alive then
					return
				end
				local a0, b0 = corners[i], corners[i % 4 + 1]
				local line = S.part({ size = Vector3.new(0.3, 0.3, 0.3), color = c, neon = true, transp = 0.2, life = 2.2 })
				sides[i] = { part = line, a = a0, b = b0 }
				S.pose(model, (i % 2 == 0) and "WingL" or "WingR", CFrame.Angles(0, 0, 0.6), 0.08)
				S.anim(0.15, function(a)
					if me.alive then
						me.pos = S.ground(a0:Lerp(b0, a))
						me.hover = 3
						me.facing = G.flatDir(a0, b0)
					end
					stretch(line, a0, a0:Lerp(b0, a))
				end)
			end } })
		end
		-- 2) il recinto si chiude: i lati scivolano verso il centro
		S.seq({ { 1.1, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			S.say(model, "CHIUDO!", c, 0.7)
			local seen = {}
			local got = 0
			local center = goal + UP * 1.2
			S.anim(0.4, function(a)
				for i = 1, 4 do
					local sd = sides[i]
					if sd then
						local pa = sd.a:Lerp(center, a)
						local pb = sd.b:Lerp(center, a)
						stretch(sd.part, pa, pb)
						if me.alive then
							got = got + #S.sweep(me, pa, pb, 1.4, 9 * k, { knock = 15, fx = rec.item.fx, bag = rec }, seen)
						end
					end
				end
			end, function()
				S.show("sparkle", goal + UP * 1.5, { c = c, n = 12 })
				if got > 0 then
					S.show("label", goal + UP * 4, { tx = "PIC!", c = c })
				end
				for i = 1, 4 do
					if sides[i] then
						S.remove(sides[i].part)
					end
				end
			end)
		end } })
		return true
	end

	return {
		onUnit = function(u, rec)
			local tilt = (#rec.units % 2 == 0) and 0 or math.pi / 4
			u.special = {
				every = 6,
				range = 30,
				pause = 2.2,
				fn = function(me, t)
					return fence(me, t, rec, tilt)
				end,
			}
		end,
	}
end
