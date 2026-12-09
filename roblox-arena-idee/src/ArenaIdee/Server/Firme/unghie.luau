-- UNGHIE (stella R, shoot): le cinque unghie a freccetta restano. Al primo colpo e poi ogni cinque sopra il
-- nemico si apre la RUOTA DEGLI SMALTI: cinque unghione finte giganti, ognuna di un colore diverso, che
-- girano come una girandola: "QUALE METTO...?". La ruota rallenta (il cerchio e' l'avviso) e si ferma su un
-- colore: quell'unghia scende e gli fa "TAC!" in testa col suo effetto (rossa lo spara via, azzurra lo
-- congela, verde lo rallenta, gialla lo stordisce, fucsia lo incanta). Poi le altre quattro picchiettano
-- tutte intorno, "TIC TIC TIC TIC!": "SMALTO PERFETTO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local COLS = {
		{ Color3.fromRGB(235, 40, 60), "ROSSO!" },
		{ Color3.fromRGB(90, 200, 255), "AZZURRO!" },
		{ Color3.fromRGB(80, 210, 110), "VERDE!" },
		{ Color3.fromRGB(255, 215, 40), "GIALLO!" },
		{ Color3.fromRGB(255, 70, 190), "FUCSIA!" },
	}

	local function wheel(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local s = math.clamp(item.size or 1, 0.8, 1.5)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local L = 2.8
		local pivot = P + UP * 9
		local nails = {}
		for i = 1, 5 do
			local col = COLS[i][1]
			nails[i] = {
				body = S.part({ size = Vector3.new(2.6, 1.2, 0.35) * s, color = col, mat = "Glass", life = L }),
				tip = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2) * s, color = col, mat = "Glass", life = L }),
				drop = nil,
			}
		end
		local hub = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = Color3.fromRGB(255, 230, 240), life = L })
		local pin = S.part({ shape = "Wedge", size = Vector3.new(0.4, 1, 1), color = Color3.new(1, 1, 1), life = L })
		local pick = math.random(1, 5)
		local st = { rot = 0, sc = 0.1 }
		local F = CFrame.lookAt(pivot, pivot - d)
		S.loop(function()
			if not hub.Parent then
				return false
			end
			hub.CFrame = F
			pin.CFrame = F * CFrame.new(0, 5.4 * s, 0) * CFrame.Angles(math.pi, 0, 0)
			for i = 1, 5 do
				local n = nails[i]
				if n.drop then
					n.body.CFrame = CFrame.new(n.drop) * (F - F.Position) * CFrame.Angles(0, 0, math.pi / 2) * CFrame.new(1.1 * s, 0, 0)
					n.tip.CFrame = CFrame.new(n.drop) * (F - F.Position) * CFrame.new(0, -0.4 * s, 0)
				else
					local th = st.rot + (i - 1) * math.pi * 2 / 5
					local cf = F * CFrame.Angles(0, 0, th)
					n.body.CFrame = cf * CFrame.new(2.2 * s * st.sc, 0, 0)
					n.tip.CFrame = cf * CFrame.new(3.5 * s * st.sc, 0, 0)
				end
			end
			return true
		end, L)
		-- quando la ruota si ferma, l'unghia scelta e' in cima (angolo pi/2)
		local final = math.pi / 2 - (pick - 1) * math.pi * 2 / 5 + math.pi * 6
		S.anim(0.25, function(a)
			st.sc = 0.1 + 0.9 * S.ease.back(a)
		end)
		S.say(pivot + UP * 6, "QUALE METTO...?", COLS[pick][1], 0.9)
		S.anim(1.3, function(a)
			st.rot = final * S.ease.out(a)
		end)
		local col = COLS[pick][1]
		S.seq({
			{ 0.7, function()
				S.warn(P, 3.5, 1.0, col)
			end },
			{ 1.3, function()
				S.show("label", pivot + UP * 6, { tx = COLS[pick][2], c = col, size = 1 })
				local n = nails[pick]
				local from = n.tip.Position
				S.anim(0.4, function(a)
					n.drop = from:Lerp(P + UP * 1.5, a * a)
				end)
				S.warn(P, 5.5, 0.7, Color3.fromRGB(255, 200, 230))
			end },
			{ 1.7, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "TAC!", c = col, size = 1.4 })
				S.fx("pop", { c = col, pos = P + UP, r = 3 })
				local opts = { knock = 8, fx = item.fx, bag = w }
				if pick == 1 then
					opts.knock = 40
					opts.up = 10
				elseif pick == 2 then
					opts.freeze = 1.2
				elseif pick == 3 then
					opts.slow = 2.5
				elseif pick == 4 then
					opts.stun = 1
				end
				local _, list = S.hit(u, P, 3.5, 7 * k, opts)
				if pick == 5 and list then
					for i = 1, #list do
						S.status(list[i].u, "charm", 1.5)
					end
				end
			end },
			{ 1.75, function()
				-- le altre quattro scendono a picchiettare tutte intorno
				local m = 0
				for i = 1, 5 do
					if i ~= pick then
						m = m + 1
						local n = nails[i]
						local from = n.tip.Position
						local ang = m * math.pi / 2 + 0.6
						local to = P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 3.5 + UP * 1.5
						S.anim(0.3, function(a)
							n.drop = from:Lerp(to, a * a)
						end)
					end
				end
			end },
			{ 2.05, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "TIC TIC TIC TIC!", c = Color3.fromRGB(255, 200, 230), size = 0.9 })
				S.hit(u, P, 5.5, 3 * k, { knock = 12, fx = item.fx, bag = w })
				S.show("sparkle", P + UP * 2, { c = col, n = 12, r = 5 })
				S.say(P + UP * 9, "SMALTO PERFETTO!", col, 0.7)
			end },
			{ 2.4, function()
				S.fade(hub, 0.3)
				S.fade(pin, 0.3)
				for i = 1, 5 do
					S.fade(nails[i].body, 0.3)
					S.fade(nails[i].tip, 0.3)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 or G.now() - (w.ungT or -10) < 3 then
				return
			end
			w.ungT = G.now()
			wheel(ps, item, w)
		end,
	}
end
