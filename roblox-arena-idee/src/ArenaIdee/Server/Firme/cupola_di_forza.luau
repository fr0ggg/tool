-- CUPOLA DI FORZA (stella Q, shield): la cupola rosa nata dalla tua mente ti protegge come sempre. In piu'
-- dalla tua testa sale una NUVOLETTA DEI PENSIERI: "PENSO... PENSO...", e la mente rende vera una gelatina
-- gigante che cala sul nemico (cerchio rosa) "SPLOTCH!" e lo tiene invischiato. Ma e' servita su un piatto
-- storto: "OPS... PENDE!", e la gelatina scivola via di lato portandoselo dietro, "ZIUUUM!" (la striscia avvisa).
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 110, 200)
	local LILAC = Color3.fromRGB(200, 160, 255)
	local CLOUD = Color3.fromRGB(250, 240, 255)
	local CHERRY = Color3.fromRGB(230, 30, 60)

	local function think(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cP = item.colors[1] or PINK
		local cL = item.colors[2] or LILAC
		local c = G.fxColor(item.fx, cP)
		-- la nuvoletta dei pensieri sopra la tua testa
		local cloud = {}
		for i = 1, 4 do
			local s = (i == 1) and 0.7 or 2.4
			cloud[i] = S.part({ shape = "Ball", size = Vector3.new(s, s, s), color = CLOUD, transp = 0.15, life = 1.4 })
		end
		S.loop(function(dt, t)
			if not (cloud[1].Parent and u.alive) then
				return false
			end
			local T = G.pos(u) + UP * 3
			cloud[1].CFrame = CFrame.new(T + Vector3.new(0.6, 1, 0))
			for i = 2, 4 do
				cloud[i].CFrame = CFrame.new(T + Vector3.new(1.2 + (i - 3) * 1.3, 3.6 + math.sin(t * 3 + i) * 0.15, 0))
			end
			return true
		end, 1.4)
		S.say(u.model, "PENSO... PENSO...", cL, 0.6)
		local P, side, plate, cherry
		local jelly = {}
		local js = { y = 14, sq = 1, wob = 0, slide = 0, tilt = 0 }
		S.seq({
			{ 0.7, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 50)
				P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 16))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = S.dir(u, ps.aim)
				end
				side = Vector3.new(-d.Z, 0, d.X)
				S.say(u.model, "UNA GELATINA!", cP, 0.6)
				S.warn(P, 4.5, 0.8, c)
				plate = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 11, 11), color = CLOUD, mat = "SmoothPlastic", life = 2.9 })
				for i = 1, 3 do
					jelly[i] = S.part({ shape = "Cylinder", size = Vector3.new(1, 1, 1), color = (i == 2) and cL or cP, mat = "Glass", transp = 0.3, life = 2.9 })
				end
				cherry = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = CHERRY, life = 2.9 })
				S.loop(function()
					if not jelly[1].Parent then
						return false
					end
					-- il piatto si inclina sul lato "side"; la gelatina scivola lungo side
					plate.CFrame = CFrame.lookAt(P + UP * 0.2, P + UP * 0.2 + side) * CFrame.Angles(-js.tilt, 0, 0) * CFrame.Angles(0, 0, math.pi / 2)
					local C = P + side * js.slide
					local w = (1 + js.wob) / math.sqrt(js.sq)
					for i = 1, 3 do
						local r = (4.6 - i * 1.1) * w
						local h = 1.3 * js.sq
						jelly[i].Size = Vector3.new(h, r * 2, r * 2)
						jelly[i].CFrame = CFrame.new(C + UP * (0.4 + js.y + h * (i - 0.5))) * CFrame.Angles(0, 0, math.pi / 2)
					end
					cherry.CFrame = CFrame.new(C + UP * (0.4 + js.y + 1.3 * js.sq * 3 + 0.4))
					return true
				end, 2.9)
			end },
			{ 1.3, function()
				if not (u.alive and P) then
					return
				end
				S.anim(0.2, function(a)
					js.y = 14 * (1 - a * a)
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 7, { tx = "SPLOTCH!", c = cP, size = 1.3 })
					S.fx("poof", { c = cP, pos = P + UP, r = 4 })
					S.hit(u, P, 4.5, 6 * k, { knock = 0, slow = 2, stun = 0.6, fx = item.fx, bag = bag })
					S.anim(0.6, function(a)
						js.wob = math.sin(a * math.pi * 6) * 0.25 * (1 - a)
						js.sq = 1 - math.sin(a * math.pi * 6) * 0.2 * (1 - a)
					end)
				end)
			end },
			{ 1.75, function()
				if not (u.alive and P) then
					return
				end
				S.say(P + UP * 7, "OPS... PENDE!", cL, 0.7)
				local m = P + side * 6 + UP * 0.15
				S.part({ size = Vector3.new(4.5, 0.1, 13), color = c, neon = true, transp = 0.55, life = 0.8, cf = CFrame.lookAt(m, m + side) })
				S.warn(P + side * 2, 5, 0.75, c)
				S.anim(0.5, function(a)
					js.tilt = 0.22 * a
				end)
			end },
			{ 2.4, function()
				if not (u.alive and P) then
					return
				end
				S.anim(0.4, function(a)
					js.slide = 12 * a * a
				end)
				S.show("label", P + side * 4 + UP * 6, { tx = "ZIUUUM!", c = cL, size = 1.4 })
				-- colpo da dietro: la spinta va verso "side"
				S.hit(u, P - side * 2.5, 5.5, 8 * k, { knock = 34, up = 6, fx = item.fx, bag = bag })
			end },
			{ 2.85, function()
				if P then
					S.show("label", P + side * 12 + UP * 4, { tx = "SPLAT!", c = cP, size = 1 })
					S.fx("poof", { c = cP, pos = P + side * 12 + UP, r = 3 })
					for i = 1, 3 do
						if jelly[i] then
							S.fade(jelly[i], 0.3)
						end
					end
					if cherry then
						S.fade(cherry, 0.3)
						S.fade(plate, 0.3)
					end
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
			think(ps, item)
		end,
	}
end
