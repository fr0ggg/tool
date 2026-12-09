-- PALLINA DI CARTA (stella E, lancio): un foglio compare in mano e si accartoccia ("CRUNCH!"). Fai
-- finta di niente ("fiu fiu...") e la tiri all'indietro, sopra la spalla, senza guardare: la pallina
-- fa un arco altissimo e cade sulla testa del nemico (cerchio 0,6 s), poi rimbalza sulla testa
-- successiva, fino a tre volte: "TOC!", "TOC!", "TOC!" (se c'e' un solo nemico, rimbalza sempre su di
-- lui). L'ultimo colpito si gira arrabbiato dalla parte sbagliata: "CHI E' STATO?!" e resta confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(240, 238, 228)
	local ANGRY = Color3.fromRGB(255, 90, 60)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 5
			rec.expires = G.now() + 5
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or PAPER)
			local B = 1.1 * math.clamp(item.size or 1, 0.7, 1.6)
			local hops = math.clamp((item.p and item.p.bounce) or 3, 2, 4)
			dir = dir or S.dir(u)
			-- il foglio si accartoccia in mano
			local sheet = S.part({ size = Vector3.new(2, 2.6, 0.05), color = c, life = 0.5 })
			local ball = S.part({ shape = "Ball", size = Vector3.new(0.2, 0.2, 0.2), color = c, mat = "Fabric", life = 5 })
			local hand = G.pos(u) + dir * 1.5 + UP * 1
			S.anim(0.35, function(a)
				if sheet.Parent then
					sheet.Size = Vector3.new(2, 2.6, 0.05) * (1 - a * 0.9)
					sheet.CFrame = S.face(hand, dir) * CFrame.Angles(a * 3, a * 5, 0)
				end
				local s = 0.2 + (B - 0.2) * a
				ball.Size = Vector3.new(s, s, s)
				ball.CFrame = CFrame.new(hand)
			end, function()
				S.remove(sheet)
			end)
			S.say(u.model, "CRUNCH!", c, 0.5)
			local last = nil
			local function hop(n, from, target)
				if not (S.alive(rec) and u.alive and ball.Parent) or n > hops or not (target and target.alive) then
					S.fade(ball, 0.3)
					return
				end
				local lock = G.pos(target)
				S.warn(S.ground(lock), 2.2, 0.6, c)
				S.fly(ball, from, lock + UP * 3, 0.6, (n == 1) and 12 or 5, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local _, list = S.hit(u, S.ground(lock), 2.2, 4 * k, { knock = 8, fx = item.fx, bag = rec })
					S.show("label", lock + UP * 5, { tx = "TOC!", c = c, size = 0.8 + n * 0.15 })
					local hit = list[1] and list[1].u
					if hit then
						last = hit
					end
					-- prossima testa: un altro nemico vicino, se no la stessa
					local nxt = hit or target
					local near = S.targets(u.team, lock, 16)
					for i = 1, #near do
						if near[i].u ~= nxt then
							nxt = near[i].u
							break
						end
					end
					if n >= hops and last then
						-- l'ultimo colpito guarda dalla parte sbagliata
						S.status(last, "confuse", 1.5, 1, u)
						S.say(last.model or (G.pos(last) + UP * 3), "CHI E' STATO?!", ANGRY, 1.4)
						S.show("glyphs", last, { tx = "?!", c = ANGRY, n = 4, mode = "rise", dur = 1.2 })
						local wrong = G.flatDir(G.pos(u), G.pos(last))
						local arrow = S.part({ shape = "Wedge", size = Vector3.new(0.2, 1, 2), color = ANGRY, neon = true, life = 1.4 })
						arrow.CFrame = S.face(G.pos(last) + UP * 4 + wrong * 1.5, wrong) * CFrame.Angles(0, 0, math.pi / 2)
						S.fade(ball, 0.3)
						return
					end
					hop(n + 1, lock + UP * 3, nxt)
				end, 3)
			end
			-- lancio all'indietro, sopra la spalla, senza guardare
			G.after(0.45, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.say(u.model, "fiu fiu...", Color3.new(1, 1, 1), 1)
				local e = S.enemy(u, 40)
				if not e then
					S.fly(ball, ball.Position, S.front(u, 14), 0.7, 10, function()
						S.fade(ball, 0.3)
					end, 3)
					return
				end
				hop(1, G.pos(u) - dir * 1.2 + UP * 3, e)
			end, "lancio pallina")
		end,
	}
end
