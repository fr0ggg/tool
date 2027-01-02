-- TRUCCHI (stella G, sparo): i laser che inseguono restano. Al primo colpo e poi ogni sesto attorno a te
-- si accendono tre chip volanti e attorno al nemico compare un MIRINO QUADRATO verde che si stringe
-- girando, con la barra "LOCK" che si riempie (cerchio d'avviso). "BERSAGLIO BLOCCATO!": i tre chip
-- sparano uno dopo l'altro sul punto bloccato. Ma il trucco si scopre: sopra la tua testa spunta la
-- bandierina rossa "SEGNALATO!" e i chip si sfaldano in pixel.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local NEON = Color3.fromRGB(60, 255, 120)
	local DARK = Color3.fromRGB(20, 25, 20)
	local FLAG = Color3.fromRGB(230, 40, 40)

	local function lock(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or NEON)
		local foe = S.enemy(u, 45)
		local P = foe and S.ground(G.pos(foe)) or S.front(u, 18, ps.aim)
		local R = 3.5 * math.clamp(item.size or 1, 0.8, 1.5)
		item.ready = math.max(item.ready or 0, G.now() + 2.4)
		S.say(u.model, "TRUCCO ATTIVO!", c, 0.7)
		-- tre chip che girano attorno a te
		local chips = {}
		for i = 1, 3 do
			chips[i] = S.part({ size = Vector3.new(1, 0.25, 1), color = item.colors[2] or DARK, life = 2.8 })
		end
		local leds = {}
		for i = 1, 3 do
			leds[i] = S.part({ size = Vector3.new(0.5, 0.3, 0.5), color = c, neon = true, life = 2.8 })
		end
		-- il mirino: quattro sbarre che si stringono girando
		local bars = {}
		for i = 1, 4 do
			bars[i] = S.part({ size = Vector3.new(0.3, 0.3, 1), color = c, neon = true, transp = 0.1, life = 1.3 })
		end
		local tight = 0
		S.loop(function(dt, t)
			if not chips[1].Parent then
				return false
			end
			local me = u.root and u.root.Position or P
			for i = 1, 3 do
				local a = t * 3 + i * math.pi * 2 / 3
				local cf = CFrame.new(me + Vector3.new(math.cos(a) * 2.6, 3 + math.sin(t * 5 + i) * 0.3, math.sin(a) * 2.6)) * CFrame.Angles(0, -a, 0)
				if chips[i].Parent then
					chips[i].CFrame = cf
					leds[i].CFrame = cf * CFrame.new(0, 0.2, 0)
				end
			end
			if bars[1].Parent then
				local half = R * (1.6 - tight * 0.6)
				local spin = CFrame.new(P + UP * 2.5) * CFrame.Angles(0, t * (2 + tight * 6), 0)
				for i = 1, 4 do
					bars[i].Size = Vector3.new(0.3, 0.3, half * 2)
					bars[i].CFrame = spin * CFrame.Angles(0, i * math.pi / 2, 0) * CFrame.new(half, 0, 0)
				end
			end
			return t < 2.8
		end, 3)
		S.warn(P, R, 1.0, c)
		S.show("meter", P + UP * 6, { tx = "LOCK", c = c, dur = 0.9 })
		S.anim(0.9, function(a) tight = a end)
		S.seq({
			{ 1.0, function()
				S.show("label", P + UP * 5, { tx = "BERSAGLIO BLOCCATO!", c = c, size = 0.8 })
				S.fade(bars[1], 0.2)
				for i = 2, 4 do
					S.remove(bars[i])
				end
			end },
		})
		for i = 1, 3 do
			S.seq({ { 1.0 + (i - 1) * 0.15, function()
				if not (u.alive and chips[i].Parent) then
					return
				end
				S.fx("bolt", { c = c, from = chips[i].Position, to = P + UP })
				S.fx("beamhit", { c = c, pos = P + UP })
				S.hit(u, P, R, 4 * k, { knock = 8, fx = item.fx, bag = w })
			end } })
		end
		S.seq({
			{ 1.6, function()
				if not (u.alive and u.root) then
					return
				end
				local pole = S.part({ size = Vector3.new(0.15, 2.4, 0.15), color = Color3.new(1, 1, 1), life = 1.2, cf = u.root.CFrame * CFrame.new(0, 4.4, 0) })
				local flag = S.part({ size = Vector3.new(0.1, 0.8, 1.2), color = FLAG, life = 1.2, cf = u.root.CFrame * CFrame.new(0, 5.2, 0.6) })
				S.say(flag, "SEGNALATO!", FLAG, 0.9)
				S.anim(1.1, function(a)
					if u.alive and u.root and flag.Parent then
						pole.CFrame = u.root.CFrame * CFrame.new(0, 4.4, 0)
						flag.CFrame = u.root.CFrame * CFrame.new(0, 5.2, 0.6) * CFrame.Angles(0, math.sin(a * 20) * 0.3, 0)
					end
				end)
			end },
			{ 2.3, function()
				for i = 1, 3 do
					if chips[i].Parent then
						S.show("glitch", chips[i].Position, { c = c, n = 6 })
						S.show("props", chips[i].Position, { mode = "cube", c = c, n = 5 })
						S.remove(chips[i])
						S.remove(leds[i])
					end
				end
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 6 ~= 1 then
				return false
			end
			return lock(ps, item, w)
		end,
	}
end
