-- GELATERIA (stella H, aura): l'ondata gelata resta. In piu' ai due lati del nemico spuntano da terra due
-- BISCOTTI-CIALDA giganti, dritti come pareti: "PANINO GELATO!". Dall'alto scende il rubinetto della gelateria
-- e riempie lo spazio in mezzo con due gusti, nemico compreso (il cerchio e' l'avviso), che resta impastato.
-- Poi i due biscotti si chiudono di scatto: "STRIZZA!", il gelato schizza fuori dai lati e lui resta gelato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DEF = { Color3.fromRGB(255, 160, 190), Color3.fromRGB(150, 235, 190), Color3.fromRGB(250, 235, 180) }
	local BISC = Color3.fromRGB(120, 75, 45)
	local STEEL = Color3.fromRGB(200, 205, 215)

	local function sandwich(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 60)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or DEF[1]
		local c2 = item.colors[2] or DEF[2]
		local c = G.fxColor(item.fx, Color3.fromRGB(190, 240, 255))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3
		local wA = S.part({ size = Vector3.new(0.6, 5, 5.5), color = BISC, mat = "Wood", life = L })
		local wB = S.part({ size = Vector3.new(0.6, 5, 5.5), color = BISC, mat = "Wood", life = L })
		local g1 = S.part({ size = Vector3.new(1, 1, 1), color = c1, mat = "Sand", transp = 1, life = L })
		local g2 = S.part({ size = Vector3.new(1, 1, 1), color = c2, mat = "Sand", transp = 1, life = L })
		local tap = S.part({ shape = "Cylinder", size = Vector3.new(3, 1.2, 1.2), color = STEEL, mat = "Metal", life = L })
		-- gap: mezza distanza fra i biscotti; rise: quanto sono usciti; fill: altezza del gelato; tapY: rubinetto
		local st = { gap = 3, rise = 0, fill = 0, tapY = 20 }
		local F = S.face(P, d)
		S.loop(function()
			if not wA.Parent then
				return false
			end
			local y = -2.5 + 5 * st.rise
			wA.CFrame = F * CFrame.new(-st.gap, y, 0)
			wB.CFrame = F * CFrame.new(st.gap, y, 0)
			local w = st.gap * 2 - 0.6
			local h1 = math.min(st.fill, 2.2)
			local h2 = math.max(0, st.fill - 2.2)
			g1.Size = Vector3.new(w, math.max(0.05, h1), 5.2 + (3 - st.gap) * 1.5)
			g1.CFrame = F * CFrame.new(0, h1 / 2, 0)
			g2.Size = Vector3.new(w, math.max(0.05, h2), 5.2 + (3 - st.gap) * 1.5)
			g2.CFrame = F * CFrame.new(0, h1 + h2 / 2, 0)
			tap.CFrame = CFrame.new(P + UP * st.tapY) * CFrame.Angles(0, 0, math.pi / 2)
			return true
		end, L)
		S.say(P + UP * 6, "PANINO GELATO!", BISC, 0.7)
		S.anim(0.35, function(a)
			st.rise = S.ease.back(a)
		end)
		S.warn(P, 3, 1.0, c1)
		S.seq({
			{ 0.25, function()
				S.anim(0.3, function(a)
					st.tapY = 20 - 13 * S.ease.out(a)
				end)
			end },
			{ 0.55, function()
				g1.Transparency = 0
				g2.Transparency = 0
				S.say(tap, "UN GUSTO... DUE GUSTI!", c2, 0.7)
				S.anim(0.5, function(a)
					st.fill = 4.2 * a
				end)
			end },
			{ 1.05, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "SPLOF!", c = c1, size = 0.9 })
				S.hit(u, P, 3, 4 * k, { knock = 0, slow = 2, fx = item.fx, bag = bag })
				S.warn(P, 4.5, 0.7, c)
				S.anim(0.3, function(a)
					st.tapY = 7 + 15 * a
				end)
				S.anim(0.6, function(a)
					st.gap = 3 + math.sin(a * math.pi * 4) * 0.15
				end)
			end },
			{ 1.75, function()
				if not u.alive then
					return
				end
				S.anim(0.15, function(a)
					st.gap = 3 - 2.2 * a
				end)
				S.show("label", P + UP * 8, { tx = "STRIZZA!", c = c2, size = 1.3 })
				S.show("props", P + UP + d * 3, { mode = "ball", c = c1, c2 = c2, n = 8, r = 5, size = 0.5 })
				S.show("props", P + UP - d * 3, { mode = "ball", c = c2, c2 = c1, n = 8, r = 5, size = 0.5 })
				S.fx("nova", { c = c, pos = P, r = 4.5 })
				S.hit(u, P, 4.5, 9 * k, { knock = 16, up = 6, freeze = 1, fx = item.fx, bag = bag })
			end },
			{ 2.35, function()
				S.anim(0.3, function(a)
					st.gap = 0.8 + 2.5 * a
					st.rise = 1 - a
				end)
				S.fade(g1, 0.4)
				S.fade(g2, 0.4)
				S.fade(tap, 0.4)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			sandwich(ps, item)
		end,
	}
end
