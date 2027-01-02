-- DIAMANTE (stella C, potere): oltre allo scudo di cristallo normale (rimanda i colpi), il diamante
-- sale sopra di te girando e un raggio di luce bianca gli cade dentro dal cielo ("PRISMA!"). Le sue
-- facce scompongono la luce: un filo colorato sottile prende la mira su ogni nemico (con il cerchio
-- d'avviso) e poi parte il raggio, ogni nemico di un colore dell'arcobaleno, due volte. Poi il diamante
-- scende e si spacca in sei schegge che ti girano attorno come uno scudo; quando lo scudo finisce
-- tremano ("CRAC...") e schizzano via tutte insieme.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(240, 250, 255)
	local SPECTRUM = {
		Color3.fromRGB(255, 60, 60), Color3.fromRGB(255, 150, 40), Color3.fromRGB(255, 235, 60),
		Color3.fromRGB(70, 230, 100), Color3.fromRGB(60, 140, 255), Color3.fromRGB(170, 80, 255),
	}

	local function prism(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local ice = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(150, 220, 255))
		local shieldT = math.clamp((item.p and item.p.time) or 4, 3, 6)

		-- 1) il diamante sale e gira sopra la testa
		local gem = S.model(item, { height = 2 })
		local spin = 0
		local hover = 6
		S.loop(function(dt, t)
			if not (gem.Parent and u.alive and u.root) then
				S.remove(gem)
				return false
			end
			spin = spin + dt * 4
			S.place(gem, CFrame.new(u.root.Position + UP * hover) * CFrame.Angles(0, spin, math.rad(20)))
			return true
		end, 3.5)
		local function gemPos()
			return u.root.Position + UP * hover
		end
		S.fx("line", { from = gemPos() + UP * 40, to = gemPos(), c = WHITE, w = 0.8, big = true })
		S.say(gem, "PRISMA!", WHITE, 1)

		-- 2) due raffiche di raggi colorati (prima il filo di mira, poi il raggio)
		local function volley(shift)
			if not (u.alive and u.root and gem.Parent) then
				return
			end
			local list = G.targets(u.team, G.pos(u), 40)
			for i = 1, math.min(#list, 4) do
				local o = list[i].u
				local col = SPECTRUM[((i + shift - 1) % #SPECTRUM) + 1]
				local p = S.ground(G.pos(o))
				S.show("beamto", p, { from = gemPos(), c = col, size = 0.15, dur = 0.7 })
				S.warn(p, 3.5, 0.7, col)
				G.after(0.7, function()
					if not (u.alive and u.root) then
						return
					end
					S.fx("line", { from = gemPos(), to = p + UP, c = col, w = 0.6, big = true })
					S.fx("beamhit", { pos = p + UP, c = col })
					S.hit(u, p + UP, 3.5, 6 * k, { fx = item.fx, knock = 20, bag = bag })
				end)
			end
		end

		-- 3) il diamante si spacca in schegge che orbitano (lo scudo)
		local function shatter()
			if not (u.alive and u.root and gem.Parent) then
				return
			end
			local at = gemPos()
			S.remove(gem)
			S.fx("pop", { pos = at, r = 4, c = ice })
			S.show("sparkle", at, { c = ice, c2 = WHITE, n = 18 })
			local shards = {}
			for i = 1, 6 do
				shards[i] = S.part({ shape = "Wedge", size = Vector3.new(0.5, 1.6, 1), color = (i % 2 == 0) and WHITE or ice, mat = "Glass", transp = 0.25, life = shieldT + 1 })
			end
			local rad = 3.5
			local shake = 0
			local flying = false
			-- scoppiano quando finisce lo scudo normale (partito insieme a questa mossa)
			local burst = math.max(1.4, shieldT - 2.2)
			S.loop(function(dt, t)
				if flying or not (u.alive and u.root and shards[1].Parent) then
					return false
				end
				local c0 = u.root.Position
				for i = 1, 6 do
					local a = t * 3 + i * math.pi / 3
					local jit = shake > 0 and Vector3.new(math.random(-10, 10), 0, math.random(-10, 10)) * shake * 0.02 or Vector3.new()
					shards[i].CFrame = CFrame.new(c0 + Vector3.new(math.cos(a) * rad, 0.5 + math.sin(t * 4 + i) * 0.5, math.sin(a) * rad) + jit) * CFrame.Angles(0, -a, 0)
				end
				return true
			end, burst + 0.2)
			-- avviso: tremano
			G.after(burst - 0.7, function()
				if not (u.alive and u.root) then
					return
				end
				shake = 1
				S.say(u.model, "CRAC...", ice, 0.7)
				S.warn(S.ground(G.pos(u)), 8, 0.7, ice)
			end)
			-- schizzano via tutte insieme
			G.after(burst, function()
				flying = true
				if not (u.alive and u.root) then
					for i = 1, 6 do
						S.remove(shards[i])
					end
					return
				end
				local c0 = u.root.Position
				for i = 1, 6 do
					local a = i * math.pi / 3
					local to = S.ground(c0 + Vector3.new(math.cos(a), 0, math.sin(a)) * 9) + UP * 0.5
					S.fly(shards[i], shards[i].Position, to, 0.3, 2, function()
						S.fade(shards[i], 0.4)
					end, 1)
				end
				S.show("label", c0 + UP * 3, { tx = "CRASH!", c = ice })
				S.hit(u, S.ground(c0) + UP, 8, 7 * k, { fx = item.fx, knock = 45, bag = bag })
			end)
		end

		S.seq({
			{ 0.3, function()
				volley(0)
			end },
			{ 1.1, function()
				volley(3)
			end },
			{ 1.8, function()
				S.anim(0.3, function(a)
					hover = 6 - 5 * S.ease.inOut(a)
				end, shatter)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			prism(ps, item)
		end,
	}
end
