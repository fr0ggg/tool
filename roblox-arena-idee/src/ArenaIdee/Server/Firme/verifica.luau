-- VERIFICA (stella E, colpo dall'alto): una voce grida "VERIFICA A SORPRESA!". Sopra il nemico piu'
-- vicino si apre un cerchio a quadretti e dal cielo planano ondeggiando i fogli del compito. Chi resta
-- dentro e' incollato al banco a scrivere per 1,5 s ("...SCRIVO..."), con una penna rossa che trema
-- sopra la testa. Allo scadere: "TEMPO SCADUTO! CONSEGNARE!": i fogli si strappano via verso di te e
-- chi e' ancora nel cerchio prende il voto in rosso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(248, 248, 238)
	local GRID = Color3.fromRGB(110, 150, 230)
	local RED = Color3.fromRGB(215, 30, 40)
	local VOTI = { "3/10", "4--", "5 e mezzo", "2!" }

	-- la penna che trema sopra chi scrive
	local function pen(v, secs)
		local body = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 0.25, 0.25), color = RED, life = secs + 0.2 })
		local tip = S.part({ size = Vector3.new(0.2, 0.2, 0.35), color = Color3.fromRGB(30, 30, 40), life = secs + 0.2 })
		S.anim(secs, function(a)
			if body.Parent and v.alive then
				local j = Vector3.new(math.sin(a * 90) * 0.15, math.cos(a * 70) * 0.1, 0)
				local cf = CFrame.new(G.pos(v) + UP * 3.6 + j) * CFrame.Angles(0, 0, math.rad(60) + math.sin(a * 60) * 0.2)
				body.CFrame = cf
				tip.CFrame = cf * CFrame.new(-0.9, 0, 0)
			end
		end)
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 5
			rec.expires = G.now() + 5
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local c = G.fxColor(item.fx, GRID)
			local R = math.clamp(((item.p and item.p.radius) or 12) * 0.45, 4, 8) * math.clamp(item.size or 1, 0.8, 1.4)
			S.say(u.model, "VERIFICA A SORPRESA!", RED, 1.3)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 40)
				local center = e and S.ground(G.pos(e)) or S.ground(spot)
				S.warn(center, R, 0.9, c)
				S.show("glyphs", center + UP * 6, { tx = "#", c = c, n = 6, mode = "rain", dur = 0.9 })
				-- i fogli planano ondeggiando
				local sheets = {}
				for i = 1, 7 do
					local ang = i * 2.4
					local land = center + Vector3.new(math.cos(ang), 0, math.sin(ang)) * R * (0.25 + (i % 3) * 0.25) + UP * 0.1
					local sh = S.part({ size = Vector3.new(1.5, 0.05, 2.1), color = PAPER, life = 3.6 })
					sheets[i] = sh
					S.anim(0.9, function(a)
						if sh.Parent then
							local sway = Vector3.new(math.sin(a * 9 + i), 0, math.cos(a * 7 + i)) * (1 - a) * 1.5
							sh.CFrame = CFrame.new(land + UP * (12 * (1 - a)) + sway) * CFrame.Angles(math.sin(a * 8 + i) * 0.5 * (1 - a), ang, 0)
						end
					end)
				end
				G.after(0.9, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.fx("poof", { pos = center, r = R, c = PAPER })
					local _, list = S.hit(u, center, R, 6 * k, { knock = 0, fx = item.fx, bag = rec })
					for i = 1, #list do
						local v = list[i].u
						S.status(v, "glue", 1.5, 1, u)
						S.say(v.model or (G.pos(v) + UP * 3), "...SCRIVO...", GRID, 1.5)
						pen(v, 1.5)
					end
					-- secondo cerchio: tra 1,5 s si consegna
					S.warn(center, R, 1.5, RED)
					S.show("count", center + UP * 7, { n = 3, tx = "TEMPO!", c = RED, dur = 1.5 })
				end, "fogli")
				G.after(2.4, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.say(center + UP * 5, "TEMPO SCADUTO! CONSEGNARE!", RED, 1.2)
					for i = 1, #sheets do
						local sh = sheets[i]
						if sh.Parent then
							S.fly(sh, sh.Position, G.pos(u) + UP * 2, 0.6, 5, function()
								S.remove(sh)
							end, 2)
						end
					end
					local _, list = S.hit(u, center, R, 5 * k, { knock = 25, fx = item.fx, bag = rec })
					for i = 1, #list do
						S.show("label", list[i].u, { tx = VOTI[math.random(1, #VOTI)], c = RED, size = 1.3 })
					end
				end, "consegna")
			end, "verifica")
		end,
	}
end
