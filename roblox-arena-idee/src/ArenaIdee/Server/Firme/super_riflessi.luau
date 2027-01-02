-- SUPER RIFLESSI (stella Q, buff): vedi i colpi al rallentatore e li rimandi indietro, come sempre. In piu'
-- davanti a te compare un GUANTONE da ricevitore che scatta a destra e a sinistra: "PROVA A COLPIRMI!".
-- Ogni proiettile nemico che ti arriva vicino lo acchiappa al volo ("PRESA!") e lo tiene da parte. Poi il
-- guantone carica il braccio (cerchio d'avviso sul nemico) e gli rilancia tutto: le palline che ha preso
-- piu' due sue, una dopo l'altra, "RISPEDITE AL MITTENTE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LEATHER = Color3.fromRGB(170, 95, 45)
	local YELLOW = Color3.fromRGB(255, 225, 60)
	local WHITE = Color3.fromRGB(250, 250, 245)

	local function mitt(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cL = LEATHER
		local cY = item.colors[1] or YELLOW
		local c = G.fxColor(item.fx, cY)
		-- il guantone: palmo tondo, quattro dita imbottite e il pollice
		local palm = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.8, 1.2), color = cL, mat = "Fabric", life = 3.4 })
		local fing = {}
		for i = 1, 4 do
			fing[i] = S.part({ shape = "Ball", size = Vector3.new(0.8, 2, 0.9), color = cL, mat = "Fabric", life = 3.4 })
		end
		local thumb = S.part({ shape = "Ball", size = Vector3.new(0.8, 1.5, 0.8), color = cY, mat = "Fabric", life = 3.4 })
		local st = { x = 0, close = 0, wind = 0, caught = 0, on = true }
		S.loop(function(dt, t)
			if not (palm.Parent and u.alive) then
				return false
			end
			local base = u.root.CFrame * CFrame.new(st.x, 1, -3.2) * CFrame.Angles(st.wind * 1.2, 0, 0)
			palm.CFrame = base
			for i = 1, 4 do
				fing[i].CFrame = base * CFrame.new((i - 2.5) * 0.65, 1.7, 0) * CFrame.Angles(-st.close * 1.2, 0, 0) * CFrame.new(0, 0.5, 0)
			end
			thumb.CFrame = base * CFrame.new(1.5, 0.2, 0) * CFrame.Angles(0, 0, -0.7 - st.close * 0.5)
			if st.on then
				-- riflessi: scatta da una parte all'altra e acchiappa i proiettili vicini
				st.x = math.sin(t * 9) * 1.4
				local list = S.projectiles(u, palm.Position, 12)
				for i = 1, #list do
					S.absorb(list[i])
					st.caught = st.caught + 1
					st.close = 1
					S.show("label", palm.Position + UP * 3, { tx = "PRESA!", c = cY, size = 0.8 })
					S.show("glyphs", G.pos(u) + UP * 4, { tx = "!", c = cY, n = 2 })
				end
				st.close = math.max(0, st.close - dt * 3)
			end
			return true
		end, 3.4)
		S.say(u.model, "PROVA A COLPIRMI!", cY, 0.9)
		S.seq({
			{ 1.1, function()
				if not u.alive then
					return
				end
				st.on = false
				st.x = 0
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 16))
				local n = math.min(5, 2 + st.caught)
				S.warn(P, 3.5, 0.8 + (n - 1) * 0.18, c)
				S.say(palm, (st.caught > 0) and ("RIMANDO " .. tostring(st.caught) .. " + 2!") or "TOCCA A ME!", cY, 0.7)
				S.anim(0.6, function(a)
					st.wind = -a
				end)
				for i = 1, n do
					G.after(0.6 + (i - 1) * 0.18, function()
						if not (u.alive and palm.Parent) then
							return
						end
						st.wind = 0.4
						local from = palm.Position
						local ball = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = WHITE, life = 1.2, cf = CFrame.new(from) })
						S.fly(ball, from, P + UP * 1, 0.25, 1.5, function()
							S.remove(ball)
							if not u.alive then
								return
							end
							S.fx("pop", { c = cY, pos = P + UP, r = 1.5 })
							local last = (i == n)
							S.show("label", P + UP * (5 + i * 0.4), { tx = last and "RISPEDITE AL MITTENTE!" or "TOC!", c = last and cY or WHITE, size = last and 1.3 or 0.8 })
							S.hit(u, P, 3.5, (last and 6 or 3) * k, { knock = last and 26 or 4, up = last and 8 or 0, fx = item.fx, bag = bag })
						end)
					end, "riflessi lancio")
				end
			end },
			{ 2.9, function()
				S.fade(palm, 0.3)
				S.fade(thumb, 0.3)
				for i = 1, 4 do
					S.fade(fing[i], 0.3)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			mitt(ps, item)
		end,
	}
end
