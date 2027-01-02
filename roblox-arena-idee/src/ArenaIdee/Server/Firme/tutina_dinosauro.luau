-- TUTINA DA DINOSAURO (stella Q, transform): chiudi la zip e diventi un dinosauro che morde, come sempre.
-- In piu' accanto al nemico cade dal cielo un UOVO DI PELUCHE gigante, a pois, "PUF!" (il cerchio avvisa).
-- L'uovo dondola, "CRIC... CRIC...", si apre e salta fuori un dinosauro cucciolo con la sua tutina in
-- miniatura: "ECCOMI!". Prova a ruggire ma gli esce un "rawr..." piccolino. Prende fiato (il cerchio
-- grande avvisa)... e "RAAAWR!": un ruggito enorme che spinge via tutti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(90, 190, 90)
	local YELLOW = Color3.fromRGB(255, 220, 70)
	local SHELL = Color3.fromRGB(250, 245, 230)
	local DARK = Color3.fromRGB(30, 30, 30)

	local function go(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or GREEN
		local cY = item.colors[2] or YELLOW
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local E = P + side * 3
		local L = 3.1
		local egg = S.part({ shape = "Ball", size = Vector3.new(4.4, 4.4, 4.4), color = SHELL, mat = "Fabric", life = L })
		local dots = {}
		for i = 1, 3 do
			dots[i] = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = cG, mat = "Fabric", life = L })
		end
		-- st.y = altezza dell'uovo, st.rock = dondolio, st.egg = uovo intero (true) o schiuso
		local st = { y = 16, rock = 0, egg = true }
		S.loop(function()
			if not (egg.Parent and st.egg) then
				return false
			end
			local cf = CFrame.new(E + UP * (2.2 + st.y)) * CFrame.fromAxisAngle(d, st.rock)
			egg.CFrame = cf
			for i = 1, 3 do
				local a = i * 2.1
				dots[i].CFrame = cf * CFrame.new(math.cos(a) * 2, (i - 2) * 0.9, math.sin(a) * 2)
			end
			return true
		end, L)
		S.say(G.pos(u) + UP * 5, "UOVO IN ARRIVO!", cY, 0.6)
		S.warn(E, 3.5, 0.55, c)
		S.anim(0.55, function(a)
			st.y = 16 * (1 - a * a)
		end, function()
			if not u.alive then
				return
			end
			S.show("label", E + UP * 6, { tx = "PUF!", c = SHELL, size = 1 })
			S.fx("poof", { c = SHELL, pos = E, r = 3 })
			S.hit(u, E, 3.5, 3 * k, { knock = 6, fx = item.fx, bag = bag })
		end)
		S.seq({
			{ 0.6, function()
				S.say(E + UP * 6, "CRIC... CRIC...", cY, 0.7)
				S.anim(0.75, function(a)
					st.rock = math.sin(a * math.pi * 6) * 0.35 * a
				end)
			end },
			{ 1.4, function()
				if not (u.alive and egg.Parent) then
					return
				end
				st.egg = false
				for i = 1, 3 do
					S.remove(dots[i])
				end
				S.remove(egg)
				S.show("props", E + UP * 2, { mode = "wedge", c = SHELL, c2 = cG, n = 8 })
				-- il cucciolo con la tutina in miniatura
				local base = S.face(E, -side)
				local bits = {
					S.part({ shape = "Ball", size = Vector3.new(2.2, 2.2, 2.2), color = cG, mat = "Fabric", life = 1.7, cf = base * CFrame.new(0, 1.1, 0) }),
					S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = cG, mat = "Fabric", life = 1.7, cf = base * CFrame.new(0, 2.6, -0.4) }),
					S.part({ size = Vector3.new(0.9, 0.6, 0.9), color = cG, mat = "Fabric", life = 1.7, cf = base * CFrame.new(0, 2.4, -1.2) }),
					S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = DARK, life = 1.7, cf = base * CFrame.new(0.4, 2.9, -1.1) }),
					S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = DARK, life = 1.7, cf = base * CFrame.new(-0.4, 2.9, -1.1) }),
					S.part({ shape = "Wedge", size = Vector3.new(0.3, 0.8, 1), color = cY, life = 1.7, cf = base * CFrame.new(0, 3.5, 0) }),
				}
				S.say(bits[2], "ECCOMI!", cY, 0.5)
				G.after(0.4, function()
					S.say(bits[2], "rawr...", cY, 0.4)
					S.warn(E, 7, 0.65, c)
				end, "tutina rawr")
				G.after(1.3, function()
					for i = 1, #bits do
						if bits[i].Parent then
							S.fade(bits[i], 0.35)
						end
					end
				end, "tutina via")
			end },
			{ 2.45, function()
				if not u.alive then
					return
				end
				S.show("label", E + UP * 8, { tx = "RAAAWR!", c = cG, size = 1.6 })
				S.show("ring", E + UP * 2, { c = cY, r = 8 })
				S.shake(E, 1)
				local _, list = S.hit(u, E, 7, 10 * k, { knock = 32, up = 8, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1.4, 1, u)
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
			G.after(0.2, function()
				go(ps, item)
			end, "tutina_dinosauro")
		end,
	}
end
