-- VIRUS INFORMATICO (stella D, potere): dopo il tilt normale, salta fuori un virus: un cubetto verde con
-- gli occhi cattivi che ride "HE HE HE!". Punta il nemico piu' vicino (cerchio verde) e ci salta in testa:
-- "INFETTO!". Da quel momento attorno alla sua testa si aprono una dopo l'altra finestrelle pop-up
-- ("OK?", "404", "X", "!!!") che gli coprono la vista, e lui va a scatti, lento e sfarfallante.
-- Poi il cerchio diventa rosso: "ERRORE!", le finestre esplodono in coriandoli di pixel e lui si blocca.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(60, 255, 90)
	local BLUE = Color3.fromRGB(40, 110, 230)
	local RED = Color3.fromRGB(255, 50, 50)
	local TEXTS = { "OK?", "404", "X", "!!!", "???" }

	local function infect(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = item.colors[1] or GREEN
		local sz = math.clamp(item.size or 1, 0.8, 1.6)
		-- il virus: corpo e due occhi cattivi
		local body = S.part({ size = Vector3.new(1.6, 1.6, 1.6) * sz, color = c, neon = true, life = 4.2 })
		local eyes = {
			S.part({ size = Vector3.new(0.45, 0.25, 0.1) * sz, color = Color3.new(0, 0, 0), life = 4.2 }),
			S.part({ size = Vector3.new(0.45, 0.25, 0.1) * sz, color = Color3.new(0, 0, 0), life = 4.2 }),
		}
		local function put(p, face)
			local cf = S.face(p, face)
			body.CFrame = cf
			eyes[1].CFrame = cf * CFrame.new(-0.4 * sz, 0.25 * sz, -0.82 * sz) * CFrame.Angles(0, 0, -0.4)
			eyes[2].CFrame = cf * CFrame.new(0.4 * sz, 0.25 * sz, -0.82 * sz) * CFrame.Angles(0, 0, 0.4)
		end
		local from = G.pos(u) + UP * 3
		put(from, S.dir(u))
		S.say(body, "HE HE HE!", c, 0.7)
		G.after(0.2, function()
			local e = S.enemy(u, 30)
			if not (u.alive and e) then
				S.fade(body, 0.3)
				S.fade(eyes[1], 0.3)
				S.fade(eyes[2], 0.3)
				return
			end
			local land = S.ground(G.pos(e))
			local face = G.flatDir(from, land)
			S.warn(land, 3, 0.7, c)
			S.anim(0.7, function(a)
				if body.Parent then
					put(from:Lerp(land + UP * 5, a) + UP * math.sin(a * math.pi) * 5, face)
				end
			end, function()
				local list = S.targets(u.team, land, 3)
				local t = list[1] and list[1].u
				if not (t and u.alive) then
					S.say(land + UP * 3, "MANCATO!", c, 0.6)
					S.fade(body, 0.3)
					S.fade(eyes[1], 0.3)
					S.fade(eyes[2], 0.3)
					return
				end
				S.hitOne(u, t, 4 * k, { knock = 0, fx = item.fx, bag = bag })
				S.show("label", G.pos(t) + UP * 5, { tx = "INFETTO!", c = c })
				S.status(t, "slow", 2.2, 1, u)
				S.show("glitch", t, { c = c, dur = 2 })
				-- finestre pop-up attorno alla testa, una ogni 0,3 s
				local wins = {}
				for i = 1, 5 do
					G.after(i * 0.3, function()
						if not (t.alive and body.Parent) then
							return
						end
						local w = S.part({ size = Vector3.new(1.8, 1.2, 0.1), color = Color3.new(1, 1, 1), life = 2.4 })
						local bar = S.part({ size = Vector3.new(1.8, 0.3, 0.12), color = BLUE, life = 2.4 })
						wins[#wins + 1] = { w, bar, i * 1.25 }
						S.say(w, TEXTS[i], BLUE, 1.4)
					end, "pop-up")
				end
				S.anim(2.3, function(a)
					if not (t.alive and body.Parent) then
						return
					end
					local head = G.pos(t) + UP * ((t.height or 5) * 0.5 + 1)
					-- il virus balla sulla testa
					put(head + UP * (1 + math.abs(math.sin(a * 20)) * 0.4), Vector3.new(math.cos(a * 9), 0, math.sin(a * 9)))
					for i = 1, #wins do
						local wi = wins[i]
						if wi[1].Parent then
							local ang = wi[3] + a * 2
							local p = head + Vector3.new(math.cos(ang) * 1.6, (i % 2) * 0.6 - 0.6, math.sin(ang) * 1.6)
							wi[1].CFrame = CFrame.lookAt(p, head + UP * ((i % 2) * 0.6 - 0.6))
							wi[2].CFrame = wi[1].CFrame * CFrame.new(0, 0.7, 0)
						end
					end
				end)
				-- ERRORE!: cerchio rosso, poi le finestre esplodono
				G.after(1.6, function()
					if not (t.alive and u.alive) then
						return
					end
					local at = S.ground(G.pos(t))
					S.warn(at, 3.5, 0.7, RED)
					G.after(0.7, function()
						if not u.alive then
							return
						end
						S.show("label", at + UP * 6, { tx = "ERRORE!", c = RED, size = 1.4 })
						S.show("confetti", at + UP * 3, { c = c, c2 = BLUE, n = 16 })
						S.hit(u, at, 3.5, 6 * k, { knock = 15, stun = 0.8, fx = item.fx, bag = bag })
						for i = 1, #wins do
							S.remove(wins[i][1])
							S.remove(wins[i][2])
						end
						S.fx("poof", { pos = body.Position, r = 2, c = c })
						S.remove(body)
						S.remove(eyes[1])
						S.remove(eyes[2])
					end, "errore")
				end, "errore avviso")
			end)
		end, "virus")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			infect(ps, item)
		end,
	}
end
