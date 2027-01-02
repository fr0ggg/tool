-- RAGE QUIT (stella D, aura): la vampata di rabbia normale resta. In piu' ti compare in mano un controller
-- che tremi sopra la testa gridando "BASTA, ME NE VADO!"; lo sbatti a terra ("CRASH!") e i quattro tasti
-- colorati schizzano via come proiettili sui nemici (ognuno col suo cerchio d'avviso). Poi sopra di te
-- compare "DISCONNESSO..." e sfarfalli... finche' torni "RICONNESSO!" con un'ultima vampata ancora piu' rossa.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(255, 60, 40)
	local KEYS = { Color3.fromRGB(240, 60, 60), Color3.fromRGB(70, 210, 90), Color3.fromRGB(70, 130, 255), Color3.fromRGB(255, 210, 50) }

	local function tantrum(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local bag = { item = item }
		local k = S.mul(item)
		local c = G.fxColor(item.fx, RED)
		local pad = S.prop("gadget", "controller", { item.colors[2] or Color3.fromRGB(30, 30, 35), item.colors[1] or RED }, 1.4)
		if pad then
			S.remove(pad, 1.6)
			S.place(pad, CFrame.new(u.root.Position + UP * 3.2))
			S.anim(0.7, function(a)
				if pad.Parent and u.alive and u.root then
					local p = u.root.Position + UP * (3.2 + a * 1.2)
					S.place(pad, CFrame.new(p) * CFrame.Angles(math.sin(a * 50) * 0.3, a * 2, math.cos(a * 43) * 0.3))
				end
			end)
		end
		S.show("bubble", u, { tx = "BASTA, ME NE VADO!", c = c })
		S.warn(S.ground(G.pos(u) + u.root.CFrame.LookVector * 3), 12, 0.7, c)
		-- i tasti: fino a 4 bersagli entro 26 studs (o punti a caso), mira bloccata subito
		local spots = {}
		S.seq({
			{ 0.7, function()
				if not (u.alive and u.root) then
					return
				end
				local p = S.ground(u.root.Position + u.root.CFrame.LookVector * 3)
				if pad and pad.Parent then
					S.fly(pad, S.cf(pad).Position, p, 0.15, 0, function()
						S.show("props", p + UP, { c = Color3.fromRGB(40, 40, 45), n = 6, mode = "cube" })
						S.remove(pad)
					end)
				end
				S.show("label", p + UP * 3, { tx = "CRASH!", c = c })
				S.shake(p, 0.8)
				S.hit(u, p, 12, 6 * k, { knock = 60, fx = item.fx, bag = bag })
				local list = S.targets(u.team, p, 26)
				for i = 1, 4 do
					local q
					if list[i] then
						q = S.ground(G.pos(list[i].u))
					else
						local a = i / 4 * math.pi * 2
						q = S.ground(p + Vector3.new(math.cos(a), 0, math.sin(a)) * 8)
					end
					spots[i] = q
					S.warn(q, 3, 0.6, KEYS[i])
					local key = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = KEYS[i], neon = true, life = 1 })
					S.fly(key, p + UP * 1.5, q + UP * 0.5, 0.6, 6, function()
						S.remove(key)
						if u.alive then
							S.fx("pop", { pos = q, r = 2.5, c = KEYS[i] })
							S.hit(u, q, 3, 4 * k, { knock = 25, fx = item.fx, bag = bag })
						end
					end)
				end
			end },
			{ 1.5, function()
				if u.alive then
					S.show("screen", u, { tx = "DISCONNESSO...", c = Color3.fromRGB(200, 200, 210), dur = 1 })
					S.show("glitch", u, { c = c, dur = 1 })
				end
			end },
			{ 2.0, function()
				if u.alive then
					S.warn(S.ground(G.pos(u)), 12, 0.6, c)
				end
			end },
			{ 2.6, function()
				if not (u.alive and u.root) then
					return
				end
				local p = S.ground(G.pos(u))
				S.show("label", p + UP * 5, { tx = "RICONNESSO!", c = c })
				S.fx("nova", { pos = p, r = 12, c = c })
				S.hit(u, p, 12, 5 * k, { knock = 40, burn = 1.5, fx = item.fx, bag = bag })
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			tantrum(ps, item)
		end,
	}
end
