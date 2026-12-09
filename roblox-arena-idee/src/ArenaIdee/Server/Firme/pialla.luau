-- PIALLA (stella I, melee): le passate che rimpiccioliscono restano. Al primo colpo e poi ogni quarto per terra
-- si stende una lunga asse di legno fino al nemico e oltre, e una pialla gigante ci scivola sopra: "SHHHHK!",
-- chi ci sta sopra viene piallato e ne esce piu' basso. Dietro volano i trucioli arricciati, che alla fine
-- si arrotolano in un ricciolo enorme e gli cadono addosso come un cappello: "RICCIOLO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PLANK = Color3.fromRGB(215, 175, 120)
	local CURL = Color3.fromRGB(240, 210, 160)

	local function plane(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 35)
		local k = S.mul(item)
		local wood = item.colors[1] or PLANK
		local steel = item.colors[2] or Color3.fromRGB(185, 190, 200)
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 200, 120))
		local from = S.ground(G.pos(u))
		local P = S.ground(e and G.pos(e) or S.aim(u, ps.aim, 20))
		local d = G.flatDir(from, P)
		if d.Magnitude < 0.5 then
			d = Vector3.new(0, 0, -1)
		end
		local A = from + d * 2
		local B = P + d * 5
		local len = (B - A).Magnitude
		local board = S.part({ size = Vector3.new(4, 0.3, len), cf = S.face((A + B) / 2 + UP * 0.15, d), color = wood, mat = "WoodPlanks", life = 2.6 })
		S.warn(P, 3.5, 0.75, c)
		-- la pialla: cassetta, pomello, impugnatura e lama
		local box = S.part({ size = Vector3.new(3, 1.6, 5), color = wood, mat = "Wood", life = 2.6 })
		local knob = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = Color3.fromRGB(160, 40, 40), life = 2.6 })
		local handle = S.part({ size = Vector3.new(0.6, 1.4, 1.6), color = Color3.fromRGB(160, 40, 40), life = 2.6 })
		local edge = S.part({ size = Vector3.new(3.1, 0.2, 0.4), color = steel, mat = "Metal", life = 2.6 })
		local st = { pos = A + UP * 4 }
		S.loop(function()
			if not box.Parent then
				return false
			end
			local cf = S.face(st.pos, d)
			box.CFrame = cf * CFrame.new(0, 0.8, 0)
			knob.CFrame = cf * CFrame.new(0, 1.9, -1.6)
			handle.CFrame = cf * CFrame.new(0, 2.1, 1.4)
			edge.CFrame = cf * CFrame.new(0, 0.1, -0.6)
			return true
		end, 2.6)
		S.anim(0.3, function(a)
			st.pos = (A + UP * 4):Lerp(A + UP * 0.3, S.ease.bounce(a))
		end)
		S.say(u.model, "UNA PASSATINA!", wood, 0.7)
		local seen = {}
		local curls = {}
		G.after(0.75, function()
			if not (u.alive and box.Parent) then
				return
			end
			S.show("label", P + UP * 5, { tx = "SHHHHK!", c = c, size = 1.1 })
			local last = A + UP * 0.3
			local n = 0
			S.anim(0.6, function(a)
				st.pos = (A + UP * 0.3):Lerp(B + UP * 0.3, a)
				local hits = S.sweep(u, last, st.pos, 2.5, 6 * k, { knock = 8, fx = item.fx, bag = w }, seen)
				for j = 1, #hits do
					S.status(hits[j], "shrink", 3)
					S.show("label", G.pos(hits[j]) + UP * 4, { tx = "-10 CM!", c = CURL, size = 0.8 })
				end
				last = st.pos
				if a > n / 6 and n < 6 then
					n = n + 1
					local sh = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 1, 1), color = CURL, mat = "Wood", life = 1.4 })
					curls[#curls + 1] = sh
					local q = st.pos + UP * 1.6
					S.fly(sh, q, q - d * 2 + UP * 2 + Vector3.new(-d.Z, 0, d.X) * ((n % 2 == 0) and 1.5 or -1.5), 0.4, 1.5, nil, 3)
				end
			end, function()
				S.fade(box, 0.4)
				S.fade(knob, 0.4)
				S.fade(handle, 0.4)
				S.fade(edge, 0.4)
				S.warn(P, 3.5, 0.6, CURL)
			end)
		end, "pialla passata")
		-- il ricciolone che cade addosso
		G.after(1.95, function()
			if not u.alive then
				return
			end
			for j = 1, #curls do
				if curls[j].Parent then
					S.fly(curls[j], curls[j].Position, P + UP * 3, 0.25, 1)
				end
			end
			local big = S.part({ shape = "Cylinder", size = Vector3.new(2.4, 3.2, 3.2), color = CURL, mat = "Wood", life = 1.2 })
			S.fly(big, P + UP * 10, P + UP * 4.5, 0.3, 0, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "RICCIOLO!", c = CURL, size = 1.2 })
				S.fx("poof", { c = CURL, pos = P + UP * 3, r = 3 })
				S.hit(u, P, 3.5, 3 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = w })
				S.fade(big, 0.6)
				S.fade(board, 0.6)
			end, 4)
		end, "pialla ricciolo")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.planeBusy or 0) then
				return
			end
			w.planeBusy = G.now() + 2.6
			plane(ps, item, w)
		end,
	}
end
