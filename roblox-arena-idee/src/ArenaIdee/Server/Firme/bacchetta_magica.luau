-- BACCHETTA MAGICA (stella C, arma): le scintille normali restano. Ogni sesto colpo la punta si carica
-- ("BIRIBI-BIRIBO...") e per terra si disegna un sentiero a serpentina di lucine (l'avviso). Poi una
-- cometa di cinque stelle corre lungo il sentiero: il primo nemico che tocca fa "PUF!" e diventa un
-- CONIGLIETTO: piccolo, con le orecchie lunghe e il codino, e saltella senza riuscire a fermarsi.
-- Dopo tre secondi le orecchie si accendono (avviso) e l'incantesimo scoppia: "PLOP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 170, 220)
	local MAGIC = Color3.fromRGB(190, 120, 255)
	local WHITE = Color3.fromRGB(255, 255, 255)

	local function bunny(u, t, item, bag, k, c)
		if not (t and t.alive) or (t.bunnyUntil and G.now() < t.bunnyUntil) then
			return
		end
		t.bunnyUntil = G.now() + 3.6
		S.status(t, "shrink", 3, 1, u)
		S.show("smoke", t, { c = PINK, n = 8 })
		S.show("label", t, { tx = "PUF! CONIGLIETTO!", c = PINK })
		local earL = S.part({ size = Vector3.new(0.35, 1.6, 0.2), color = WHITE, life = 4 })
		local earR = S.part({ size = Vector3.new(0.35, 1.6, 0.2), color = WHITE, life = 4 })
		local tail = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = WHITE, life = 4 })
		local nextHop = 0.3
		local warned = false
		S.loop(function(dt, tt)
			if tt > 3.6 or not (t.alive and earL.Parent) then
				S.remove(earL)
				S.remove(earR)
				S.remove(tail)
				return false
			end
			local cf = t.root and t.root.CFrame or CFrame.new(G.pos(t))
			local h = (t.height or 5) * 0.35
			local wig = math.sin(tt * 10) * 0.25
			earL.CFrame = cf * CFrame.new(-0.3, h + 0.9, 0) * CFrame.Angles(0, 0, 0.25 + wig)
			earR.CFrame = cf * CFrame.new(0.3, h + 0.9, 0) * CFrame.Angles(0, 0, -0.25 - wig)
			tail.CFrame = cf * CFrame.new(0, -h * 0.4, 0.6)
			-- saltella senza fermarsi
			if tt >= nextHop and tt < 3 then
				nextHop = tt + 0.6
				G.knock(t, UP * 30)
				S.say(G.pos(t) + UP * 3, "hop!", PINK, 0.3)
			end
			-- le orecchie si accendono: tra poco scoppia
			if tt >= 3 and not warned then
				warned = true
				earL.Color = c
				earR.Color = c
				earL.Material = Enum.Material.Neon
				earR.Material = Enum.Material.Neon
				S.warn(S.ground(G.pos(t)), 3, 0.6, c)
			end
			if tt >= 3.6 - dt * 1.5 and warned then
				S.hit(u, G.pos(t), 3, 5 * k, { fx = item.fx, knock = 30, bag = bag })
				S.show("confetti", G.pos(t) + UP * 2, { c = PINK, c2 = WHITE, n = 14 })
				S.show("label", G.pos(t) + UP * 2, { tx = "PLOP!", c = c })
				S.remove(earL)
				S.remove(earR)
				S.remove(tail)
				return false
			end
			return true
		end, 4)
	end

	local function comet(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, MAGIC)
		local tip = (G.Ideas and G.Ideas.muzzle) and G.Ideas.muzzle(u) or (G.pos(u) + UP)
		local dir = S.dir(u, ps.aim)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local base = S.ground(G.pos(u))
		local LEN = 30 * math.max(1, math.sqrt(item.size or 1))
		local function at(s)
			return S.ground(base + dir * s + side * math.sin(s * 0.3) * 3) + UP * 0.8
		end
		S.say(u.model, "BIRIBI-BIRIBO...", MAGIC, 0.7)
		S.show("sparkle", tip, { c = c, n = 10 })
		-- il sentiero d'avviso
		local prev = at(2)
		for i = 1, 8 do
			local nx = at(2 + i * (LEN - 2) / 8)
			S.fx("line", { from = prev, to = nx, c = c, w = 0.25 })
			prev = nx
		end
		S.warn(S.ground(at(LEN)), 3, 0.7, c)
		-- la cometa di stelle
		local stars = {}
		for i = 1, 5 do
			local col = (i % 2 == 0) and PINK or WHITE
			if i == 1 then
				col = c
			end
			local sz = 1.1 - i * 0.12
			stars[i] = S.part({ shape = "Ball", size = Vector3.new(sz, sz, sz), color = col, neon = true, life = 2.6 })
			stars[i].CFrame = CFrame.new(tip)
		end
		local seen = {}
		local done = false
		local last = at(2)
		S.seq({
			{ 0.6, function()
				S.loop(function(dt, tt)
					local s = 2 + tt * 38
					if s > LEN or not u.alive then
						S.show("sparkle", last, { c = c, n = 8 })
						for i = 1, #stars do
							S.fade(stars[i], 0.3)
						end
						return false
					end
					for i = 1, #stars do
						if stars[i].Parent then
							stars[i].CFrame = CFrame.new(at(math.max(2, s - (i - 1) * 1.2)) + UP * math.sin(tt * 14 + i) * 0.3)
						end
					end
					local p = at(s)
					if not done then
						local hits = S.sweep(u, last, p, 2.5, 6 * k, { fx = item.fx, knock = 10, bag = w }, seen)
						if #hits > 0 then
							done = true
							bunny(u, hits[1], item, w, k, c)
						end
					end
					last = p
					return true
				end, 2)
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 6 ~= 0 then
				return false
			end
			return comet(ps, item, w)
		end,
	}
end
