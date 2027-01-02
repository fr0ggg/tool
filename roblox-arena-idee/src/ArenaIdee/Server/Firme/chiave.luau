-- CHIAVE (stella S, move): apri la porta invisibile e ricompari piu' in la', come sempre. In piu' sotto i
-- piedi del nemico si disegna una BOTOLA di legno col buco della serratura (e' l'avviso) e dal cielo cala
-- una chiavona d'oro che ci si pianta dritta: "TUNK!". Un giro, "CLIC...", e la botola sobbalza; due giri,
-- "CLIC...", e sobbalza di piu'. Al terzo giro "SBLOCCATO!": l'anta scatta su come una catapulta e lo
-- spara in aria. Poi la chiave salta fuori dalla toppa e torna da te volteggiando: "CHIAVE MIA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(150, 100, 60)
	local DARK = Color3.fromRGB(95, 60, 35)
	local GOLD = Color3.fromRGB(240, 195, 70)
	local HALF = 3.5

	local function unlock(ps, item)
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
		local cK = item.colors[1] or GOLD
		local c = G.fxColor(item.fx, cK)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local L = 3.6
		local panel = S.part({ size = Vector3.new(HALF * 2, 0.3, HALF * 2), color = WOOD, mat = "WoodPlanks", life = L })
		local strip1 = S.part({ size = Vector3.new(HALF * 2, 0.35, 0.5), color = DARK, mat = "Wood", life = L })
		local strip2 = S.part({ size = Vector3.new(HALF * 2, 0.35, 0.5), color = DARK, mat = "Wood", life = L })
		local plate = S.part({ size = Vector3.new(1.2, 0.4, 1.6), color = cK, mat = "Metal", life = L })
		local shaft = S.part({ size = Vector3.new(0.45, 3, 0.45), color = cK, mat = "Metal", life = L })
		local collar = S.part({ size = Vector3.new(1, 0.3, 1), color = cK, mat = "Metal", life = L })
		local bow = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 2.4, 2.4), color = cK, mat = "Metal", life = L })
		local eye = S.part({ shape = "Cylinder", size = Vector3.new(0.45, 1.1, 1.1), color = DARK, life = L })
		local st = { hop = 0, ang = 0, ky = 14, kr = 0, free = nil, grow = 0 }
		S.loop(function(dt, t)
			if not panel.Parent then
				return false
			end
			local s = math.max(0.05, st.grow)
			local base = S.face(P + UP * (0.15 + st.hop), d)
			local PC = base * CFrame.new(0, 0, HALF) * CFrame.Angles(st.ang, 0, 0) * CFrame.new(0, 0, -HALF)
			panel.Size = Vector3.new(HALF * 2 * s, 0.3, HALF * 2 * s)
			panel.CFrame = PC
			strip1.CFrame = PC * CFrame.new(0, 0.05, -HALF * 0.55 * s)
			strip2.CFrame = PC * CFrame.new(0, 0.05, HALF * 0.55 * s)
			plate.CFrame = PC * CFrame.new(0, 0.1, 0)
			local KC = st.free or (PC * CFrame.new(0, 0.2 + st.ky, 0) * CFrame.Angles(0, st.kr, 0))
			shaft.CFrame = KC * CFrame.new(0, 1.2, 0)
			collar.CFrame = KC * CFrame.new(0, 2.5, 0)
			bow.CFrame = KC * CFrame.new(0, 3.7, 0) * CFrame.Angles(0, math.pi / 2, 0)
			eye.CFrame = KC * CFrame.new(0, 3.7, 0) * CFrame.Angles(0, math.pi / 2, 0)
			return u.alive
		end, L)
		S.anim(0.25, function(a)
			st.grow = S.ease.back(a)
		end)
		S.warn(P, 4, 1.5, c)
		S.anim(0.35, function(a)
			st.ky = 14 * (1 - a * a)
		end, function()
			S.show("label", P + UP * 5, { tx = "TUNK!", c = cK, size = 0.8 })
		end)
		local function turn(t, label, dmg, up)
			local r0 = st.kr
			S.anim(t, function(a)
				st.kr = r0 + math.pi / 2 * S.ease.out(a)
			end)
			S.say(bow, label, cK, 0.5)
			if dmg > 0 then
				S.anim(0.3, function(a)
					st.hop = math.sin(a * math.pi) * (0.4 + up * 0.03)
				end)
				G.after(0.15, function()
					if u.alive then
						S.hit(u, P, 4, dmg * k, { knock = 2, up = up, fx = item.fx, bag = bag })
					end
				end, "chiave clic")
			end
		end
		S.seq({
			{ 0.65, function()
				turn(0.25, "CLIC...", 3, 8)
			end },
			{ 1.2, function()
				S.warn(P, 4.5, 1, c)
				turn(0.25, "CLIC...", 3, 12)
			end },
			{ 1.85, function()
				turn(0.15, "SBLOCCATO!", 0, 0)
			end },
			{ 2.1, function()
				if not u.alive then
					return
				end
				S.anim(0.15, function(a)
					st.ang = 1.3 * S.ease.out(a)
				end)
				S.fx("pop", { c = c, pos = P + UP * 2, r = 4 })
				S.show("props", P + UP, { mode = "wedge", c = WOOD, n = 6, size = 0.5 })
				S.hit(u, P - d * 2, 5, 10 * k, { knock = 16, up = 34, fx = item.fx, bag = bag })
			end },
			{ 2.4, function()
				local k0 = shaft.CFrame * CFrame.new(0, -1.2, 0)
				S.anim(0.55, function(a)
					local to = G.pos(u) + UP * 3
					local p = k0.Position:Lerp(to, a) + UP * 5 * math.sin(a * math.pi)
					st.free = CFrame.new(p) * CFrame.Angles(0, a * 10, a * 3)
				end, function()
					S.say(G.pos(u) + UP * 4, "CHIAVE MIA!", cK, 0.6)
					S.show("sparkle", G.pos(u) + UP * 3, { c = cK, n = 8 })
				end)
				S.anim(0.4, function(a)
					st.ang = 1.3 * (1 - S.ease.out(a))
				end)
			end },
			{ 3.1, function()
				for _, p in ipairs({ panel, strip1, strip2, plate, shaft, collar, bow, eye }) do
					S.fade(p, 0.3)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				unlock(ps, item)
			end, "chiave")
		end,
	}
end
