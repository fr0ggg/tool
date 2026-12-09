-- LUCCIOLA (stella E, potere): oltre all'aura normale, uno sciame di lucciole ti gira attorno, ognuna che
-- si accende e si spegne per conto suo. Poi piano piano i lampi si mettono a tempo (si vede: tutte insieme,
-- sempre piu' veloci) e a terra si accende il cerchio. Al lampo finale ("FLASH!") chi e' nel cerchio resta
-- abbagliato per un secondo. Succede due volte prima che lo sciame se ne vada.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLOW = Color3.fromRGB(230, 255, 90)
	local DIM = Color3.fromRGB(70, 80, 30)

	local function swarm(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cg = item.colors[1] or GLOW
		local ce = G.fxColor(item.fx, cg)
		local R = math.max(13, item.x and item.x.radius or 10) * math.clamp(item.size or 1, 0.8, 1.5)
		local N = 12
		local flies = {}
		for i = 1, N do
			flies[i] = {
				p = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = DIM, life = 7 }),
				ph = math.random() * math.pi * 2,
				sp = 2 + math.random() * 3,
				r = R * (0.35 + math.random() * 0.45),
				h = 1.5 + math.random() * 3,
			}
		end
		S.say(u.model, "LUCCIOLE!", cg, 0.8)
		-- sync: 0 = ognuna per se', 1 = tutte a tempo; due cicli (lampo a 2,2 s e 4,6 s)
		local FLASHES = { 2.2, 4.6 }
		local done = {}
		local warned = {}
		S.loop(function(dt, t)
			if not u.alive or t > 6 then
				for i = 1, N do
					S.remove(flies[i].p)
				end
				return false
			end
			local c = G.pos(u)
			-- quanto sono sincronizzate: sale verso ogni lampo, poi si rompe
			local sync, rate = 0, 3
			for f = 1, #FLASHES do
				local dtF = FLASHES[f] - t
				if dtF <= 1.2 and dtF > -0.3 then
					sync = math.clamp(1 - dtF / 1.2, 0, 1)
					rate = 3 + sync * 9
				end
				if dtF <= 0.7 and not warned[f] then
					warned[f] = c
					S.warn(c, R, 0.7, ce)
					S.say(u.model, "UNO... DUE...", cg, 0.6)
				end
				if dtF <= 0 and warned[f] and not done[f] then
					done[f] = true
					local wc = warned[f]
					S.flash(wc + UP * 2, cg, R)
					S.show("label", wc + UP * 5, { tx = "FLASH!", c = cg })
					local _, list = S.hit(u, wc, R, 5 * k, { knock = 8, fx = item.fx, bag = bag })
					for j = 1, #(list or {}) do
						local v = list[j].u
						S.status(v, "stun", 1, 1, u)
						S.show("tint", v, { c = Color3.new(1, 1, 0.85), dur = 1 })
						S.say(v.model, "TROPPE LUCINE!", cg, 0.8)
					end
				end
			end
			for i = 1, N do
				local fl = flies[i]
				if fl.p.Parent then
					local ang = fl.ph + t * fl.sp * 0.6
					local p = c + Vector3.new(math.cos(ang), 0, math.sin(ang)) * fl.r + UP * (fl.h + math.sin(t * 3 + fl.ph) * 0.6)
					fl.p.CFrame = CFrame.new(p)
					-- fase propria che si avvicina a quella comune
					local own = math.sin(t * rate + fl.ph * (1 - sync))
					local on = own > 0.3
					fl.p.Color = on and cg or DIM
					fl.p.Material = on and Enum.Material.Neon or Enum.Material.SmoothPlastic
				end
			end
			return true
		end, 7)
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			swarm(ps, item)
		end,
	}
end
