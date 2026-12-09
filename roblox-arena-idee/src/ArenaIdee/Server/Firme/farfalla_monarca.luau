-- FARFALLA MONARCA (stella G, potere): l'aura velenosa e la corsa veloce restano. In piu' parte la
-- MIGRAZIONE: da dietro di te arriva un fiume di farfalle arancioni che ondeggia nell'aria. A terra si
-- accende la loro rotta fino al nemico; lo stormo gli passa attraverso (velenoso!), piu' avanti fa
-- inversione, "SI TORNA A CASA!", lo riattraversa al ritorno e alla fine si disperde in un vortice.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(255, 140, 20)
	local BLACK = Color3.fromRGB(30, 25, 25)
	local N = 9

	local function migrate(ps, item)
		local u = ps.unit
		if not (u and u.alive) then
			return
		end
		local e = S.enemy(u, 55)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or ORANGE
		local c2 = item.colors[2] or BLACK
		local cp = G.fxColor(item.fx, c1)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		local side = Vector3.new(-d.Z, 0, d.X)
		local A = S.ground(G.pos(u) - d * 6) + UP * 3
		local B = P + d * 10 + UP * 3
		local wings = {}
		for i = 1, N do
			wings[i] = {
				S.part({ size = Vector3.new(1.1, 0.06, 0.9), color = (i % 3 == 0) and c2 or c1, life = 4 }),
				S.part({ size = Vector3.new(1.1, 0.06, 0.9), color = (i % 3 == 0) and c2 or c1, life = 4 }),
			}
		end
		-- s = avanzamento del capofila sulla rotta (0..1 andata, 1..2 ritorno)
		local s, spread = -0.3, 1
		local function posOf(i, tt)
			local si = s - i * 0.05
			local f = si
			if si > 1 then
				f = 2 - si
			end
			f = math.clamp(f, -0.2, 1.15)
			local base = A:Lerp(B, f)
			return base + side * (math.sin(tt * 3 + i) * 1.6 * spread) + UP * (math.sin(tt * 5 + i * 2) * 0.8)
		end
		S.loop(function(dt, tt)
			if not wings[1][1].Parent then
				return false
			end
			for i = 1, N do
				local p = posOf(i, tt)
				local flap = math.sin(tt * 28 + i) * 0.9
				local cf = S.face(p, (s > 1) and -d or d)
				wings[i][1].CFrame = cf * CFrame.Angles(0, 0, flap) * CFrame.new(-0.55, 0, 0)
				wings[i][2].CFrame = cf * CFrame.Angles(0, 0, -flap) * CFrame.new(0.55, 0, 0)
			end
			return tt < 4
		end, 4)
		S.say(u.model, "MIGRAZIONE!", c1, 0.8)
		for i = 1, 4 do
			S.warn(S.ground(A:Lerp(B, i / 4)), 3.5, 0.8, cp)
		end
		local function pass(from, to, dur, dmg)
			local seen, prev = {}, nil
			S.anim(dur, function(a)
				s = from + (to - from) * a
				local lead = posOf(0, 0)
				if prev and u.alive then
					S.sweep(u, prev, lead, 3, dmg, { knock = 10, fx = item.fx, bag = bag }, seen)
				end
				prev = lead
			end)
		end
		S.seq({
			{ 0.8, function() pass(0, 1.15, 0.8, 5 * k) end },
			{ 1.6, function()
				S.say(B, "SI TORNA A CASA!", c1, 0.9)
				for i = 1, 4 do
					S.warn(S.ground(B:Lerp(A, i / 4)), 3.5, 0.6, cp)
				end
				S.anim(0.5, function(a)
					s = 1.15 + 0.15 * a
				end)
			end },
			{ 2.15, function() pass(1.3, 2.2, 0.8, 4 * k) end },
			{ 3.0, function()
				S.fx("vortex", { c = c1, pos = A, r = 4, time = 0.8 })
				S.anim(0.8, function(a)
					spread = 1 + a * 4
				end)
				for i = 1, N do
					S.fade(wings[i][1], 0.8)
					S.fade(wings[i][2], 0.8)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			migrate(ps, item)
		end,
	}
end
