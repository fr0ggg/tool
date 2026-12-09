-- TAVOLA DA SURF (stella E, cavalcatura): un'onda blu si alza dal pavimento sotto di te e ci surfi sopra.
-- Invece di andare dritto fai un "giro di boa" tutto intorno al nemico: la scia di schiuma disegna un
-- anello (avviso) che si chiude in un mulinello e lo strattona. Poi decolli dal labbro dell'onda,
-- fai un avvitamento in aria ("AVVITAMENTO!"), atterri di tavola al centro dell'anello (cerchio d'avviso)
-- e l'onda dietro di te si rovescia in avanti, verso dove guardi (la scia d'avviso si vede in volo).
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SEA = Color3.fromRGB(40, 150, 255)
	local FOAM = Color3.fromRGB(235, 250, 255)
	local SUN = Color3.fromRGB(255, 220, 60)

	local function run(rec, dir)
		local u = S.owner(rec)
		if not (u and u.alive) then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local cols = item.colors or {}
		local sea = G.fxColor(item.fx, SEA)
		local deck = cols[1] or Color3.fromRGB(60, 220, 210)
		local start = S.ground(G.pos(u))
		local board = S.part({ size = Vector3.new(1.6, 0.3, 5.5), cf = S.face(start + UP * 0.6, dir), color = deck, life = 4.5 })
		local stripe = S.part({ size = Vector3.new(0.4, 0.32, 5.2), color = cols[2] or SUN, life = 4.5 })
		local wave = S.part({ shape = "Wedge", size = Vector3.new(4, 2.5, 5), color = sea, mat = "Glass", transp = 0.3, life = 4.5 })
		local pos, face = start, dir
		local lift = 0
		local function place()
			local cf = S.face(pos + UP * (1.6 + lift), face)
			board.CFrame = cf
			stripe.CFrame = cf
			wave.CFrame = S.face(pos + UP * 0.9, -face) * CFrame.new(0, 0, -1.5)
		end
		S.anim(0.25, function(a)
			lift = -1.5 + 1.5 * a
			place()
		end)
		S.ride(u, board, 3.2)
		S.say(board, "SI SURFA!", sea, 0.7)
		S.seq({ { 0.25, function()
			if not (S.alive(rec) and u.alive) then
				return
			end
			-- 1) giro di boa intorno al nemico
			local e = S.enemy(u, 45)
			local c = S.ground(e and G.pos(e) or (start + dir * 16))
			local R = 8 * math.clamp(item.size or 1, 0.8, 1.4)
			local off = pos - c
			off = Vector3.new(off.X, 0, off.Z)
			if off.Magnitude < 1 then
				off = -dir
			end
			local a0 = math.atan2(off.Z, off.X)
			local r0 = off.Magnitude
			S.warn(c, R, 1.3, sea)
			S.show("ring", c, { c = FOAM, r = R, dur = 1.3 })
			local last = pos
			S.anim(1.3, function(a)
				if not board.Parent then
					return
				end
				local ang = a0 + a * math.pi * 2
				local rr = r0 + (R - r0) * math.min(1, a * 3)
				pos = S.ground(c + Vector3.new(math.cos(ang), 0, math.sin(ang)) * rr)
				local d = Vector3.new(pos.X - last.X, 0, pos.Z - last.Z)
				if d.Magnitude > 0.05 then
					face = d.Unit
				end
				last = pos
				lift = 0.4 * math.sin(a * 20)
				place()
			end, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.fx("vortex", { pos = c, r = R, c = sea, time = 0.6 })
				S.hit(u, c, R, 5 * k, { knock = 10, slow = 1.5, fx = item.fx, bag = rec })
				S.say(c + UP * 3, "MULINELLO!", FOAM, 0.8)
				-- 2) decollo, avvitamento e atterraggio al centro
				S.warn(c, 5, 0.8, SUN)
				S.say(board, "AVVITAMENTO!", SUN, 0.8)
				-- dove si rovescera' l'onda all'atterraggio (bloccato qui: verso dove guardi)
				local fwd = S.dir(u)
				local tip = S.ground(c + fwd * 16)
				for i = 1, 3 do
					S.warn(S.ground(c + fwd * (i * 5)), 3, 0.9, sea)
				end
				local from = pos
				local f0 = face
				S.anim(0.8, function(a)
					if not board.Parent then
						return
					end
					pos = from:Lerp(c, a)
					lift = 12 * math.sin(a * math.pi)
					local ang = a * math.pi * 2
					face = Vector3.new(f0.X * math.cos(ang) - f0.Z * math.sin(ang), 0, f0.X * math.sin(ang) + f0.Z * math.cos(ang))
					place()
				end, function()
					S.unride(u)
					if not S.alive(rec) then
						return
					end
					S.fx("geyser", { pos = c, r = 5, c = sea })
					S.show("label", c + UP * 5, { tx = "TAVOLATA!", c = SUN })
					S.hit(u, c, 5, 9 * k, { knock = 40, up = 25, fx = item.fx, bag = rec })
					-- l'onda si rovescia in avanti e travolge chi c'e' sotto
					S.anim(0.35, function(a)
						if wave.Parent then
							wave.CFrame = S.face(c:Lerp(tip, a) + UP * (1.4 - a), fwd)
						end
					end, function()
						if S.alive(rec) then
							S.line(u, c, tip, 3, 6 * k, { knock = 45, slow = 1.5, fx = item.fx, bag = rec })
							S.say(tip + UP * 3, "SPLASH!", FOAM, 0.7)
						end
						S.fade(wave, 0.4)
					end)
					S.fade(board, 0.8)
					S.fade(stripe, 0.8)
				end)
			end)
		end } })
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 5
			rec.expires = G.now() + 5
			run(rec, dir or S.dir(S.owner(rec)))
		end,
	}
end
