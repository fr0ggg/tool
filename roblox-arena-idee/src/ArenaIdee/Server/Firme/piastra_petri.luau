-- PIASTRA DI PETRI (stella O, trap): le capsule colorate a terra restano. In piu' sotto il nemico scivola
-- una PIASTRA DI PETRI gigante: il coperchio di vetro si alza, "TOC TOC... SI BALLA!", e saltano fuori
-- quattro gelatine colorate con gli occhietti che gli ballano il trenino attorno (il cerchio e' l'avviso).
-- "UN, DUE... CHA-CHA-CHA!": a ogni CHA saltano tutte insieme verso di lui, e all'ultimo lo fanno saltare
-- in aria. Poi tornano di corsa nella piastra, si inchinano, "GRAZIE!", e il coperchio si chiude: "TAC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local EYE = Color3.fromRGB(25, 25, 30)
	local GLASS = Color3.fromRGB(205, 235, 245)
	local NB = 4

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cols = { item.colors[2] or Color3.fromRGB(150, 230, 60), item.colors[3] or Color3.fromRGB(255, 220, 60), Color3.fromRGB(255, 120, 200), Color3.fromRGB(90, 220, 255) }
			local c = G.fxColor(item.fx, cols[3])
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.4
				local dish = S.part({ shape = "Cylinder", size = Vector3.new(0.9, 9.4, 9.4), color = GLASS, mat = "Glass", transp = 0.55, life = L })
				local lid = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 9.8, 9.8), color = GLASS, mat = "Glass", transp = 0.6, life = L })
				local blobs = {}
				for i = 1, NB do
					local b = { body = S.part({ shape = "Ball", size = Vector3.new(1.9, 1.9, 1.9), color = cols[i], neon = true, transp = 0.15, life = L }), eyes = {} }
					for j = 1, 2 do
						b.eyes[j] = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = EYE, life = L })
					end
					blobs[i] = b
				end
				-- st.c = centro piastra; r = raggio del trenino; hop = salto; open = coperchio
				local st = { c = P - d * 10, r = 0, ang = 0, hop = 0, open = 0, spin = 2.5, squash = 0 }
				S.loop(function(dt, t)
					if not dish.Parent then
						return false
					end
					st.ang = st.ang + dt * st.spin
					dish.CFrame = CFrame.new(st.c + UP * 0.45) * CFrame.Angles(0, 0, math.pi / 2)
					local hinge = st.c + UP * 0.95 + d * 4.9
					lid.CFrame = CFrame.new(hinge) * CFrame.fromAxisAngle(side, st.open) * CFrame.new(-d * 4.9) * CFrame.Angles(0, 0, math.pi / 2)
					for i = 1, NB do
						local b = blobs[i]
						local a = st.ang + i * math.pi * 2 / NB
						local y = 1.2 + math.abs(math.sin(t * 8 + i)) * 1.1 * st.hop
						local p = st.c + Vector3.new(math.cos(a), 0, math.sin(a)) * st.r + UP * y
						local sq = 1 + 0.25 * math.sin(t * 16 + i) * st.hop + st.squash
						b.body.Size = Vector3.new(1.9 / sq, 1.9 * sq, 1.9 / sq)
						local toC = G.flatDir(p, P)
						if toC.Magnitude < 0.1 then
							toC = d * -1
						end
						local look = CFrame.lookAt(p, p + toC)
						for j = 1, 2 do
							local s = (j == 1) and -0.35 or 0.35
							b.eyes[j].CFrame = look * CFrame.new(s, 0.35 * sq, -0.85)
						end
						b.body.CFrame = look
					end
					return S.alive(rec)
				end, L)
				S.anim(0.3, function(a)
					st.c = (P - d * 10):Lerp(P, S.ease.out(a))
				end)
				S.seq({
					{ 0.35, function()
						S.say(P + UP * 6, "TOC TOC... SI BALLA!", cols[1], 0.8)
						S.anim(0.25, function(a)
							st.open = -1.9 * S.ease.back(a)
						end)
						S.anim(0.4, function(a)
							st.r = 3.4 * S.ease.back(a)
							st.hop = a
						end)
						S.show("glyphs", P, { tx = "♪♫", c = c, n = 8, r = 4, mode = "orbit", dur = 2 })
					end },
					{ 0.8, function()
						S.show("label", P + UP * 6, { tx = "UN, DUE...", c = cols[2], size = 0.9 })
						S.warn(P, 3.4, 1.5, c)
					end },
				})
				-- tre CHA: le gelatine saltano verso il centro e tornano
				for n = 1, 3 do
					G.after(1.25 + n * 0.3, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.22, function(a)
							st.r = 3.4 - 2.2 * math.sin(a * math.pi)
						end)
						S.show("label", P + UP * (5 + n), { tx = (n < 3) and "CHA!" or "CHA-CHA-CHA!", c = cols[n], size = 0.8 + n * 0.2 })
						G.after(0.11, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							if n < 3 then
								S.hit(u, P, 3.4, 3 * k, { knock = 3, fx = item.fx, bag = rec })
							else
								S.show("confetti", P + UP * 2, { c = cols[3], n = 14 })
								S.hit(u, P, 3.4, 6 * k, { knock = 6, up = 20, fx = item.fx, bag = rec })
							end
						end, "petri cha")
					end, "petri ballo")
				end
				S.seq({
					{ 2.4, function()
						st.hop = 0
						S.anim(0.3, function(a)
							st.r = 3.4 * (1 - a)
							st.spin = 2.5 * (1 - a)
						end)
					end },
					{ 2.7, function()
						S.say(P + UP * 5, "GRAZIE!", cols[4], 0.6)
						S.anim(0.2, function(a)
							st.squash = 0.4 * math.sin(a * math.pi)
							st.open = -1.9 * (1 - a)
						end)
					end },
					{ 2.9, function()
						S.show("label", P + UP * 4, { tx = "TAC!", c = GLASS, size = 1 })
						S.fade(dish, 0.4)
						S.fade(lid, 0.4)
						for i = 1, NB do
							S.fade(blobs[i].body, 0.3)
							S.fade(blobs[i].eyes[1], 0.3)
							S.fade(blobs[i].eyes[2], 0.3)
						end
					end },
				})
			end, "piastra_petri")
		end,
	}
end
