-- METROPOLITANA (stella H, movimento): sparisci sottoterra e riemergi lontano come sempre. Intanto attorno
-- al nemico piu' vicino spuntano dal pavimento le porte scorrevoli della metro, aperte, con le lucine che
-- lampeggiano: "DIN DON! PORTE IN CHIUSURA" (il cerchio e' l'avviso). Le porte si chiudono di colpo su di
-- lui, "SBAM!", e subito dietro passa sfrecciando il treno: lo spostamento d'aria lo sbatte via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(190, 195, 205)
	local BLUE = Color3.fromRGB(40, 90, 200)
	local AMBER = Color3.fromRGB(255, 170, 30)

	local function run(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[2] or BLUE)
		local body = item.colors[1] or SILVER
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		S.say(G.pos(u) + UP * 5, "FERMATA: ARENA!", c, 0.9)
		local P, d, side
		local doors, lamps = {}, {}
		local gap = 4.5
		local rise = 0
		S.seq({
			{ 0.4, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 70)
				d = S.dir(u, ps.aim)
				P = S.ground(e and G.pos(e) or (G.pos(u) + d * 12))
				local fd = G.flatDir(G.pos(u), P)
				if e and fd.Magnitude > 0.5 and (P - G.pos(u)).Magnitude > 3 then
					d = fd
				end
				side = Vector3.new(-d.Z, 0, d.X)
				for i = 1, 2 do
					doors[i] = S.part({ size = Vector3.new(3 * sz, 6 * sz, 0.4), color = body, mat = "Metal", life = 2.8 })
					lamps[i] = S.part({ size = Vector3.new(0.7, 0.4, 0.5), color = AMBER, neon = true, life = 2.8 })
				end
				local win = { S.part({ size = Vector3.new(1.6 * sz, 2.4 * sz, 0.5), color = Color3.fromRGB(150, 210, 255), mat = "Glass", transp = 0.3, life = 2.8 }),
					S.part({ size = Vector3.new(1.6 * sz, 2.4 * sz, 0.5), color = Color3.fromRGB(150, 210, 255), mat = "Glass", transp = 0.3, life = 2.8 }) }
				S.loop(function(dt, tt)
					if not doors[1].Parent then
						return false
					end
					local base = CFrame.lookAt(P, P + d)
					for i = 1, 2 do
						local s = (i == 1) and -1 or 1
						local x = s * (gap * 0.5 + 1.5) * sz
						local cf = base * CFrame.new(x, (3 - 6 * (1 - rise)) * sz, 0)
						doors[i].CFrame = cf
						win[i].CFrame = cf * CFrame.new(0, 1 * sz, 0)
						lamps[i].CFrame = base * CFrame.new(s * 3.2 * sz, (6.4 - 6.4 * (1 - rise)) * sz, 0)
						lamps[i].Transparency = (math.floor(tt * 5) % 2 == 0) and 0 or 0.8
					end
					return tt < 2.7
				end, 2.8)
				S.anim(0.3, function(a)
					rise = S.ease.out(a)
				end)
				S.warn(P, 3.2 * sz, 1.0, AMBER)
				S.show("label", P + UP * 8, { tx = "DIN DON!", c = AMBER, size = 0.8 })
				S.say(P + UP * 9.5, "PORTE IN CHIUSURA", c, 0.9)
			end },
			{ 1.4, function()
				if not (u.alive and P) then
					return
				end
				S.anim(0.12, function(a)
					gap = 4.5 * (1 - a) + 0.05
				end)
			end },
			{ 1.52, function()
				if not (u.alive and P) then
					return
				end
				S.show("label", P + UP * 6, { tx = "SBAM!", c = body, size = 1.1 })
				S.show("shake", P, { r = 14, size = 0.6 })
				local _, list = S.hit(u, P, 3.2 * sz, 9 * k, { stun = 0.7, knock = 2, fx = item.fx, bag = bag })
				for j = 1, #(list or {}) do
					S.show("bubble", list[j].u, { tx = "ASPETTATE!", c = c })
				end
				-- la corsia del treno, appena dietro le porte
				S.warn(P + d * 2.5, 3.5, 0.65, c)
				S.show("label", P + d * 2.5 + UP * 4, { tx = "ALLONTANARSI!", c = AMBER, size = 0.6 })
			end },
			{ 1.8, function()
				gap = 4.5
			end },
			{ 2.17, function()
				if not (u.alive and P) then
					return
				end
				local lane = P + d * 2.5
				local car = S.part({ size = Vector3.new(16, 5, 4) * sz, color = body, mat = "Metal", life = 0.7 })
				local stripe = S.part({ size = Vector3.new(16.1, 0.8, 4.1) * sz, color = c, neon = true, life = 0.7 })
				local from = lane - side * 30 + UP * 2.6 * sz
				local seen = {}
				local prev = from
				S.say(car, "VUUUUSH!", c, 0.5)
				S.anim(0.4, function(a)
					if not car.Parent then
						return
					end
					local p = from + side * (60 * a)
					local cf = CFrame.lookAt(p, p + d)
					car.CFrame = cf
					stripe.CFrame = cf * CFrame.new(0, 0.6 * sz, 0)
					S.sweep(u, prev, p, 3 * sz, 4 * k, { knock = 40, up = 8, fx = item.fx, bag = bag }, seen)
					prev = p
				end)
			end },
			{ 2.5, function()
				for i = 1, #doors do
					S.fade(doors[i], 0.3)
					S.fade(lamps[i], 0.3)
				end
				S.anim(0.3, function(a)
					rise = 1 - a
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
			run(ps, item)
		end,
	}
end
