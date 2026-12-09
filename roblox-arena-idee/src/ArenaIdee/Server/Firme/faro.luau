-- FARO (stella E, raggio): il faro sale dal terreno alle tue spalle e la lanterna in cima si accende. Il fascio
-- di luce gira piano sull'arena come la lancetta di un orologio: davanti a lui a terra scorre una striscia
-- chiara (l'avviso di dove passera'). Chi viene illuminato resta abbagliato per un attimo. A ogni giro
-- completo la sirena da nebbia suona "BUUUU!" (prima l'anello d'avviso) e spinge via chi e' vicino al faro.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LIGHT = Color3.fromRGB(255, 245, 170)
	local RED = Color3.fromRGB(220, 40, 40)
	local TURN = 4 -- secondi per un giro
	local LEAD = math.rad(55) -- quanto la striscia d'avviso anticipa il fascio (~0,6 s)
	local REACH = 50

	local function flatAt(ang)
		return Vector3.new(math.cos(ang), 0, math.sin(ang))
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local c = G.fxColor(item.fx, LIGHT)
			rec.life = 10
			rec.expires = G.now() + 10
			local H = 12 * math.clamp(item.size or 1, 0.8, 1.4)
			local face = S.dir(u, rec.ps and rec.ps.aim)
			local base = S.ground(G.pos(u) - face * 5)
			local tower = S.model(item, { height = H })
			rec.faroModel = tower
			S.remove(tower, 10.5)
			S.anim(0.6, function(a)
				if tower.Parent then
					S.place(tower, S.face(base - UP * H * (1 - S.ease.out(a)), face))
				end
			end)
			S.shake(base, 0.6)
			S.say(base + UP * H, "SI ACCENDE!", c, 1)
			local lampPos = base + UP * H * 0.9
			local lamp = S.part({ shape = "Ball", size = Vector3.new(2.2, 2.2, 2.2), color = c, neon = true, transp = 1, cf = CFrame.new(lampPos), life = 10 })
			local beam = S.part({ size = Vector3.new(2.2, 2.2, REACH), color = c, neon = true, transp = 1, life = 10 })
			local hint = S.part({ size = Vector3.new(1.2, 0.08, REACH), color = c, neon = true, transp = 1, life = 10 })
			-- parte un po' prima del nemico, cosi' il primo passaggio arriva presto ma con l'avviso
			local foe = S.enemy(u, 70)
			local toward = foe and G.flatDir(base, G.pos(foe)) or face
			local ang = math.atan2(toward.Z, toward.X) - math.rad(75)
			local seen, turnStart, horns = {}, 0.7, 0
			S.loop(function(dt, t)
				if not S.alive(rec) or t > 9.6 then
					S.remove(lamp)
					S.remove(beam)
					S.remove(hint)
					return false
				end
				if t < 0.7 then
					lamp.Transparency = 1 - t / 0.7
					return true
				end
				lamp.Transparency = 0
				beam.Transparency = 0.55
				hint.Transparency = 0.6
				ang = ang + dt * math.pi * 2 / TURN
				local far = S.ground(base + flatAt(ang) * REACH)
				local mid = (lampPos + far) / 2
				beam.CFrame = CFrame.lookAt(mid, far)
				local hfar = S.ground(base + flatAt(ang + LEAD) * REACH)
				hint.CFrame = CFrame.lookAt((base + hfar) / 2 + UP * 0.1, hfar + UP * 0.1)
				-- chi sta sotto il fascio (a terra) resta abbagliato
				local a = base + UP * 2
				local b = far + UP * 2
				local hits = S.sweep(u, a, b, 2.5, 3 * k, { knock = 10, fx = item.fx, bag = rec }, seen)
				for i = 1, #hits do
					S.status(hits[i], "stun", 0.6, 1, u)
					S.show("label", G.pos(hits[i]) + UP * 4, { tx = "ABBAGLIATO!", c = c, size = 0.9 })
				end
				-- a ogni giro: la sirena da nebbia
				if t - turnStart >= TURN - 0.65 and horns < 2 and not rec.faroHorn then
					rec.faroHorn = true
					S.warn(base, 14, 0.65, RED)
					S.say(base + UP * H, "...", RED, 0.6)
					G.after(0.65, function()
						rec.faroHorn = nil
						if not (S.alive(rec) and u.alive) then
							return
						end
						horns = horns + 1
						turnStart = t + 0.65
						seen = {}
						S.show("label", base + UP * (H + 2), { tx = "BUUUU!", c = RED, size = 1.5 })
						S.show("ring", base + UP * 0.5, { c = c, r = 14, dur = 0.6 })
						S.shake(base, 0.8)
						S.hit(u, base, 14, 4 * k, { knock = 65, fx = item.fx, bag = rec })
					end, "faro sirena")
				end
				return true
			end, 10)
			S.seq({ { 9.6, function()
				if tower.Parent then
					S.anim(0.6, function(a)
						if tower.Parent then
							S.place(tower, S.face(base - UP * H * a, face))
						end
					end)
				end
			end } })
		end,
		onEnd = function(rec)
			if rec.faroModel and rec.faroModel.Parent then
				S.remove(rec.faroModel, 0.7)
			end
		end,
	}
end
