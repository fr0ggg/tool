-- ROBOT DA CUCINA (stella R, aura): l'impasto che confonde chi ti sta attorno resta. In piu' accanto a te
-- si piazza la planetaria-robot con la frusta che gira: "OGGI RAVIOLI!". Lancia una SFOGLIA gigante che
-- si stende sopra il nemico, il mestolo ci versa il ripieno (il cerchio e' l'avviso), la sfoglia gli cade
-- addosso e si chiude: "RAVIOLONE!". Una forchettona gli chiude i bordi, "TIC! TIC! TIC!", e alla fine il
-- robot lo fa saltare in aria come in padella: "AL VOLO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DOUGH = Color3.fromRGB(250, 225, 150)
	local GREEN = Color3.fromRGB(110, 170, 80)
	local STEEL = Color3.fromRGB(200, 205, 215)
	local FLAT = CFrame.Angles(0, 0, math.pi / 2)

	local function ravioli(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or Color3.fromRGB(220, 50, 50)
		local c = G.fxColor(item.fx, GREEN)
		local e = S.enemy(u, 45)
		local P = S.ground(e and G.pos(e) or S.front(u, 14, ps.aim))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local R = S.ground(G.pos(u) + side * 4)
		local L = 3.7
		local bot = S.model(item, { height = 3.5 })
		S.place(bot, S.face(R + UP * 1.75, d))
		S.remove(bot, L)
		local whisk = S.part({ shape = "Cylinder", size = Vector3.new(1.8, 1.1, 1.1), color = STEEL, mat = "Metal", transp = 0.25, life = L })
		local sheet = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1, 1), color = DOUGH, mat = "Sand", cf = CFrame.new(R + UP * 4) * FLAT, life = L })
		local fill = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = c, transp = 1, life = L })
		local ladle = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), color = cR, mat = "Metal", transp = 1, life = L })
		local fork = S.part({ size = Vector3.new(1.4, 4.5, 0.3), color = STEEL, mat = "Metal", transp = 1, life = L })
		local spin = { on = true, v = 16 }
		S.loop(function(dt, t)
			if not (whisk.Parent and bot.Parent) then
				return false
			end
			whisk.CFrame = CFrame.new(R + UP * 4.4) * CFrame.Angles(0, t * spin.v, 0) * CFrame.Angles(0.25, 0, math.pi / 2)
			return spin.on
		end, L)
		S.show("bubble", bot, { tx = "OGGI RAVIOLI!", c = cR, dur = 1 })
		local H = P + UP * 7
		S.seq({
			{ 0.3, function()
				S.warn(P, 4.5, 0.9, DOUGH)
				S.show("label", H + UP * 2, { tx = "SFOGLIA!", c = DOUGH, size = 0.9 })
				local from = sheet.Position
				S.anim(0.5, function(a)
					local s = 1 + 7 * S.ease.out(a)
					sheet.Size = Vector3.new(0.3, s, s)
					sheet.CFrame = CFrame.new(from:Lerp(H, a) + UP * (4 * a * (1 - a))) * FLAT
				end)
			end },
			{ 0.65, function()
				ladle.Transparency = 0
				ladle.CFrame = CFrame.new(H + UP * 3 + side * 1.5)
				S.say(ladle, "RIPIENO!", c, 0.6)
				fill.Transparency = 0
				S.anim(0.4, function(a)
					fill.CFrame = CFrame.new(H + UP * (3 - 2.6 * a * a))
				end)
			end },
			{ 1.2, function()
				if not u.alive then
					return
				end
				S.fade(ladle, 0.2)
				S.anim(0.2, function(a)
					local p = H:Lerp(P + UP * 1.2, a * a)
					sheet.Size = Vector3.new(0.3 + 2.1 * a, 8, 8)
					sheet.CFrame = CFrame.new(p) * FLAT
					fill.CFrame = CFrame.new(p + UP * (0.4 + 1.2 * a))
				end, function()
					S.show("label", P + UP * 6, { tx = "RAVIOLONE!", c = DOUGH, size = 1.2 })
					S.show("props", P + UP, { mode = "ball", c = Color3.new(1, 1, 1), c2 = DOUGH, n = 10, size = 0.3 })
					S.hit(u, P, 4.5, 5 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = bag })
				end)
			end },
			{ 1.5, function()
				S.warn(P, 4.8, 0.6, STEEL)
				fork.Transparency = 0
				S.say(bot, "CHIUDO I BORDI...", STEEL, 0.7)
			end },
		})
		for i = 1, 3 do
			G.after(1.55 + i * 0.25, function()
				if not (u.alive and fork.Parent) then
					return
				end
				local ang = i * 2.1
				local Q = P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 3.4
				S.anim(0.2, function(a)
					local y = 2.6 + 3 * (1 - a * a)
					fork.CFrame = CFrame.lookAt(Q + UP * y, P + UP * y)
				end, function()
					S.show("label", Q + UP * 4, { tx = "TIC!", c = STEEL, size = 0.7 })
					S.hit(u, P, 4.8, 2 * k, { knock = 0, stun = 0.3, fx = item.fx, bag = bag })
				end)
			end, "robot da cucina forchetta")
		end
		S.seq({
			{ 2.3, function()
				S.fade(fork, 0.2)
				S.warn(P, 4.8, 0.6, cR)
				S.say(bot, "E ORA... AL VOLO!", cR, 0.7)
				spin.v = 40
			end },
			{ 2.9, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "AL VOLO!", c = cR, size = 1.3 })
				S.hit(u, P, 4.8, 8 * k, { knock = 8, up = 30, fx = item.fx, bag = bag })
				local p0 = sheet.Position
				S.anim(0.6, function(a)
					sheet.CFrame = CFrame.new(p0 + UP * (14 * a * (1 - a) * 2)) * CFrame.Angles(a * math.pi * 2, 0, 0) * FLAT
					fill.CFrame = sheet.CFrame
				end)
			end },
			{ 3.3, function()
				spin.on = false
				S.say(bot, "RAVIOLO PRONTO!", DOUGH, 0.5)
				S.fade(sheet, 0.3)
				S.fade(fill, 0.3)
				S.fade(whisk, 0.3)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			ravioli(ps, item)
		end,
	}
end
