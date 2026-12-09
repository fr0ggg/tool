-- SERVER (stella G, costruzione): il server ronzante che spara raggi di dati si monta come sempre. In
-- piu' dal retro escono tre CAVI DI RETE colorati che strisciano per terra fino al nemico e si
-- "attaccano" attorno a lui con tre spine (il cerchio blu e' l'avviso). Sopra di lui compare la barra
-- "UPLOAD...", lungo i cavi corrono i pacchetti luminosi e, a barra piena, "SOVRACCARICO!": scossa.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(60, 170, 255)
	local CABLES = { Color3.fromRGB(60, 170, 255), Color3.fromRGB(255, 220, 60), Color3.fromRGB(80, 230, 120) }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 6
			rec.expires = G.now() + 6
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local fxc = G.fxColor(item.fx, item.colors[2] or BLUE)
			local base = S.ground(spot)
			S.say(base + UP * 7, "BZZZ... CONNESSIONE...", fxc, 1)
			G.after(0.3, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				if not e then
					return
				end
				local P = S.ground(G.pos(e))
				local R = 4
				S.warn(P, R, 1.2, fxc)
				S.show("meter", P + UP * 6, { tx = "UPLOAD", c = fxc, dur = 1.2 })
				local cables, plugs, ends = {}, {}, {}
				for i = 1, 3 do
					local ang = i * math.pi * 2 / 3
					ends[i] = P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * (R - 0.6) + UP * 0.25
					cables[i] = S.part({ size = Vector3.new(0.3, 0.3, 0.1), color = CABLES[i], mat = "SmoothPlastic", life = 2.4 })
					plugs[i] = S.part({ size = Vector3.new(0.7, 0.9, 0.7), color = CABLES[i], neon = true, transp = 1, life = 2.4 })
				end
				local start = base + UP * 0.25
				local reach, pulseT = 0, -1
				local pulses = {}
				for i = 1, 3 do
					pulses[i] = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = Color3.new(1, 1, 1), neon = true, transp = 1, life = 2.4 })
				end
				S.anim(0.45, function(a)
					reach = a
				end, function()
					S.say(P + UP * 4, "CLIC! CLIC! CLIC!", fxc, 0.5)
					for i = 1, 3 do
						plugs[i].Transparency = 0
					end
				end)
				S.loop(function(dt, t)
					if not cables[1].Parent then
						return false
					end
					for i = 1, 3 do
						local wob = Vector3.new(0, 0, math.sin(t * 12 + i) * 0.2)
						local b = start:Lerp(ends[i], reach) + wob * (1 - reach)
						local len = (b - start).Magnitude
						if len > 0.05 then
							cables[i].Size = Vector3.new(0.3, 0.3, len)
							cables[i].CFrame = CFrame.lookAt((start + b) / 2, b)
						end
						plugs[i].CFrame = CFrame.new(ends[i] + UP * 0.3)
						if pulseT >= 0 then
							local f = (pulseT * 2 + i * 0.33) % 1
							pulses[i].Transparency = 0
							pulses[i].CFrame = CFrame.new(start:Lerp(ends[i], f) + UP * 0.3)
						end
					end
					if pulseT >= 0 then
						pulseT = pulseT + dt
					end
					return t < 2.3
				end, 2.4)
				G.after(0.5, function()
					pulseT = 0
				end, "server")
				G.after(1.2, function()
					for i = 1, 3 do
						S.remove(pulses[i])
					end
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 5, { tx = "SOVRACCARICO!", c = fxc, size = 1.2 })
					S.show("glyphs", P + UP * 3, { tx = "01", c = fxc, n = 10 })
					for i = 1, 3 do
						S.fx("bolt", { c = CABLES[i], from = ends[i] + UP * 0.5, to = P + UP * 2 })
					end
					S.hit(u, P, R, 11 * k, { knock = 30, stun = 0.7, fx = item.fx, bag = rec })
				end, "server")
				G.after(1.6, function()
					for i = 1, 3 do
						S.fade(cables[i], 0.4)
						S.fade(plugs[i], 0.4)
					end
				end, "server")
			end, "server")
		end,
	}
end
