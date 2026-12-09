-- POLIZIOTTO (stella C): l'agente spara i suoi colpi storditori come sempre. Ogni tanto si ferma,
-- alza la mano e soffia nel fischietto ("FRRRIII!"): attorno al nemico spuntano quattro birilli
-- arancioni (il cerchio avvisa). "ALT!": tra i birilli si tende il nastro giallo e nero di una zona
-- transennata, che si stringe attorno al nemico (danno, rallentato). Intanto sul berretto si accende il
-- lampeggiante rosso-blu: cerchio attorno all'agente, poi "UIII-UOOO!" e l'onda della sirena stordisce
-- tutti gli altri nemici vicini.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(255, 40, 50)
	local BLUE = Color3.fromRGB(40, 110, 255)
	local TAPE = Color3.fromRGB(255, 220, 30)
	local CONE = Color3.fromRGB(255, 120, 30)

	local function cordon(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local h = math.clamp(S.height(model), 3, 10)
		local tp = S.ground(G.pos(t))
		S.hold(me, 2.8)
		S.pose(model, "ArmL", CFrame.Angles(math.rad(160), 0, 0), 0.25)
		S.say(model, "FRRRIII!", Color3.new(1, 1, 1), 0.9)
		S.show("ring", model, { c = Color3.new(1, 1, 1), n = 2, r = 8 })
		S.warn(tp, 4, 0.7, TAPE)

		-- quattro birilli attorno al nemico
		local cones = {}
		for i = 1, 4 do
			local ang = i * math.pi / 2 + math.pi / 4
			local off = Vector3.new(math.cos(ang), 0, math.sin(ang))
			local cp = S.part({ size = Vector3.new(0.4, 1.8, 1.8), shape = "Cylinder", color = CONE, life = 3 })
			cones[i] = { part = cp, off = off }
			cp.CFrame = CFrame.new(tp + off * 4.5 + UP * 0.9) * CFrame.Angles(0, 0, math.pi / 2)
			S.grow(cp, 0.1, 1, 0.2)
		end
		local tapes = {}
		-- il lampeggiante sul berretto
		local light = S.part({ size = Vector3.new(0.7, 0.5, 0.7), color = RED, neon = true, life = 3 })
		local victim = t
		S.loop(function(dt, tt)
			if not (model.Parent and light.Parent) or tt > 2.8 then
				S.remove(light)
				return false
			end
			light.CFrame = S.cf(model) * CFrame.new(0, h + 0.4, 0)
			light.Color = (math.floor(tt * 8) % 2 == 0) and RED or BLUE
			return true
		end, 3)

		S.seq({
			{ 0.7, function()
				if not (S.alive(rec) and model.Parent) then
					return
				end
				S.show("label", tp + UP * 5, { tx = "ALT!", c = TAPE })
				for i = 1, 4 do
					tapes[i] = S.part({ size = Vector3.new(0.15, 0.5, 6.4), color = i % 2 == 0 and TAPE or Color3.fromRGB(30, 30, 30), neon = i % 2 == 0, life = 2.2 })
				end
				if victim.alive then
					S.hitOne(me, victim, 6 * k, { knock = 0, slow = 2, fx = item.fx, bag = rec })
				end
				-- il recinto si stringe
				S.anim(1.1, function(a)
					local r = 4.5 - 2.5 * S.ease.out(a)
					for i = 1, 4 do
						local cp = cones[i].part
						if cp.Parent then
							cp.CFrame = CFrame.new(tp + cones[i].off * r + UP * 0.9) * CFrame.Angles(0, 0, math.pi / 2)
						end
					end
					for i = 1, 4 do
						local p1 = tp + cones[i].off * r + UP * 1.4
						local p2 = tp + cones[i % 4 + 1].off * r + UP * 1.4
						local tl = tapes[i]
						if tl and tl.Parent then
							tl.Size = Vector3.new(0.15, 0.5, (p2 - p1).Magnitude)
							tl.CFrame = CFrame.lookAt((p1 + p2) / 2, p2)
						end
					end
				end, function()
					if victim.alive and S.alive(rec) then
						S.hit(me, tp, 2.6, 7 * k, { knock = 0, stun = 0.8, fx = item.fx, bag = rec })
						S.show("label", tp + UP * 5, { tx = "IN ZONA ROSSA!", c = RED })
					end
					for i = 1, 4 do
						S.fade(cones[i].part, 0.5)
						if tapes[i] then
							S.fade(tapes[i], 0.5)
						end
					end
				end)
			end },
			{ 1.0, function()
				if model.Parent then
					S.warn(S.ground(G.pos(me)), 12, 0.7, BLUE)
				end
			end },
			{ 1.7, function()
				if not (S.alive(rec) and model.Parent and me.alive) then
					return
				end
				local p = G.pos(me)
				S.say(model, "UIII-UOOO!", BLUE, 1)
				S.show("ring", model, { c = RED, c2 = BLUE, n = 3, r = 12 })
				S.fx("pulse", { pos = p, r = 12, c = BLUE })
				S.hit(me, p, 12, 4 * k, { knock = 25, stun = 0.8, skip = { [victim] = true }, bag = rec })
				S.pose(model, "ArmL", CFrame.new(), 0.3)
			end },
		})
		return true
	end

	return {
		onSpawn = function(rec)
			local me = rec.units[1]
			if me and me.model then
				S.say(me.model, "IN SERVIZIO!", TAPE, 1.2)
			end
		end,
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 24,
				pause = 2.4,
				next = G.now() + 1.5,
				fn = function(me, t)
					return cordon(me, t, rec)
				end,
			}
		end,
	}
end
