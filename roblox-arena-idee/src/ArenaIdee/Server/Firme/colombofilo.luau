-- COLOMBOFILO (stella Q, summon): lo stormo di piccioni di citta' si lancia sui nemici come sempre. Ma prima
-- c'e' la GARA! Davanti a te spunta la colombaia di legno e i piccioni si mettono in fila, una corsia
-- ciascuno, puntati verso il nemico; dietro di lui si tende il nastro del traguardo. "PRONTI... ATTENTI..."
-- (le corsie accese sono l'avviso), "VIA!": lo sportello cade e lo stormo sfreccia dritto attraverso di
-- lui fino al nastro. Il vincitore fa il giro d'onore sopra la sua testa, "CRU CRU! PRIMO!", e scende in
-- picchiata del campione.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(170, 120, 70)
	local ROOF = Color3.fromRGB(180, 60, 50)
	local TAPE = Color3.fromRGB(250, 250, 250)
	local GOLD = Color3.fromRGB(255, 205, 60)

	local function race(rec)
		local u = S.owner(rec)
		if not (S.alive(rec) and u and u.alive) then
			return
		end
		local birds = {}
		for _, b in ipairs(rec.units or {}) do
			if b.alive and #birds < 6 then
				birds[#birds + 1] = b
			end
		end
		local e = S.enemy(u, 60)
		if #birds == 0 or not e then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, GOLD)
		local P = S.ground(G.pos(e))
		local O = S.ground(G.pos(u))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local A = O + d * 3
		local F = P + d * 4
		local L = 3.6
		local loft = S.part({ size = Vector3.new(5, 2.4, 1.6), color = item.colors[1] or WOOD, mat = "Wood", cf = S.face(A - d * 1.2 + UP * 1.2, d), life = L })
		local roof = S.part({ size = Vector3.new(5.6, 0.4, 2.2), color = ROOF, cf = S.face(A - d * 1.2 + UP * 2.6, d), life = L })
		local door = S.part({ size = Vector3.new(4.6, 2, 0.15), color = WOOD, mat = "Wood", life = L })
		local poleL = S.part({ size = Vector3.new(0.3, 4, 0.3), color = TAPE, cf = CFrame.new(F + side * 4 + UP * 2), life = L })
		local poleR = S.part({ size = Vector3.new(0.3, 4, 0.3), color = TAPE, cf = CFrame.new(F - side * 4 + UP * 2), life = L })
		local tape = S.part({ size = Vector3.new(8, 0.3, 0.08), color = TAPE, neon = true, cf = S.face(F + UP * 1.6, d), life = L })
		local st = { door = 0 }
		S.loop(function()
			if not door.Parent then
				return false
			end
			door.CFrame = S.face(A - d * 0.35 + UP * 0.2, d) * CFrame.Angles(-st.door, 0, 0) * CFrame.new(0, 1, 0)
			return S.alive(rec)
		end, 2.2)
		-- in fila sulla linea di partenza
		local lanes, spd, best = {}, {}, 1
		for i = 1, #birds do
			local off = ((i - 0.5) / #birds - 0.5) * 5
			lanes[i] = off
			spd[i] = 1 + math.random() * 0.35
			if spd[i] > spd[best] then
				best = i
			end
			local b = birds[i]
			S.hold(b, 3.3)
			b.pos = S.ground(A + side * off)
			b.facing = d
			b.hover = 1
		end
		S.say(loft, "PRONTI...", GOLD, 0.6)
		S.part({ size = Vector3.new(5.5, 0.1, (F - A).Magnitude), cf = CFrame.lookAt((A + F) / 2 + UP * 0.08, F + UP * 0.08), color = c, neon = true, transp = 0.6, life = 1.4 })
		S.seq({
			{ 0.4, function()
				S.say(loft, "ATTENTI...", GOLD, 0.5)
				S.warn(P, 3.2, 0.9, c)
			end },
			{ 0.9, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", A + UP * 6, { tx = "VIA!", c = GOLD, size = 1.4 })
				S.anim(0.15, function(a)
					st.door = 1.5 * a
				end)
				local seen = {}
				local last = {}
				for i = 1, #birds do
					last[i] = birds[i].pos
				end
				S.anim(0.75, function(a)
					for i = 1, #birds do
						local b = birds[i]
						if b.alive then
							local f = math.min(1, a * spd[i])
							local p = S.ground(A:Lerp(F, f) + side * lanes[i])
							b.pos = p
							b.facing = d
							b.hover = 1 + math.sin(f * math.pi) * 0.6
							S.sweep(b, last[i], p, 2, 6 * k, { knock = 14, up = 6, fx = item.fx, bag = rec }, seen)
							last[i] = p
						end
					end
				end, function()
					S.show("props", F + UP * 1.6, { mode = "cube", c = TAPE, n = 6, size = 0.3 })
					S.remove(tape)
					local w = birds[best]
					if w and w.alive then
						S.say(w.model or F, "CRU CRU! PRIMO!", GOLD, 0.8)
						S.show("sparkle", F + UP * 3, { c = GOLD, n = 8 })
					end
				end)
			end },
			{ 1.8, function()
				local w = birds[best]
				if not (w and w.alive and S.alive(rec)) then
					return
				end
				local Q = S.ground(e.alive and G.pos(e) or P)
				S.warn(Q, 3, 0.85, c)
				S.anim(0.6, function(a)
					if w.alive then
						local ang = a * math.pi * 2
						w.pos = S.ground(Q + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 3.5)
						w.facing = Vector3.new(-math.sin(ang), 0, math.cos(ang))
						w.hover = 6
					end
				end, function()
					local from = w.pos
					S.anim(0.2, function(a)
						if w.alive then
							w.pos = from:Lerp(Q, a)
							w.hover = 6 * (1 - a)
						end
					end, function()
						if not (w.alive and S.alive(rec)) then
							return
						end
						S.show("label", Q + UP * 5.5, { tx = "PICCHIATA DEL CAMPIONE!", c = GOLD, size = 1 })
						S.show("props", Q + UP, { mode = "wedge", c = Color3.fromRGB(170, 170, 185), n = 6, size = 0.3 })
						S.hit(w, Q, 3, 5 * k, { knock = 10, up = 8, fx = item.fx, bag = rec })
					end)
				end)
			end },
			{ 3.0, function()
				for _, p in ipairs({ loft, roof, door, poleL, poleR }) do
					S.fade(p, 0.4)
				end
				for i = 1, #birds do
					S.release(birds[i])
				end
			end },
		})
	end

	return {
		onSpawn = function(rec)
			G.after(0.3, function()
				race(rec)
			end, "colombofilo")
		end,
	}
end
