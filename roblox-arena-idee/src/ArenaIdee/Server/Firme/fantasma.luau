-- FANTASMA (stella A, potere): le luci sfarfallano e un "BUUU!" gigante (cinematica), poi diventi
-- un fantasma (la trasformazione normale). Sotto di te c'e' un cerchio gelido che tutti vedono:
-- chi ci passa attraverso resta paralizzato dalla paura (punto esclamativo). Alla fine lanci un
-- urlo spettrale (avviso 0,7 s) che spinge via tutti, e chi era gia' spaventato si fa piu' male.
return function(G, S)
	local PALE = Color3.fromRGB(210, 240, 255)
	local CYAN = Color3.fromRGB(140, 230, 255)
	local UP = Vector3.new(0, 1, 0)

	local function haunt(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.model) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item } -- tetto dei danni per questo uso
		local c = G.fxColor(item.fx, CYAN)
		local sz = math.clamp(item.size or 1, 0.7, 2)
		local p0 = G.pos(u)
		local dir = S.dir(u, ps.aim)
		local side = Vector3.new(-dir.Z, 0, dir.X)

		-- 1) luci che sfarfallano e BUUU!
		S.seq({
			{ 0, function()
				S.flash(p0 + UP * 3, PALE, 10)
			end },
			{ 0.2, function()
				S.flash(p0 + UP * 3 + side * 4, Color3.fromRGB(120, 120, 160), 8)
			end },
			{ 0.4, function()
				if u.alive then
					S.flash(G.pos(u) + UP * 3, PALE, 14)
					S.say(u.model, "BUUUUU!", PALE, 1.6)
				end
			end },
		})
		S.cine(u, {
			title = "BUUU!",
			c = PALE,
			shots = {
				{ from = p0 + dir * 5 + UP * 1.5, at = p0 + UP * 1.5, t = 0.9, fov = 50 },
				{ from = p0 + dir * 8 + side * 8 + UP * 7, at = p0 + UP * 1, t = 1.0, fov = 70 },
			},
		})

		-- 2) cerchio gelido che segue il fantasma (si vede: e' l'avviso)
		local scareR = 3.6 * sz
		local ring = S.part({ size = Vector3.new(0.2, scareR * 2, scareR * 2), shape = "Cylinder", color = c, neon = true, transp = 0.6, life = 8 })
		local scared = {}
		local trailAt = 0
		local screamAt = 6
		local screamed = false
		S.loop(function(dt, t)
			if not u.alive or not ring.Parent then
				if ring.Parent then
					S.fade(ring, 0.3)
				end
				return false
			end
			local me = G.pos(u)
			local g = S.ground(me)
			ring.CFrame = CFrame.new(g + UP * 0.12) * CFrame.Angles(0, t * 2, math.pi / 2)
			ring.Transparency = 0.55 + 0.2 * math.sin(t * 6)
			-- scia di ectoplasma
			if t >= trailAt and t < screamAt then
				trailAt = t + 0.35
				local blob = S.part({ size = Vector3.new(0.9, 0.9, 0.9), pos = me + Vector3.new(math.random() - 0.5, -0.5, math.random() - 0.5), shape = "Ball", color = PALE, neon = true, transp = 0.4, life = 1 })
				S.fly(blob, blob.Position, blob.Position + UP * 2, 0.8, 0)
				S.fade(blob, 0.8)
			end
			-- chi attraversi resta paralizzato (una volta sola a testa)
			if t >= 0.6 and t < screamAt then
				local list = G.targets(u.team, me, scareR)
				for i = 1, #list do
					local o = list[i].u
					if not scared[o] then
						scared[o] = true
						S.say(G.pos(o) + UP * 3, "!", Color3.fromRGB(255, 240, 80), 1.2)
						S.status(o, "stun", 1.4, 1, u)
						S.hit(u, G.pos(o), 0.3, 2 * k, { knock = 0, bag = bag })
					end
				end
			end
			-- 3) urlo spettrale: avviso, poi spinta per tutti
			if not screamed and t >= screamAt then
				screamed = true
				local r = 16 * sz
				S.warn(g, r, 0.7, c)
				S.say(u.model, "UUUUUUH...", PALE, 0.8)
				S.anim(0.7, function(a)
					if ring.Parent then
						ring.Size = Vector3.new(0.2, (scareR + (r - scareR) * a) * 2, (scareR + (r - scareR) * a) * 2)
					end
				end, function()
					if not u.alive then
						return
					end
					local at = G.pos(u)
					S.fx("nova", { big = true, c = PALE, pos = S.ground(at), r = r })
					S.fx("pulse", { c = c, pos = at, r = r })
					S.say(u.model, "UAAAAAAH!", PALE, 1)
					-- chi era gia' spaventato prende di piu'
					local calm = {}
					local list = G.targets(u.team, at, r)
					for i = 1, #list do
						if not scared[list[i].u] then
							calm[list[i].u] = true
						end
					end
					S.hit(u, at, r, 8 * k, { knock = 75, skip = scared, bag = bag })
					S.hit(u, at, r, 13 * k, { knock = 85, skip = calm, bag = bag })
					if ring.Parent then
						S.fade(ring, 0.4)
					end
				end)
			end
			return true
		end, 9)
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			haunt(ps, item)
		end,
	}
end
