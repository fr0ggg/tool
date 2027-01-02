-- LAVORO DI GRUPPO (stella P, summon): i tre compagni ti aiutano tirando cartoncini, come sempre. Ogni tanto
-- due di loro reggono il CARTELLONE finito, "ATTENTO, E' FRESCO!", e il terzo arriva col barattolone dei
-- BRILLANTINI per l'ultimo tocco... ma inciampa nel laccio slacciato: "OPS!". Il barattolo vola ad arco (il
-- cerchio e' l'avviso) e scoppia sul nemico in una nuvola scintillante che lo stordisce e lo rallenta.
-- I compagni: "NOOO!". E lui, felice: "...PERO' E' BELLO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local COLS = { Color3.fromRGB(230, 70, 60), Color3.fromRGB(80, 190, 90), Color3.fromRGB(70, 120, 230) }
	local GLASS = Color3.fromRGB(200, 230, 255)
	local GOLD = Color3.fromRGB(255, 215, 80)
	local PAPER = Color3.fromRGB(250, 245, 230)

	local function glitter(me, t, rec)
		if not (t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c1 = item.colors[1] or COLS[1]
		local c = G.fxColor(item.fx, GOLD)
		local mates = {}
		for i = 1, 3 do
			local m = rec.units[i]
			mates[i] = (m and m.alive and m.model and m.model.Parent) and m or me
		end
		local P = S.ground(G.pos(t))
		local L = 3.2
		-- il cartellone tra i primi due
		local a, b = mates[1].pos, mates[2].pos
		local mid = (a + b) / 2
		if (a - b).Magnitude < 1 then
			mid = a + G.flatDir(a, P) * 2
		end
		local board = S.part({ size = Vector3.new(4, 2.6, 0.15), color = PAPER, life = L, cf = CFrame.lookAt(mid + UP * 3, mid + UP * 3 + G.flatDir(mid, P)) })
		local stripe = S.part({ size = Vector3.new(3.4, 0.5, 0.05), color = c1, neon = true, life = L, cf = board.CFrame * CFrame.new(0, 0.5, -0.1) })
		S.say(mates[1].model or me.model, "ATTENTO, E' FRESCO!", COLS[2], 0.7)
		-- il terzo arriva col barattolo sopra la testa
		local holder = mates[3]
		local hp = holder.pos + UP * 4.5
		local jar = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 1.2, 1.2), color = GLASS, transp = 0.35, life = L, cf = CFrame.new(hp) * CFrame.Angles(0, 0, math.pi / 2) })
		local fill = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = c, neon = true, life = L, pos = hp })
		local lid = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.3, 1.3), color = c1, life = L, cf = CFrame.new(hp + UP * 0.8) * CFrame.Angles(0, 0, math.pi / 2) })
		local st = { pos = hp, bob = true }
		S.loop(function(dt, tt)
			if not jar.Parent then
				return false
			end
			local p = st.pos + (st.bob and UP * math.abs(math.sin(tt * 7)) * 0.3 or Vector3.new())
			jar.CFrame = CFrame.new(p) * CFrame.Angles(tt * (st.bob and 0 or 9), 0, math.pi / 2)
			fill.Position = p
			lid.CFrame = jar.CFrame * CFrame.new(0.8, 0, 0)
			return true
		end, L)
		S.say(holder.model or me.model, "ARRIVANO I BRILLANTINI!", COLS[3], 0.7)
		S.show("sparkle", hp, { c = c, n = 6 })
		S.seq({
			{ 0.8, function()
				if not S.alive(rec) then
					return
				end
				S.say(holder.model or me.model, "OPS!", COLS[3], 0.6)
				S.show("label", holder.pos + UP * 2, { tx = "LACCIO SLACCIATO!", c = PAPER, size = 0.6 })
				S.warn(P, 4, 0.75, c)
				st.bob = false
				S.anim(0.7, function(x)
					st.pos = hp:Lerp(P + UP * 1.5, x) + UP * (7 * 4 * x * (1 - x))
				end)
			end },
			{ 1.55, function()
				if not S.alive(rec) then
					return
				end
				S.show("label", P + UP * 6, { tx = "SCINTILL!", c = c, size = 1.3 })
				S.show("sparkle", P + UP * 2, { c = c, n = 30, r = 4 })
				S.show("confetti", P + UP * 3, { c = c, c2 = c1, n = 20 })
				S.fx("pop", { c = c, pos = P + UP * 1.5, r = 4 })
				S.hit(me, P, 4, 8 * k, { knock = 10, stun = 0.6, slow = 1.5, fx = item.fx, bag = rec })
				S.remove(jar)
				S.remove(fill)
				S.fly(lid, lid.Position, S.ground(P + G.flatDir(holder.pos, P) * 4) + UP * 0.3, 0.5, 3, nil, 3)
				S.say(mates[1].model or me.model, "NOOO!", COLS[2], 0.6)
				S.warn(P, 3.5, 0.6, c)
			end },
			{ 2.2, function()
				if not S.alive(rec) then
					return
				end
				S.show("sparkle", P + UP * 2, { c = c, n = 14, r = 3 })
				S.hit(me, P, 3.5, 3 * k, { knock = 4, up = 10, fx = item.fx, bag = rec })
				S.say(holder.model or me.model, "...PERO' E' BELLO!", c, 0.8)
			end },
			{ 2.8, function()
				S.fade(board, 0.3)
				S.fade(stripe, 0.3)
				S.fade(lid, 0.3)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			-- la scenetta la organizza solo il primo compagno
			if rec.units[1] ~= u then
				return
			end
			u.special = {
				every = 8,
				range = 30,
				pause = 2.2,
				fn = function(me, t)
					return glitter(me, t, rec)
				end,
			}
		end,
	}
end
