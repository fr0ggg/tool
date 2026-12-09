-- BUCA STRADALE (stella M, trap): le buche in cui cade chiunque restano. In piu' davanti a te si apre una
-- BUCA CON GLI OCCHI, piena di pozzanghera, che si mette a strisciare sull'asfalto dietro al nemico: "NESSUNO
-- MI RIPARA!". Dove si ferma si accende il cerchio e lui ci casca dentro: "CLONK! SPLASH!". Poi "UNA BUCA
-- TIRA L'ALTRA!": dall'orlo partono le crepe in tre direzioni e la strada crolla tutta: "VORAGINE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ASPHALT = Color3.fromRGB(60, 60, 65)
	local HOLE = Color3.fromRGB(15, 15, 18)
	local WATER = Color3.fromRGB(90, 150, 210)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local FLAT = CFrame.Angles(0, 0, math.pi / 2)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cA = item.colors[1] or ASPHALT
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 170, 40))
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local O = S.ground(G.pos(u))
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(O, P)
				if d.Magnitude < 0.1 then
					d = dir or Vector3.new(0, 0, -1)
				end
				local T = 3.6
				local st = { pos = O + d * 4, r = 0, eyes = 1 }
				local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 4, 4), color = cA, mat = "Slate", life = T })
				local hole = S.part({ shape = "Cylinder", size = Vector3.new(0.22, 3.2, 3.2), color = HOLE, life = T })
				local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.24, 2.4, 2.4), color = WATER, transp = 0.3, mat = "Glass", life = T })
				local eyes, pups = {}, {}
				for i = 1, 2 do
					eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = WHITE, life = T })
					pups[i] = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = HOLE, life = T })
				end
				local cracks = {}
				for i = 1, 3 do
					cracks[i] = S.part({ size = Vector3.new(0.35, 0.12, 0.1), color = HOLE, transp = 1, life = T })
				end
				S.loop(function(dt, t)
					if not (rim.Parent and S.alive(rec)) then
						return false
					end
					local s = math.max(st.r, 0.05)
					local base = CFrame.new(st.pos + UP * 0.08)
					rim.Size = Vector3.new(0.2, 4 * s, 4 * s)
					rim.CFrame = base * FLAT
					hole.Size = Vector3.new(0.22, 3.2 * s, 3.2 * s)
					hole.CFrame = base * CFrame.new(0, 0.02, 0) * FLAT
					pool.Size = Vector3.new(0.24, 2.4 * s, 2.4 * s)
					pool.CFrame = base * CFrame.new(0, 0.04 + math.sin(t * 6) * 0.03, 0) * FLAT
					local look = S.face(st.pos, d)
					for i = 1, 2 do
						local x = (i == 1) and -0.5 or 0.5
						local q = look * CFrame.new(x * s, 0.3 * st.eyes, 1.9 * s)
						eyes[i].CFrame = q
						pups[i].CFrame = q * CFrame.new(0, 0.05, -0.3)
						eyes[i].Transparency = 1 - st.eyes
						pups[i].Transparency = 1 - st.eyes
					end
					return true
				end, T)
				S.fx("crater", { pos = st.pos, r = 2 })
				S.anim(0.3, function(a)
					st.r = S.ease.back(a)
				end)
				S.say(st.pos + UP * 3, "NESSUNO MI RIPARA!", cA, 0.8)
				-- striscia dietro al nemico, poi si ferma: da li' il cerchio non si sposta
				local from = st.pos
				S.anim(0.6, function(a)
					local goal = (e and e.alive) and S.ground(G.pos(e)) or P
					st.pos = from:Lerp(goal, a * 0.85)
				end, function()
					if e and e.alive then
						P = S.ground(G.pos(e))
					end
					S.warn(P, 3.2, 0.6, c)
					local f2 = st.pos
					G.after(0.45, function()
						S.anim(0.15, function(a)
							st.pos = f2:Lerp(P, a)
						end)
					end, "buca scatta")
				end)
				S.seq({
					{ 1.2, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.eyes = 0
						S.show("label", P + UP * 5, { tx = "CLONK!", c = cA, size = 1.1 })
						S.show("props", P + UP, { mode = "ball", c = WATER, n = 8, size = 0.4 })
						S.say(P + UP * 3, "SPLASH!", WATER, 0.6)
						S.hit(u, P, 3.2, 6 * k, { knock = 2, stun = 0.8, fx = item.fx, bag = rec })
					end },
					{ 1.45, function()
						if not S.alive(rec) then
							return
						end
						S.say(P + UP * 4, "UNA BUCA TIRA L'ALTRA!", cA, 0.8)
						S.warn(P, 5, 0.75, c)
						-- tre crepe che corrono fuori dall'orlo
						S.anim(0.7, function(a)
							for i = 1, 3 do
								local ang = (i - 1) * 2 * math.pi / 3
								local dd = (CFrame.Angles(0, ang, 0) * CFrame.new(d)).Position
								local len = 1 + 6 * a
								cracks[i].Transparency = 0
								cracks[i].Size = Vector3.new(0.35 + math.sin(a * 20 + i) * 0.1, 0.12, len)
								cracks[i].CFrame = S.face(P + dd * (1.6 + len / 2) + UP * 0.1, dd)
							end
						end)
					end },
					{ 2.2, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.25, function(a)
							st.r = 1 + 1.5 * S.ease.out(a)
						end)
						S.show("label", P + UP * 7, { tx = "VORAGINE!", c = c, size = 1.4 })
						S.fx("pit", { pos = P, r = 5 })
						S.show("props", P + UP, { mode = "cube", c = cA, n = 10, size = 0.7 })
						S.shake(P, 0.8)
						S.hit(u, P, 5, 8 * k, { knock = 6, up = 14, fx = item.fx, bag = rec })
					end },
					{ 3.0, function()
						S.anim(0.5, function(a)
							st.r = 2.5 * (1 - a)
						end)
						for i = 1, 3 do
							S.fade(cracks[i], 0.4)
						end
					end },
				})
			end, "buca stradale")
		end,
	}
end
