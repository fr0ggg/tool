-- OLIATORE (stella S, buff): una goccia nelle giunture e via ruggine, cigolii e brutti stati, come sempre.
-- In piu' sotto il nemico spunta un vecchio ELEVATORE A PANTOGRAFO tutto arrugginito: prova ad alzarsi ma
-- si inceppa, "IIIK... CRIIIK..." (il cerchio e' l'avviso), e lui resta bloccato sopra. Arriva saltellando
-- la lattina d'olio: "UNA GOCCIA!", "GLU GLU", e le giunture tornano lucide e lisce: le forbici si aprono
-- di scatto, "ZING-ZING-ZING!", e la piattaforma lo spara in alto. Poi si richiude piano: "...SQUIT."
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RUST = Color3.fromRGB(165, 85, 40)
	local SHINY = Color3.fromRGB(200, 205, 215)
	local OIL = Color3.fromRGB(240, 190, 40)
	local BL = 4

	local function lift(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, OIL)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.4
		local base = S.part({ size = Vector3.new(4.4, 0.3, 4.4), color = RUST, mat = "Metal", life = L })
		local deck = S.part({ size = Vector3.new(4.6, 0.35, 4.6), color = RUST, mat = "DiamondPlate", life = L })
		local bars = {}
		for i = 1, 8 do
			bars[i] = S.part({ size = Vector3.new(0.3, 0.3, BL), color = RUST, mat = "Metal", life = L })
		end
		local st = { y = -1, ang = 0.12 }
		S.loop(function(dt, t)
			if not (deck.Parent and u.alive) then
				return false
			end
			local O = P + UP * st.y
			local frame = S.face(O, d)
			base.CFrame = frame * CFrame.new(0, 0.15, 0)
			local h = BL * math.sin(st.ang)
			local w = BL * math.cos(st.ang)
			local n = 0
			for lv = 0, 1 do
				for s = -1, 1, 2 do
					local y0, y1 = 0.3 + lv * h, 0.3 + (lv + 1) * h
					local a1 = (frame * CFrame.new(s * 2, y0, -w / 2)).Position
					local b1 = (frame * CFrame.new(s * 2, y1, w / 2)).Position
					local a2 = (frame * CFrame.new(s * 2, y0, w / 2)).Position
					local b2 = (frame * CFrame.new(s * 2, y1, -w / 2)).Position
					bars[n + 1].CFrame = CFrame.lookAt((a1 + b1) / 2, b1)
					bars[n + 2].CFrame = CFrame.lookAt((a2 + b2) / 2, b2)
					n = n + 2
				end
			end
			deck.CFrame = frame * CFrame.new(0, 0.5 + 2 * h, 0)
			return true
		end, L)
		S.anim(0.3, function(a)
			st.y = -1 + a
		end)
		S.warn(P, 3, 1.0, c)
		S.say(P + UP * 4, "IIIK...", RUST, 0.5)
		local Q = S.ground(P + side * 4.5 - d * 1.5)
		local can = S.model(item, { height = 1.6 })
		S.remove(can, L)
		S.fly(can, G.pos(u) + UP, Q + UP * 0.9, 0.7, 3)
		S.seq({
			{ 0.35, function()
				S.anim(0.12, function(a)
					st.ang = 0.12 + 0.12 * math.sin(a * math.pi)
				end)
				S.say(P + UP * 5, "CRIIIK...", RUST, 0.5)
			end },
			{ 0.9, function()
				if not u.alive then
					return
				end
				S.hit(u, P, 3, 2 * k, { knock = 0, stun = 1.4, fx = item.fx, bag = bag })
				S.say(can, "UNA GOCCIA!", OIL, 0.7)
				S.place(can, CFrame.lookAt(Q + UP * 0.9, P) * CFrame.Angles(-0.9, 0, 0))
				S.warn(P, 3.2, 0.9, c)
			end },
			{ 1.05, function()
				for i = 1, 3 do
					local drop = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.5, 0.4), color = OIL, mat = "Glass", life = 1 })
					G.after(i * 0.12, function()
						S.fly(drop, Q + UP * 1.6, P + side * ((i - 2) * 1.5) + UP * 1, 0.3, 1.5, function()
							S.remove(drop)
						end)
					end, "oliatore goccia")
				end
				S.show("label", Q + UP * 4, { tx = "GLU GLU", c = OIL, size = 0.9 })
			end },
			{ 1.5, function()
				for i = 1, 8 do
					bars[i].Color = SHINY
				end
				deck.Color = SHINY
				S.show("sparkle", P + UP * 1.5, { c = OIL, n = 8 })
			end },
			{ 1.8, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "ZING-ZING-ZING!", c = SHINY, size = 1.3 })
				S.anim(0.18, function(a)
					st.ang = 0.12 + 1.0 * a
				end)
				S.hit(u, P, 3.4, 9 * k, { knock = 6, up = 42, fx = item.fx, bag = bag })
			end },
			{ 2.3, function()
				S.say(P + UP * 9, "...SQUIT.", SHINY, 0.6)
				S.anim(0.6, function(a)
					st.ang = 1.12 - 1.0 * a
				end)
			end },
			{ 3.0, function()
				S.fade(deck, 0.3)
				S.fade(base, 0.3)
				S.fade(can, 0.3)
				for i = 1, 8 do
					S.fade(bars[i], 0.3)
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
			G.after(0.1, function()
				lift(ps, item)
			end, "oliatore")
		end,
	}
end
