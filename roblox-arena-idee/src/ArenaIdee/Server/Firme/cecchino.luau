-- CECCHINO (stella C, arma): al primo colpo e poi uno si' e uno no, il "COLPO DA LONTANO". Il mirino
-- manda un riflesso (una stellina che brilla sulla canna: il nemico la vede) e un puntino rosso si posa
-- sul petto del bersaglio e lo segue per 0,7 s (l'avviso). Poi il colpo attraversa TUTTA l'arena e
-- buca chiunque sia sulla linea, lasciando una lunga scia rossa che si sfalda in scintille.
-- Il tocco unico: se il bersaglio e' rimasto fermo mentre era puntato, "COLPO PERFETTO" (piu' danni).
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(255, 40, 50)
	local GLINT = Color3.fromRGB(255, 255, 210)

	local function muzzleOf(u)
		local m = G.muzzle and G.muzzle(u)
		local chest = u.root.Position + UP * 1.5
		if typeof(m) ~= "Vector3" or (m - chest).Magnitude > 8 then
			return chest + u.root.CFrame.LookVector * 1.5
		end
		return m
	end

	local function longShot(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local aim = S.aim(u, ps.aim, 120)
		local t = G.nearestEnemy(u.team, aim, 18)
		local start = t and G.pos(t) or aim
		-- riflesso del mirino: una stellina che pulsa sulla canna
		local glint = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = GLINT, neon = true, life = 0.8 })
		local dot = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = RED, neon = true, life = 0.8 })
		S.say(u.model, "...", RED, 0.6)
		S.anim(0.7, function(a)
			if not (u.alive and u.root) then
				return
			end
			local s = 0.4 + math.abs(math.sin(a * math.pi * 4)) * 1.4
			glint.Size = Vector3.new(s, s, s)
			glint.CFrame = CFrame.new(muzzleOf(u) + UP * 0.3)
			local tp = (t and t.alive) and G.pos(t) or start
			dot.CFrame = CFrame.new(tp + UP * 1.2)
		end)
		S.warn(S.ground(start), 2, 0.7, RED)
		S.seq({
			{ 0.7, function()
				if not (u.alive and u.root) then
					return
				end
				local m = muzzleOf(u)
				local goal = (t and t.alive) and G.pos(t) or start
				local still = t and t.alive and (G.pos(t) - start).Magnitude < 1.5
				local d = goal - m
				if d.Magnitude < 1 then
					d = u.root.CFrame.LookVector
				end
				local far = m + d.Unit * 260
				S.fx("muzzle", { pos = m, c = RED })
				S.show("shake", u, { r = 10, size = 0.6 })
				local list = G.targets(u.team, (m + far) / 2, 140)
				local n = 0
				for i = 1, #list do
					local o = list[i].u
					if G.hitDist(o, m, far) <= 1.3 + (o.radius or 1) then
						n = n + 1
						local perfect = still and o == t
						S.hitOne(u, o, (perfect and 20 or 13) * k, { knock = 35, fx = item.fx, bag = w })
						S.fx("beamhit", { pos = G.pos(o), c = RED })
						S.show("label", o, { tx = perfect and "COLPO PERFETTO!" or "PRESO!", c = perfect and GLINT or RED })
					end
				end
				-- scia rossa lunga tutta l'arena che si sfalda
				local trail = S.part({ size = Vector3.new(0.2, 0.2, 260), cf = CFrame.lookAt((m + far) / 2, far), color = RED, neon = true, transp = 0.1, life = 1.4 })
				S.anim(1.2, function(a)
					if trail.Parent then
						trail.Transparency = 0.1 + 0.9 * a
						trail.Size = Vector3.new(0.2 + a * 0.8, 0.2 + a * 0.8, 260)
					end
				end)
				for i = 1, 4 do
					S.show("sparkle", m + d.Unit * (i * 18), { c = RED, n = 5 })
				end
				if n == 0 then
					S.say(m + UP * 2, "MANCATO...", RED, 0.7)
				end
			end },
		})
		item.ready = G.now() + 1.7
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 2 ~= 1 then
				return false
			end
			return longShot(ps, item, w)
		end,
	}
end
