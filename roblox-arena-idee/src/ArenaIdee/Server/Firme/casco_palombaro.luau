-- CASCO DA PALOMBARO (stella P, buff): chiuso nell'ottone i colpi rimbalzano sull'oblo', come sempre. In piu'
-- ai piedi ti spuntano i pesantissimi SCARPONI DI PIOMBO e fai tre passi lenti da palombaro sul fondo del
-- mare: "TUM... TUM... TUM!". A ogni passo dal casco esce una bolla, "BLUB", e un'onda di sabbia corre per
-- terra fino al nemico (il cerchio e' l'avviso). All'ultimo passo saltelli e atterri con tutto il peso:
-- "PIOMBO!", la sabbia sotto di lui esplode in una nuvola e lo sbalza in alto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BRASS = Color3.fromRGB(200, 150, 60)
	local GLASS = Color3.fromRGB(170, 220, 240)
	local LEAD = Color3.fromRGB(70, 75, 85)
	local SAND = Color3.fromRGB(225, 200, 140)

	local function stomp(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local cB = item.colors[1] or BRASS
		local L = 3.2
		local helm = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.6, 2.6), color = cB, mat = "Metal", life = L })
		local port = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.4, 1.4), color = item.colors[2] or GLASS, mat = "Glass", transp = 0.3, life = L })
		local collar = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 3, 3), color = cB, mat = "Metal", life = L })
		local boots = {
			S.part({ size = Vector3.new(1.2, 1, 1.9), color = LEAD, mat = "Metal", life = L }),
			S.part({ size = Vector3.new(1.2, 1, 1.9), color = LEAD, mat = "Metal", life = L }),
		}
		local st = { lift = 0, step = 0 }
		S.loop(function(dt, t)
			if not (helm.Parent and u.alive and u.root) then
				return false
			end
			local rc = u.root.CFrame
			local hc = rc * CFrame.new(0, 2.6 + st.lift * 0.3, 0)
			helm.CFrame = hc
			port.CFrame = hc * CFrame.new(0, 0, -1.2) * CFrame.Angles(0, math.pi / 2, 0)
			collar.CFrame = rc * CFrame.new(0, 1.4, 0) * CFrame.Angles(0, 0, math.pi / 2)
			local s = st.step
			boots[1].CFrame = rc * CFrame.new(-0.6, -2.5 + math.max(0, s) * 0.8 + st.lift, -0.2)
			boots[2].CFrame = rc * CFrame.new(0.6, -2.5 + math.max(0, -s) * 0.8 + st.lift, -0.2)
			return true
		end, L)
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, SAND)
		local P = S.ground(G.pos(e))
		-- un'onda di sabbia che corre per terra dai tuoi piedi al nemico
		local function wave(big)
			local O = S.ground(G.pos(u))
			local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 2, 2), color = SAND, mat = "Sand", life = 0.8 })
			S.anim(0.55, function(a)
				local q = O:Lerp(P, a)
				local r = 2 + a * (big and 5 or 3)
				ring.Size = Vector3.new(0.4 + a * 0.4, r, r)
				ring.CFrame = CFrame.new(q + UP * 0.2) * CFrame.Angles(0, 0, math.pi / 2)
			end, function()
				S.fade(ring, 0.2)
			end)
		end
		local function step(i, big)
			if not (u.alive and u.root) then
				return
			end
			local side = (i % 2 == 0) and -1 or 1
			S.anim(0.25, function(a)
				st.step = side * math.sin(a * math.pi)
				if big then
					st.lift = math.sin(a * math.pi) * 2
				end
			end)
			S.show("label", G.pos(u) + UP * 6, { tx = big and "TUM!" or "TUM...", c = LEAD, size = big and 1 or 0.6 })
			S.show("bubble", helm, { tx = "BLUB", c = GLASS })
			S.shake(G.pos(u), big and 0.6 or 0.25)
			G.after(0.25, function()
				wave(big)
			end, "palombaro onda")
		end
		S.warn(P, 3.4, 0.85, c)
		S.seq({
			{ 0, function() step(1, false) end },
			{ 0.6, function() step(2, false) end },
			{ 0.85, function()
				if u.alive then
					S.hit(u, P, 3.4, 3 * k, { knock = 4, slow = 1, fx = item.fx, bag = bag })
					S.warn(P, 3.4, 0.6, c)
				end
			end },
			{ 1.2, function() step(3, true) end },
			{ 1.45, function()
				if u.alive then
					S.hit(u, P, 3.4, 3 * k, { knock = 4, slow = 1, fx = item.fx, bag = bag })
					S.warn(P, 4.2, 0.6, c)
				end
			end },
			{ 2.05, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "PIOMBO!", c = LEAD, size = 1.3 })
				S.show("smoke", P + UP * 1, { c = SAND, n = 8, r = 3 })
				S.fx("thud", { pos = P, r = 4 })
				S.hit(u, P, 4.2, 8 * k, { knock = 10, up = 20, fx = item.fx, bag = bag })
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				stomp(ps, item)
			end, "casco_palombaro")
		end,
	}
end
