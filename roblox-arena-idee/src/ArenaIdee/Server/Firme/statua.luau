-- STATUA (stella E, potere): diventi di pietra come sempre, ma prima sali su un piedistallo di marmo con la
-- targa dorata e resti in posa, immobile ("IN POSA."): per un paio di secondi i colpi ti fanno pochissimo e
-- invece di ferirti ti lasciano crepe scure addosso ("CRAC!"). Poi la pietra scricchiola (cerchio d'avviso):
-- le crepe esplodono in schegge di marmo tutt'attorno, piu' crepe hai preso e piu' fanno male.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MARBLE = Color3.fromRGB(235, 232, 225)
	local GOLD = Color3.fromRGB(230, 185, 70)
	local CRACK = Color3.fromRGB(45, 40, 40)
	local POSE = 2.4

	local function pose(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = item.colors[1] or MARBLE
		local total = (item.p and item.p.time) or 10
		local t0 = G.now()
		-- in posa: fermo e quasi intoccabile; dopo, la pietra normale
		G.buff(u, "speed", 0.05, POSE)
		G.buff(u, "armor", 0.9, POSE)
		G.after(POSE, function()
			if u.alive and total - POSE > 0.3 then
				G.buff(u, "speed", 0.55, total - POSE)
				G.buff(u, "armor", 0.8, total - POSE)
			end
		end, "statua")
		local g = S.ground(G.pos(u))
		local base = S.part({ size = Vector3.new(3.6, 1.2, 3.6), color = c, mat = "Marble", life = POSE + 1, cf = CFrame.new(g - UP * 0.6) })
		local plaque = S.part({ size = Vector3.new(1.6, 0.5, 0.1), color = GOLD, mat = "Metal", life = POSE + 1 })
		local look = S.dir(u, nil)
		S.anim(0.3, function(a)
			if base.Parent then
				base.CFrame = S.face(g + UP * (-0.6 + 0.9 * a), look)
				plaque.CFrame = base.CFrame * CFrame.new(0, 0, -1.85)
			end
		end)
		S.say(u.model, "IN POSA.", c, 1)
		S.show("sparkle", u, { c = c, n = 6 })
		-- le crepe: una per ogni colpo preso, attaccate al corpo
		local cracks, seenHit = {}, u.lastHit
		S.loop(function()
			if not (u.alive and u.root) or G.now() - t0 > POSE then
				for i = 1, #cracks do
					S.remove(cracks[i].p)
				end
				return false
			end
			if u.lastHit and u.lastHit ~= seenHit and u.lastHit > t0 and #cracks < 6 then
				seenHit = u.lastHit
				local off = CFrame.new((math.random() - 0.5) * 1.4, (math.random() - 0.3) * 2.2, -0.62) * CFrame.Angles(0, 0, math.random() * 3)
				cracks[#cracks + 1] = { p = S.part({ size = Vector3.new(0.12, 1.3, 0.05), color = CRACK, life = POSE + 0.5 }), off = off }
				S.show("label", G.pos(u) + UP * 4, { tx = "CRAC!", c = CRACK, size = 0.8 })
			end
			for i = 1, #cracks do
				if cracks[i].p.Parent then
					cracks[i].p.CFrame = u.root.CFrame * cracks[i].off
				end
			end
			return true
		end, POSE + 0.5)
		S.seq({
			{ POSE - 0.65, function()
				if u.alive then
					S.say(u.model, "SCRICCH...", CRACK, 0.6)
					S.warn(S.ground(G.pos(u)), 7, 0.65, c)
					S.shake(G.pos(u), 0.3)
				end
			end },
			{ POSE, function()
				if not u.alive then
					return
				end
				local n = #cracks
				local p = G.pos(u)
				S.show("label", p + UP * 5, { tx = "SBRAAAK!", c = c, size = 1.3 })
				S.flash(p, c, 7)
				for i = 1, 6 + n do
					local ang = i / (6 + n) * math.pi * 2
					local shard = S.part({ shape = "Wedge", size = Vector3.new(0.3, 0.8, 0.6), color = (i % 3 == 0) and CRACK or c, mat = "Marble", life = 1 })
					S.fly(shard, p + UP, S.ground(p + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 7) + UP * 0.3, 0.45, 2.5, nil, 2)
				end
				S.hit(u, p, 7, (5 + 2.5 * n) * k, { knock = 45, up = 10, fx = item.fx, bag = bag })
				S.fade(base, 0.4)
				S.fade(plaque, 0.4)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			pose(ps, item)
		end,
	}
end
