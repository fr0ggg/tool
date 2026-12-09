-- TRADUTTORE UNIVERSALE (stella L, aura): parli tutte le lingue e i nemici vicini si fermano ad ascoltarti,
-- come sempre. In piu' dalle cuffie escono tre FUMETTI in lingua aliena ("BLIP ZORGO!", "GNAFFA VRUU?",
-- "KRUMPLI TOK!") che volano a girare attorno al nemico mentre la barra dice "TRADUCO..." (cerchio
-- d'avviso). Poi arriva la traduzione, "VUOL DIRE: CIAO!", e i fumetti gli scoppiano addosso uno dopo
-- l'altro in cuoricini, "POP! POP! POP!": l'ultimo lo spinge via incantato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CYAN = Color3.fromRGB(80, 220, 255)
	local PINK = Color3.fromRGB(255, 110, 180)
	local WORDS = { "BLIP ZORGO!", "GNAFFA VRUU?", "KRUMPLI TOK!", "ZEEB ZEEB!", "MOFFOLO?", "TRANKA PLUU!" }

	local function talk(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cC = item.colors[2] or CYAN
		local c = G.fxColor(item.fx, PINK)
		local P = S.ground(G.pos(e))
		local L = 2.4
		local pick = math.random(0, 1) * 3
		local bubbles = {}
		local from = G.pos(u) + UP * 3
		for i = 1, 3 do
			local ball = S.part({ shape = "Ball", size = Vector3.new(2.2, 1.6, 2.2), color = Color3.new(1, 1, 1), life = L })
			local tail = S.part({ size = Vector3.new(0.5, 0.9, 0.5), color = Color3.new(1, 1, 1), life = L })
			bubbles[i] = { ball = ball, tail = tail, a0 = i * math.pi * 2 / 3, r = 5, pos = from, out = 0, word = WORDS[pick + i] }
		end
		S.say(u.model, "TRADUZIONE ATTIVA!", cC, 0.8)
		S.show("meter", P + UP * 6, { tx = "TRADUCO", c = cC, c2 = PINK, dur = 1.1 })
		S.warn(P, 5, 1.4, c)
		S.loop(function(dt, t)
			for i = 1, 3 do
				local b = bubbles[i]
				if b.ball.Parent then
					local a = b.a0 + t * 2.2
					local orbit = P + Vector3.new(math.cos(a) * b.r, 4.5 + math.sin(t * 5 + i) * 0.4, math.sin(a) * b.r)
					local p = from:Lerp(orbit, math.min(1, t / 0.5))
					b.pos = p
					b.ball.CFrame = CFrame.new(p) * CFrame.Angles(0, -a, math.sin(t * 7 + i) * 0.15)
					b.tail.CFrame = CFrame.new(p + Vector3.new(0, -0.9, 0)) * CFrame.Angles(0, -a, 0.7)
				end
			end
			return t < L and bubbles[3].ball.Parent ~= nil
		end, L)
		for i = 1, 3 do
			G.after(0.3 + i * 0.12, function()
				local b = bubbles[i]
				if b.ball.Parent then
					S.show("bubble", b.ball, { tx = b.word, c = cC, dur = 1.1, size = 0.6 })
				end
			end, "traduttore fumetto")
		end
		G.after(1.2, function()
			S.say(P + UP * 9, "VUOL DIRE: CIAO!", PINK, 1)
		end, "traduttore traduzione")
		for i = 1, 3 do
			G.after(1.4 + (i - 1) * 0.2, function()
				local b = bubbles[i]
				if not b.ball.Parent then
					return
				end
				local bp = b.pos
				b.ball:Destroy()
				b.tail:Destroy()
				S.show("label", bp + UP, { tx = "POP!", c = PINK, size = 0.8 })
				S.fx("pop", { c = PINK, pos = bp, r = 2 })
				if not u.alive then
					return
				end
				local last = i == 3
				if last then
					S.show("confetti", P + UP * 3, { c = PINK, c2 = cC, n = 12 })
				end
				S.hit(u, P, 5, (last and 7 or 3) * k, { knock = last and 24 or 3, fx = item.fx, bag = bag })
			end, "traduttore pop")
		end
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				talk(ps, item)
			end, "traduttore")
		end,
	}
end
