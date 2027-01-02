-- GIRABACCHINO (stella Q, beam): il raggio lento che rallenta resta. In piu' davanti al nemico spunta una
-- grossa BOTTE di legno piena d'acqua piovana, e dietro la botte il vecchio trapano a manovella comincia a
-- bucarla piano piano: "CRIIK... CRIIK...". La botte si gonfia e trema, la striscia per terra e' l'avviso...
-- "SPILLATO!": la punta esce dall'altra parte e un getto d'acqua fortissimo travolge il nemico e lo lascia
-- fradicio e lento. Alla fine la botte, vuota, fa "GLU GLU".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(160, 110, 60)
	local IRON = Color3.fromRGB(105, 110, 120)
	local WATER = Color3.fromRGB(110, 180, 245)

	local function tap(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.bucoT = G.now() + 4
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or WOOD
		local cI = item.colors[2] or IRON
		local c = G.fxColor(item.fx, WATER)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local B = P - d * 6
		local R = 2.2
		local L = 3
		local V = CFrame.Angles(0, 0, math.pi / 2)
		local barrel = S.part({ shape = "Cylinder", size = Vector3.new(4.4, 4.4, 4.4), color = cW, mat = "Wood", life = L })
		local hoops = {}
		for i = 1, 2 do
			hoops[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 4.7, 4.7), color = cI, mat = "Metal", life = L })
		end
		local bit = S.part({ shape = "Cylinder", size = Vector3.new(3, 0.45, 0.45), color = cI, mat = "Metal", life = L })
		local arm = S.part({ size = Vector3.new(0.4, 2.4, 0.4), color = cI, mat = "Metal", life = L })
		local handle = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 0.8, 0.8), color = cW, mat = "Wood", life = L })
		local knob = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = cW, mat = "Wood", life = L })
		-- g = botte che esce; x = quanto e' entrata la punta; rot = giro manovella; bulge = gonfiore
		local st = { g = 0, x = 0, rot = 0, rate = 0, bulge = 0 }
		local axis = CFrame.lookAt(B + UP * 2.2, B + UP * 2.2 + d)
		S.loop(function(dt, t)
			if not barrel.Parent then
				return false
			end
			st.rot = st.rot + dt * st.rate
			local wob = 1 + st.bulge * (0.08 + 0.05 * math.sin(t * 40))
			local h = 4.4 * st.g
			barrel.Size = Vector3.new(math.max(0.2, h), 4.4 * wob, 4.4 * wob)
			barrel.CFrame = CFrame.new(B + UP * (h / 2)) * V
			for i = 1, 2 do
				hoops[i].Size = Vector3.new(0.4, 4.7 * wob, 4.7 * wob)
				hoops[i].CFrame = CFrame.new(B + UP * (h * ((i == 1) and 0.2 or 0.8))) * V
			end
			local tip = axis * CFrame.new(0, 0, R + 1.6 - st.x)
			bit.CFrame = tip * CFrame.new(0, 0, 1.5) * CFrame.Angles(0, math.pi / 2, 0)
			local crank = tip * CFrame.new(0, 0, 3) * CFrame.Angles(0, 0, st.rot)
			arm.CFrame = crank * CFrame.new(0, 1.2, 0)
			handle.CFrame = crank * CFrame.new(0, 2.4, 0.8) * CFrame.Angles(0, math.pi / 2, 0)
			knob.CFrame = tip * CFrame.new(0, 0, 4.3)
			return true
		end, L)
		S.say(u.model, "PIANO PIANO...", cW, 0.7)
		S.anim(0.3, function(a)
			st.g = S.ease.back(a)
		end, function()
			S.fx("thud", { pos = B, r = 2 })
		end)
		S.seq({
			{ 0.35, function()
				S.say(B + UP * 7, "CRIIK... CRIIK...", cW, 1)
				st.rate = 4
				S.anim(1.1, function(a)
					st.x = 1.6 * a
					st.bulge = a
				end)
			end },
			{ 0.6, function()
				local A = B + d * R
				local Z = B + d * 13
				S.part({ size = Vector3.new(3.4, 0.1, 11), cf = CFrame.lookAt((A + Z) / 2 + UP * 0.1, Z + UP * 0.1), color = c, neon = true, transp = 0.6, life = 1.4 })
				S.warn(P, 3, 0.9, c)
			end },
			{ 1.5, function()
				st.rate = 18
				st.bulge = 0.3
				if not u.alive then
					return
				end
				local A = B + d * R + UP * 2
				local Z = B + d * 13 + UP * 2
				local jet = S.part({ shape = "Cylinder", size = Vector3.new(11, 1.4, 1.4), color = WATER, mat = "Glass", transp = 0.3, life = 1 })
				S.anim(0.8, function(a)
					if jet.Parent then
						local th = 1.4 * (1 - a * 0.6)
						jet.Size = Vector3.new(11, th, th)
						jet.CFrame = CFrame.lookAt((A + Z) / 2, Z) * CFrame.Angles(0, math.pi / 2, 0)
					end
				end)
				S.fade(jet, 0.9)
				S.show("label", P + UP * 6, { tx = "SPILLATO!", c = WATER, size = 1.3 })
				S.show("smoke", P + UP, { c = WATER, n = 6 })
				S.sweep(u, A, Z, 2.4, 9 * k, { knock = 26, up = 6, slow = 2.5, fx = item.fx, bag = bag }, {})
			end },
			{ 2.3, function()
				st.rate = 0
				S.say(B + UP * 5, "GLU GLU", WATER, 0.5)
				S.anim(0.4, function(a)
					st.g = 1 - a * 0.5
				end)
			end },
			{ 2.6, function()
				local all = { barrel, hoops[1], hoops[2], bit, arm, handle, knob }
				for i = 1, #all do
					S.fade(all[i], 0.3)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or G.now() < (w.bucoT or 0) then
				return
			end
			tap(ps, item, w)
		end,
	}
end
