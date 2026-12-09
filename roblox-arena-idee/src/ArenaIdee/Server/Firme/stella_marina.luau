-- STELLA MARINA (stella E, lancio): la stella parte girando come una girandola rosa (cerchio sul
-- nemico, 0,6 s) e gli si attacca in faccia con uno "SPLAT!": le cinque braccia lo abbracciano e
-- pulsano come ventose, lui non vede piu' niente e va a zonzo confuso ("MMMPF!") per 1,5 s. Poi la
-- stella si stacca con un "PLOP!" che lo spinge indietro e torna roteando nella tua mano: "PRESA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CORAL = Color3.fromRGB(255, 110, 140)
	local WHITE = Color3.new(1, 1, 1)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or CORAL)
			local sz = math.clamp(item.size or 1, 0.8, 1.6)
			local core = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.5) * sz, color = item.colors[2] or c, life = 4.5 })
			local arms = {}
			for i = 1, 5 do
				arms[i] = S.part({ size = Vector3.new(0.5, 1.4, 0.3) * sz, color = c, life = 4.5 })
			end
			-- la stella: braccia intorno al centro, "spin" = rotazione, "hug" = braccia piegate
			local function put(cf, spin, hug)
				core.CFrame = cf
				for i = 1, 5 do
					local ang = spin + i * math.pi * 2 / 5
					arms[i].CFrame = cf * CFrame.Angles(0, 0, ang) * CFrame.new(0, 0.8 * sz, 0) * CFrame.Angles(-hug, 0, 0)
				end
			end
			put(CFrame.new(G.pos(u) + UP * 1.5), 0, 0)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 35)
				local lock = e and G.pos(e) or (S.front(u, 16) + UP * 3)
				S.warn(S.ground(lock), 2.5, 0.6, c)
				S.say(u.model, "VAI GIRANDOLA!", c, 0.6)
				local from = G.pos(u) + UP * 1.5
				local face = G.flatDir(from, lock)
				S.anim(0.6, function(a)
					if core.Parent then
						local p = from:Lerp(lock + UP * 1.5, a) + UP * math.sin(a * math.pi) * 3
						put(CFrame.lookAt(p, p + face), a * 25, 0)
					end
				end, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local list = S.targets(u.team, S.ground(lock), 2.5)
					local v = list[1] and list[1].u
					if not v then
						S.say(lock, "plic.", WHITE, 0.6)
					else
						S.show("label", G.pos(v) + UP * 4, { tx = "SPLAT!", c = c })
						S.hitOne(u, v, 6 * k, { knock = 0, fx = item.fx, bag = rec })
						S.status(v, "confuse", 1.5, 1, u)
						S.status(v, "slow", 1.5, 0.5, u)
						S.say(v.model or (G.pos(v) + UP * 3), "MMMPF!", WHITE, 1.4)
					end
					-- attaccata alla faccia (1,5 s) poi PLOP e ritorno
					S.anim(v and 1.5 or 0.3, function(a)
						if not core.Parent then
							return
						end
						if v and v.alive then
							local pulse = 0.5 + math.sin(a * 30) * 0.15
							local hp = G.pos(v) + UP * 1.6
							put(CFrame.lookAt(hp - face * 0.9, hp - face * 2), a * 0.5, pulse)
						end
					end, function()
						if not core.Parent then
							return
						end
						if v and v.alive and u.alive and S.alive(rec) then
							S.show("label", G.pos(v) + UP * 4, { tx = "PLOP!", c = WHITE })
							S.hitOne(u, v, 4 * k, { knock = 35, fx = item.fx, bag = rec })
						end
						local start = core.Position
						S.anim(0.6, function(a)
							if core.Parent and u.root then
								local p = start:Lerp(G.pos(u) + UP * 1.5, a) + UP * math.sin(a * math.pi) * 2.5
								put(CFrame.lookAt(p, p - face), -a * 25, 0)
							end
						end, function()
							if u.alive then
								S.say(u.model, "PRESA!", c, 0.6)
							end
							S.remove(core)
							for i = 1, 5 do
								S.remove(arms[i])
							end
						end)
					end)
				end)
			end, "stella marina")
		end,
	}
end
