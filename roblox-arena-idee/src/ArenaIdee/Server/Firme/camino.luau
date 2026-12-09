-- CAMINO (stella F, aura): il calduccio che ti cura resta. In piu' accanto a te spunta il caminetto con
-- un grosso MANTICE che soffia "FFF! FFF! FFF!": a ogni soffio le fiamme crescono. Davanti alla bocca
-- del camino si accendono i cerchi, poi "FIAMMATA!": una lingua di fuoco esce di colpo verso il nemico
-- e lo brucia. Per finire i ceppi scoppiettano ("CRAC!") e sputano tre braci sui cerchi accanto a lui.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FIRE = Color3.fromRGB(255, 120, 30)
	local WOOD = Color3.fromRGB(120, 75, 40)
	local LEATHER = Color3.fromRGB(150, 90, 50)

	local function bellows(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cf = G.fxColor(item.fx, FIRE)
		local foe = S.enemy(u, 45)
		local me = S.ground(G.pos(u))
		local dir = foe and G.flatDir(me, G.pos(foe)) or S.dir(u, ps.aim)
		if dir.Magnitude < 0.5 then
			dir = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local base = me + side * 3.5
		local hearth = S.prop("candle", "fireplace", { item.colors[1] or Color3.fromRGB(170, 70, 50), item.colors[2] or FIRE }, 4)
		S.place(hearth, S.face(base, dir))
		S.remove(hearth, 4)
		local mouth = base + dir * 1.2 + UP * 1.2
		-- fiamme che crescono e il mantice (due assi di legno con la pelle in mezzo)
		local flames = {}
		for i = 1, 3 do
			flames[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = cf, neon = true, transp = 0.2, life = 3.6 })
		end
		local top = S.part({ size = Vector3.new(1.4, 0.2, 2.2), color = WOOD, life = 2.2 })
		local bot = S.part({ size = Vector3.new(1.4, 0.2, 2.2), color = WOOD, life = 2.2 })
		local skin = S.part({ size = Vector3.new(1.2, 0.6, 1.8), color = LEATHER, life = 2.2 })
		local heat, open = 0.3, 0
		local bcf = S.face(base - dir * 0.5 - side * 1.8 + UP * 1, side)
		S.loop(function(dt, t)
			if t > 3.6 or not hearth.Parent then
				return false
			end
			for i = 1, 3 do
				local s = 0.6 + heat * (1.2 + math.sin(t * 13 + i * 2) * 0.3)
				flames[i].Size = Vector3.new(s, s * 1.4, s)
				flames[i].CFrame = CFrame.new(mouth + side * ((i - 2) * 0.5) + UP * (s * 0.4 - 0.5))
			end
			if top.Parent then
				top.CFrame = bcf * CFrame.new(0, 0.3, 0) * CFrame.Angles(-open, 0, 0) * CFrame.new(0, 0.3 * open, 0)
				bot.CFrame = bcf * CFrame.new(0, -0.3, 0)
				skin.Size = Vector3.new(1.2, 0.3 + open * 1.2, 1.8)
				skin.CFrame = bcf * CFrame.new(0, open * 0.3, 0.2)
			end
			return true
		end, 3.8)
		-- tre soffi: le fiamme crescono
		for i = 1, 3 do
			S.seq({ { 0.05 + (i - 1) * 0.3, function()
				S.anim(0.28, function(a)
					open = 0.6 * math.sin(a * math.pi)
				end)
				heat = 0.3 + i * 0.35
				S.say(top, "FFF!", Color3.new(1, 1, 1), 0.3)
				S.show("smoke", mouth, { c = Color3.fromRGB(90, 90, 90), n = 2 })
			end } })
		end
		-- avviso davanti alla bocca: tre cerchi in fila (0,6 s fermi)
		local range = 17
		local warnAt = {}
		S.seq({
			{ 0.9, function()
				for i = 1, 3 do
					warnAt[i] = S.ground(mouth + dir * (range * i / 3.4))
					S.warn(warnAt[i], 2 + i, 0.6, cf)
				end
				S.say(hearth, "SCOTTA...", cf, 0.6)
			end },
			{ 1.5, function()
				if not u.alive then
					return
				end
				S.remove(top)
				S.remove(bot)
				S.remove(skin)
				heat = 2.2
				S.fx("cone", { c = cf, dir = dir, from = mouth, range = range })
				S.show("label", mouth + dir * 6 + UP * 3, { tx = "FIAMMATA!", c = cf, size = 1.1 })
				local e2 = S.enemy(u, 60); G.report("CAMINODBG", tostring(foe ~= nil) .. " " .. tostring(G.pos(u)) .. " " .. tostring(mouth) .. " " .. tostring(dir) .. " " .. tostring(e2 and G.pos(e2))) --(foe ~= nil, e2 and (G.pos(e2) - mouth).Magnitude, e2 and G.flatDir(mouth, G.pos(e2)):Dot(dir))
				S.cone(u, mouth, dir, range, 40, 9 * k, { knock = 20, burn = 2, fx = item.fx, bag = bag })
			end },
			{ 2.0, function()
				heat = 0.6
				S.show("label", mouth + UP * 2.5, { tx = "CRAC!", c = WOOD, size = 0.7 })
				-- tre braci sputate sui cerchi accanto al nemico
				local P = foe and foe.alive and S.ground(G.pos(foe)) or S.ground(mouth + dir * 12)
				for i = 1, 3 do
					local spot = S.ground(P + side * ((i - 2) * 3) + dir * (math.random() - 0.5) * 2)
					S.warn(spot, 2.2, 0.6, cf)
					local ember = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = cf, neon = true, life = 1 })
					S.fly(ember, mouth, spot, 0.6, 5, function()
						S.remove(ember)
						if u.alive then
							S.fx("pop", { pos = spot, r = 2, c = cf })
							S.hit(u, spot, 2.2, 3 * k, { knock = 6, fx = item.fx, bag = bag })
						end
					end)
				end
			end },
			{ 3.3, function()
				S.fade(hearth, 0.4)
				for i = 1, 3 do
					S.fade(flames[i], 0.3)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			print("CAMINODBG onUse"); bellows(ps, item)
		end,
	}
end
