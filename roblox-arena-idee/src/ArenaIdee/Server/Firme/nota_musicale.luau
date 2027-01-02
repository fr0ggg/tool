-- NOTA MUSICALE (stella R, strike): la pioggia di note dal cielo resta. In piu' arrivano le ALTERAZIONI,
-- i due segni che cambiano le note. Prima il DIESIS: un "#" gigante cade di piatto attorno al nemico e lo
-- chiude nel quadratino di mezzo come in una gabbia, poi si alza: "MEZZO TONO SU!", e lui sale con lui. Poi
-- il BEMOLLE: una "b" enorme si alza sopra di lui (il cerchio e' l'avviso) e cala giu' di peso: "MEZZO TONO
-- GIU'!", e lo rimette a terra con un bel tonfo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local INK = Color3.fromRGB(25, 20, 35)
	local VIOLET = Color3.fromRGB(150, 80, 230)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cI = item.colors[1] or INK
			local cV = item.colors[2] or VIOLET
			local c = G.fxColor(item.fx, cV)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir or Vector3.new(0, 0, -1)
				end
				local L = 3.8
				local bars = {}
				for i = 1, 4 do
					bars[i] = S.part({ size = Vector3.new(0.7, 1.4, 9), color = cI, life = L })
				end
				local stem = S.part({ size = Vector3.new(0.8, 9, 0.8), color = cV, transp = 1, life = L })
				local loop = S.part({ shape = "Cylinder", size = Vector3.new(0.9, 4.6, 4.6), color = cV, transp = 1, life = L })
				local hole = S.part({ shape = "Cylinder", size = Vector3.new(1, 2.2, 2.2), color = Color3.fromRGB(245, 240, 255), transp = 1, life = L })
				-- sy: altezza del diesis; by: altezza della bemolle
				local st = { sy = 16, by = 18, spin = 0 }
				S.loop(function(dt, t)
					if not bars[1].Parent then
						return false
					end
					local C = CFrame.new(P + UP * (0.7 + st.sy)) * CFrame.Angles(0, st.spin, 0)
					-- il "#": due sbarre per verso, un po' storte come nel segno vero
					bars[1].CFrame = C * CFrame.new(-1.6, 0, 0) * CFrame.Angles(0, 0.12, 0)
					bars[2].CFrame = C * CFrame.new(1.6, 0, 0) * CFrame.Angles(0, 0.12, 0)
					bars[3].CFrame = C * CFrame.new(0, 0.1, -1.6) * CFrame.Angles(0, math.pi / 2, 0)
					bars[4].CFrame = C * CFrame.new(0, 0.1, 1.6) * CFrame.Angles(0, math.pi / 2, 0)
					-- la "b" guarda verso chi l'ha evocata: asta a sinistra, pancia in basso a destra
					local F = CFrame.lookAt(P + UP * st.by, P + UP * st.by + d)
					stem.CFrame = F * CFrame.new(-1.9, 4.5, 0)
					loop.CFrame = F * CFrame.new(0, 2.3, 0) * CFrame.Angles(0, math.pi / 2, 0)
					hole.CFrame = F * CFrame.new(0, 2.3, 0) * CFrame.Angles(0, math.pi / 2, 0)
					return S.alive(rec)
				end, L)
				S.say(P + UP * 10, "DIESIS!", cV, 0.6)
				S.warn(P, 4.5, 0.65, c)
				S.anim(0.6, function(a)
					st.sy = 16 * (1 - a * a)
					st.spin = (1 - a) * 3
				end)
				S.seq({
					{ 0.65, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.fx("thud", { pos = P, r = 4 })
						S.show("label", P + UP * 5, { tx = "#", c = cI, size = 1.6 })
						S.hit(u, P, 4.5, 3 * k, { knock = 0, stun = 0.7, fx = item.fx, bag = rec })
						S.warn(P, 4.5, 0.55, c)
					end },
					{ 1.2, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(P + UP * 9, "MEZZO TONO SU!", cV, 0.7)
						S.anim(0.3, function(a)
							st.sy = 3 * S.ease.out(a)
						end)
						S.show("sparkle", P + UP * 2, { c = cV, n = 8 })
						S.hit(u, P, 4.5, 2 * k, { knock = 0, up = 18, fx = item.fx, bag = rec })
						stem.Transparency = 0
						loop.Transparency = 0
						hole.Transparency = 0
						S.say(P + UP * 20, "BEMOLLE!", cV, 0.6)
						S.anim(0.4, function(a)
							st.by = 18 - 6 * S.ease.out(a)
						end)
						S.warn(P, 4.5, 0.9, c)
					end },
					{ 1.6, function()
						for i = 1, 4 do
							S.fade(bars[i], 0.3)
						end
					end },
					{ 2.1, function()
						S.anim(0.15, function(a)
							st.by = 12 * (1 - a * a)
						end)
					end },
					{ 2.25, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "MEZZO TONO GIU'!", c = cV, size = 1.3 })
						S.fx("crater", { pos = P, r = 4 })
						S.shake(P, 0.8)
						S.hit(u, P, 4.5, 8 * k, { knock = 10, stun = 0.5, fx = item.fx, bag = rec })
					end },
					{ 2.9, function()
						S.fade(stem, 0.4)
						S.fade(loop, 0.4)
						S.fade(hole, 0.4)
					end },
				})
			end, "nota_musicale")
		end,
	}
end
