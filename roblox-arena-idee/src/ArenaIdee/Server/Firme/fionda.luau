-- FIONDA (stella C, arma): i tiri normali restano. Ogni terzo tiro "TIRA... TIRA...": l'elastico si
-- allunga dietro di te fino a diventare lunghissimo (barra "TENSIONE") mentre davanti, sulla linea di
-- tiro, si accendono quattro cerchi. Poi "SFIUUU!": il sasso parte basso e rimbalza sul prato come un
-- sasso piatto sull'acqua, saltello dopo saltello ("PLIC! PLIC! PLOC!"), e ogni rimbalzo colpisce chi
-- ci sta sopra con uno spruzzo d'erba. L'ultimo rimbalzo e' il piu' forte.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BAND = Color3.fromRGB(230, 60, 60)
	local STONE = Color3.fromRGB(130, 130, 140)
	local GRASS = Color3.fromRGB(110, 200, 90)

	local function handPos(u, dir)
		local chest = u.root.Position + UP * 0.8
		local m = G.muzzle and G.muzzle(u)
		if not m or (m - chest).Magnitude > 8 then
			m = chest + dir * 1.8
		end
		return m
	end

	local function skip(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or BAND)
		local dir = S.dir(u, ps.aim)
		local nSkips = math.clamp(3 + (item.count or 1), 4, 6)
		item.ready = math.max(item.ready or 0, G.now() + 1.5)

		-- punti dei rimbalzi: sempre piu' vicini fra loro, l'ultimo (il piu' forte) sul punto mirato
		local base = G.pos(u)
		local far = math.clamp((S.aim(u, ps.aim, 32) - base).Magnitude, 12, 32)
		local spots = {}
		for i = 1, nSkips do
			local f = 1 - (1 - i / nSkips) ^ 1.6
			spots[i] = S.ground(base + dir * (far * (0.25 + 0.75 * f)))
			S.warn(spots[i], (i == nSkips) and 3.5 or 2.5, 0.9 + i * 0.12 + far / 45, c)
		end

		-- l'elastico che si allunga dietro
		S.say(u.model, "TIRA... TIRA...", c, 0.8)
		S.show("meter", u, { tx = "TENSIONE", c = c, dur = 0.7 })
		local bandL = S.part({ size = Vector3.new(0.12, 0.12, 1), color = c, neon = true, life = 0.9 })
		local bandR = S.part({ size = Vector3.new(0.12, 0.12, 1), color = c, neon = true, life = 0.9 })
		S.anim(0.75, function(a)
			if not (u.alive and u.root and bandL.Parent) then
				return
			end
			local h = handPos(u, dir)
			local side = Vector3.new(-dir.Z, 0, dir.X) * 0.5
			local back = h - dir * (1 + 7 * S.ease.out(a))
			local function stretch(p, from, to)
				local mid = (from + to) / 2
				p.Size = Vector3.new(0.12, 0.12, (to - from).Magnitude)
				p.CFrame = CFrame.lookAt(mid, to)
			end
			stretch(bandL, h + side, back)
			stretch(bandR, h - side, back)
		end, function()
			S.remove(bandL)
			S.remove(bandR)
		end)

		S.seq({
			{ 0.75, function()
				if not (u.alive and u.root) then
					return
				end
				S.say(u.model, "SFIUUU!", c, 0.6)
				local stone = S.part({ size = Vector3.new(0.9, 0.35, 0.9), shape = "Cylinder", color = STONE, mat = "Slate", life = 4 })
				local words = { "PLIC!", "PLIC!", "PLOC!", "PLIC!", "PLAC!", "PLOC!" }
				local function hop(i, from)
					if i > nSkips or not stone.Parent then
						S.remove(stone)
						return
					end
					local to = spots[i]
					local dist = (to - from).Magnitude
					S.fly(stone, from, to + UP * 0.3, math.max(0.12, dist / 45), math.min(3, dist * 0.25), function()
						if not (u.alive and stone.Parent) then
							S.remove(stone)
							return
						end
						local last = i == nSkips
						S.fx("poof", { pos = to, r = 1.5, c = GRASS })
						S.show("ring", to, { c = GRASS, r = 2.5, n = 1 })
						S.say(to + UP * 2, words[i] or "PLIC!", c, 0.5)
						S.hit(u, to, last and 3.5 or 2.5, (last and 7 or 3) * k, { knock = last and 40 or 12, fx = item.fx, bag = w })
						hop(i + 1, to + UP * 0.3)
					end, 3)
				end
				hop(1, handPos(u, dir))
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 0) % 3 ~= 0 then
				return false
			end
			return skip(ps, item, w)
		end,
	}
end
