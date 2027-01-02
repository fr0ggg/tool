-- ASPIRAFOGLIE (stella N, force): il risucchio che tira dentro foglie e nemici resta. Al primo uso e poi
-- ogni tre accanto al nemico c'e' un NANETTO DA GIARDINO di ceramica: l'aspirafoglie lo risucchia, "SLURP!",
-- ma il nanetto si incastra nella bocchetta: "BLOCCATO!". Il tubo si gonfia e trema (barra PRESSIONE)...
-- allora lo giri su SOFFIA e il nanetto parte come un tappo dritto sul nemico: "BONK!". Lui rimbalza e saluta.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local HAT = Color3.fromRGB(220, 40, 40)
	local COAT = Color3.fromRGB(60, 110, 200)
	local BEARD = Color3.fromRGB(245, 245, 245)
	local SKIN = Color3.fromRGB(245, 200, 170)

	local function gnome(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cA = item.colors[1] or Color3.fromRGB(255, 140, 30)
		local c = G.fxColor(item.fx, cA)
		local d = G.flatDir(G.pos(u), G.pos(e))
		if d.Magnitude < 0.5 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local st = { pos = S.ground(G.pos(e)) + side * 3 + UP * 0.8, spin = 0, bulge = 0 }
		local body = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.6, 1.4), color = COAT, life = 3.2 })
		local head = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = SKIN, life = 3.2 })
		local beard = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.8, 0.5), color = BEARD, life = 3.2 })
		local hat = S.part({ shape = "Wedge", size = Vector3.new(0.9, 1.3, 0.9), color = HAT, life = 3.2 })
		local nozzle = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = cA, transp = 1, life = 3.2 })
		S.loop(function()
			if not body.Parent then
				return false
			end
			local cf = CFrame.lookAt(st.pos, st.pos - d) * CFrame.Angles(st.spin, 0, 0)
			body.CFrame = cf
			head.CFrame = cf * CFrame.new(0, 1.1, 0)
			beard.CFrame = cf * CFrame.new(0, 0.8, -0.4)
			hat.CFrame = cf * CFrame.new(0, 2, 0)
			if st.bulge > 0 and u.alive then
				local n = G.pos(u) + d * 2.5 + UP * 0.5
				local s = 1.4 + st.bulge * (1.6 + math.sin(G.now() * 40) * 0.2)
				nozzle.Transparency = 0.2
				nozzle.Size = Vector3.new(s, s, s)
				nozzle.CFrame = CFrame.new(n)
			else
				nozzle.Transparency = 1
			end
			return true
		end, 3.2)
		S.say(head, "SALVE!", HAT, 0.5)
		-- risucchiato fino alla bocchetta
		G.after(0.35, function()
			if not (u.alive and w.item == item) then
				return
			end
			local from = st.pos
			S.show("label", from + UP * 3, { tx = "SLURP!", c = cA })
			S.anim(0.45, function(a)
				st.pos = from:Lerp(G.pos(u) + d * 2.5 + UP * 0.5, a * a)
				st.spin = a * 9
			end, function()
				st.bulge = 0.1
				S.say(G.pos(u) + UP * 5, "BLOCCATO!", HAT, 0.8)
				S.show("meter", G.pos(u) + d * 2 + UP * 3, { tx = "PRESSIONE", c = cA, dur = 0.7 })
				S.anim(0.7, function(a)
					st.bulge = 0.1 + 0.9 * a
					if u.alive then
						st.pos = G.pos(u) + d * 2.5 + UP * 0.5
					end
				end)
			end)
		end, "aspirafoglie slurp")
		-- avviso sul nemico, poi SOFFIA
		local P
		G.after(1.0, function()
			if not (u.alive and w.item == item) then
				return
			end
			P = S.ground(e.alive and G.pos(e) or (G.pos(u) + d * 14))
			S.warn(P, 3.2, 0.7, c)
		end, "aspirafoglie mira")
		G.after(1.7, function()
			st.bulge = 0
			if not (u.alive and w.item == item and P) then
				return
			end
			local from = st.pos
			S.say(G.pos(u) + UP * 5, "SOFFIA!", cA, 0.6)
			S.fx("cone", { c = c, dir = d, from = from, range = 6 })
			S.anim(0.25, function(a)
				st.pos = from:Lerp(P + UP * 1.5, a)
				st.spin = 9 + a * 10
			end, function()
				S.show("label", P + UP * 6, { tx = "BONK!", c = HAT, size = 1.4 })
				S.fx("pop", { c = HAT, pos = P + UP * 2, r = 3 })
				S.hit(u, P, 3.2, 8 * k, { knock = 45, up = 14, stun = 0.6, fx = item.fx, bag = w })
				local land = P - d * 3 + side * 2 + UP * 0.8
				S.anim(0.5, function(a)
					st.pos = (P + UP * 1.5):Lerp(land, a) + UP * (math.sin(a * math.pi) * 4)
					st.spin = 19 + a * 6.28 * 2 - 19 * a
				end, function()
					st.spin = 0
					S.say(head, "SALVE DI NUOVO!", HAT, 0.6)
					G.after(0.5, function()
						S.fade(body, 0.3)
						S.fade(head, 0.3)
						S.fade(beard, 0.3)
						S.fade(hat, 0.3)
					end, "nanetto via")
				end)
			end)
		end, "aspirafoglie soffia")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			gnome(ps, item, w)
		end,
	}
end
