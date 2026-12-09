-- GRAFENE (stella L, buff): l'armatura sottilissima che ti fa prendere meta' dei colpi resta. In piu' sopra il
-- nemico si stende un FOGLIO di grafene fatto di dischetti neri a nido d'ape: "UN ATOMO DI SPESSORE!". Per
-- dimostrare quanto e' forte, dal cielo ci casca sopra un ELEFANTE: "NESSUN PROBLEMA!". Il foglio non si rompe
-- ma si incurva fino a schiacciare il nemico (il cerchio e' l'avviso), poi si inclina e l'elefante scivola giu'
-- come da uno scivolo, atterrando accanto a lui: "TONF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CARBON = Color3.fromRGB(40, 42, 48)
	local SHINE = Color3.fromRGB(120, 200, 255)
	local ELE = Color3.fromRGB(150, 155, 170)
	local COLS, ROWS = 4, 3
	local H0 = 6.5

	local function hammock(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cC = item.colors[1] or CARBON
		local c = G.fxColor(item.fx, SHINE)
		G.after(0.2, function()
			if not (u.alive and u.root) then
				return
			end
			local e = S.enemy(u, 50)
			local d = e and G.flatDir(G.pos(u), G.pos(e)) or S.dir(u, ps.aim)
			if d.Magnitude < 0.1 then
				d = S.dir(u, ps.aim)
			end
			local side = Vector3.new(-d.Z, 0, d.X)
			local P = S.ground(e and G.pos(e) or (G.pos(u) + d * 14))
			local L = 3.2
			local st = { sag = 0, tilt = 0, grow = 0 }
			local discs = {}
			for r = 1, ROWS do
				for col = 1, COLS do
					local x = (col - 2.5) * 2.2 + ((r % 2 == 0) and 0.55 or 0)
					local z = (r - 2) * 1.9
					discs[#discs + 1] = { x = x, z = z, p = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 2.2, 2.2), color = cC, mat = "Metal", life = L }) }
				end
			end
			local function sheetY(x, z)
				local rr = math.min(1, (x * x + z * z) / 16)
				return H0 - st.sag * (1 - rr) + st.tilt * x
			end
			local hand = G.pos(u) + UP * 2
			S.loop(function()
				if not discs[1].p.Parent then
					return false
				end
				for i = 1, #discs do
					local dk = discs[i]
					local goal = P + side * dk.x + d * dk.z + UP * sheetY(dk.x, dk.z)
					dk.p.CFrame = CFrame.new(hand:Lerp(goal, st.grow)) * CFrame.Angles(0, 0, math.pi / 2)
				end
				return true
			end, L)
			S.anim(0.4, function(a)
				st.grow = S.ease.out(a)
			end)
			S.say(u.model, "UN ATOMO DI SPESSORE!", c, 0.7)
			S.warn(P, 3.5, 1.1, c)
			-- l'elefante: corpo, testa, proboscide, orecchie e zampe
			local ele = {
				{ S.part({ shape = "Ball", size = Vector3.new(3.2, 3.2, 3.2), color = ELE, life = L }), CFrame.new(0, 1.6, 0) },
				{ S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), color = ELE, life = L }), CFrame.new(0, 2.6, -1.8) },
				{ S.part({ shape = "Cylinder", size = Vector3.new(1.8, 0.5, 0.5), color = ELE, life = L }), CFrame.new(0, 1.8, -2.9) * CFrame.Angles(0, 0, math.pi / 2 - 0.3) },
				{ S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1.8, 1.8), color = Color3.fromRGB(230, 160, 170), life = L }), CFrame.new(1.1, 2.8, -1.6) },
				{ S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1.8, 1.8), color = Color3.fromRGB(230, 160, 170), life = L }), CFrame.new(-1.1, 2.8, -1.6) },
				{ S.part({ size = Vector3.new(0.7, 1, 0.7), color = ELE, life = L }), CFrame.new(0.8, 0.3, 0.8) },
				{ S.part({ size = Vector3.new(0.7, 1, 0.7), color = ELE, life = L }), CFrame.new(-0.8, 0.3, 0.8) },
				{ S.part({ size = Vector3.new(0.7, 1, 0.7), color = ELE, life = L }), CFrame.new(0.8, 0.3, -0.8) },
				{ S.part({ size = Vector3.new(0.7, 1, 0.7), color = ELE, life = L }), CFrame.new(-0.8, 0.3, -0.8) },
			}
			local est = { pos = P + UP * 22 }
			S.loop(function()
				if not ele[1][1].Parent then
					return false
				end
				local cf = CFrame.lookAt(est.pos, est.pos + d)
				for i = 1, #ele do
					ele[i][1].CFrame = cf * ele[i][2]
				end
				return true
			end, L)
			S.seq({
				{ 0.55, function()
					S.show("label", P + UP * 16, { tx = "UN ELEFANTE?!", c = ELE, size = 1 })
					local from = est.pos
					S.anim(0.45, function(a)
						est.pos = from:Lerp(P + UP * (H0 + 0.2), a * a)
					end)
				end },
				{ 1.0, function()
					if not u.alive then
						return
					end
					S.say(P + UP * (H0 + 5), "NESSUN PROBLEMA!", c, 0.7)
					-- il foglio si incurva fino al nemico
					S.anim(0.25, function(a)
						st.sag = 3.4 * S.ease.out(a)
						est.pos = P + UP * (H0 - st.sag + 0.2)
					end, function()
						if not u.alive then
							return
						end
						S.show("label", P + UP * 5, { tx = "STRIZZ!", c = cC, size = 1.1 })
						S.hit(u, P, 3.5, 7 * k, { knock = 3, stun = 0.6, slow = 1.5, fx = item.fx, bag = bag })
					end)
					S.warn(P + side * 4.5, 4, 1.1, c)
				end },
				{ 1.6, function()
					-- il foglio si inclina: l'elefante scivola giu' e salta accanto al nemico
					S.say(P + UP * (H0 + 3), "SCIVOLO!", ELE, 0.6)
					local from = est.pos
					local land = P + side * 4.5
					S.anim(0.4, function(a)
						st.sag = 3.4 * (1 - a)
						st.tilt = -0.5 * a
						est.pos = from:Lerp(P + side * 3.5 + UP * 3, a)
					end, function()
						local f2 = est.pos
						S.anim(0.25, function(a)
							est.pos = f2:Lerp(land, a)
						end, function()
							if not u.alive then
								return
							end
							S.show("label", land + UP * 6, { tx = "TONF!", c = ELE, size = 1.3 })
							S.fx("quake", { pos = land, r = 4 })
							S.shake(land, 0.6)
							S.hit(u, land, 4, 6 * k, { knock = 24, up = 8, fx = item.fx, bag = bag })
						end)
					end)
				end },
				{ 2.8, function()
					for i = 1, #discs do
						S.fade(discs[i].p, 0.3)
					end
					for i = 1, #ele do
						S.fade(ele[i][1], 0.3)
					end
				end },
			})
		end, "grafene")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			hammock(ps, item)
		end,
	}
end
