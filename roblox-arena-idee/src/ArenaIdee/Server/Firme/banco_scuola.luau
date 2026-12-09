-- BANCO DI SCUOLA (stella R, build): la barricata di banchi resta. In piu' accanto al nemico spunta un BANCO
-- ANTICO col piano a ribalta: "CRIIIC...", il coperchio si alza e dal vano salta fuori un vecchio TAMPONE
-- ASSORBENTE a dondolo, quello per asciugare l'inchiostro. Fa un saltello e atterra sul nemico (il cerchio e'
-- l'avviso), "TUMP!", poi ci dondola sopra avanti e indietro, "TAMP!... TAMP!", e all'ultima dondolata, la piu'
-- forte, lo catapulta in aria come un'altalena: "ASCIUGATO!". Il coperchio del banco si richiude: "CLAC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(150, 100, 60)
	local INK = Color3.fromRGB(35, 45, 130)
	local BLOT = Color3.fromRGB(240, 170, 190)
	local R = 1.6

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cW = item.colors[1] or WOOD
			local cG = item.colors[2] or Color3.fromRGB(150, 155, 165)
			local c = G.fxColor(item.fx, BLOT)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				local side = Vector3.new(-d.Z, 0, d.X)
				local axis = UP:Cross(d)
				local hingeAxis = side:Cross(UP)
				local Q = P - side * 7
				local L = 3.5
				local box = S.part({ size = Vector3.new(2.8, 1, 4.4), color = cW, mat = "Wood", life = L })
				local lid = S.part({ size = Vector3.new(2.9, 0.25, 4.5), color = cW, mat = "Wood", life = L })
				local legA = S.part({ size = Vector3.new(2.4, 2.5, 0.3), color = cG, life = L })
				local legB = S.part({ size = Vector3.new(2.4, 2.5, 0.3), color = cG, life = L })
				local well = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 0.7, 0.7), color = INK, mat = "Glass", life = L })
				local roll = S.part({ shape = "Cylinder", size = Vector3.new(3.6, R * 2, R * 2), color = BLOT, mat = "Fabric", life = L })
				local plate = S.part({ size = Vector3.new(2.4, 0.3, 3.8), color = cW, mat = "Wood", life = L })
				local knob = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = cW, mat = "Wood", life = L })
				local st = { y = -4, lid = 0, bpos = Q + UP * 1.2, th = 0 }
				S.loop(function()
					if not box.Parent then
						return false
					end
					local B = Q + UP * st.y
					box.CFrame = CFrame.lookAt(B + UP * 3, B + UP * 3 + d)
					local H = B + UP * 3.55 - side * 1.4
					lid.CFrame = CFrame.new(H) * CFrame.fromAxisAngle(hingeAxis, st.lid) * CFrame.new(side * 1.45) * CFrame.lookAt(Vector3.new(), d)
					legA.CFrame = CFrame.lookAt(B + UP * 1.25 + d * 2, B + UP * 1.25 + d * 3)
					legB.CFrame = CFrame.lookAt(B + UP * 1.25 - d * 2, B + UP * 1.25 - d)
					well.CFrame = lid.CFrame * CFrame.new(0.8, 0.25, -1.6) * CFrame.Angles(0, 0, math.pi / 2)
					local C = st.bpos + d * (R * st.th) + UP * R
					local rot = CFrame.fromAxisAngle(axis, st.th)
					roll.CFrame = CFrame.new(C) * rot * CFrame.lookAt(Vector3.new(), d)
					plate.CFrame = CFrame.new(C) * rot * CFrame.new(0, R - 0.1, 0) * CFrame.lookAt(Vector3.new(), side)
					knob.CFrame = CFrame.new(C) * rot * CFrame.new(0, R + 0.5, 0)
					return S.alive(rec)
				end, L)
				S.anim(0.3, function(a)
					st.y = -4 + 4 * S.ease.back(a)
				end)
				S.say(Q + UP * 6.5, "CRIIIC...", cW, 0.6)
				S.seq({
					{ 0.3, function()
						S.anim(0.25, function(a)
							st.lid = 1.4 * S.ease.out(a)
						end)
						S.warn(P, 3, 0.95, c)
						S.say(Q + UP * 6.5, "TAMPONE!", BLOT, 0.7)
					end },
					{ 0.55, function()
						local from = Q + UP * 2.5
						S.anim(0.7, function(a)
							st.bpos = from:Lerp(P, a) + UP * (7 * 4 * a * (1 - a))
							st.th = a * math.pi * 2
						end, function()
							st.th = 0
							st.bpos = P
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 5, { tx = "TUMP!", c = BLOT, size = 1 })
							S.fx("thud", { pos = P, r = 3 })
							S.hit(u, P, 3, 4 * k, { knock = 2, stun = 0.6, fx = item.fx, bag = rec })
							S.warn(P, 3, 0.6, c)
						end)
					end },
					{ 1.4, function()
						S.anim(0.6, function(a)
							st.th = 0.55 * math.sin(a * math.pi * 2)
						end)
						S.anim(0.25, function(a)
							st.lid = 1.4 * (1 - a)
						end, function()
							S.show("label", Q + UP * 5, { tx = "CLAC!", c = cW, size = 0.8 })
						end)
					end },
					{ 1.55, function()
						if S.alive(rec) and u.alive then
							S.show("label", P + d * 1.5 + UP * 4, { tx = "TAMP!", c = BLOT, size = 0.9 })
							S.hit(u, P, 3, 3 * k, { knock = 3, fx = item.fx, bag = rec })
						end
					end },
					{ 1.85, function()
						S.show("label", P - d * 1.5 + UP * 4, { tx = "TAMP!", c = BLOT, size = 0.9 })
						S.warn(P, 3.4, 0.65, c)
					end },
					{ 2.05, function()
						S.anim(0.45, function(a)
							st.th = -0.9 * math.sin(math.min(1, a * 2) * math.pi * 0.5) + 0.9 * S.ease.back(math.max(0, a * 2 - 1))
						end)
					end },
					{ 2.5, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "ASCIUGATO!", c = BLOT, size = 1.3 })
						S.show("sparkle", P + UP * 3, { c = Color3.new(1, 1, 1), n = 8 })
						S.hit(u, P, 3.4, 8 * k, { knock = 10, up = 20, fx = item.fx, bag = rec })
					end },
					{ 2.95, function()
						for _, p in ipairs({ box, lid, legA, legB, well, roll, plate, knob }) do
							S.fade(p, 0.4)
						end
					end },
				})
			end, "banco_scuola")
		end,
	}
end
