-- SURRISCALDAMENTO (stella O, transform): diventi una fiamma vivente, come sempre. In piu' sotto i piedi del
-- nemico scivola un PROCESSORE gigante con accanto il suo termometro: "40°"... "70°"... il chip diventa
-- arancione e scotta (il cerchio e' l'avviso). E' cosi' caldo che dal cielo casca un uovo e ci si frigge
-- sopra: "SFRIIIII!". A "99°" suona l'allarme, "SPEGNIMENTO DI EMERGENZA!", e un getto di vapore lo spara in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CHIPC = Color3.fromRGB(70, 90, 75)
	local STEEL = Color3.fromRGB(190, 195, 205)
	local HOT = Color3.fromRGB(255, 120, 30)
	local WHITE = Color3.fromRGB(250, 250, 245)
	local YOLK = Color3.fromRGB(255, 190, 40)

	local function cpu(ps, item)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cH = item.colors[1] or HOT
		local c = G.fxColor(item.fx, cH)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.4
		local chip = S.part({ size = Vector3.new(6, 0.4, 6), color = CHIPC, life = L })
		local lid = S.part({ size = Vector3.new(4, 0.3, 4), color = STEEL, mat = "Metal", life = L })
		local T = P + side * 4.2
		local tube = S.part({ shape = "Cylinder", size = Vector3.new(4, 0.6, 0.6), cf = CFrame.new(T + UP * 2.6) * CFrame.Angles(0, 0, math.pi / 2), color = WHITE, transp = 0.5, life = L })
		local bulb = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), pos = T + UP * 0.6, color = Color3.fromRGB(230, 30, 30), life = L })
		local liquid = S.part({ size = Vector3.new(0.35, 0.2, 0.35), color = Color3.fromRGB(230, 30, 30), neon = true, life = L })
		local st = { temp = 0, at = G.pos(u) }
		S.loop(function()
			if not chip.Parent then
				return false
			end
			local h = 0.2 + 3.6 * st.temp
			liquid.Size = Vector3.new(0.35, h, 0.35)
			liquid.CFrame = CFrame.new(T + UP * (0.9 + h / 2))
			chip.CFrame = CFrame.new(st.at + UP * 0.2)
			lid.CFrame = CFrame.new(st.at + UP * 0.55)
			local col = CHIPC:Lerp(c, st.temp)
			chip.Color = col
			lid.Color = STEEL:Lerp(c, st.temp * 0.8)
			return true
		end, L)
		-- il chip scivola sotto il nemico
		local from = S.ground(G.pos(u))
		S.anim(0.3, function(a)
			st.at = from:Lerp(P, S.ease.out(a))
		end)
		S.anim(2.4, function(a)
			st.temp = a
		end)
		S.warn(P, 3.8, 2.4, c)
		S.say(chip, "40°", c, 0.5)
		local temps = { { 0.6, "70°" }, { 1.3, "85°" }, { 1.9, "99°!" } }
		for i = 1, 3 do
			G.after(temps[i][1], function()
				S.show("label", T + UP * 5.5, { tx = temps[i][2], c = c, size = 0.7 + i * 0.15 })
			end, "surriscaldamento gradi")
		end
		for i = 1, 2 do
			G.after(0.7 + (i - 1) * 0.8, function()
				if u.alive then
					S.show("label", P + UP * 5, { tx = "SCOTTA!", c = c, size = 0.8 })
					S.hit(u, P, 3.8, 3 * k, { knock = 0, fx = item.fx, bag = bag })
				end
			end, "surriscaldamento scotta")
		end
		-- l'uovo che si frigge sul processore
		local egg = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.6, 1.2), color = WHITE, life = L })
		local spot = P + d * 1.8 - side * 1.2 + UP * 0.75
		S.fly(egg, spot + UP * 14, spot + UP * 0.4, 0.9, 0)
		S.seq({
			{ 0.95, function()
				if not egg.Parent then
					return
				end
				S.show("label", spot + UP * 3, { tx = "CRACK!", c = WHITE, size = 0.8 })
				egg.Size = Vector3.new(2.4, 0.15, 2.4)
				egg.Shape = Enum.PartType.Cylinder
				egg.Size = Vector3.new(0.15, 2.6, 2.6)
				egg.CFrame = CFrame.new(spot) * CFrame.Angles(0, 0, math.pi / 2)
				local y = S.part({ shape = "Ball", size = Vector3.new(1, 0.5, 1), pos = spot + UP * 0.15, color = YOLK, life = L - 1 })
				S.say(y, "SFRIIIII!", YOLK, 0.9)
				S.show("smoke", spot, { c = WHITE, n = 5, r = 1 })
			end },
			{ 2.4, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "SPEGNIMENTO DI EMERGENZA!", c = WHITE, size = 1.1 })
				S.fx("geyser", { c = WHITE, pos = P, r = 3.5 })
				S.shake(P, 0.5)
				S.hit(u, P, 4, 9 * k, { knock = 10, up = 22, fx = item.fx, bag = bag })
				st.temp = 0
				S.fade(chip, 0.6)
				S.fade(lid, 0.6)
				S.fade(tube, 0.5)
				S.fade(bulb, 0.5)
				S.remove(liquid)
			end },
		})
		G.after(1.9, function()
			S.say(T + UP * 4, "BIIIP! BIIIP!", Color3.fromRGB(255, 60, 60), 0.6)
		end, "surriscaldamento allarme")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				cpu(ps, item)
			end, "surriscaldamento")
		end,
	}
end
