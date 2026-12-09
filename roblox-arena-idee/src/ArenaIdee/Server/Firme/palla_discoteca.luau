-- PALLA DA DISCOTECA (stella C): la palla vola sopra il nemico appesa a una catena e comincia a
-- girare: sotto di lei si accende una pista da ballo di 9 piastrelle che cambiano colore a ritmo.
-- A ogni "battuta" alcune piastrelle lampeggiano di bianco (l'avviso): poi i riflessi della palla le
-- colpiscono e chi ci sta sopra si mette a ballare, confuso ("BALLA!"). Quattro figure diverse
-- (anello, croce, scacchiera, angoli) e alla fine la palla scende, gira a tutta e va in mille pezzi.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(215, 220, 230)
	local WHITE = Color3.fromRGB(255, 255, 255)
	local PARTY = {
		Color3.fromRGB(255, 60, 170), Color3.fromRGB(60, 200, 255), Color3.fromRGB(170, 70, 255),
		Color3.fromRGB(255, 220, 60), Color3.fromRGB(60, 255, 140),
	}
	local TILE = 4
	-- figure della pista (indici 1..9, riga per riga)
	local FIGURES = {
		{ 1, 2, 3, 4, 6, 7, 8, 9 }, -- anello
		{ 2, 4, 5, 6, 8 }, -- croce
		{ 1, 3, 5, 7, 9 }, -- scacchiera
		{ 1, 3, 7, 9, 5 }, -- angoli + centro
	}
	local BEAT = { 1.4, 2.5, 3.6, 4.7 }

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local c1 = item.colors[2] or PARTY[3]
		local zap = G.fxColor(item.fx, c1)
		local t = G.nearestEnemy(u.team, spot, 40)
		local center = t and S.ground(G.pos(t)) or S.ground(spot + dir * 8)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local hang = center + UP * 10

		-- palla e catena
		local ball = S.model(item, { height = 2.6 * math.max(1, math.sqrt(item.size or 1)) })
		for _, d in ipairs(ball:GetDescendants()) do
			if d:IsA("BasePart") then
				d.Anchored = true
				d.CanCollide = false
				d.CanQuery = false
				d.CanTouch = false
			end
		end
		rec.ball = ball
		local chain = S.part({ size = Vector3.new(0.2, 6, 0.2), color = Color3.fromRGB(120, 120, 130), mat = "Metal", life = 7 })
		local from = G.pos(u) + UP * 3
		S.say(u.model, "MUSICA!", c1, 0.8)

		-- pista: 9 piastrelle
		local tiles = {}
		for r = 0, 2 do
			for q = 0, 2 do
				local p = center + side * ((q - 1) * TILE) + dir * ((r - 1) * TILE)
				local tile = S.part({ size = Vector3.new(TILE - 0.2, 0.15, TILE - 0.2), cf = S.face(S.ground(p) + UP * 0.08, dir), color = PARTY[1], neon = true, transp = 1, life = 7 })
				tiles[#tiles + 1] = { part = tile, pos = S.ground(p), lit = 0 }
			end
		end

		local spinSpeed = 2
		local low = 0 -- quanto e' scesa la palla nel finale
		local broken = false
		local beatN = 0
		S.loop(function(dt, tt)
			if not S.alive(rec) or broken then
				return false
			end
			-- la palla arriva, poi gira appesa
			local a = math.min(1, tt / 0.6)
			local p = from:Lerp(hang, S.ease.out(a)) + UP * math.sin(a * math.pi) * 4 - UP * low
			if ball.Parent then
				S.place(ball, CFrame.new(p) * CFrame.Angles(0, tt * spinSpeed, 0))
			end
			if chain.Parent then
				chain.CFrame = CFrame.new(p + UP * 4.2)
				chain.Transparency = (a < 1) and 1 or 0
			end
			-- piastrelle che cambiano colore a ritmo (bianco lampeggiante = avviso)
			local step = math.floor(tt * 4)
			for i, tl in ipairs(tiles) do
				if tl.part.Parent then
					if tl.lit > G.now() then
						tl.part.Color = (math.floor(tt * 12) % 2 == 0) and WHITE or zap
					else
						tl.part.Color = PARTY[((i + step) % #PARTY) + 1]
					end
					tl.part.Transparency = math.max(0.15, 1 - tt * 1.5)
				end
			end
			return true
		end, 7)

		-- quattro battute: avviso sulle piastrelle, poi i riflessi colpiscono
		for b = 1, #BEAT do
			G.after(BEAT[b] - 0.7, function()
				if not S.alive(rec) or broken then
					return
				end
				local fig = FIGURES[b]
				for _, i in ipairs(fig) do
					local tl = tiles[i]
					tl.lit = G.now() + 0.7
					S.warn(tl.pos, 2, 0.7, WHITE)
				end
				spinSpeed = 2 + b * 1.5
				G.after(0.7, function()
					if not S.alive(rec) or broken then
						return
					end
					beatN = beatN + 1
					local bp = ball.Parent and S.cf(ball).Position or hang
					local dancers = {}
					for _, i in ipairs(fig) do
						local tl = tiles[i]
						S.fx("line", { from = bp, to = tl.pos + UP * 0.2, c = PARTY[(i % #PARTY) + 1], w = 0.25 })
						local list = G.targets(u.team, tl.pos, 2.3)
						for j = 1, #list do
							local o = list[j].u
							if not dancers[o] then
								dancers[o] = true
								S.hitOne(u, o, 4 * k, { knock = 6, fx = item.fx, bag = rec })
								S.status(o, "confuse", 1.2, 1, u)
								S.say(G.pos(o) + UP * 3.5, "BALLA!", PARTY[(beatN % #PARTY) + 1], 0.8)
								-- passettini di danza
								G.knock(o, side * ((beatN % 2 == 0) and 14 or -14) + UP * 12)
							end
						end
					end
					S.show("spot", center, { c = PARTY[(beatN % #PARTY) + 1], r = 6, dur = 0.5 })
				end, "riflessi")
			end, "battuta")
		end

		-- finale: scende, gira a tutta e si rompe in mille pezzi
		S.seq({
			{ 5.2, function()
				if not S.alive(rec) then
					return
				end
				S.say(center + UP * 7, "ULTIMO GIRO!", c1, 0.8)
				S.warn(center, 6.5, 0.8, zap)
				for _, tl in ipairs(tiles) do
					tl.lit = G.now() + 0.8
				end
				spinSpeed = 14
				S.anim(0.8, function(a)
					low = a * 6
				end)
			end },
			{ 6.0, function()
				if not S.alive(rec) then
					return
				end
				broken = true
				local bp = ball.Parent and S.cf(ball).Position or (center + UP * 4)
				S.remove(ball)
				S.remove(chain)
				S.flash(bp, WHITE, 8)
				S.show("confetti", bp, { c = c1, c2 = SILVER, n = 30 })
				S.show("label", bp + UP * 3, { tx = "CRASH DISCO!", c = c1 })
				for i = 1, 8 do
					local sh = S.part({ size = Vector3.new(0.5, 0.5, 0.1), color = SILVER, mat = "Glass", life = 1.5 })
					local ang = i / 8 * math.pi * 2
					S.fly(sh, bp, S.ground(center + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 6) + UP * 0.1, 0.4, 2, function()
						S.fade(sh, 0.5)
					end, 3)
				end
				local n, list = S.hit(u, center, 6.5, 6 * k, { knock = 35, up = 20, fx = item.fx, bag = rec })
				for j = 1, #list do
					S.status(list[j].u, "confuse", 1.5, 1, u)
				end
				for _, tl in ipairs(tiles) do
					S.fade(tl.part, 0.6)
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 7
			rec.expires = G.now() + 7
			run(rec, spot, dir)
		end,
		onEnd = function(rec)
			if rec.ball and rec.ball.Parent then
				S.remove(rec.ball)
			end
		end,
	}
end
