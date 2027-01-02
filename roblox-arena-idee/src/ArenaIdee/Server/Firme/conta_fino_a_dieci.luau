-- CONTA FINO A DIECI (stella O, strike): lo scoppio di pazienza resta. In piu' accanto al nemico sale un
-- RABBIOMETRO, un termometro gigante che si scalda a ogni numero: "UNO... DUE... TRE...". A meta' quasi
-- bolle ("GRRR!"), poi fai un bel respirone, "RESPIRA...", e il rosso torna giu' azzurro. A "DIECI!" sei
-- calmissimo: il tappo salta e il termometro sbuffa un lungo "FIUUU..." di vapore fresco che spinge via il
-- nemico (il cerchio avvisa) e lo lascia rilassato e lento.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WORDS = { "UNO", "DUE", "TRE", "QUATTRO", "CINQUE", "SEI", "SETTE", "OTTO", "NOVE", "DIECI!" }
	local HOT = Color3.fromRGB(235, 50, 40)
	local COOL = Color3.fromRGB(110, 200, 255)
	local GLASS = Color3.fromRGB(235, 245, 255)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local c = G.fxColor(item.fx, COOL)
			local cW = item.colors[1] or GLASS
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local T = P + side * 4.5
				local H = 7
				local L = 3.3
				local tube = S.part({ shape = "Cylinder", size = Vector3.new(H, 1.4, 1.4), color = cW, mat = "Glass", transp = 0.45, life = L })
				local bulb = S.part({ shape = "Ball", size = Vector3.new(2.4, 2.4, 2.4), color = HOT, neon = true, life = L })
				local fill = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 0.9, 0.9), color = HOT, neon = true, life = L })
				local cap = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 1.6, 1.6), color = item.colors[2] or HOT, life = L })
				-- lvl = livello del rosso (0..1), heat = colore (1 caldo, 0 fresco), rise = quanto e' uscito da terra
				local st = { lvl = 0, heat = 1, rise = 0, capOff = false }
				S.loop(function(dt, t)
					if not tube.Parent then
						return false
					end
					local base = T + UP * (-H + (H + 1.2) * st.rise)
					local shake = (st.lvl > 0.75 and st.heat > 0.6) and math.sin(t * 60) * 0.12 or 0
					local col = COOL:Lerp(HOT, st.heat)
					tube.CFrame = CFrame.new(base + UP * (H / 2) + side * shake) * CFrame.Angles(0, 0, math.pi / 2)
					bulb.CFrame = CFrame.new(base)
					bulb.Color = col
					local fh = math.max(0.2, (H - 1) * st.lvl)
					fill.Size = Vector3.new(fh, 0.9, 0.9)
					fill.CFrame = CFrame.new(base + UP * (fh / 2) + side * shake) * CFrame.Angles(0, 0, math.pi / 2)
					fill.Color = col
					if not st.capOff then
						cap.CFrame = CFrame.new(base + UP * (H + 0.2)) * CFrame.Angles(0, 0, math.pi / 2)
					end
					return S.alive(rec)
				end, L)
				S.anim(0.3, function(a)
					st.rise = S.ease.back(a)
				end)
				S.say(T + UP * 10, "CONTA FINO A DIECI...", cW, 0.8)
				-- il conto: sale fino al CINQUE, poi il respirone lo raffredda
				for i = 1, 10 do
					G.after(0.25 + (i - 1) * 0.17, function()
						if not (S.alive(rec) and tube.Parent) then
							return
						end
						S.show("label", T + UP * (9 + (i % 2) * 0.6), { tx = WORDS[i], c = COOL:Lerp(HOT, st.heat), size = i == 10 and 1.3 or 0.7 })
						local to = i <= 5 and (i / 5.5) or (0.9 - (i - 5) * 0.12)
						local from = st.lvl
						local h0 = st.heat
						local h1 = i > 5 and math.max(0, 1 - (i - 5) * 0.2) or 1
						S.anim(0.15, function(a)
							st.lvl = from + (to - from) * a
							st.heat = h0 + (h1 - h0) * a
						end)
						if i == 5 then
							S.say(tube, "GRRR!", HOT, 0.5)
						elseif i == 6 then
							S.say(T + UP * 4, "RESPIRA...", COOL, 0.8)
						end
					end, "conta numero")
				end
				S.seq({
					{ 1.25, function()
						S.warn(P, 4.5, 0.85, c)
					end },
					{ 2.1, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.capOff = true
						S.fly(cap, cap.Position, cap.Position + UP * 7 - side * 2, 0.6, 2)
						S.fade(cap, 0.6)
						S.show("label", P + UP * 7, { tx = "FIUUU...", c = COOL, size = 1.3 })
						S.show("smoke", T + UP * 8, { c = GLASS, n = 6 })
						S.show("smoke", P + UP, { c = COOL, n = 6 })
						S.fx("line", { c = COOL, from = T + UP * 7, to = P + UP * 2, w = 1.2 })
						S.hit(u, P, 4.5, 8 * k, { knock = 22, slow = 2, fx = item.fx, bag = rec })
					end },
					{ 2.8, function()
						S.anim(0.4, function(a)
							st.rise = 1 - a
						end)
						S.fade(tube, 0.4)
						S.fade(fill, 0.4)
						S.fade(bulb, 0.4)
					end },
				})
			end, "conta_fino_a_dieci")
		end,
	}
end
