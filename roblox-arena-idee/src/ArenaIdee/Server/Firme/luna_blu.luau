-- LUNA BLU (stella P, aura): l'aura della luna blu resta come sempre. In piu' accanto al nemico spunta un
-- CALENDARIO da strappare gigante: "UNA VOLTA OGNI... QUANDO?". I fogli si strappano da soli a tutta
-- velocita', "GEN! FEB! MAR!...", e gli volano addosso come una bufera di carta (il cerchio e' l'avviso).
-- Finalmente il calendario si ferma su un foglio tutto blu: "OGGI: LUNA BLU!". Dal foglio salta fuori una
-- grossa luna azzurra, felicissima, e gli piomba in testa: "RARISSIMA!", in uno scoppio di stelline blu.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(80, 140, 255)
	local SKY = Color3.fromRGB(150, 200, 255)
	local PAPER = Color3.fromRGB(250, 248, 240)
	local RED = Color3.fromRGB(220, 60, 60)
	local MONTHS = { "GEN!", "FEB!", "MAR!", "APR!", "MAG!", "GIU!", "LUG!", "AGO!" }

	local function rare(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[2] or BLUE
		local c = G.fxColor(item.fx, item.colors[1] or SKY)
		local P = S.ground(e and G.pos(e) or S.front(u, 16, ps.aim))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local Q = P + side * 6 + UP * 6
		local face = CFrame.lookAt(Q, Q - d)
		local L = 3.3
		local board = S.part({ size = Vector3.new(5.4, 6.6, 0.4), cf = face, color = Color3.fromRGB(60, 50, 45), life = L })
		local page = S.part({ size = Vector3.new(4.8, 5.6, 0.1), cf = face * CFrame.new(0, -0.3, -0.26), color = PAPER, life = L })
		local head = S.part({ size = Vector3.new(4.8, 1.3, 0.12), cf = face * CFrame.new(0, 2.6, -0.3), color = RED, life = L })
		local rings = S.part({ shape = "Cylinder", size = Vector3.new(5, 0.35, 0.35), cf = face * CFrame.new(0, 3.3, -0.3), color = Color3.fromRGB(190, 190, 200), mat = "Metal", life = L })
		local moon = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = cB, neon = true, transp = 1, life = L })
		local all = { board, page, head, rings, moon }
		S.say(Q + UP * 5, "UNA VOLTA OGNI... QUANDO?", SKY, 0.9)
		-- la bufera di fogli: ognuno si stacca e vola sul nemico girando
		for i = 1, #MONTHS do
			G.after(0.35 + (i - 1) * 0.11, function()
				if not u.alive then
					return
				end
				S.show("label", Q + UP * 4.2, { tx = MONTHS[i], c = RED, size = 0.6 })
				local sheet = S.part({ size = Vector3.new(3, 3.4, 0.08), color = PAPER, life = 0.8 })
				local to = P + UP * (1 + math.random() * 3) + side * (math.random() * 3 - 1.5)
				S.fly(sheet, (face * CFrame.new(0, -0.3, -0.4)).Position, to, 0.45, 2, function()
					if sheet.Parent then
						S.fade(sheet, 0.2)
					end
				end, 2)
			end, "luna blu foglio")
		end
		S.warn(P, 4, 0.95, c)
		for i = 1, 3 do
			G.after(1.0 + (i - 1) * 0.2, function()
				if u.alive then
					S.hit(u, P, 4, 2 * k, { knock = 3, fx = item.fx, bag = bag })
				end
			end, "luna blu fogli")
		end
		S.seq({
			{ 1.4, function()
				head.Color = cB
				page.Color = SKY
				S.show("label", Q + UP * 4.5, { tx = "OGGI: LUNA BLU!", c = cB, size = 1.1 })
				S.show("sparkle", Q, { c = cB, n = 6 })
				moon.Transparency = 0
				S.anim(0.3, function(a)
					local s = 0.5 + 3 * S.ease.back(a)
					moon.Size = Vector3.new(s, s, s)
					moon.CFrame = face * CFrame.new(0, -0.3, -0.4 - 1.6 * a)
				end)
				S.warn(P, 4.5, 0.8, c)
			end },
			{ 1.8, function()
				S.say(moon, "FINALMENTE!", SKY, 0.6)
				local from = moon.Position
				S.anim(0.4, function(a)
					if moon.Parent then
						moon.CFrame = CFrame.new(from:Lerp(P + UP * 2, a) + UP * 6 * 4 * a * (1 - a))
					end
				end)
			end },
			{ 2.2, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "RARISSIMA!", c = cB, size = 1.4 })
				S.show("sparkle", P + UP * 2, { c = cB, n = 12 })
				S.show("confetti", P + UP * 4, { c = cB, c2 = SKY, n = 12 })
				S.shake(P, 0.4)
				S.hit(u, P, 4.5, 10 * k, { knock = 14, up = 8, fx = item.fx, bag = bag })
			end },
			{ 2.9, function()
				for i = 1, #all do
					if all[i].Parent then
						S.fade(all[i], 0.3)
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
			G.after(0.15, function()
				rare(ps, item)
			end, "luna_blu")
		end,
	}
end
