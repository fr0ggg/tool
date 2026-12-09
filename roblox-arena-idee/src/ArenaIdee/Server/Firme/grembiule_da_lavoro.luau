-- GREMBIULE DA LAVORO (stella T, shield): il cuoio spesso davanti a te fa rimbalzare via i colpi, come
-- sempre. In piu' un secondo grembiule di cuoio vola sopra il nemico e si arrotola, si cuce da solo coi
-- suoi lacci, "CUCI CUCI...", e diventa un vecchio PALLONE DI CUOIO a spicchi. Il pallone palleggia
-- accanto a lui: "TUM!", "TUM!" (ogni rimbalzo ha il suo cerchio), poi sale altissimo e ricade con una
-- "PALLONATA!" che lo spedisce lontano. Alla fine si srotola, torna grembiule e saluta: "FINE PARTITA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LEATHER = Color3.fromRGB(150, 90, 45)
	local DARK = Color3.fromRGB(85, 50, 30)
	local LACE = Color3.fromRGB(240, 225, 190)
	local R = 1.9

	local function go(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cL = item.colors[1] or LEATHER
		local cD = item.colors[2] or DARK
		local c = G.fxColor(item.fx, cL)
		local U = G.pos(u)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(U, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local Bc = P - d * 1.6
		local L = 3.5
		local apron = S.part({ size = Vector3.new(3.6, 4.8, 0.25), color = cL, mat = "Fabric", life = L })
		local pocket = S.part({ size = Vector3.new(2.4, 1.2, 0.3), color = cD, mat = "Fabric", life = L })
		local strap = S.part({ size = Vector3.new(2, 0.25, 0.25), color = cD, mat = "Fabric", life = L })
		local ball = S.part({ shape = "Ball", size = Vector3.new(R * 2, R * 2, R * 2), color = cL, mat = "Fabric", transp = 1, life = L })
		local seams = {}
		for i = 1, 2 do
			seams[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.25, R * 2 + 0.1, R * 2 + 0.1), color = cD, mat = "Fabric", transp = 1, life = L })
		end
		local lace = S.part({ size = Vector3.new(0.3, 0.3, 1.4), color = LACE, mat = "Fabric", transp = 1, life = L })
		-- ap = posizione del grembiule, roll = 0 grembiule .. 1 pallone, by = altezza del pallone, sq = schiacciato
		local st = { ap = U + UP * 4 + d * 2, roll = 0, by = 7, sq = 0, spin = 0 }
		S.loop(function(dt, t)
			if not apron.Parent then
				return false
			end
			st.spin = st.spin + dt * 5
			local sh = 1 - st.roll
			local A = CFrame.lookAt(st.ap, st.ap - d) * CFrame.Angles(math.sin(t * 6) * 0.15, 0, 0)
			apron.Size = Vector3.new(3.6 * sh + 0.2, 4.8 * sh + 0.2, 0.25)
			apron.CFrame = A
			pocket.CFrame = A * CFrame.new(0, -0.6 * sh, -0.2)
			strap.CFrame = A * CFrame.new(0, 2.5 * sh, 0)
			local vis = st.roll >= 1
			for _, p in ipairs({ apron, pocket, strap }) do
				p.Transparency = vis and 1 or 0
			end
			local s = 1 - 0.35 * st.sq
			local Bp = Bc + UP * (R * s + st.by)
			ball.Size = Vector3.new(R * 2 * (2 - s), R * 2 * s, R * 2 * (2 - s))
			local BC = CFrame.new(Bp) * CFrame.Angles(st.spin, 0, st.spin * 0.5)
			ball.CFrame = BC
			seams[1].CFrame = BC
			seams[2].CFrame = BC * CFrame.Angles(0, math.pi / 2, 0)
			lace.CFrame = BC * CFrame.new(R, 0, 0)
			for _, p in ipairs({ ball, seams[1], seams[2], lace }) do
				p.Transparency = vis and 0 or 1
			end
			return u.alive
		end, L)
		S.say(u.model, "AL LAVORO!", cL, 0.6)
		local A0 = st.ap
		S.anim(0.45, function(a)
			st.ap = A0:Lerp(Bc + UP * 9, a) + UP * math.sin(a * math.pi) * 3
		end)
		S.warn(P, 3.6, 1.0, c)
		local function bounce(t0, dur, h, txt, dmg, opts)
			G.after(t0, function()
				S.anim(dur, function(a)
					st.by = h * 4 * a * (1 - a)
					st.sq = 0
				end)
			end, "grembiule rimbalzo")
			G.after(t0 + dur, function()
				st.sq = 1
				G.after(0.1, function()
					st.sq = 0
				end, "grembiule squash")
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = txt, c = cL, size = 1 })
				S.hit(u, P, 3.6, dmg * k, opts)
			end, "grembiule tum")
		end
		S.seq({
			{ 0.45, function()
				S.say(Bc + UP * 12, "CUCI CUCI...", LACE, 0.5)
				S.anim(0.35, function(a)
					st.roll = a
				end)
			end },
			{ 0.8, function()
				st.by = 7
				S.anim(0.2, function(a)
					st.by = 7 * (1 - a * a)
				end)
			end },
		})
		bounce(1.0, 0.01, 0, "TUM!", 4, { knock = 4, stun = 0.4, fx = item.fx, bag = bag })
		G.after(1.05, function()
			S.warn(P, 3.6, 0.6, c)
		end, "grembiule avviso")
		bounce(1.05, 0.6, 4, "TUM!", 4, { knock = 4, stun = 0.4, fx = item.fx, bag = bag })
		G.after(1.7, function()
			S.warn(P, 4.5, 0.8, c)
			S.say(ball, "PALLONATA!", cL, 0.7)
		end, "grembiule avviso2")
		bounce(1.7, 0.85, 12, "PALLONATA!", 8, { knock = 26, up = 18, fx = item.fx, bag = bag })
		S.seq({
			{ 2.6, function()
				st.ap = Bc + UP * (R + 1)
				S.anim(0.3, function(a)
					st.roll = 1 - a
					st.ap = Bc + UP * (R + 1 + 3 * a)
				end)
			end },
			{ 2.95, function()
				S.say(apron, "FINE PARTITA!", cL, 0.5)
				for _, p in ipairs({ apron, pocket, strap, ball, seams[1], seams[2], lace }) do
					S.fade(p, 0.35)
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
				go(ps, item)
			end, "grembiule_da_lavoro")
		end,
	}
end
