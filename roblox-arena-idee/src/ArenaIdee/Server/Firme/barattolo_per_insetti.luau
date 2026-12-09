-- BARATTOLO PER INSETTI (stella S, throw): il barattolo che chiude dentro il nemico, piccolo come un insetto,
-- resta. In piu' arriva un barattolone di vetro sdraiato, con il rametto e la foglia dentro: "UN NUOVO AMICO?".
-- Scivola a bocca aperta sul nemico e lo raccoglie, "SCOOP!" (il cerchio e' l'avviso), poi vola su il tappo
-- verde coi buchini, "TAC! SI RESPIRA BENE!". Il barattolo si mette in piedi e accanto spunta un fiore: e' ora
-- di liberarlo con gentilezza. "POP!": il tappo salta, il barattolo si piega verso il prato e lo fa
-- scivolare fuori lontano: "LIBERO! SALUTA I GRILLI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(200, 230, 240)
	local GREEN = Color3.fromRGB(70, 170, 80)
	local TWIG = Color3.fromRGB(120, 85, 50)
	local PETAL = Color3.fromRGB(255, 200, 60)

	local function go(rec, spot, u)
		local item = rec.item
		local k = S.mul(item)
		local cG = item.colors[1] or GLASS
		local cL = item.colors[2] or GREEN
		local c = G.fxColor(item.fx, cL)
		local e = S.enemy(u, 55)
		local P = S.ground(e and G.pos(e) or spot)
		local d = G.flatDir(G.pos(u), P)
		local side = Vector3.new(-d.Z, 0, d.X)
		local LEN, DIA = 5.2, 4
		local L = 3.9
		local body = S.part({ shape = "Cylinder", size = Vector3.new(LEN, DIA, DIA), color = cG, mat = "Glass", transp = 0.6, life = L })
		local bottom = S.part({ shape = "Cylinder", size = Vector3.new(0.25, DIA, DIA), color = cG, mat = "Glass", transp = 0.35, life = L })
		local lid = S.part({ shape = "Cylinder", size = Vector3.new(0.45, DIA + 0.3, DIA + 0.3), color = cL, mat = "Metal", life = L })
		local holes = {}
		for i = 1, 3 do
			holes[i] = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = Color3.fromRGB(25, 25, 25), life = L })
		end
		local twig = S.part({ size = Vector3.new(3.4, 0.25, 0.25), color = TWIG, mat = "Wood", life = L })
		local leaf = S.part({ size = Vector3.new(1.2, 0.08, 0.7), color = GREEN, life = L })
		local stem = S.part({ size = Vector3.new(0.25, 0.1, 0.25), color = GREEN, transp = 1, life = L })
		local bloom = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = PETAL, transp = 1, life = L })
		local F = P + d * 6.5
		-- pos = centro, th = 0 sdraiato (bocca verso il nemico), pi/2 in piedi; lidAt = 0 lontano, 1 avvitato
		local st = { pos = P - d * 8 + UP * 12, th = 0, lidAt = 0, lidSpin = 0, lidOff = Vector3.new(0, 0, 0), flower = 0 }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local x = d * math.cos(st.th) + UP * math.sin(st.th)
			local y = -d * math.sin(st.th) + UP * math.cos(st.th)
			local cf = CFrame.fromMatrix(st.pos, x, y)
			body.CFrame = cf
			bottom.CFrame = cf * CFrame.new(-LEN / 2, 0, 0)
			twig.CFrame = cf * CFrame.new(0, -DIA * 0.3, 0) * CFrame.Angles(0, 0, 0.15)
			leaf.CFrame = cf * CFrame.new(0.6, -DIA * 0.3 + 0.35, 0.2) * CFrame.Angles(0.4, 0, 0)
			local far = st.pos + UP * 7 + side * 2 + st.lidOff
			local near = (cf * CFrame.new(LEN / 2 + 0.2, 0, 0)).Position
			local lp = far:Lerp(near, st.lidAt) + st.lidOff * st.lidAt
			local lcf = CFrame.fromMatrix(lp, x, y) * CFrame.Angles(st.lidSpin, 0, 0)
			lid.CFrame = lcf
			for i = 1, 3 do
				holes[i].CFrame = lcf * CFrame.new(0.2, (i - 2) * 0.8, (i == 2) and 0.6 or -0.3)
			end
			local h = 3.2 * st.flower
			stem.Size = Vector3.new(0.25, math.max(0.1, h), 0.25)
			stem.CFrame = CFrame.new(F + UP * (h / 2))
			stem.Transparency = (st.flower > 0.02) and 0 or 1
			bloom.CFrame = CFrame.new(F + UP * (h + 0.5)) * CFrame.Angles(0, t * 2, 0)
			bloom.Transparency = (st.flower > 0.5) and 0 or 1
			return S.alive(rec)
		end, L)
		local J = P - d * 7 + UP * (DIA / 2)
		local from = st.pos
		S.anim(0.35, function(a)
			st.pos = from:Lerp(J, a) + UP * math.sin(a * math.pi) * 2
		end, function()
			S.fx("thud", { pos = S.ground(J), r = 2 })
			S.say(body, "UN NUOVO AMICO?", cL, 0.7)
		end)
		S.seq({
			{ 0.4, function()
				S.warn(P, 3, 0.8, c)
			end },
			{ 1.0, function()
				local a0 = st.pos
				S.anim(0.2, function(a)
					st.pos = a0:Lerp(P + UP * (DIA / 2), a)
				end, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 6, { tx = "SCOOP!", c = cG, size = 1.1 })
					S.hit(u, P, 3, 4 * k, { knock = 0, stun = 0.6, fx = item.fx, bag = rec })
				end)
			end },
			{ 1.35, function()
				S.anim(0.3, function(a)
					st.lidAt = a
					st.lidSpin = a * 8
				end, function()
					S.say(lid, "TAC! SI RESPIRA BENE!", cL, 0.8)
				end)
			end },
			{ 1.8, function()
				S.anim(0.35, function(a)
					st.th = S.ease.back(a) * math.pi / 2
					st.pos = P + UP * (DIA / 2 + (LEN - DIA) / 2 * a)
				end)
				S.anim(0.5, function(a)
					st.flower = S.ease.back(a)
				end)
				S.say(F + UP * 5, "ECCO IL PRATO!", PETAL, 0.7)
			end },
			{ 2.2, function()
				S.warn(P, 3.5, 0.7, c)
			end },
			{ 2.9, function()
				S.anim(0.3, function(a)
					st.lidOff = (UP * 6 + d * 3) * a
					st.lidSpin = 8 + a * 10
				end)
				S.anim(0.3, function(a)
					st.th = math.pi / 2 * (1 - S.ease.out(a))
					st.pos = P + UP * (DIA / 2 + (LEN - DIA) / 2 * (1 - a))
				end)
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", P + UP * 6, { tx = "POP!", c = cL, size = 1 })
				S.show("label", F + UP * 6, { tx = "LIBERO! SALUTA I GRILLI!", c = PETAL, size = 1 })
				S.show("confetti", F + UP * 3, { c = PETAL, n = 8 })
				S.hit(u, P - d * 2, 4.5, 7 * k, { knock = 22, up = 14, fx = item.fx, bag = rec })
			end },
			{ 3.45, function()
				S.fade(body, 0.35)
				S.fade(bottom, 0.35)
				S.fade(lid, 0.35)
				S.fade(twig, 0.35)
				S.fade(leaf, 0.35)
				S.fade(stem, 0.35)
				S.fade(bloom, 0.35)
				for i = 1, 3 do
					S.fade(holes[i], 0.35)
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			pcall(S.base, u, rec.item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if S.alive(rec) and u.alive and u.root then
					go(rec, spot, u)
				end
			end, "barattolo per insetti")
		end,
	}
end
