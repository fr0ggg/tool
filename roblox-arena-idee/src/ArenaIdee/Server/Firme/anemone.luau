-- ANEMONE DI MARE (stella P, trap): le anemoni-trappola che pungono restano. In piu' ai piedi del nemico
-- sboccia un'anemone gigante fucsia, un cuscino di tentacoli morbidi che ondeggiano: "CHE MORBIDA...".
-- Due pizzicotti, "PIZZ! PIZZ!" (cerchio piccolo), poi l'anemone si RITIRA di colpo come quelle vere:
-- diventa una pallina di gelatina che trema, "GLOM!", e lo tiene fermo... finche' si riapre di scatto,
-- "SBOCCIA!", e lo spara via in una nuvola di spore rosa.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(240, 80, 170)
	local CORAL = Color3.fromRGB(255, 140, 120)
	local N = 8

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cA = item.colors[1] or PINK
			local cB = item.colors[2] or CORAL
			local c = G.fxColor(item.fx, cA)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local L = 3.4
				local body = S.part({ shape = "Ball", size = Vector3.new(4, 1.2, 4), color = cB, mat = "SmoothPlastic", life = L })
				local arms, tips = {}, {}
				for i = 1, N do
					arms[i] = S.part({ size = Vector3.new(0.55, 2.4, 0.55), color = cA, mat = "SmoothPlastic", life = L })
					tips[i] = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = cB, neon = true, life = L })
				end
				-- open: 0 = ritirata in palla, 1 = fiore aperto; ball = quanto e' gonfia la palla
				local st = { open = 0, ball = 0, wave = 1 }
				S.loop(function(dt, t)
					if not body.Parent then
						return false
					end
					local q = math.sin(t * 30) * 0.15 * st.ball
					local bs = 4 - 1.2 * st.ball
					body.Size = Vector3.new(bs + q, 1.2 + 1.8 * st.ball - q, bs + q)
					body.CFrame = CFrame.new(P + UP * (0.5 + 0.8 * st.ball))
					local len = 0.2 + 2.4 * st.open
					for i = 1, N do
						local a = i * math.pi * 2 / N
						local out = Vector3.new(math.cos(a), 0, math.sin(a))
						local tilt = 0.35 + 0.55 * st.open + math.sin(t * 5 + i) * 0.25 * st.wave
						local root = P + UP * 0.9 + out * (1.4 * math.max(st.open, 0.2))
						local cf = CFrame.lookAt(root, root + out) * CFrame.Angles(-tilt, 0, 0)
						arms[i].Size = Vector3.new(0.55, len, 0.55)
						arms[i].CFrame = cf * CFrame.new(0, len / 2, 0)
						tips[i].CFrame = cf * CFrame.new(0, len, 0)
						arms[i].Transparency = (st.open > 0.05) and 0 or 1
						tips[i].Transparency = arms[i].Transparency
					end
					return true
				end, L)
				S.anim(0.4, function(a)
					st.open = S.ease.back(a)
				end)
				S.say(P + UP * 5, "CHE MORBIDA...", cA, 0.8)
				S.warn(P, 3, 1.15, c)
				local pinch = function(n)
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * (4 + n), { tx = "PIZZ!", c = cA, size = 0.8 })
					S.hit(u, P, 3, 3 * k, { knock = 2, slow = 1, fx = item.fx, bag = rec })
				end
				S.seq({
					{ 0.6, function()
						pinch(1)
					end },
					{ 1.15, function()
						pinch(2)
					end },
					-- si ritira: palla di gelatina che tiene fermo chi c'e'
					{ 1.25, function()
						if not S.alive(rec) then
							return
						end
						st.wave = 0
						S.anim(0.2, function(a)
							st.open = 1 - a
							st.ball = a
						end)
						S.show("label", P + UP * 4, { tx = "GLOM!", c = cB, size = 1 })
						S.warn(P, 5, 0.8, c)
						local list = S.targets(u.team, P, 3)
						for i = 1, #list do
							S.status(list[i].u, "glue", 0.7)
						end
					end },
					{ 2.05, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.wave = 1
						S.anim(0.25, function(a)
							st.open = 1.4 * S.ease.back(a)
							st.ball = 1 - a
						end)
						S.show("label", P + UP * 6, { tx = "SBOCCIA!", c = cA, size = 1.3 })
						S.show("smoke", P + UP * 2, { c = cA, n = 8 })
						S.show("props", P + UP * 2, { mode = "ball", c = cB, n = 8, size = 0.35 })
						S.hit(u, P, 5, 8 * k, { knock = 26, up = 30, fx = item.fx, bag = rec })
					end },
					{ 2.8, function()
						S.fade(body, 0.5)
						for i = 1, N do
							S.fade(arms[i], 0.5)
							S.fade(tips[i], 0.5)
						end
					end },
				})
			end, "anemone")
		end,
	}
end
