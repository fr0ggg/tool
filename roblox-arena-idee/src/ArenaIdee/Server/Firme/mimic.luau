-- MIMIC (stella E, trappola): il mimic si traveste da un oggetto qualsiasi (barile, sedia o cassa,
-- a caso) e resta fermo respirando piano. Se nessuno si avvicina si spazientisce ("...") e
-- saltella di nascosto verso il nemico. Quando qualcuno e' vicino l'oggetto trema, spuntano quattro
-- zampette e un cerchio rosso segna dove salta (l'avviso): POF, il travestimento sparisce, il
-- forziere coi denti balza e morde, tenendo fermo chi prende. Poi si traveste DI NUOVO da un altro
-- oggetto, li' dov'e', e aspetta il prossimo (al massimo due morsi).
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(220, 40, 50)
	local WHITE = Color3.fromRGB(250, 245, 230)
	local LOOKS = { { "barrel", "barrel" }, { "chair", "" }, { "box", "crate" } }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			local k = S.mul(item)
			rec.life = 10
			rec.expires = G.now() + 10
			dir = dir or S.dir(u)
			local c = G.fxColor(item.fx, RED)
			local pos = S.ground(spot)
			local look, fake, busy, bites, lastLook = nil, nil, false, 0, 0

			local function disguise()
				local n = math.random(1, #LOOKS)
				if n == lastLook then
					n = n % #LOOKS + 1
				end
				lastLook = n
				look = LOOKS[n]
				fake = S.prop(look[1], look[2], item.colors, 3)
				S.place(fake, S.face(pos, dir))
				S.fx("poof", { pos = pos + UP, r = 2.5, c = WHITE })
			end

			local function bite(t)
				busy = true
				local goal = S.ground(G.pos(t))
				local legs = {}
				S.show("label", pos + UP * 4.5, { tx = "?!", c = c })
				S.warn(goal, 4.5, 0.7, c)
				for i = 1, 4 do
					legs[i] = S.part({ size = Vector3.new(0.3, 0.1, 0.3), color = item.colors[1], life = 1 })
				end
				S.anim(0.4, function(a)
					if fake and fake.Parent then
						S.place(fake, S.face(pos + UP * (a * 1.2) + Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * 0.4, dir))
					end
					for i = 1, 4 do
						local ox = (i % 2 == 0) and 0.9 or -0.9
						local oz = (i <= 2) and 0.9 or -0.9
						legs[i].Size = Vector3.new(0.3, math.max(0.1, a * 1.2), 0.3)
						legs[i].CFrame = S.face(pos, dir) * CFrame.new(ox, a * 0.6, oz)
					end
				end, function()
					for i = 1, 4 do
						S.remove(legs[i])
					end
					if fake then
						S.fx("poof", { pos = pos + UP, r = 3, c = WHITE })
						S.remove(fake)
						fake = nil
					end
					if not S.alive(rec) then
						return
					end
					-- il forziere vero balza a bocca aperta
					local chest = S.model(item, { height = 2.6 * math.clamp(item.size or 1, 0.8, 1.5) })
					S.place(chest, S.face(pos, dir))
					local lid = S.lid(chest, { size = Vector3.new(2.6, 0.4, 2), color = item.colors[2] or item.colors[1], hinge = Vector3.new(0, 0, 1) })
					lid:open(0.15, 100)
					for j = 1, 3 do
						S.part({ shape = "Wedge", size = Vector3.new(0.4, 0.6, 0.4), cf = S.face(pos, dir) * CFrame.new((j - 2) * 0.7, 2.7, -0.8), color = WHITE, life = 0.35 })
					end
					local face = G.flatDir(pos, goal)
					S.fly(chest, pos, goal, 0.3, 2.5, function()
						if not chest.Parent then
							return
						end
						lid:close(0.08)
						S.show("label", goal + UP * 4, { tx = "CHOMP!", c = c })
						S.fx("bite", { model = chest, pos = goal })
						S.hit(u, goal, 4.5, 14 * k, { knock = 8, stun = 1, fx = item.fx, bag = rec })
						bites = bites + 1
						pos = goal
						dir = face
						-- mastica un attimo e si ritraveste
						S.seq({ { 1.1, function()
							S.remove(chest)
							if S.alive(rec) and bites < 2 then
								disguise()
								S.say(fake, "...", WHITE, 1)
								busy = false
							end
						end } })
					end)
				end)
			end

			disguise()
			S.loop(function(dt, t)
				if not S.alive(rec) or not (u and u.alive) or t > 9.8 then
					if fake then
						S.remove(fake)
					end
					return false
				end
				if busy or not fake then
					return true
				end
				-- respira piano
				S.place(fake, S.face(pos, dir) * CFrame.new(0, math.abs(math.sin(t * 2)) * 0.12, 0))
				if t < 0.3 then
					return true
				end
				local near = S.enemy(u, 30)
				if near then
					local d = Vector3.new(G.pos(near).X - pos.X, 0, G.pos(near).Z - pos.Z)
					if d.Magnitude <= 8 then
						bite(near)
					elseif t > 1.2 then
						-- spazientito: saltella di nascosto verso il nemico
						if not rec.mimicHuff then
							rec.mimicHuff = true
							S.say(fake, "...", WHITE, 0.8)
						end
						pos = S.ground(pos + d.Unit * 9 * dt)
						dir = d.Unit
						S.place(fake, S.face(pos, dir) * CFrame.new(0, math.abs(math.sin(t * 12)) * 0.6, 0))
					end
				end
				return true
			end, 10)
		end,
	}
end
