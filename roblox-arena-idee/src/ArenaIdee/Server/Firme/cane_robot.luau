-- CANE ROBOT (stella D, creatura): morde come sempre, ma ogni tanto passa in MODALITA' DRONE: abbaia con
-- voce metallica "BAU. BAU.", la coda diventa un'elica che gira sempre piu' forte e lo solleva da terra.
-- Gli occhi si accendono di rosso e due mirini laser seguono il nemico ("SCANSIONE..."); quando il
-- bersaglio e' agganciato compare il cerchio d'avviso, poi "PEW PEW!": due raggi rossi dagli occhi.
-- Infine l'elica rallenta, il cane riatterra e scodinzola: "BAU. MISSIONE COMPIUTA."
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(255, 40, 40)
	local STEEL = Color3.fromRGB(170, 180, 195)

	local function drone(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, RED)
		local h = math.clamp(me.height or 3, 2, 8)
		local rad = math.clamp(me.radius or 1.5, 1, 4)
		S.hold(me, 3.2)
		S.say(model, "BAU. BAU.", STEEL, 0.9)
		local eyes, blades, beams = {}, {}, {}
		for i = 1, 2 do
			eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = c, neon = true, life = 3.3 })
			blades[i] = S.part({ size = Vector3.new(0.25, 0.08, h * 0.7), color = STEEL, mat = "Metal", life = 3.3 })
			beams[i] = S.part({ size = Vector3.new(0.08, 0.08, 1), color = c, neon = true, transp = 1, life = 3.3 })
		end
		local spin, lift, aimOn, lock = 0, 0, false, nil
		local h0 = me.hover or 0
		S.loop(function(dt, tt)
			if not (me.alive and model.Parent and S.alive(rec)) or tt > 3.2 then
				for i = 1, 2 do
					S.remove(eyes[i])
					S.remove(blades[i])
					S.remove(beams[i])
				end
				if me.heldBy then
					me.heldBy.hover = h0
				end
				return false
			end
			local f = me.facing or Vector3.new(0, 0, -1)
			local sd = Vector3.new(-f.Z, 0, f.X)
			me.hover = h0 + lift * 3.5
			local p = me.pos + UP * me.hover
			local face = CFrame.lookAt(p, p + f)
			spin = spin + dt * (6 + lift * 30)
			for i = 1, 2 do
				local eye = p + f * (rad + 0.3) + UP * (h * 0.75) + sd * ((i == 1) and -0.35 or 0.35)
				eyes[i].CFrame = CFrame.new(eye)
				blades[i].CFrame = face * CFrame.new(0, h * 0.7, rad + 0.3) * CFrame.Angles(0, 0, spin + i * math.pi / 2) * CFrame.Angles(math.pi / 2, 0, 0)
				local to = lock or (t.alive and S.ground(G.pos(t))) or nil
				if aimOn and to then
					beams[i].Transparency = lock and 0 or 0.5
					beams[i].Size = Vector3.new(lock and 0.35 or 0.08, lock and 0.35 or 0.08, (to - eye).Magnitude)
					beams[i].CFrame = CFrame.lookAt((eye + to) / 2, to)
				else
					beams[i].Transparency = 1
				end
			end
			return true
		end, 3.4)
		S.anim(0.6, function(a)
			lift = S.ease.out(a)
		end)
		S.seq({
			{ 0.6, function()
				aimOn = true
				S.say(model, "SCANSIONE...", c, 0.8)
				S.show("holo", model, { tx = "BERSAGLIO", c = c, dur = 1 })
			end },
			{ 1.0, function()
				if not (t.alive and me.alive) then
					aimOn = false
					return
				end
				lock = S.ground(G.pos(t))
				S.warn(lock, 3.5, 0.75, c)
				aimOn = false
			end },
			{ 1.75, function()
				if not (me.alive and lock and S.alive(rec)) then
					return
				end
				aimOn = true
				S.show("label", lock + UP * 3, { tx = "PEW PEW!", c = c })
				S.fx("beamhit", { pos = lock, c = c })
				S.hit(me, lock, 3.5, 8 * k, { knock = 30, up = 10, stun = 0.4, fx = item.fx, bag = rec })
			end },
			{ 2.1, function()
				aimOn = false
				S.anim(0.6, function(a)
					lift = 1 - a
				end)
			end },
			{ 2.8, function()
				if me.alive and model.Parent then
					S.say(model, "BAU. MISSIONE COMPIUTA.", STEEL, 1)
					S.pose(model, "Tail", CFrame.Angles(0, 0.6, 0), 0.15)
				end
			end },
			{ 3.0, function()
				if model.Parent then
					S.pose(model, "Tail", CFrame.new(), 0.2)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 30,
				pause = 3.2,
				next = G.now() + 1,
				fn = function(me, t)
					return drone(me, t, rec)
				end,
			}
		end,
	}
end
