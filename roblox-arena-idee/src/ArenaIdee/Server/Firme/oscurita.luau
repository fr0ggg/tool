-- OSCURITA (stella F, potere): oltre all'aura di tenebre, attorno a te si accendono cinque candele.
-- Un soffio misterioso le spegne una alla volta "FFF... FFF..." e a ogni candela spenta il cerchio si fa
-- piu' scuro. Quando si spegne l'ultima: "BUIO!" e chi e' nel cerchio non vede piu' niente (resta fermo un
-- attimo), mentre nel nero si aprono due occhi viola. Poi le candele si riaccendono di fiamme viola.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WAX = Color3.fromRGB(235, 225, 200)
	local FLAME = Color3.fromRGB(255, 190, 80)
	local VIOLET = Color3.fromRGB(150, 60, 220)

	local function candles(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cv = G.fxColor(item.fx, item.colors[2] or VIOLET)
		local R = math.max(15, (item.x and item.x.radius or 14)) * math.clamp(item.size or 1, 0.8, 1.4)
		local N = 5
		local list = {}
		for i = 1, N do
			list[i] = {
				stick = S.part({ shape = "Cylinder", size = Vector3.new(2, 0.6, 0.6), color = WAX, life = 4.4 }),
				flame = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.9, 0.6), color = FLAME, neon = true, life = 4.4 }),
				on = true,
			}
		end
		S.say(u.model, "SSSH...", cv, 0.7)
		local C = nil
		S.loop(function(dt, t)
			if not u.alive or t > 4.2 then
				for i = 1, N do
					S.remove(list[i].stick)
					S.remove(list[i].flame)
				end
				return false
			end
			local c = S.ground(G.pos(u))
			for i = 1, N do
				local cd = list[i]
				local a = (i / N) * math.pi * 2 + t * 0.4
				local p = c + Vector3.new(math.cos(a), 0, math.sin(a)) * (R - 1)
				if cd.stick.Parent then
					cd.stick.CFrame = CFrame.new(p + UP * 1) * CFrame.Angles(0, 0, math.pi / 2)
					cd.flame.CFrame = CFrame.new(p + UP * (2.4 + math.sin(t * 15 + i) * 0.08))
				end
			end
			return true
		end, 4.4)
		-- si spengono una alla volta (ogni 0,35 s); alla terza il cerchio si ferma e avvisa
		for i = 1, N do
			G.after(0.3 + (i - 1) * 0.35, function()
				local cd = list[i]
				if not (u.alive and cd.flame.Parent) then
					return
				end
				cd.on = false
				cd.flame.Transparency = 1
				S.show("smoke", cd.flame.Position, { c = Color3.fromRGB(90, 90, 100), n = 3, dur = 0.6 })
				S.say(cd.flame.Position + UP, "FFF...", Color3.fromRGB(200, 200, 210), 0.4)
				if i == 3 then
					C = S.ground(G.pos(u))
					S.warn(C, R, 0.75, cv)
				end
			end, "oscurita candela")
		end
		-- BUIO (dopo l'ultima candela)
		G.after(0.3 + (N - 1) * 0.35 + 0.05, function()
			if not (u.alive and C) then
				return
			end
			S.show("label", C + UP * 6, { tx = "BUIO!", c = cv, size = 1.4 })
			S.fx("nova", { pos = C + UP, r = R, c = Color3.fromRGB(15, 5, 25) })
			local _, hit = S.hit(u, C, R, 8 * k, { knock = 6, stun = 0.9, fx = item.fx, bag = bag })
			for j = 1, #(hit or {}) do
				local v = hit[j].u
				S.show("tint", v, { c = Color3.fromRGB(10, 0, 20), dur = 1 })
				S.say(v.model or G.pos(v), "CHI HA SOFFIATO?", cv, 0.8)
				-- due occhi viola che si aprono nel buio davanti a lui
				local vp = G.pos(v) + UP * 3 + G.flatDir(C, G.pos(v)) * 2.5
				for e = -1, 1, 2 do
					local eye = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.1, 0.6), cf = CFrame.new(vp + Vector3.new(e * 0.6, 0, 0)), color = cv, neon = true, life = 1.2 })
					S.anim(0.3, function(a)
						if eye.Parent then
							eye.Size = Vector3.new(0.6, 0.1 + 0.4 * a, 0.6)
						end
					end)
				end
			end
		end, "oscurita buio")
		-- si riaccendono viola
		G.after(2.8, function()
			for i = 1, N do
				local cd = list[i]
				if cd.flame.Parent then
					cd.flame.Color = cv
					cd.flame.Transparency = 0
					S.fx("pop", { pos = cd.flame.Position, r = 1, c = cv })
				end
			end
			if u.alive then
				S.say(u.model, "...LUCE!", cv, 0.7)
			end
		end, "oscurita luce")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			candles(ps, item)
		end,
	}
end
