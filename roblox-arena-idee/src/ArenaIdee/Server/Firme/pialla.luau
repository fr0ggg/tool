-- PIALLA (stella I, melee): le passate che rimpiccioliscono restano. Al primo colpo e poi ogni quarto per terra
-- si stende una lunga asse di legno fino al nemico, e una pialla gigante ci scivola sopra: "SHHHHK!", chi ci
-- sta sopra viene piallato e ne esce piu' basso. Ma poco piu' avanti c'e' un NODO scuro nel legno: la pialla
-- ci sbatte contro, "TONK! UN NODO!", l'asse trema tutta e da' uno scossone che lancia in aria il nemico,
-- mentre il nodo schizza fuori dall'asse e vola via. "LEGNO TESTARDO!".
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
		-- il nodo scuro nel legno, poco oltre il nemico
		local K = P + d * 2.2
		local knot = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 1.4, 1.4), color = Color3.fromRGB(95, 60, 35), mat = "Wood", life = 2.6, cf = CFrame.new(K + UP * 0.32) * CFrame.Angles(0, 0, math.pi / 2) })
		local seen = {}
		G.after(0.75, function()
			if not (u.alive and box.Parent) then
				return
			end
			S.show("label", P + UP * 5, { tx = "SHHHHK!", c = c, size = 1.1 })
			local last = A + UP * 0.3
			local n = 0
			local stop = K - d * 2.5 + UP * 0.3
			S.anim(0.5, function(a)
				st.pos = (A + UP * 0.3):Lerp(stop, a)
				local hits = S.sweep(u, last, st.pos, 2.5, 6 * k, { knock = 4, fx = item.fx, bag = w }, seen)
				for j = 1, #hits do
					S.status(hits[j], "shrink", 3)
					S.show("label", G.pos(hits[j]) + UP * 4, { tx = "-10 CM!", c = CURL, size = 0.8 })
				end
				last = st.pos
				if a > n / 4 and n < 4 then
					n = n + 1
					local sh = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 1, 1), color = CURL, mat = "Wood", life = 0.9 })
					local q = st.pos + UP * 1.6
					S.fly(sh, q, q - d * 2 + UP * 2 + Vector3.new(-d.Z, 0, d.X) * ((n % 2 == 0) and 1.5 or -1.5), 0.4, 1.5, nil, 3)
				end
			end, function()
				if not u.alive then
					return
				end
				-- la pialla sbatte contro il nodo e si incastra
				S.show("label", K + UP * 5, { tx = "TONK! UN NODO!", c = Color3.fromRGB(95, 60, 35), size = 1.1 })
				S.shake(K, 0.5)
				S.warn(P, 3.5, 0.6, c)
				local b0 = board.CFrame
				S.anim(0.5, function(a)
					st.pos = stop + UP * math.abs(math.sin(a * 30)) * 0.4 * (1 - a)
					board.CFrame = b0 * CFrame.new(0, math.sin(a * 40) * 0.2 * (1 - a), 0)
				end)
			end)
		end, "pialla passata")
		-- il legno da' lo scossone e il nodo salta fuori
		G.after(1.85, function()
			if not u.alive then
				return
			end
			S.show("label", P + UP * 6, { tx = "SBANG!", c = CURL, size = 1.2 })
			S.fx("thud", { pos = P, r = 3.5 })
			S.hit(u, P, 3.5, 5 * k, { knock = 10, up = 16, fx = item.fx, bag = w })
			if knot.Parent then
				S.fly(knot, K + UP * 0.3, K + d * 6 + UP * 0.3, 0.5, 5, function()
					S.fade(knot, 0.3)
				end, 4)
			end
			S.fade(box, 0.4)
			S.fade(knob, 0.4)
			S.fade(handle, 0.4)
			S.fade(edge, 0.4)
			S.fade(board, 0.5)
			S.say(u.model, "LEGNO TESTARDO!", wood, 0.7)
		end, "pialla nodo")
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
