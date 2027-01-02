-- PALLA DI ENERGIA (stella D, arma che spara): i colpi normali restano. Al primo colpo e poi ogni 4,
-- la "PALLA CARICA": la barra "CARICA" si riempie sopra di te e davanti alle tue mani nasce una sfera
-- di luce che ronza e cresce, con un anello che le gira intorno. La lasci cadere e la palleggi una
-- volta ("BOING!"), intanto sotto il nemico si accende il cerchio d'avviso; poi la calci: "ZAAP!",
-- lampo azzurro, e chi e' preso resta coi capelli dritti (punte di luce sulla testa) e stordito.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CYAN = Color3.fromRGB(90, 230, 255)
	local WHITE = Color3.fromRGB(235, 255, 255)

	-- capelli dritti: 5 punte luminose sulla testa per 2 secondi
	local function hair(t, c)
		local spikes = {}
		for i = 1, 5 do
			spikes[i] = S.part({ shape = "Wedge", size = Vector3.new(0.15, 1.3, 0.5), color = c, neon = true, life = 2.2 })
		end
		S.loop(function(dt, tt)
			if not t.alive or tt > 2 then
				for i = 1, 5 do
					S.remove(spikes[i])
				end
				return false
			end
			local head = G.pos(t) + UP * ((t.height or 5) * 0.5 + 0.6)
			for i = 1, 5 do
				local ang = i * math.pi * 2 / 5 + tt * 3
				spikes[i].CFrame = CFrame.new(head) * CFrame.Angles(0, ang, 0) * CFrame.Angles(0.35 + math.sin(tt * 30 + i) * 0.1, 0, 0) * CFrame.new(0, 0.6, 0)
			end
			return true
		end, 2.2)
	end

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
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or CYAN)
			local D = 2.2 * math.clamp(item.size or 1, 0.8, 1.8)
			local orb = S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = c, neon = true, transp = 0.1, life = 2.6 })
			local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 0.3, 0.3), color = WHITE, neon = true, transp = 0.4, life = 2.6 })
			S.show("meter", u, { tx = "CARICA", c = c, c2 = WHITE, dur = 0.8 })
			S.show("sparkle", u, { c = c, n = 10 })
			local target, land, kicked = nil, nil, false
			local function hand()
				return G.pos(u) + S.dir(u) * 2.4 + UP * 0.6
			end
			-- carica (0..0.8) e palleggio (0.8..1.4): la sfera segue il giocatore
			S.anim(1.4, function(a, dt)
				if not (orb.Parent and u.alive) or kicked then
					return
				end
				local s = math.min(1, a / 0.57) * D
				local p = hand()
				if a > 0.57 then
					local b = (a - 0.57) / 0.43
					p = p + UP * (-2.6 * math.sin(b * math.pi))
				end
				orb.Size = Vector3.new(s, s, s) * (1 + math.sin(a * 60) * 0.05)
				orb.CFrame = CFrame.new(p)
				ring.Size = Vector3.new(0.1, s * 1.5, s * 1.5)
				ring.CFrame = CFrame.new(p) * CFrame.Angles(a * 20, a * 13, 0) * CFrame.Angles(0, 0, math.pi / 2)
			end)
			S.seq({
				{ 0.8, function()
					if not (u.alive and orb.Parent) then
						return
					end
					target = S.enemy(u, 45)
					land = target and S.ground(G.pos(target)) or S.front(u, 18)
					S.warn(land, 4.5, 1.05, c)
					S.say(u.model, "BZZZZ...", c, 0.6)
				end },
				{ 1.1, function()
					if orb.Parent then
						S.show("label", orb.Position + UP * 2, { tx = "BOING!", c = WHITE })
					end
				end },
				{ 1.55, function()
					if not (u.alive and orb.Parent and land) then
						S.remove(orb)
						S.remove(ring)
						return
					end
					kicked = true
					S.remove(ring)
					S.say(u.model, "CALCIO!", c, 0.5)
					S.fly(orb, orb.Position, land + UP * 1.2, 0.3, 1.5, function()
						S.remove(orb)
						if not u.alive then
							return
						end
						S.flash(land, c, 7)
						S.show("label", land + UP * 3, { tx = "ZAAP!", c = c, size = 1.3 })
						S.show("bolt", land, { c = c })
						local _, list = S.hit(u, land, 4.5, 10 * k, { knock = 35, up = 15, stun = 0.8, fx = item.fx, bag = w })
						for j = 1, #(list or {}) do
							hair(list[j].u, c)
						end
					end)
				end },
			})
		end,
	}
end
