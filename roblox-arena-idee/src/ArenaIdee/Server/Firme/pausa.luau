-- PAUSA (stella F, potere): oltre all'onda che ferma chi ti sta vicino, sopra di te compare un enorme
-- simbolo di pausa (le due sbarre bianche). Vola sopra il nemico, lampeggia (cerchio d'avviso) e le due
-- sbarre gli piombano ai lati: "PAUSA" e lui resta grigio e immobile mentre girano i puntini di attesa.
-- Poi le sbarre si piegano e diventano un grande triangolo "PLAY" che parte e lo spinge via lontano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 245, 250)
	local GREY = Color3.fromRGB(150, 150, 160)
	local GREEN = Color3.fromRGB(80, 220, 120)

	local function pause(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or WHITE
		local cg = item.colors[2] or GREY
		local cp = G.fxColor(item.fx, GREEN)
		local sz = math.clamp(item.size or 1, 0.8, 1.5)
		local R = 4 * sz
		local bars = {
			S.part({ size = Vector3.new(1.2, 5, 1.2) * sz, color = c1, neon = true, life = 3.6 }),
			S.part({ size = Vector3.new(1.2, 5, 1.2) * sz, color = c1, neon = true, life = 3.6 }),
		}
		local f = S.dir(u, ps.aim)
		local side = Vector3.new(-f.Z, 0, f.X)
		local centre = G.pos(u) + UP * 7
		local gap, drop = 1.2, 0
		local follow = true
		S.loop(function(dt, t)
			if t > 3.5 then
				return false
			end
			if follow and u.alive then
				centre = G.pos(u) + UP * 7
			end
			for s = 1, 2 do
				local sg = (s == 1) and -1 or 1
				local b = bars[s]
				if b.Parent then
					b.CFrame = S.face(centre - UP * drop + side * sg * gap * sz, f)
				end
			end
			return true
		end, 3.6)
		S.say(u.model, "UN ATTIMO!", c1, 0.7)
		local at, victims = nil, {}
		S.seq({
			-- 1) vola sopra il nemico e lampeggia (mira bloccata)
			{ 0.2, function()
				if not u.alive then
					return
				end
				local t = S.enemy(u, 45)
				at = S.ground(t and G.pos(t) or (G.pos(u) + f * 14))
				f = G.flatDir(G.pos(u), at)
				side = Vector3.new(-f.Z, 0, f.X)
				follow = false
				local from = centre
				S.anim(0.35, function(a)
					centre = from:Lerp(at + UP * 9, S.ease.out(a))
				end)
				S.warn(at, R, 0.8, c1)
				S.show("glyphs", at + UP * 6, { tx = "||", c = c1, n = 3, mode = "spin", dur = 0.7 })
			end },
			-- 2) le sbarre piombano ai lati: PAUSA
			{ 1.0, function()
				if not (u.alive and at) then
					return
				end
				gap = 2.2
				S.anim(0.12, function(a)
					drop = 6.5 * a
				end)
				S.show("label", at + UP * 6, { tx = "PAUSA", c = c1, size = 1.3 })
				S.fx("thud", { pos = at, r = R })
				local _, list = S.hit(u, at, R, 4 * k, { knock = 0, stun = 1.3, fx = item.fx, bag = bag })
				for i = 1, #(list or {}) do
					local v = list[i].u
					victims[#victims + 1] = v
					S.show("tint", v, { c = cg, dur = 1.3 })
					S.show("glyphs", v, { tx = ".", c = c1, n = 6, mode = "orbit", dur = 1.2 })
				end
			end },
			-- 3) le sbarre diventano PLAY: la striscia dove passera' (avviso fermo 0,7 s)
			{ 1.6, function()
				if not (u.alive and at) then
					return
				end
				for i = 1, 3 do
					S.warn(S.ground(at + f * (i - 1) * 4), 3, 0.7, cp)
				end
				for s = 1, 2 do
					local b = bars[s]
					if b.Parent then
						S.anim(0.5, function(a)
							if b.Parent then
								b.Color = c1:Lerp(cp, a)
							end
						end)
					end
				end
				S.show("bubble", at + UP * 7, { tx = "RIPRENDI...", c = cp })
			end },
			{ 2.3, function()
				for s = 1, 2 do
					S.remove(bars[s])
				end
				if not (u.alive and at) then
					return
				end
				-- il triangolo: due cunei uno sull'altro, punta in avanti
				local tri = {
					S.part({ shape = "Wedge", size = Vector3.new(1, 3, 4) * sz, color = cp, neon = true, life = 1 }),
					S.part({ shape = "Wedge", size = Vector3.new(1, 3, 4) * sz, color = cp, neon = true, life = 1 }),
				}
				S.show("label", at + UP * 6, { tx = "PLAY!", c = cp, size = 1.4 })
				local p0 = at - f * 3 + UP * 3 * sz
				local seen = {}
				local last = p0
				S.anim(0.45, function(a)
					local p = p0 + f * 14 * S.ease.out(a)
					local base = CFrame.lookAt(p, p + f)
					if tri[1].Parent then
						tri[1].CFrame = base * CFrame.new(0, 1.5 * sz, 0)
						tri[2].CFrame = base * CFrame.new(0, -1.5 * sz, 0) * CFrame.Angles(0, 0, math.pi)
					end
					S.sweep(u, last, p, 2.5 * sz, 8 * k, { knock = 75, up = 15, fx = item.fx, bag = bag }, seen)
					last = p
				end, function()
					S.fade(tri[1], 0.3)
					S.fade(tri[2], 0.3)
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			pause(ps, item)
		end,
	}
end
