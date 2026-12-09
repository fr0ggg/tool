-- RASTRELLO PER FOGLIE (stella N, force): il rastrello che ti tira vicino i nemici resta. Al primo uso e poi
-- ogni tre, dietro al nemico si pianta un RASTRELLO A VENTAGLIO gigante e lo rastrella verso di te in due
-- passate, "GRAT! GRAT!", come un mucchietto di foglie. Poi le foglie gli si ammucchiano addosso: "CHE BEL
-- MUCCHIO!"... ma dentro dormiva un RICCIO, che si sveglia di colpo e salta fuori: "PUNF!", tutti in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(200, 160, 105)
	local LEAVES = { Color3.fromRGB(230, 130, 40), Color3.fromRGB(200, 70, 35), Color3.fromRGB(235, 195, 60) }
	local HOG = Color3.fromRGB(120, 85, 60)

	local function rake(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cT = item.colors[1] or Color3.fromRGB(70, 160, 70)
		local c = G.fxColor(item.fx, LEAVES[1])
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.5 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local st = { pos = P + d * 3.5, lift = 3 }
		local handle = S.part({ shape = "Cylinder", size = Vector3.new(9, 0.4, 0.4), color = WOOD, life = 3.2 })
		local bar = S.part({ size = Vector3.new(0.3, 0.3, 4.4), color = cT, life = 3.2 })
		local tines = {}
		for i = 1, 7 do
			tines[i] = S.part({ size = Vector3.new(0.15, 0.15, 2.6), color = cT, life = 3.2 })
		end
		S.loop(function()
			if not handle.Parent then
				return false
			end
			local base = CFrame.lookAt(st.pos + UP * st.lift, st.pos + UP * st.lift - side)
			handle.CFrame = CFrame.lookAt(st.pos + UP * (st.lift + 3.4) + d * 3.6, st.pos + UP * st.lift) * CFrame.new(0, 0, -0.5) * CFrame.Angles(0, math.pi / 2, 0)
			bar.CFrame = base
			for i = 1, 7 do
				local f = (i - 4) / 3
				tines[i].CFrame = base * CFrame.new(0, -0.2, f * 2.1) * CFrame.Angles(0, -f * 0.5, 0) * CFrame.new(0, 0, 0) * CFrame.Angles(math.rad(70), 0, 0) * CFrame.new(0, 0, -1.2)
			end
			return true
		end, 3.2)
		S.anim(0.3, function(a)
			st.lift = 3 * (1 - a)
		end)
		S.say(P + UP * 7, "GRAT GRAT...", cT, 0.8)
		-- due passate: ogni passata tira il nemico di qualche passo verso di te
		local function stroke(t0, from, to)
			G.after(t0, function()
				if not (u.alive and w.item == item) then
					return
				end
				S.warn(from - d * 3.5, 4, 0.55, c)
			end, "rastrello avviso")
			G.after(t0 + 0.55, function()
				if not (u.alive and w.item == item) then
					return
				end
				S.anim(0.3, function(a)
					st.pos = from:Lerp(to, S.ease.out(a))
				end)
				S.show("label", from + UP * 5, { tx = "GRAT!", c = cT })
				S.show("props", from, { mode = "wedge", c = LEAVES[1], c2 = LEAVES[3], n = 8, size = 0.5 })
				S.hit(u, from, 4.8, 3 * k, { knock = 28, fx = item.fx, bag = w })
			end, "rastrello passata")
		end
		stroke(0.05, P + d * 3.5, P - d * 1)
		G.after(0.95, function()
			st.lift = 0
			st.pos = P + d * 0.5
		end, "rastrello")
		stroke(1.0, P + d * 0.5, P - d * 4)
		-- il mucchio di foglie e il riccio che dormiva dentro
		local Q = P - d * 5
		local pile
		G.after(1.75, function()
			if not (u.alive and w.item == item) then
				return
			end
			S.fade(handle, 0.3)
			S.fade(bar, 0.3)
			for i = 1, 7 do
				S.fade(tines[i], 0.3)
			end
			S.warn(Q, 4.2, 0.8, c)
			S.say(Q + UP * 6, "CHE BEL MUCCHIO!", LEAVES[3], 0.8)
			pile = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = LEAVES[1], mat = "Grass", life = 1.4, cf = CFrame.new(Q) })
			S.anim(0.6, function(a)
				if pile.Parent then
					local s = 1 + 6 * S.ease.back(a)
					pile.Size = Vector3.new(s * 1.2, s * 0.7, s * 1.2)
					pile.CFrame = CFrame.new(Q + UP * (s * 0.2))
				end
			end)
		end, "rastrello mucchio")
		G.after(2.55, function()
			if pile then
				S.remove(pile)
			end
			if not (u.alive and w.item == item) then
				return
			end
			local hog = S.part({ shape = "Ball", size = Vector3.new(2.6, 2, 2.8), color = HOG, mat = "Fabric", life = 1.2, cf = CFrame.new(Q + UP) })
			local nose = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = Color3.fromRGB(30, 25, 25), life = 1.2, cf = CFrame.new(Q + UP + d * 1.4) })
			S.fly(hog, Q + UP, Q + UP * 6, 0.5, 2, nil, 2)
			S.fly(nose, Q + UP + d * 1.4, Q + UP * 6 + d * 1.4, 0.5, 2)
			S.say(hog, "PUNF! CHI MI SVEGLIA?", HOG, 0.9)
			S.show("props", Q + UP, { mode = "wedge", c = LEAVES[2], c2 = LEAVES[3], n = 16, size = 0.6 })
			S.show("glyphs", Q + UP * 2, { tx = "!", c = HOG, mode = "burst", n = 8 })
			S.fx("poof", { pos = Q + UP * 2, r = 4.5, c = LEAVES[3] })
			S.hit(u, Q, 4.2, 7 * k, { knock = 12, up = 30, stun = 0.5, fx = item.fx, bag = w })
		end, "rastrello riccio")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			rake(ps, item, w)
		end,
	}
end
