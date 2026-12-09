-- OSTRICA (stella H, shield): ti chiudi nel guscio e rimandi indietro i colpi come sempre. In piu', sotto i
-- piedi del nemico si spalanca un'ostrica gigante con la perla in mezzo (il cerchio e' l'avviso): "CLAC!"
-- le valve si chiudono e lo tengono dentro mentre il guscio sbatacchia ("MMMF!"). Poi "PTUI!": l'ostrica
-- lo sputa in aria e gli tira dietro la perla, che gli rimbalza in testa con un "TOC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SHELL = Color3.fromRGB(150, 140, 130)
	local NACRE = Color3.fromRGB(235, 215, 230)
	local PEARL = Color3.fromRGB(255, 250, 238)

	local function run(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or SHELL
		local c = G.fxColor(item.fx, NACRE)
		local sz = math.clamp(item.size or 1, 0.8, 1.6)
		local R = 3.4 * sz
		local disc = Vector3.new(0.7, R * 2, R * 2)
		local st = { ang = 0, wob = 0 }
		local P, d, low, top, pearl
		local function put()
			if not (low and low.Parent and top.Parent) then
				return
			end
			local base = S.face(P + UP * 0.35, d) * CFrame.Angles(0, st.wob, 0)
			local flat = CFrame.Angles(0, 0, math.rad(90))
			low.CFrame = base * flat
			top.CFrame = base * CFrame.new(0, 0.5, R) * CFrame.Angles(math.rad(st.ang), 0, 0) * CFrame.new(0, 0, -R) * flat
			if pearl.Parent and st.ang > 5 then
				pearl.CFrame = base * CFrame.new(0, 0.9 * sz, 0)
			end
		end
		S.say(u.model, "GUSCIO!", c1, 0.6)
		S.seq({
			-- l'ostrica si apre sotto il nemico (avviso fermo)
			{ 0.25, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 40)
				P = S.ground(e and G.pos(e) or S.front(u, 12, ps.aim))
				d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = S.dir(u, ps.aim)
				end
				low = S.part({ shape = "Cylinder", size = disc, color = c1, mat = "Slate", life = 3.6 })
				top = S.part({ shape = "Cylinder", size = disc, color = c1, mat = "Slate", life = 3.6 })
				pearl = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3) * sz, color = PEARL, mat = "Glass", life = 3.6 })
				S.warn(P, R, 0.8, c)
				S.say(P + UP * 3, "AAAAH...", c, 0.7)
				S.anim(0.35, function(a)
					st.ang = 75 * S.ease.back(a)
					put()
				end)
			end },
			-- CLAC! si chiude
			{ 1.05, function()
				if not (low and low.Parent and u.alive) then
					return
				end
				S.anim(0.08, function(a)
					st.ang = 75 * (1 - a)
					put()
				end)
				S.show("label", P + UP * 4, { tx = "CLAC!", c = c, size = 1.2 })
				S.fx("thud", { pos = P, r = R })
				local n = S.hit(u, P, R, 6 * k, { knock = 0, stun = 1.1, fx = item.fx, bag = bag })
				if n > 0 then
					S.say(P + UP * 2.5, "MMMF! MMMF!", c, 0.8)
				end
				S.anim(0.85, function(a)
					st.wob = math.sin(a * 30) * 0.15 * (1 - a)
					put()
				end)
			end },
			-- PTUI! lo sputa in aria e la perla lo insegue
			{ 2.05, function()
				if not (low and low.Parent and u.alive) then
					return
				end
				st.wob = 0
				S.anim(0.12, function(a)
					st.ang = 110 * a
					put()
				end)
				S.show("label", P + UP * 5, { tx = "PTUI!", c = c, size = 1.2 })
				S.show("props", P + UP, { mode = "ball", c = c, n = 6, size = 0.4 })
				local _, list = S.hit(u, P, R, 5 * k, { knock = 8, up = 45, fx = item.fx, bag = bag })
				local v = list and list[1] and list[1].u
				if pearl.Parent then
					local to = v and (G.pos(v) + UP * 9) or (P + UP * 8)
					S.fly(pearl, pearl.Position, to, 0.55, 3, function()
						if v and v.alive and u.alive then
							S.show("label", G.pos(v) + UP * 4, { tx = "TOC!", c = PEARL, size = 0.9 })
							S.hitOne(u, v, 4 * k, { knock = 12, fx = item.fx, bag = bag })
						end
						S.fade(pearl, 0.4)
					end)
				end
			end },
			-- si richiude e sprofonda
			{ 2.9, function()
				if low and low.Parent then
					S.anim(0.2, function(a)
						st.ang = 110 * (1 - a)
						put()
					end)
					S.fade(low, 0.6)
					S.fade(top, 0.6)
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
			run(ps, item)
		end,
	}
end
