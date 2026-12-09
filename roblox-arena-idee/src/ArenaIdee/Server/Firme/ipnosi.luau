-- IPNOSI (stella D, raggio): il raggio normale resta. Al primo colpo e poi ogni 4, sopra il nemico vicino
-- scende un pendolo con una moneta dorata che oscilla ("GUARDA... IL... PENDOLO..."), con un cerchio
-- d'avviso sotto di lui. Se non scappa in tempo, davanti ai suoi occhi girano due spirali: viene da te
-- a braccia tese, incantato ("SI'... CAPO..."). Poi schiocchi le dita: "SNAP!" e lui, senza capire,
-- da' una spallata a chi gli sta vicino (anello d'avviso), mentre il filo si spezza e la moneta gli
-- cade in testa ("TOC!") e lo lascia confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MAGENTA = Color3.fromRGB(230, 60, 220)
	local GOLD = Color3.fromRGB(255, 205, 60)

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			local u = ps.unit
			if not (u and u.alive and u.root) then
				return
			end
			local o = S.enemy(u, 32)
			if not o then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or MAGENTA)
			local lock = S.ground(G.pos(o))
			local cord = S.part({ size = Vector3.new(0.06, 3, 0.06), color = Color3.fromRGB(230, 230, 230), life = 3 })
			local coin = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1.1, 1.1), color = GOLD, mat = "Metal", life = 3 })
			local eyes = {}
			for i = 1, 2 do
				eyes[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.08, 0.55, 0.55), color = c, neon = true, transp = 1, life = 3 })
			end
			local tranced, swinging = false, true
			S.loop(function(dt, t)
				if not (o.alive and u.alive and coin.Parent) or t > 2.9 then
					for i = 1, 2 do
						S.remove(eyes[i])
					end
					return false
				end
				local h = (o.height or 5)
				local p = G.pos(o)
				local toMe = G.flatDir(p, G.pos(u))
				local sd = Vector3.new(-toMe.Z, 0, toMe.X)
				if swinging then
					local piv = p + toMe * 1.6 + UP * (h * 0.5 + 3.5)
					local ang = math.sin(t * 5) * 0.7
					local cf = CFrame.lookAt(piv, piv + toMe) * CFrame.Angles(0, 0, ang)
					cord.CFrame = cf * CFrame.new(0, -1.5, 0)
					coin.CFrame = cf * CFrame.new(0, -3.2, 0) * CFrame.Angles(0, math.pi / 2, 0)
				end
				for i = 1, 2 do
					local eye = p + toMe * 0.9 + UP * (h * 0.32) + sd * ((i == 1) and -0.3 or 0.3)
					eyes[i].Transparency = tranced and 0 or 1
					eyes[i].CFrame = CFrame.lookAt(eye, eye + toMe) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(t * 12, 0, 0)
				end
				return true
			end, 3)
			S.say(u.model, "GUARDA... IL... PENDOLO...", c, 1)
			S.warn(lock, 4, 0.8, c)
			S.seq({
				{ 0.8, function()
					if not (o.alive and u.alive) then
						return
					end
					local d = G.pos(o) - lock
					if Vector3.new(d.X, 0, d.Z).Magnitude > 5 then
						S.say(o.model, "NON CI CASCO!", Color3.new(1, 1, 1), 0.8)
						return
					end
					tranced = true
					S.hitOne(u, o, 3 * k, { knock = 0, fx = item.fx, bag = w })
					S.status(o, "charm", 1.6, 1, u)
					S.show("glyphs", o, { tx = "@", c = c, n = 5 })
					S.say(o.model, "SI'... CAPO...", c, 1.2)
				end },
				{ 1.8, function()
					if tranced and o.alive then
						S.warn(S.ground(G.pos(o)), 8, 0.6, c)
					end
				end },
				{ 2.4, function()
					if not (tranced and o.alive and u.alive) then
						return
					end
					S.show("label", G.pos(u) + UP * 4, { tx = "SNAP!", c = c, size = 1.2 })
					local p = G.pos(o)
					S.show("ring", p, { c = c, r = 8 })
					S.hit(u, S.ground(p), 8, 6 * k, { knock = 40, skip = { [o] = true }, fx = item.fx, bag = w })
					-- il filo si spezza e la moneta cade in testa
					swinging = false
					S.remove(cord)
					S.fly(coin, coin.Position, p + UP * ((o.height or 5) * 0.5 + 0.3), 0.2, 0, function()
						S.remove(coin)
						if o.alive and u.alive then
							S.show("label", p + UP * 3, { tx = "TOC!", c = GOLD })
							S.hitOne(u, o, 4 * k, { knock = 10, fx = item.fx, bag = w })
							S.status(o, "confuse", 1.5, 1, u)
						end
					end)
				end },
			})
		end,
	}
end
