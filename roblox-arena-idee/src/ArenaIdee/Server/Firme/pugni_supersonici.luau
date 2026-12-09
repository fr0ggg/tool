-- PUGNI SUPERSONICI (stella Q, melee): la raffica normale resta. Al primo colpo e poi ogni quarto tiri sei
-- pugni cosi' veloci che restano APPESI nell'aria, sei guantoni trasparenti a ventaglio con sopra la scritta
-- "PAUSA". Ti guardi attorno: "...E ADESSO?". Il cerchio sotto il nemico si accende e "PLAY!": i sei pugni
-- ripartono uno dopo l'altro, "TA-TA-TA-TA-TA-TA!", e alla fine si fondono in un guantone enorme che lo
-- spinge via: "FINE DEL REPLAY!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YEL = Color3.fromRGB(255, 220, 40)
	local RED = Color3.fromRGB(230, 40, 40)
	local N = 6

	local function burst(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 35)
		if not e then
			return
		end
		local k = S.mul(item)
		local cY = item.colors[1] or YEL
		local cR = item.colors[2] or RED
		local c = G.fxColor(item.fx, cY)
		local L = 3
		local O = G.pos(u)
		local d = G.flatDir(O, G.pos(e))
		local side = Vector3.new(-d.Z, 0, d.X)
		local P = S.ground(G.pos(e))
		local gl = {}
		for i = 1, N do
			local a = (i - (N + 1) / 2) * 0.32
			local spot = O + UP * (1.5 + (i % 2) * 1.2) + d * (3 + math.cos(a) * 1.5) + side * math.sin(a) * 4
			gl[i] = { part = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.4, 1.8), color = (i % 2 == 0) and cR or cY, neon = true, transp = 1, life = L }), spot = spot, done = false }
			gl[i].trail = S.part({ size = Vector3.new(0.3, 0.3, 2.4), color = Color3.new(1, 1, 1), neon = true, transp = 1, life = L })
		end
		S.say(u.model, "TROPPO VELOCI!", cY, 0.6)
		for i = 1, N do
			S.seq({ { (i - 1) * 0.08, function()
				local g = gl[i]
				if not g.part.Parent then
					return
				end
				g.part.Transparency = 0.45
				g.trail.Transparency = 0.6
				g.part.CFrame = CFrame.lookAt(g.spot, g.spot + d)
				g.trail.CFrame = CFrame.lookAt(g.spot - d * 1.6, g.spot)
				S.fx("pop", { c = c, pos = g.spot, r = 1 })
			end } })
		end
		S.seq({
			{ 0.55, function()
				S.show("label", O + d * 4 + UP * 5, { tx = "PAUSA", c = Color3.new(1, 1, 1), size = 1 })
				P = S.ground(e.alive and G.pos(e) or P)
				S.warn(P, 3.5, 1.9, c)
			end },
			{ 0.85, function()
				if u.alive then
					S.say(u.model, "...E ADESSO?", cR, 0.6)
				end
			end },
			{ 1.45, function()
				S.show("label", O + d * 4 + UP * 5, { tx = "PLAY!", c = c, size = 1.2 })
			end },
		})
		for i = 1, N do
			S.seq({ { 1.55 + (i - 1) * 0.1, function()
				local g = gl[i]
				if not (g.part.Parent and u.alive) then
					return
				end
				local from = g.spot
				local to = P + UP * 2.5
				g.trail.Transparency = 1
				S.anim(0.12, function(a)
					if g.part.Parent then
						g.part.CFrame = CFrame.lookAt(from:Lerp(to, a), to + d)
					end
				end, function()
					g.part.Transparency = 1
					S.fx("pulse", { c = c, pos = to, r = 2 })
					S.show("label", to + UP * (2 + i * 0.4), { tx = "TA!", c = (i % 2 == 0) and cR or cY, size = 0.7 })
					S.hit(u, P, 3.5, 2 * k, { knock = 3, fx = item.fx, bag = w })
				end)
			end } })
		end
		S.seq({ { 2.35, function()
			if not u.alive then
				return
			end
			local big = S.part({ shape = "Ball", size = Vector3.new(4.5, 4, 5), color = cY, neon = true, transp = 0.3, life = 0.6 })
			S.anim(0.25, function(a)
				if big.Parent then
					big.CFrame = CFrame.lookAt(P - d * 3 + d * 3 * a + UP * 2.5, P + d * 5 + UP * 2.5)
				end
			end, function()
				S.fade(big, 0.3)
			end)
			S.hit(u, P, 4, 6 * k, { knock = 50, up = 12, stun = 0.3, fx = item.fx, bag = w })
			S.show("label", P + UP * 7, { tx = "FINE DEL REPLAY!", c = cR, size = 1.2 })
			S.show("ring", P + UP * 2, { c = c, r = 6 })
		end } })
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			burst(ps, item, w)
		end,
	}
end
