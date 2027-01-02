-- CHIAVE INGLESE (stella G, arma da mischia): le sprangate normali restano. Al primo colpo e poi ogni
-- quarto picchi la chiave per terra, "DONG!", e dal pavimento affiora un tubo dell'acqua a pezzi, dai
-- tuoi piedi fino al nemico. Sotto di lui spunta la valvola rossa che gira da sola cigolando (il cerchio
-- e' l'avviso): "PERDITA!" e un getto d'acqua bollente lo spara in alto, intontito. Poi il tubo rientra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PIPE = Color3.fromRGB(120, 125, 135)
	local VALVE = Color3.fromRGB(220, 40, 40)
	local WATER = Color3.fromRGB(150, 210, 255)
	local SEG = 6

	local function leak(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c1 = item.colors[1] or PIPE
		local c2 = item.colors[2] or VALVE
		local wc = G.fxColor(item.fx, WATER)
		local from = S.ground(G.pos(u))
		local e = S.enemy(u, 40)
		local P = e and S.ground(G.pos(e)) or S.ground(from + S.dir(u, ps.aim) * 14)
		local d = G.flatDir(from, P)
		local L = math.max(4, (P - from).Magnitude)
		item.ready = math.max(item.ready or 0, G.now() + 1.6)
		S.say(u.model, "DONG!", c1, 0.5)
		S.fx("thud", { pos = from + d * 2, r = 2 })
		S.warn(P, 4, 0.9, wc)
		local segs = {}
		local segLen = L / SEG
		for i = 1, SEG do
			G.after(i * 0.07, function()
				local a = from + d * ((i - 1) * segLen)
				local mid = a + d * (segLen / 2)
				local p = S.part({ shape = "Cylinder", size = Vector3.new(segLen * 0.92, 1.1, 1.1), color = (i % 2 == 0) and c1 or PIPE, mat = "Metal", cf = CFrame.lookAt(mid - UP * 1, mid + d) * CFrame.Angles(0, math.pi / 2, 0), life = 3 })
				segs[i] = p
				S.anim(0.18, function(a2)
					if p.Parent then
						p.CFrame = CFrame.lookAt(mid + UP * (-1 + 1.4 * a2), mid + UP * (-1 + 1.4 * a2) + d) * CFrame.Angles(0, math.pi / 2, 0)
					end
				end)
				S.fx("drop", { c = wc, pos = mid + UP * 0.6 })
			end, "chiave")
		end
		-- valvola che gira e cigola
		local stem = S.part({ shape = "Cylinder", size = Vector3.new(1.8, 0.6, 0.6), color = c1, mat = "Metal", cf = CFrame.new(P + UP * 0.9) * CFrame.Angles(0, 0, math.pi / 2), life = 2.6 })
		local wheel = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 2.4, 2.4), color = c2, mat = "Metal", life = 2.6 })
		local flying = false
		S.loop(function(dt, t)
			if flying or not wheel.Parent then
				return false
			end
			wheel.CFrame = CFrame.new(P + UP * 1.9) * CFrame.Angles(0, t * 9, math.pi / 2)
			return t < 2.5
		end, 2.6)
		S.say(P + UP * 4, "IIIH... IIIH...", c2, 0.8)
		G.after(0.9, function()
			if not (u.alive and w.item == item) then
				return
			end
			S.show("label", P + UP * 5, { tx = "PERDITA!", c = wc, size = 1.2 })
			S.fx("geyser", { c = wc, pos = P, r = 3.5 })
			S.show("smoke", P + UP * 2, { c = Color3.fromRGB(240, 240, 250), n = 8 })
			S.hit(u, P, 4, 10 * k, { knock = 10, up = 55, stun = 0.8, fx = item.fx, bag = w })
			flying = true
			S.fly(wheel, wheel.Position, P + UP * 14 + d * 3, 0.6, 3, nil, 3)
		end, "chiave")
		G.after(1.8, function()
			for i = SEG, 1, -1 do
				local p = segs[i]
				if p and p.Parent then
					G.after((SEG - i) * 0.05, function()
						if p.Parent then
							S.fade(p, 0.25)
						end
					end, "chiave")
				end
			end
			S.fade(stem, 0.3)
		end, "chiave")
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return false
			end
			return leak(ps, item, w)
		end,
	}
end
