-- INTERROGAZIONE (stella F, colpo dall'alto): "CHI INTERROGO OGGI...?". Un occhio di bue salta qua e la'
-- attorno al nemico ("tum... tum..."), tutti trattengono il fiato, poi si ferma su di lui: "TU!". Dal
-- cielo scende una matita gigante che gli disegna attorno un cerchio rosso, come un errore sul quaderno
-- (e' l'avviso). Chiuso il cerchio, "IMPREPARATO!": la matita si pianta di punta nel mezzo e lo stordisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 225, 90)
	local RED = Color3.fromRGB(220, 30, 40)
	local GRAPHITE = Color3.fromRGB(60, 60, 70)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local c = G.fxColor(item.fx, RED)
			local R = 4.5 * math.clamp(item.size or 1, 0.8, 1.4)
			S.say(u.model, "CHI INTERROGO OGGI...?", YELLOW, 1)
			local e, P
			-- l'occhio di bue che salta (l'ultimo salto e' sul nemico)
			for i = 1, 4 do
				G.after(0.15 + (i - 1) * 0.22, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					e = e or S.enemy(u, 45)
					local base = e and G.pos(e) or spot
					local a = i * 2.1
					local at = S.ground(base + (i < 4 and Vector3.new(math.cos(a), 0, math.sin(a)) * 5 or Vector3.new()))
					S.show("spot", at, { c = YELLOW, r = 2.5, dur = 0.25 })
					S.say(at + UP * 4, i < 4 and "tum..." or "TU!", i < 4 and Color3.new(1, 1, 1) or RED, 0.4)
					if i == 4 then
						P = at
					end
				end, "occhio di bue")
			end
			G.after(0.9, function()
				if not (S.alive(rec) and u.alive and P) then
					return
				end
				local pencil = S.model(item, { height = 6 })
				S.remove(pencil, 2.5)
				local trail = 0
				S.warn(P, R, 0.9, c)
				-- la matita gira attorno e lascia il segno rosso
				S.anim(0.9, function(a)
					if not pencil.Parent then
						return
					end
					local ang = a * math.pi * 2
					local tip = P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * R
					S.place(pencil, CFrame.new(tip + UP * 6.3) * CFrame.Angles(math.pi, ang, 0))
					if a * 10 > trail then
						trail = trail + 1
						S.part({ size = Vector3.new(0.35, 0.06, R * 0.7), cf = S.face(S.ground(tip) + UP * 0.08, Vector3.new(-math.sin(ang), 0, math.cos(ang))), color = c, neon = true, life = 1.6 })
					end
				end, function()
					if not (S.alive(rec) and u.alive and pencil.Parent) then
						S.remove(pencil)
						return
					end
					S.say(P + UP * 6, "IMPREPARATO!", RED, 1)
					S.anim(0.18, function(a)
						if pencil.Parent then
							S.place(pencil, CFrame.new(P + UP * (14 - 7.6 * a)) * CFrame.Angles(math.pi, 0, 0))
						end
					end, function()
						S.shake(P, 0.8)
						S.fx("crater", { pos = P, r = 2 })
						S.show("props", P + UP, { c = GRAPHITE, c2 = item.colors[1] or YELLOW, n = 8, mode = "wedge" })
						S.hit(u, P, R, 9 * k, { knock = 20, up = 10, stun = 1.2, fx = item.fx, bag = rec })
						S.fade(pencil, 0.6)
					end)
				end)
			end, "matita")
		end,
	}
end
