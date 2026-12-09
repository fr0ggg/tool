-- BANCO DI SCUOLA (stella R, build): la barricata di banchi resta. In piu' accanto al nemico spunta un BANCO
-- ANTICO col calamaio: la penna col pennino si intinge, "INTING!", e scrive "IN BELLA COPIA" un grande ghirigoro
-- d'inchiostro attorno a lui (il ghirigoro e' l'avviso), che appiccica e rallenta: "INCHIOSTRO FRESCO!". Poi dal
-- banco arriva il TAMPONE ASSORBENTE a dondolo per asciugarlo: dondola sopra il nemico, "TAMP!... TAMP!", e
-- all'ultima dondolata piu' forte lo catapulta in aria come un'altalena: "ASCIUGATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(150, 100, 60)
	local INK = Color3.fromRGB(35, 45, 130)
	local FEATHER = Color3.fromRGB(250, 250, 245)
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
			local c = G.fxColor(item.fx, INK)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				local side = Vector3.new(-d.Z, 0, d.X)
				local axis = UP:Cross(d)
				local Q = P - side * 7
				local L = 3.5
				local top = S.part({ size = Vector3.new(2.8, 0.3, 4.4), color = cW, mat = "Wood", life = L })
				local legA = S.part({ size = Vector3.new(2.4, 3, 0.3), color = cG, life = L })
				local legB = S.part({ size = Vector3.new(2.4, 3, 0.3), color = cG, life = L })
				local well = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 0.9, 0.9), color = INK, mat = "Glass", life = L })
				local quill = S.part({ size = Vector3.new(0.15, 0.15, 2.6), color = Color3.fromRGB(60, 50, 40), life = L })
				local plume = S.part({ size = Vector3.new(0.1, 0.7, 1.6), color = FEATHER, life = L })
				local dots = {}
				for i = 1, 10 do
					dots[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 1.5, 1.5), color = INK, transp = 1, life = L })
				end
				local roll = S.part({ shape = "Cylinder", size = Vector3.new(3.6, R * 2, R * 2), color = BLOT, mat = "Fabric", transp = 1, life = L })
				local plate = S.part({ size = Vector3.new(2.4, 0.3, 3.8), color = cW, mat = "Wood", transp = 1, life = L })
				local knob = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = cW, mat = "Wood", transp = 1, life = L })
				local function ring(i)
					local a = (i / 10) * math.pi * 2
					local o = Vector3.new(math.cos(a), 0, math.sin(a))
					return P + o * (4 + 0.7 * math.sin(a * 3)) + UP * 0.08
				end
				local st = { y = -4, pen = 0, write = -1, blot = false, by = 10, th = 0 }
				local W = Q + UP * 3.15 + d * 1.4
				S.loop(function(dt, t)
					if not top.Parent then
						return false
					end
					local B = Q + UP * st.y
					top.CFrame = CFrame.lookAt(B + UP * 3, B + UP * 3 + d)
					legA.CFrame = CFrame.lookAt(B + UP * 1.5 + d * 2, B + UP * 1.5 + d * 3)
					legB.CFrame = CFrame.lookAt(B + UP * 1.5 - d * 2, B + UP * 1.5 - d)
					local Wp = W + UP * (st.y + 0.3)
					well.CFrame = CFrame.new(Wp) * CFrame.Angles(0, 0, math.pi / 2)
					-- la punta della penna: nel calamaio, oppure sul ghirigoro che sta scrivendo
					local tipP = Wp + UP * (0.4 + st.pen)
					if st.write >= 0 then
						tipP = ring(math.min(10, st.write * 10))
					end
					quill.CFrame = CFrame.lookAt(tipP + UP * 1.2 + side * 0.4, tipP + UP * 2.4 + side * 0.8)
					plume.CFrame = quill.CFrame * CFrame.new(0, 0.2, -0.9)
					if st.blot then
						local C = P + d * (R * st.th) + UP * (R + st.by)
						local rot = CFrame.fromAxisAngle(axis, st.th)
						roll.CFrame = CFrame.new(C) * rot * CFrame.lookAt(Vector3.new(), d)
						plate.CFrame = CFrame.new(C) * rot * CFrame.new(0, R - 0.1, 0) * CFrame.lookAt(Vector3.new(), side)
						knob.CFrame = CFrame.new(C) * rot * CFrame.new(0, R + 0.5, 0)
					end
					return S.alive(rec)
				end, L)
				S.anim(0.3, function(a)
					st.y = -4 + 4 * S.ease.back(a)
				end)
				S.say(Q + UP * 6, "IN BELLA COPIA!", INK, 0.8)
				S.seq({
					{ 0.25, function()
						S.anim(0.25, function(a)
							st.pen = 1.5 * math.sin(a * math.pi)
						end)
						S.show("label", W + UP * 3, { tx = "INTING!", c = INK, size = 0.8 })
					end },
					{ 0.5, function()
						S.warn(P, 4.5, 1.05, c)
						local shown = 0
						S.anim(0.6, function(a)
							st.write = a
							while shown < math.floor(a * 10) do
								shown = shown + 1
								dots[shown].CFrame = CFrame.new(ring(shown)) * CFrame.Angles(0, 0, math.pi / 2)
								dots[shown].Transparency = 0
							end
						end, function()
							st.write = -1
						end)
					end },
					{ 1.15, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 5, { tx = "INCHIOSTRO FRESCO!", c = INK, size = 1 })
						S.hit(u, P, 4.5, 3 * k, { knock = 1, slow = 1.4, fx = item.fx, bag = rec })
						-- arriva il tampone a dondolo
						st.blot = true
						for _, p in ipairs({ roll, plate, knob }) do
							p.Transparency = 0
						end
						S.anim(0.35, function(a)
							st.by = 10 * (1 - a * a)
						end)
						S.warn(P, 3, 0.95, c)
						S.say(P + UP * 7, "TAMPONE!", BLOT, 0.6)
					end },
					{ 1.5, function()
						S.anim(0.6, function(a)
							st.th = 0.55 * math.sin(a * math.pi * 2)
						end)
					end },
					{ 1.65, function()
						if S.alive(rec) and u.alive then
							S.show("label", P + d * 1.5 + UP * 4, { tx = "TAMP!", c = BLOT, size = 0.9 })
							S.hit(u, P, 3, 3 * k, { knock = 3, fx = item.fx, bag = rec })
						end
					end },
					{ 1.95, function()
						S.show("label", P - d * 1.5 + UP * 4, { tx = "TAMP!", c = BLOT, size = 0.9 })
						S.warn(P, 3.4, 0.65, c)
					end },
					{ 2.15, function()
						S.anim(0.45, function(a)
							st.th = -0.9 * math.sin(a * math.pi * 0.5) + 0.9 * S.ease.back(math.max(0, a * 2 - 1))
						end)
					end },
					{ 2.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "ASCIUGATO!", c = BLOT, size = 1.3 })
						S.show("sparkle", P + UP * 3, { c = FEATHER, n = 8 })
						S.hit(u, P, 3.4, 8 * k, { knock = 10, up = 20, fx = item.fx, bag = rec })
						for i = 1, 10 do
							S.fade(dots[i], 0.3)
						end
					end },
					{ 3.0, function()
						for _, p in ipairs({ top, legA, legB, well, quill, plume, roll, plate, knob }) do
							S.fade(p, 0.4)
						end
					end },
				})
			end, "banco_scuola")
		end,
	}
end
