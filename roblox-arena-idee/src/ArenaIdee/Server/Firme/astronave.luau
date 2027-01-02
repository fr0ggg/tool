-- ASTRONAVE (stella B): l'astronave si alza davanti a te e carica il salto spaziale: le stelle le
-- corrono incontro e lei sparisce in una scia di stelle ("SALTO!"). Dietro al nemico compare un portale
-- (l'avviso di dove esce), l'astronave riappare alle sue spalle e lo punta con un mirino a croce,
-- poi una raffica di laser colorati (rosso, giallo, verde, azzurro, viola). Infine risale in verticale.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STAR = Color3.fromRGB(240, 245, 255)
	local CYAN = Color3.fromRGB(80, 220, 255)
	local LASERS = {
		Color3.fromRGB(255, 70, 90),
		Color3.fromRGB(255, 220, 60),
		Color3.fromRGB(90, 255, 120),
		Color3.fromRGB(80, 200, 255),
		Color3.fromRGB(200, 110, 255),
	}

	local function okm(rec, m)
		return S.alive(rec) and m and m.Parent
	end

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, CYAN)
		local ship = S.model(item, { height = math.clamp(item.height * (item.size or 1) * 0.5, 3, 6) })
		rec.model = ship
		local h = math.clamp(S.height(ship), 2, 7)
		local P0 = S.ground(spot) + UP * 4
		local face = S.face(P0, dir)
		S.place(ship, face - UP * 4)
		S.fx("spawn", { pos = S.ground(spot), r = 4, c = c })
		local extra = {}
		rec.extra = extra
		local glow = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = c, neon = true, transp = 0.2, life = 8 })
		extra[1] = glow
		local st = { glow = 1 }
		S.loop(function()
			if not okm(rec, ship) then
				S.remove(glow)
				return false
			end
			local s = st.glow * (0.9 + math.random() * 0.3)
			glow.Size = Vector3.new(s, s, s)
			glow.CFrame = S.cf(ship) * CFrame.new(0, 0, h * 0.8)
			return true
		end, 8)

		-- 1) decollo e carica del salto: le stelle corrono verso la nave
		S.anim(0.5, function(a)
			if ship.Parent then
				S.place(ship, face - UP * (4 * (1 - S.ease.out(a))))
			end
		end)
		S.say(ship, "MOTORI A CURVATURA...", c, 1.1)
		S.show("meter", ship, { tx = "SALTO", c = c, dur = 1 })
		local streak = 0
		S.anim(1.1, function(a)
			st.glow = 1 + a * 3
			if a >= streak and ship.Parent then
				streak = a + 0.08
				local p = S.cf(ship).Position
				local from = p + dir * 20 + Vector3.new((math.random() - 0.5) * 12, (math.random() - 0.5) * 6, (math.random() - 0.5) * 12)
				S.fx("line", { from = from, to = from:Lerp(p, 0.6), c = STAR, w = 0.12 })
			end
		end)

		local exitAt, aimDir
		S.seq({
			-- 2) sparisce in una scia di stelle; il portale d'uscita appare dietro al nemico
			{ 1.3, function()
				if not okm(rec, ship) then
					return
				end
				local p = S.cf(ship).Position
				local e = S.enemy(u, 60)
				local ep = e and G.pos(e) or (p + dir * 22)
				local back = G.flatDir(p, ep)
				if back.Magnitude < 0.1 then
					back = dir
				end
				exitAt = S.ground(ep + back * 10) + UP * 5
				aimDir = -back
				S.fx("blink", { from = p, to = exitAt, c = STAR })
				S.show("glyphs", p, { tx = "*+*", c = STAR, mode = "burst", dur = 0.8 })
				S.say(p, "SALTO!", STAR, 0.8)
				S.place(ship, S.face(p, dir) - UP * 200)
				st.glow = 0.01
				-- il portale dove riappare (avviso)
				local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1, 1), color = c, neon = true, transp = 0.3, life = 2 })
				extra[#extra + 1] = ring
				S.anim(0.6, function(a)
					if ring.Parent then
						local r = 1 + 7 * S.ease.back(a)
						ring.Size = Vector3.new(0.3, r, r)
						ring.CFrame = CFrame.lookAt(exitAt, exitAt + aimDir) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(a * 6, 0, 0)
					end
				end, function()
					if ring.Parent then
						S.fade(ring, 0.6)
					end
				end)
				S.warn(S.ground(ep), 6, 1.2, c)
			end },
			-- 3) riappare alle spalle del nemico
			{ 1.9, function()
				if not (okm(rec, ship) and exitAt) then
					return
				end
				S.place(ship, S.face(exitAt, aimDir))
				st.glow = 1.5
				S.fx("nova", { pos = exitAt, r = 6, c = STAR })
				S.show("sparkle", exitAt, { c = STAR, n = 14 })
				S.say(ship, "SORPRESA!", c, 0.8)
				-- mirino a croce sul nemico (avviso della raffica)
				local e = S.enemy(u, 40)
				if e then
					local g = S.ground(G.pos(e))
					S.warn(g, 3.5, 0.6, LASERS[1])
					S.fx("line", { from = g + Vector3.new(-3, 0.3, 0), to = g + Vector3.new(3, 0.3, 0), c = LASERS[1], w = 0.2 })
					S.fx("line", { from = g + Vector3.new(0, 0.3, -3), to = g + Vector3.new(0, 0.3, 3), c = LASERS[1], w = 0.2 })
				end
			end },
			-- 4) raffica di laser colorati sul punto segnato (si gira verso il nemico prima di ogni colpo)
			{ 2.5, function()
				if not (okm(rec, ship) and exitAt) then
					return
				end
				for i = 1, 5 do
					G.after((i - 1) * 0.16, function()
						if not okm(rec, ship) then
							return
						end
						local from = S.cf(ship).Position + UP * 0.2
						local e = S.enemy(u, 40)
						local tp = e and G.pos(e) or (from + aimDir * 15 - UP * 4)
						local d = tp - from
						if d.Magnitude < 0.1 then
							return
						end
						local to = from + d.Unit * math.min(40, d.Magnitude + 6)
						S.place(ship, S.face(from, d))
						local col = LASERS[i]
						S.fx("line", { from = from, to = to, c = col, w = 0.35, big = true })
						S.fx("beamhit", { pos = tp, c = col })
						local n = S.line(u, from, to, 1.2, 5 * k, { knock = 12, fx = item.fx, bag = rec })
						if n > 0 and i == 5 then
							S.show("label", tp + UP * 3, { tx = "ZAP ZAP!", c = col })
						end
					end, "laser")
				end
			end },
			-- 5) risale in verticale e sparisce
			{ 3.7, function()
				if not okm(rec, ship) then
					return
				end
				local p0 = S.cf(ship)
				S.say(ship, "A PRESTO, TERRESTRI!", STAR, 0.9)
				st.glow = 3
				S.anim(0.7, function(a)
					if ship.Parent then
						S.place(ship, p0 + UP * (40 * a * a))
					end
				end, function()
					if ship.Parent then
						S.fx("blink", { from = S.cf(ship).Position, to = S.cf(ship).Position + UP * 30, c = STAR })
						ship:Destroy()
					end
				end)
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			rec.life = 5.2
			rec.expires = G.now() + 5.2
			run(rec, spot or S.front(u, 8), dir or S.dir(u))
		end,
		onEnd = function(rec)
			if rec.model and rec.model.Parent then
				S.fade(rec.model, 0.3)
			end
			for _, p in ipairs(rec.extra or {}) do
				S.remove(p)
			end
		end,
	}
end
