-- DINOSAURO ROBOT (stella C): il T-rex di metallo si ferma con uno sbuffo di vapore e sopra la testa
-- compare lo schermo "BERSAGLIO... AGGANCIATO". Un sottile raggio rosso di puntamento spazza il
-- ventaglio davanti a lui da sinistra a destra (e' l'avviso): poi la mascella si spalanca e lo stesso
-- ventaglio lo ripassa un laser enorme, da destra a sinistra, che lascia una riga di scintille.
-- Ogni passo che fa dopo lascia una crepa elettrica che scintilla.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(255, 40, 60)
	local STEAM = Color3.fromRGB(220, 220, 230)

	local function rotY(v, ang)
		local c, s = math.cos(ang), math.sin(ang)
		return Vector3.new(v.X * c - v.Z * s, 0, v.X * s + v.Z * c)
	end

	local function sweepLaser(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or RED)
		local h = math.clamp(me.height or 5, 3, 12)
		S.hold(me, 3.2)
		local dir = G.flatDir(me.pos, G.pos(t))
		me.facing = dir
		local range = 22
		local half = math.rad(50)
		local mouth = me.pos + UP * h * 0.75 + dir * h * 0.4

		-- 1) vapore, schermo e raggio di puntamento (sinistra -> destra)
		S.show("smoke", model, { c = STEAM, n = 4 })
		S.show("screen", model, { tx = "BERSAGLIO_AGGANCIATO", c = c, dur = 1.4 })
		S.say(model, "BIP... BIP...", c, 0.9)
		local beam = S.part({ size = Vector3.new(0.12, 0.12, range), color = c, neon = true, transp = 0.4, life = 2.6 })
		local function aimBeam(d, w)
			if beam.Parent then
				local from = mouth
				local to = S.ground(from + d * range) + UP * 0.3
				beam.Size = Vector3.new(w, w, (to - from).Magnitude)
				beam.CFrame = CFrame.lookAt((from + to) / 2, to)
			end
		end
		S.anim(0.9, function(a)
			aimBeam(rotY(dir, -half + 2 * half * a), 0.12)
		end)
		S.warn(S.ground(me.pos + dir * range * 0.55), range * 0.5, 1.8, c)

		S.seq({
			-- 2) mascella aperta e laser vero (destra -> sinistra)
			{ 1.0, function()
				if not (me.alive and S.alive(rec)) then
					S.remove(beam)
					return
				end
				S.pose(model, "Jaw", CFrame.Angles(math.rad(40), 0, 0), 0.12)
				S.say(model, "ZRRRAAAK!", c, 0.9)
				local seen = {}
				local sparkAt = 0
				beam.Transparency = 0.05
				S.anim(0.8, function(a)
					if not me.alive then
						return
					end
					local d = rotY(dir, half - 2 * half * a)
					aimBeam(d, 1.4)
					local to = S.ground(mouth + d * range)
					local list = G.targets(me.team, mouth, range + 2)
					for i = 1, #list do
						local o = list[i].u
						if not seen[o] and G.hitDist(o, mouth, to) <= 1.6 + (o.radius or 1) then
							seen[o] = true
							S.hitOne(me, o, 9 * k, { knock = 35, fx = item.fx, bag = rec })
							S.fx("beamhit", { pos = G.pos(o), c = c })
						end
					end
					if a >= sparkAt then
						sparkAt = a + 0.2
						S.show("sparkle", to, { c = c, n = 4 })
					end
				end, function()
					S.fade(beam, 0.2)
				end)
			end },
			-- 3) richiude la mascella; i passi lasciano crepe elettriche
			{ 1.9, function()
				if model.Parent then
					S.pose(model, "Jaw", CFrame.new(), 0.2)
				end
				local last = me.pos
				local n = 0
				S.loop(function(dt, tt)
					if not (me.alive and S.alive(rec)) or tt > 3 or n >= 5 then
						return false
					end
					if (me.pos - last).Magnitude > 4 then
						last = me.pos
						n = n + 1
						local crack = S.part({ size = Vector3.new(0.3, 0.08, 2.5), cf = CFrame.new(S.ground(me.pos) + UP * 0.05) * CFrame.Angles(0, math.random() * 6, 0), color = Color3.fromRGB(120, 220, 255), neon = true, life = 1.2 })
						S.fade(crack, 1.1)
						S.show("sparkle", crack.Position, { c = Color3.fromRGB(120, 220, 255), n = 3 })
					end
					return true
				end, 4)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 22,
				pause = 3,
				fn = function(me, t)
					return sweepLaser(me, t, rec)
				end,
			}
		end,
	}
end
