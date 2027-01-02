-- MEME (stella E, arma): le carte normali restano. Ogni dodici colpi, per tre colpi di fila (anche al primo),
-- invece delle carte spari una cornice quadrata con una faccia buffa scarabocchiata (occhi storti e bocca
-- a zigzag). Il cerchio d'avviso si accende dove arrivera': chi viene preso si piega in due dal ridere
-- ("AHAHAH!") e resta fermo un secondo. Il terzo meme di fila esce GIGANTE ("EPICO!"), arriva piu' lento
-- con un cerchio piu' grande e spinge via il bersaglio.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local INK = Color3.fromRGB(25, 25, 25)
	local LOL = Color3.fromRGB(255, 220, 60)

	-- una cornice con la faccia: ritorna le parti e una funzione che le mette in posa
	local function frame(s, col)
		local parts = {
			{ S.part({ size = Vector3.new(2.4 * s, 2.4 * s, 0.15), color = col, life = 2 }), CFrame.new() },
			{ S.part({ size = Vector3.new(2 * s, 2 * s, 0.1), color = WHITE, life = 2 }), CFrame.new(0, 0, -0.1) },
			{ S.part({ size = Vector3.new(0.3 * s, 0.45 * s, 0.1), color = INK, life = 2 }), CFrame.new(-0.45 * s, 0.4 * s, -0.16) },
			{ S.part({ size = Vector3.new(0.45 * s, 0.3 * s, 0.1), color = INK, life = 2 }), CFrame.new(0.45 * s, 0.35 * s, -0.16) * CFrame.Angles(0, 0, 0.4) },
			{ S.part({ size = Vector3.new(0.6 * s, 0.15 * s, 0.1), color = INK, life = 2 }), CFrame.new(-0.3 * s, -0.4 * s, -0.16) * CFrame.Angles(0, 0, 0.5) },
			{ S.part({ size = Vector3.new(0.6 * s, 0.15 * s, 0.1), color = INK, life = 2 }), CFrame.new(0.3 * s, -0.4 * s, -0.16) * CFrame.Angles(0, 0, -0.5) },
		}
		return function(cf)
			for i = 1, #parts do
				if parts[i][1].Parent then
					parts[i][1].CFrame = cf * parts[i][2]
				end
			end
		end, parts
	end

	local function shootMeme(ps, item, w, big)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, LOL)
		local foe = G.nearestEnemy(u.team, S.aim(u, ps.aim, 50), 14) or S.enemy(u, 40)
		local dir = S.dir(u, ps.aim)
		local at = foe and S.ground(G.pos(foe)) or S.front(u, 18, ps.aim)
		local s = big and 3 or 1
		local T = big and 0.8 or 0.55
		local R = big and 5 or 2.8
		local place, parts = frame(s * math.clamp(item.size or 1, 0.8, 1.5), item.colors[2] or INK)
		local from = G.pos(u) + dir * 2 + UP * 1.5
		local to = at + UP * (1.5 + s * 0.8)
		S.warn(at, R, T, c)
		if big then
			S.say(u.model, "EPICO!", LOL, 0.8)
		end
		S.anim(T, function(a)
			local p = from:Lerp(to, a) + UP * (2 * 4 * a * (1 - a))
			local d = to - from
			place(CFrame.lookAt(p, p - Vector3.new(d.X, 0, d.Z)) * CFrame.Angles(0, 0, math.sin(a * 12) * 0.3))
		end, function()
			for i = 1, #parts do
				S.remove(parts[i][1], 0.25)
			end
			if not u.alive then
				return
			end
			S.fx("pop", { pos = to, r = R, c = WHITE })
			local _, list = S.hit(u, at, R, (big and 8 or 3) * k, { knock = big and 60 or 2, up = big and 12 or nil, fx = item.fx, bag = w })
			for i = 1, #list do
				local o = list[i].u
				if not big then
					S.status(o, "stun", 1, 1, u)
				end
				S.show("label", o, { tx = big and "TROPPO FORTE!" or "AHAHAH!", c = LOL })
				S.show("glyphs", o, { tx = "HA", c = LOL, mode = "burst", dur = 1 })
			end
		end)
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w then
				return false
			end
			local m = (w.n or 1) % 12
			if m < 1 or m > 3 then
				return false
			end
			return shootMeme(ps, item, w, m == 3)
		end,
	}
end
