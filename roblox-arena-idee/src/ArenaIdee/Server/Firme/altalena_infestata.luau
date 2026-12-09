-- ALTALENA INFESTATA (stella L, trap): le altalene che cigolano e lanciano in cielo restano. In piu'
-- un'altalena fantasma si monta da sola proprio attorno al nemico, "CIIIC... CIOOC...", con un fantasmino
-- buffo seduto sopra che ridacchia "IIH IIH!". Il seggiolino dondola sempre piu' forte e a ogni passaggio
-- spazza il cerchio sotto di lui: "UNO!", "DUE!"... e al "TREEE!" lo scaraventa in alto. Poi il
-- fantasmino fa il giro completo attorno alla sbarra, "WHEEE!", e l'altalena svanisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GHOST = Color3.fromRGB(240, 248, 255)
	local BLACK = Color3.fromRGB(20, 20, 25)
	local H = 7

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cR = item.colors[1] or Color3.fromRGB(150, 80, 50)
			local cG = item.colors[2] or Color3.fromRGB(80, 80, 90)
			local c = G.fxColor(item.fx, Color3.fromRGB(170, 230, 255))
			local L = 4.1
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (spot + dir * 10))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local T = P + UP * (H + 0.6)
				local all = {}
				for s = -1, 1, 2 do
					all[#all + 1] = S.part({ size = Vector3.new(0.6, H + 1, 0.6), color = cG, mat = "Metal", life = L, cf = CFrame.new(P + side * s * 3.5 + UP * ((H + 1) / 2)) })
				end
				all[#all + 1] = S.part({ shape = "Cylinder", size = Vector3.new(7.6, 0.6, 0.6), color = cG, mat = "Metal", life = L, cf = CFrame.lookAt(T, T + d) * CFrame.Angles(0, math.pi / 2, 0) })
				local chL = S.part({ size = Vector3.new(0.15, H - 0.6, 0.15), color = cR, mat = "Metal", life = L })
				local chR = S.part({ size = Vector3.new(0.15, H - 0.6, 0.15), color = cR, mat = "Metal", life = L })
				local seat = S.part({ size = Vector3.new(2.6, 0.3, 1.2), color = cR, mat = "Wood", life = L })
				local gh = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.6, 1.3), color = GHOST, transp = 0.15, life = L })
				local e1 = S.part({ shape = "Ball", size = Vector3.new(0.25, 0.4, 0.15), color = BLACK, life = L })
				local e2 = S.part({ shape = "Ball", size = Vector3.new(0.25, 0.4, 0.15), color = BLACK, life = L })
				for _, p in ipairs({ chL, chR, seat, gh, e1, e2 }) do
					all[#all + 1] = p
				end
				S.fx("build", { c = cR, pos = P, r = 4 })
				S.say(T, "CIIIC... CIOOC...", cR, 1)
				local st = { ang = 0, amp = 0.35, loopA = nil }
				local base = CFrame.lookAt(T, T + d)
				S.loop(function(dt, t)
					if not (S.alive(rec) and seat.Parent) then
						return false
					end
					local ang = st.loopA or (st.amp * math.sin(t * math.pi / 0.6))
					local cf = base * CFrame.Angles(ang, 0, 0)
					local sp = cf * CFrame.new(0, -(H - 0.3), 0)
					seat.CFrame = sp
					chL.CFrame = cf * CFrame.new(-1.2, -(H - 0.6) / 2, 0)
					chR.CFrame = cf * CFrame.new(1.2, -(H - 0.6) / 2, 0)
					gh.CFrame = sp * CFrame.new(0, 0.95, 0)
					e1.CFrame = sp * CFrame.new(-0.25, 1.15, 0.6)
					e2.CFrame = sp * CFrame.new(0.25, 1.15, 0.6)
					return true
				end, L)
				S.anim(1.9, function(a)
					st.amp = 0.35 + a * 0.75
				end)
				G.after(0.4, function()
					if gh.Parent then
						S.say(gh, "IIH IIH!", GHOST, 0.8)
					end
				end, "altalena ride")
				-- passaggi del seggiolino sul nemico (zeri del dondolio: 0.6, 1.2, 1.8 s dopo l'inizio)
				local swings = {
					{ 0.6, 3, 3, { knock = 8, up = 6, fx = item.fx, bag = rec }, "UNO!" },
					{ 1.2, 3, 3, { knock = 8, up = 6, fx = item.fx, bag = rec }, "DUE!" },
					{ 1.8, 3.5, 8, { knock = 12, up = 28, fx = item.fx, bag = rec }, "TREEE!" },
				}
				for i = 1, 3 do
					local sw = swings[i]
					G.after(sw[1] - 0.55, function()
						if S.alive(rec) then
							S.warn(P, sw[2], 0.55, (i == 3) and Color3.fromRGB(255, 120, 90) or c)
						end
					end, "altalena avviso")
					G.after(sw[1], function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 5, { tx = sw[5], c = cR, size = (i == 3) and 1.4 or 1 })
						S.fx("cone", { c = c, dir = d, from = P, range = 4 })
						S.hit(u, P, sw[2], sw[3] * k, sw[4])
					end, "altalena passaggio")
				end
				G.after(2.1, function()
					if not (S.alive(rec) and gh.Parent) then
						return
					end
					S.say(gh, "WHEEE!", GHOST, 0.8)
					local a0 = st.amp * math.sin(2.1 * math.pi / 0.6)
					S.anim(0.8, function(a)
						st.loopA = a0 + a * math.pi * 2
					end, function()
						st.loopA = 0
					end)
				end, "altalena giro")
				G.after(3.3, function()
					S.fx("poof", { c = GHOST, pos = P + UP * 3, r = 4 })
					for i = 1, #all do
						if all[i].Parent then
							S.fade(all[i], 0.5)
						end
					end
				end, "altalena via")
			end, "altalena infestata")
		end,
	}
end
