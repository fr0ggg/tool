-- PISTOLA AD ACQUA (stella C, arma): gli spruzzi normali restano. Ogni 12 spruzzi "POMPA! POMPA!":
-- sopra la pistola si gonfia una bolla di pressione (barra "PRESSIONE") e a terra si accende la riga
-- del getto. Poi parte un getto lunghissimo e continuo, fatto di gocce che scorrono, che spinge
-- indietro chi ci sta davanti. Dove il getto finisce resta una pozzanghera azzurra: chi ci mette
-- piede scivola gambe all'aria ("SCIUF!") per qualche secondo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(80, 180, 255)
	local FOAM = Color3.fromRGB(220, 245, 255)

	local function handPos(u, dir)
		local chest = u.root.Position + UP * 0.8
		local m = G.muzzle and G.muzzle(u)
		if not m or (m - chest).Magnitude > 8 then
			m = chest + dir * 1.8
		end
		return m
	end

	-- pozzanghera scivolosa (una volta a testa, max 4 s)
	local function puddle(u, w, item, at, k)
		local r = 3.5
		local pool = S.part({ size = Vector3.new(0.12, r * 2, r * 2), shape = "Cylinder", color = WATER, transp = 0.35, mat = "Glass", life = 4.5, cf = CFrame.new(at + UP * 0.06) * CFrame.Angles(0, 0, math.pi / 2) })
		local slipped = {}
		S.loop(function(dt, t)
			if not pool.Parent or t > 4 then
				if pool.Parent then
					S.fade(pool, 0.4)
				end
				return false
			end
			-- i primi 0,5 s la pozza si allarga (avviso), poi scivola
			if t >= 0.5 then
				local list = G.targets(u.team, at, r)
				for i = 1, #list do
					local o = list[i].u
					if not slipped[o] then
						slipped[o] = true
						S.status(o, "stun", 0.7, 1, u)
						G.knock(o, Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * 30 + UP * 22)
						S.hitOne(u, o, 3 * k, { knock = 0, bag = w })
						S.show("label", G.pos(o) + UP * 3, { tx = "SCIUF!", c = FOAM })
					end
				end
			end
			return true
		end, 5)
	end

	local function blast(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or WATER)
		local dir = S.dir(u, ps.aim)
		local range = 26
		item.ready = math.max(item.ready or 0, G.now() + 1.7)

		-- 1) pompa e bolla di pressione
		S.say(u.model, "POMPA! POMPA!", c, 0.7)
		S.show("meter", u, { tx = "PRESSIONE", c = c, dur = 0.6 })
		local bub = S.part({ size = Vector3.new(0.6, 0.6, 0.6), shape = "Ball", color = c, mat = "Glass", transp = 0.3, life = 0.8 })
		S.anim(0.6, function(a)
			if bub.Parent and u.alive and u.root then
				local s = 0.6 + a * 1.4 + math.sin(a * 30) * 0.1
				bub.Size = Vector3.new(s, s, s)
				bub.CFrame = CFrame.new(handPos(u, dir) + UP * 0.9)
			end
		end, function()
			S.remove(bub)
		end)
		local endAt = S.ground(G.pos(u) + dir * range)
		for i = 1, 4 do
			S.warn(S.ground(G.pos(u) + dir * (i * range / 4)), 2.2, 0.6, c)
		end

		-- 2) il getto continuo: gocce che scorrono e spinta (piccoli colpi, max 4 a testa)
		S.seq({
			{ 0.6, function()
				if not (u.alive and u.root) then
					return
				end
				S.say(u.model, "SPLAAASH!", FOAM, 0.6)
				local drops = {}
				for i = 1, 6 do
					drops[i] = S.part({ size = Vector3.new(0.8, 0.8, 1.6), color = (i % 2 == 0) and c or FOAM, transp = 0.2, life = 1.1 })
				end
				local hits = {}
				local tick = 0
				S.anim(0.9, function(a, dt)
					if not (u.alive and u.root) then
						return
					end
					local from = handPos(u, dir)
					for i = 1, 6 do
						local f = (a * 3 + i / 6) % 1
						local p = from + dir * range * f + UP * (-1.5 * f * f)
						if drops[i].Parent then
							drops[i].CFrame = CFrame.lookAt(p, p + dir)
						end
					end
					tick = tick + dt
					if tick >= 0.2 then
						tick = 0
						local list = G.targets(u.team, (from + endAt) / 2, range / 2 + 3)
						for i = 1, #list do
							local o = list[i].u
							if G.hitDist(o, from, endAt + UP) <= 1.4 + (o.radius or 1) and (hits[o] or 0) < 4 then
								hits[o] = (hits[o] or 0) + 1
								S.hitOne(u, o, 2 * k, { knock = 35, fx = item.fx, bag = w })
							end
						end
					end
				end, function()
					for i = 1, 6 do
						S.remove(drops[i])
					end
					if u.alive then
						S.fx("geyser", { pos = endAt, r = 2, c = c })
						puddle(u, w, item, endAt, k)
					end
				end)
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 0) % 12 ~= 1 then
				return false
			end
			return blast(ps, item, w)
		end,
	}
end
