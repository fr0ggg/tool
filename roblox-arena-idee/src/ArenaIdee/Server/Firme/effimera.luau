-- EFFIMERA (stella N, summon): le effimere scoppiano sui nemici come sempre. Ma vivono un giorno solo, e
-- ogni tanto una vive la sua GIORNATA IN DUE SECONDI sopra il nemico: un soletto spunta all'orizzonte
-- ("ALBA! CHE EMOZIONE!"), sale fino a mezzogiorno sopra la sua testa ("PRANZO!") e diventa rosso
-- tramonto (il cerchio e' l'avviso). "IL SOLE TRAMONTA... SU DI TE!": il sole gli cade addosso, "PLOF!",
-- e si accendono le stelline della notte: "BUONANOTTE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DAWN = Color3.fromRGB(255, 170, 80)
	local NOON = Color3.fromRGB(255, 240, 110)
	local DUSK = Color3.fromRGB(255, 80, 70)
	local NIGHT = Color3.fromRGB(120, 140, 255)

	local function day(me, target, rec)
		if rec.dayBusy or not (S.alive(rec) and me.alive and me.model and target and target.alive) then
			return false
		end
		local u = S.owner(rec)
		if not (u and u.alive) then
			return false
		end
		rec.dayBusy = true
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, DUSK)
		local P = S.ground(G.pos(target))
		local s = G.flatDir(G.pos(me), P)
		if s.Magnitude < 0.1 then
			s = Vector3.new(1, 0, 0)
		end
		s = Vector3.new(-s.Z, 0, s.X)
		local L = 2.8
		S.hold(me, 2.2)
		local sun = S.part({ shape = "Ball", size = Vector3.new(2.2, 2.2, 2.2), color = DAWN, neon = true, life = L })
		local glow = S.part({ shape = "Ball", size = Vector3.new(3.4, 3.4, 3.4), color = DAWN, neon = true, transp = 0.75, life = L })
		local hz = S.part({ size = Vector3.new(0.15, 0.15, 16), color = DAWN, neon = true, transp = 0.4, life = 1.2,
			cf = CFrame.lookAt(P + UP * 0.2, P + UP * 0.2 + s) })
		local st = { pos = P - s * 8 + UP * 0.5, col = DAWN, swell = 1 }
		S.loop(function(dt, t)
			if not sun.Parent then
				return false
			end
			sun.CFrame = CFrame.new(st.pos)
			glow.CFrame = sun.CFrame
			local w = st.swell * (1 + math.sin(t * 9) * 0.06)
			sun.Size = Vector3.new(2.2, 2.2, 2.2) * w
			glow.Size = Vector3.new(3.4, 3.4, 3.4) * w
			sun.Color = st.col
			glow.Color = st.col
			return true
		end, L)
		S.say(me.model, "ALBA! CHE EMOZIONE!", DAWN, 0.9)
		S.warn(P, 4.5, 1.85, c)
		S.anim(0.9, function(a)
			local th = a * math.pi / 2
			st.pos = P - s * 8 * math.cos(th) + UP * (0.5 + 8 * math.sin(th))
			st.col = DAWN:Lerp(NOON, a)
		end)
		S.seq({
			{ 0.9, function()
				S.say(me.model, "MEZZOGIORNO! PRANZO!", NOON, 0.7)
				S.anim(0.75, function(a)
					st.col = NOON:Lerp(DUSK, a)
					st.swell = 1 + 0.5 * a
				end)
			end },
			{ 1.45, function()
				S.say(me.model, "IL SOLE TRAMONTA... SU DI TE!", DUSK, 0.8)
				local from = st.pos
				S.anim(0.38, function(a)
					st.pos = from:Lerp(P + UP * 1.2, a * a)
				end)
			end },
			{ 1.85, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", P + UP * 6, { tx = "PLOF!", c = DUSK, size = 1.3 })
				S.fx("nova", { c = DUSK, pos = P + UP, r = 4.5 })
				S.hit(me, P, 4.5, 9 * k, { knock = 10, up = 18, fx = item.fx, bag = rec })
				S.fade(sun, 0.3)
				S.fade(glow, 0.3)
			end },
			{ 2.1, function()
				S.show("glyphs", P + UP * 5, { tx = "*", c = NIGHT, mode = "burst", n = 10 })
				S.show("sparkle", P + UP * 3, { c = NIGHT, n = 10 })
				if me.alive and me.model then
					S.say(me.model, "BUONANOTTE!", NIGHT, 0.8)
				end
			end },
			{ 2.5, function()
				rec.dayBusy = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 35,
				pause = 2,
				next = G.now() + 0.4,
				fn = function(me, t)
					return day(me, t, rec)
				end,
			}
		end,
	}
end
