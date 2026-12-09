-- CHEERLEADER (stella F, potere): la vita che sale col tifo resta. In piu' accanto a te spuntano tre
-- tifose di cartone coi pon pon e fanno la PIRAMIDE: due sotto, una che sale sopra, "UNO! DUE! TRE!".
-- Poi quelle di sotto lanciano in alto quella di sopra, che vola facendo le capriole fin sopra il nemico
-- (cerchio d'avviso) e ci atterra a stella: "VAI!", coriandoli e pon pon, e il nemico rimbalza via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CARD = Color3.fromRGB(205, 165, 115)
	local COUNT = { "UNO!", "DUE!", "TRE!" }

	-- una tifosa: corpo, testa e due pon pon (pezzi con lo spostamento dal centro)
	local function fan(c1, c3)
		return {
			{ p = S.part({ size = Vector3.new(1.2, 2.2, 0.4), color = c1, life = 3.2 }), off = CFrame.new(0, 1.1, 0) },
			{ p = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = CARD, life = 3.2 }), off = CFrame.new(0, 2.7, 0) },
			{ p = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = c3, mat = "Fabric", life = 3.2 }), off = CFrame.new(-1, 2.6, 0), arm = -1 },
			{ p = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = c3, mat = "Fabric", life = 3.2 }), off = CFrame.new(1, 2.6, 0), arm = 1 },
		}
	end

	local function put(f, cf, wave)
		for i = 1, #f do
			local q = f[i]
			if q.p.Parent then
				local off = q.off
				if q.arm then
					off = off * CFrame.new(q.arm * wave * 0.3, wave * 0.5, 0)
				end
				q.p.CFrame = cf * off
			end
		end
	end

	local function cheer(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or Color3.fromRGB(220, 40, 50)
		local c3 = item.colors[3] or Color3.fromRGB(255, 205, 60)
		local fxc = G.fxColor(item.fx, c3)
		local dir = S.dir(u, ps.aim)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local base = S.ground(G.pos(u) + side * 4)
		local face = CFrame.lookAt(base, base + dir)
		local fans = { fan(c1, c3), fan(c1, c3), fan(c1, c3) }
		local topCf = face * CFrame.new(0, 0, 1.5)
		local flying = false
		S.loop(function(dt, t)
			if t > 2.6 then
				for i = 1, 3 do
					for j = 1, 4 do
						S.fade(fans[i][j].p, 0.4)
					end
				end
				return false
			end
			local grow = math.min(1, t / 0.3)
			local wave = math.sin(t * 14)
			put(fans[1], face * CFrame.new(-0.8, -3 * (1 - grow), 0), wave)
			put(fans[2], face * CFrame.new(0.8, -3 * (1 - grow), 0), -wave)
			if not flying then
				-- la terza sale sulle spalle delle altre due
				local climb = math.clamp((t - 0.3) / 0.4, 0, 1)
				topCf = face * CFrame.new(0, 2.6 * climb - 3 * (1 - grow), 1.5 * (1 - climb))
				put(fans[3], topCf, wave)
			end
			return true
		end, 3)
		for i = 1, 3 do
			S.seq({ { (i - 1) * 0.3, function()
				S.say(base + UP * 7, COUNT[i], c3, 0.4)
			end } })
		end
		S.seq({ { 0.9, function()
			if not u.alive then
				return
			end
			local e = S.enemy(u, 45)
			local spot = e and S.ground(G.pos(e)) or S.front(u, 15, ps.aim)
			S.warn(spot, 4, 1.0, fxc)
			S.say(base + UP * 6, "OPLA'!", c1, 0.5)
			flying = true
			local from = topCf
			-- capriole in aria fino al nemico
			S.anim(1.0, function(a)
				local p = from.Position:Lerp(spot, a) + UP * (14 * a * (1 - a))
				put(fans[3], CFrame.lookAt(p, p + dir) * CFrame.Angles(-a * math.pi * 4, 0, 0) * CFrame.new(0, -1.3, 0), 1)
			end, function()
				if not u.alive then
					return
				end
				S.show("label", spot + UP * 5, { tx = "VAI!", c = c1, size = 1.3 })
				S.show("confetti", spot + UP * 2, { c = c1, c2 = c3, n = 30 })
				S.fx("thud", { pos = spot, r = 4 })
				S.hit(u, spot, 4, 10 * k, { knock = 30, up = 25, fx = item.fx, bag = bag })
				S.say(base + UP * 6, "SIII!", c3, 0.6)
			end)
		end } })
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			cheer(ps, item)
		end,
	}
end
