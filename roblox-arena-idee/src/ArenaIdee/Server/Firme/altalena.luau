-- ALTALENA (stella F, movimento): dietro di te spunta un'altalena e ti ci ritrovi seduto sopra. Due belle
-- spinte, sempre piu' in alto ("UNO!" "DUE!"), mentre sotto il nemico si accende il cerchio d'arrivo.
-- Al "TRE!" molli le catene e voli ad arco "WHEEE!" fino a piombargli addosso: "TONF!", con un'onda d'urto
-- fino al cerchio grande. L'altalena vuota dondola all'impazzata e il seggiolino colpisce chi passa.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(220, 50, 50)
	local STEEL = Color3.fromRGB(170, 175, 185)

	-- velocita' per arrivare da "from" a "to" in T secondi con la gravita'
	local function launch(from, to, T)
		local g = workspace.Gravity
		local d = to - from
		return Vector3.new(d.X / T, (d.Y + 0.5 * g * T * T) / T, d.Z / T)
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 5.5
			rec.expires = G.now() + 5.5
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c1 = item.colors[1] or RED
			local c2 = item.colors[2] or STEEL
			local cfx = G.fxColor(item.fx, c1)
			local R = 5 * math.clamp(item.size or 1, 0.8, 1.5)
			local R2 = 15
			local e0 = S.enemy(u, 55)
			local f = e0 and G.flatDir(G.pos(u), G.pos(e0)) or (dir or S.dir(u))
			local side = Vector3.new(-f.Z, 0, f.X)
			local base = S.ground(G.pos(u))
			local H, L = 8, 6.5
			local P = base + UP * H
			-- il telaio ad A, la sbarra, le catene e il seggiolino
			local frame = {}
			for s = -1, 1, 2 do
				for e = -1, 1, 2 do
					local top = P + side * s * 2.6
					local foot = base + side * s * 3.2 + f * e * 3
					frame[#frame + 1] = S.part({ size = Vector3.new(0.45, (top - foot).Magnitude, 0.45), cf = CFrame.lookAt((top + foot) / 2, foot) * CFrame.Angles(math.pi / 2, 0, 0), color = c1, mat = "Metal", life = 5.5 })
				end
			end
			frame[#frame + 1] = S.part({ size = Vector3.new(0.5, 0.5, 5.6), cf = CFrame.lookAt(P, P + side), color = c2, mat = "Metal", life = 5.5 })
			local chains = { S.part({ size = Vector3.new(0.15, L, 0.15), color = c2, mat = "Metal", life = 5.5 }), S.part({ size = Vector3.new(0.15, L, 0.15), color = c2, mat = "Metal", life = 5.5 }) }
			local seat = S.part({ size = Vector3.new(2.6, 0.3, 1.2), color = c1, mat = "Wood", life = 5.5 })
			for i = 1, #frame do
				local p = frame[i]
				local goal = p.CFrame
				S.anim(0.3, function(a)
					if p.Parent then
						p.CFrame = goal - UP * (1 - S.ease.back(a)) * H
					end
				end)
			end
			local ang = 0
			local function seatPos()
				return P - UP * L * math.cos(ang) + f * L * math.sin(ang)
			end
			S.loop(function()
				if not (S.alive(rec) and seat.Parent) then
					return false
				end
				local sp = seatPos()
				seat.CFrame = CFrame.lookAt(sp, sp + f) * CFrame.Angles(ang, 0, 0)
				for s = 1, 2 do
					local sg = (s == 1) and -1 or 1
					local a1 = P + side * sg * 1.2
					local b1 = sp + side * sg * 1.2
					chains[s].CFrame = CFrame.lookAt((a1 + b1) / 2, b1) * CFrame.Angles(math.pi / 2, 0, 0)
				end
				return true
			end, 5.5)
			S.ride(u, seat, 1.6)
			-- due spinte: l'ampiezza cresce, poi al TRE si molla in avanti in alto
			S.say(u.model, "UNO!", c1, 0.5)
			S.anim(1.55, function(a)
				local amp = 0.35 + 0.85 * a
				ang = math.sin(a * math.pi * 2.5) * amp
			end)
			local land = nil
			S.seq({
				{ 0.7, function()
					if u.alive then
						S.say(u.model, "DUE!", c1, 0.5)
					end
				end },
				{ 0.9, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local t = S.enemy(u, 55)
					land = t and S.ground(G.pos(t)) or S.ground(base + f * 18)
					S.warn(land, R, 1.25, cfx)
					S.warn(land, R2, 1.25, c2)
					S.show("spot", land, { c = cfx, dur = 1.2 })
				end },
				{ 1.55, function()
					if not (S.alive(rec) and u.alive and u.root and land) then
						return
					end
					S.unride(u)
					S.say(u.model, "TRE! WHEEE!", c1, 0.8)
					G.motion(u, "impulse", launch(seatPos() + UP * 2, land + UP * 3, 0.6))
					S.fx("dash", { c = c1, model = u.model })
				end },
				{ 2.15, function()
					if not (S.alive(rec) and u.alive and land) then
						return
					end
					S.show("label", land + UP * 5, { tx = "TONF!", c = c1, size = 1.3 })
					S.fx("thud", { pos = land, r = R })
					S.shake(land, 1.2)
					local _, inner = S.hit(u, land, R, 12 * k, { knock = 45, up = 25, stun = 0.5, fx = item.fx, bag = rec })
					-- l'onda d'urto dell'atterraggio arriva fino al cerchio grande
					local skip = {}
					for i = 1, #(inner or {}) do
						skip[inner[i].u] = true
					end
					S.show("ring", land, { c = c2, r = R2, n = 2 })
					S.hit(u, land, R2, 5 * k, { knock = 35, skip = skip, fx = item.fx, bag = rec })
				end },
			})
			-- l'altalena vuota dondola all'impazzata: il seggiolino colpisce chi passa (cerchio sempre acceso)
			G.after(1.6, function()
				if not S.alive(rec) then
					return
				end
				S.warn(S.ground(base + f * 4), 3, 0.6, cfx)
				S.warn(S.ground(base - f * 4), 3, 0.6, cfx)
				local seen = {}
				local last = seatPos()
				S.anim(2.6, function(a)
					ang = math.sin(a * math.pi * 2 * 3) * 1.1 * (1 - a * 0.6)
					local sp = seatPos()
					if a > 0.23 and u.alive then
						S.sweep(u, last, sp, 1.4, 5 * k, { knock = 40, bag = rec }, seen)
					end
					last = sp
				end, function()
					for i = 1, #frame do
						S.fade(frame[i], 0.5)
					end
					S.fade(seat, 0.5)
					S.fade(chains[1], 0.5)
					S.fade(chains[2], 0.5)
				end)
			end, "altalena")
		end,
	}
end
