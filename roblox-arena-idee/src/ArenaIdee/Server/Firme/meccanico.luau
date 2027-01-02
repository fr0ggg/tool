-- MECCANICO (stella F, arma): le chiavate normali restano. Al primo colpo e poi ogni quarto, "TAGLIANDO!":
-- sotto il nemico scivola un cric giallo (cerchio d'avviso) che pompa tre volte "TAC TAC TAC" e lo
-- solleva di colpo in aria ("SU!"). Mentre e' su arriva di lato una chiave inglese gigante che gira e
-- lo stringe come un bullone: "STRETTO!". Il cric si abbassa e sputa via un bullone: "CONTROLLO OK!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(250, 200, 30)
	local STEEL = Color3.fromRGB(170, 175, 185)

	local function jack(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local foe = G.nearestEnemy(u.team, S.aim(u, ps.aim, 40), 16) or S.enemy(u, 30)
		if not foe then
			return
		end
		local k = S.mul(item)
		local cW = item.colors[1] or STEEL
		local cJ = G.fxColor(item.fx, YELLOW)
		item.ready = math.max(item.ready or 0, G.now() + 1.4)
		local lock = S.ground(G.pos(foe))
		local d = G.flatDir(G.pos(u), lock)
		local side = Vector3.new(-d.Z, 0, d.X)
		-- il cric: base, due bracci a forbice e il piatto in cima
		local plate = S.part({ size = Vector3.new(3, 0.3, 1.6), color = cJ, mat = "Metal", life = 2.6 })
		local arm1 = S.part({ size = Vector3.new(0.3, 0.3, 2.2), color = cJ, mat = "Metal", life = 2.6 })
		local arm2 = S.part({ size = Vector3.new(0.3, 0.3, 2.2), color = cJ, mat = "Metal", life = 2.6 })
		local pad = S.part({ size = Vector3.new(2.4, 0.3, 1.2), color = Color3.fromRGB(50, 50, 55), life = 2.6 })
		local st = { h = 0.2, slide = 1 }
		local function place()
			if not plate.Parent then
				return false
			end
			local g = lock - side * 6 * st.slide
			local cf = CFrame.lookAt(g + UP * 0.15, g + UP * 0.15 + d)
			local ang = math.asin(math.clamp(st.h / 2.2, 0, 1))
			plate.CFrame = cf
			arm1.CFrame = cf * CFrame.new(0, st.h / 2, 0) * CFrame.Angles(ang, 0, 0)
			arm2.CFrame = cf * CFrame.new(0, st.h / 2, 0) * CFrame.Angles(-ang, 0, 0)
			pad.CFrame = cf * CFrame.new(0, st.h + 0.2, 0)
			return true
		end
		S.loop(function()
			return place()
		end, 2.6)
		S.say(u.model, "TAGLIANDO!", cJ, 0.8)
		S.warn(lock, 3.3, 0.8, cJ)
		S.anim(0.3, function(a)
			st.slide = 1 - S.ease.out(a)
		end)
		for i = 1, 3 do
			G.after(0.3 + (i - 1) * 0.15, function()
				S.show("label", lock + UP * (2 + i * 0.6), { tx = "TAC", c = cJ, size = 0.5 })
				S.anim(0.1, function(a)
					st.h = 0.2 + (i - 1 + a) * 0.25
				end)
			end, "cric tac")
		end
		S.seq({
			{ 0.8, function()
				if not u.alive then
					return
				end
				S.anim(0.12, function(a)
					st.h = 0.95 + a * 1.2
				end)
				S.show("label", lock + UP * 4, { tx = "SU!", c = cJ, size = 1 })
				S.hit(u, lock, 3.3, 5 * k, { knock = 2, up = 40, fx = item.fx, bag = w })
				-- la chiave gigante arriva di lato
				S.warn(lock, 4, 0.5, cW)
			end },
			{ 1.3, function()
				if not u.alive then
					return
				end
				local wr = S.model(item, { height = 6 * math.clamp(item.size or 1, 0.8, 1.5) })
				S.remove(wr, 1.2)
				local c0 = lock + UP * 4
				S.anim(0.4, function(a)
					if wr.Parent then
						local p = (c0 + side * 8):Lerp(c0, S.ease.out(math.min(1, a * 2)))
						S.place(wr, CFrame.lookAt(p, p + d) * CFrame.Angles(0, 0, a * math.pi * 3) * CFrame.Angles(math.pi / 2, 0, 0))
					end
				end, function()
					if not u.alive then
						return
					end
					S.fx("swing", { model = wr, c = cW, arc = 180, reach = 5, n = 1, spin = true })
					S.show("label", lock + UP * 6, { tx = "STRETTO!", c = cW, size = 1.1 })
					S.hit(u, lock, 4, 7 * k, { knock = 28, fx = item.fx, bag = w })
					S.fade(wr, 0.5)
				end)
			end },
			{ 2.0, function()
				S.anim(0.3, function(a)
					st.h = 2.15 * (1 - a) + 0.2 * a
				end)
				local bolt = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 0.7, 0.7), color = STEEL, mat = "Metal", life = 1 })
				S.fly(bolt, lock + UP * 2, G.pos(u) + UP * 2, 0.5, 4, nil, 3)
				S.say(lock + UP * 3, "CONTROLLO OK!", cJ, 0.9)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if w and (w.n or 1) % 4 == 1 then
				jack(ps, item, w)
			end
		end,
	}
end
