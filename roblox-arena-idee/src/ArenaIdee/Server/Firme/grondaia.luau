-- GRONDAIA (stella T, strike): tutta l'acqua del tetto che si scarica in un punto solo resta. In piu' sopra
-- il nemico cala un pezzo di TETTO con la sua grondaia, sotto una nuvoletta che piove. Ma la grondaia e'
-- intasata di foglie: "INTASATA!", gocciola "PLIC!" "PLOC!" (il cerchio e' l'avviso) e si gonfia in mezzo
-- come una pancia. Poi la staffa cede, "CRAC!": la grondaia si stacca da un lato e si apre come uno
-- sportello, e tutta l'acqua con le foglie gli piomba giu' in un colpo solo: "SCIAAAF!". Resta li' appesa
-- che dondola: "...CHI LA PULISCE?".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local COPPER = Color3.fromRGB(190, 115, 70)
	local GREY = Color3.fromRGB(150, 155, 160)
	local TILE = Color3.fromRGB(180, 70, 50)
	local WATER = Color3.fromRGB(90, 170, 240)
	local LEAF = { Color3.fromRGB(90, 160, 60), Color3.fromRGB(225, 140, 40), Color3.fromRGB(200, 90, 40) }
	local LEN = 10
	local H = 11

	local function go(rec, spot, dir, u)
		local item = rec.item
		local k = S.mul(item)
		local cG = item.colors[1] or COPPER
		local cB = item.colors[2] or GREY
		local c = G.fxColor(item.fx, WATER)
		local e = S.enemy(u, 55)
		local P = S.ground(e and G.pos(e) or spot)
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = dir
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L0 = P - side * (LEN / 2) + UP * H
		local L = 4.1
		local roof = S.part({ size = Vector3.new(LEN + 1, 0.4, 4), color = TILE, mat = "Slate", life = L })
		local bottom = S.part({ size = Vector3.new(LEN, 0.3, 1.4), color = cG, mat = "Metal", life = L })
		local lipA = S.part({ size = Vector3.new(LEN, 0.9, 0.2), color = cG, mat = "Metal", life = L })
		local lipB = S.part({ size = Vector3.new(LEN, 0.9, 0.2), color = cG, mat = "Metal", life = L })
		local water = S.part({ size = Vector3.new(LEN - 0.6, 0.5, 1), color = WATER, mat = "Glass", transp = 0.3, life = L })
		local leaves, cloud = {}, {}
		for i = 1, 3 do
			leaves[i] = S.part({ size = Vector3.new(0.9, 0.15, 0.6), color = LEAF[i], mat = "Grass", life = L })
			cloud[i] = S.part({ shape = "Ball", size = Vector3.new(3, 2.4, 3), color = cB, mat = "SmoothPlastic", life = L })
		end
		local drop = S.part({ shape = "Ball", size = Vector3.new(0.9, 1.2, 0.9), color = WATER, mat = "Glass", transp = 1, life = L })
		-- y = discesa dal cielo, th = rotazione della grondaia attorno alla staffa sinistra, sag = pancia
		local st = { y = 14, th = 0, sag = 0, full = 1 }
		S.loop(function(dt, t)
			if not roof.Parent then
				return false
			end
			local O = L0 + UP * st.y
			local Fr = CFrame.lookAt(O, O + d)
			roof.CFrame = Fr * CFrame.new(LEN / 2, 1.6, 1.6) * CFrame.Angles(0.45, 0, 0)
			for i = 1, 3 do
				cloud[i].CFrame = Fr * CFrame.new(LEN / 2 + (i - 2) * 2.6, 5 + math.sin(t * 2 + i) * 0.3, 1.5)
			end
			local Gc = Fr * CFrame.Angles(0, 0, -st.th) * CFrame.new(LEN / 2, -st.sag, 0)
			bottom.CFrame = Gc
			lipA.CFrame = Gc * CFrame.new(0, 0.45, 0.65)
			lipB.CFrame = Gc * CFrame.new(0, 0.45, -0.65)
			water.Size = Vector3.new(LEN - 0.6, 0.5 * st.full + 0.05, 1)
			water.Transparency = (st.full > 0.05) and 0.3 or 1
			water.CFrame = Gc * CFrame.new(0, 0.3, 0)
			for i = 1, 3 do
				if st.full > 0.05 then
					leaves[i].CFrame = Gc * CFrame.new((i - 2) * 0.9, 0.6, 0) * CFrame.Angles(0, i, 0)
				end
			end
			return S.alive(rec)
		end, L)
		S.anim(0.45, function(a)
			st.y = 14 * (1 - S.ease.out(a))
		end)
		S.say(P + UP * (H + 3), "INTASATA!", cG, 0.8)
		S.warn(P, 3.4, 1.35, c)
		local function plic(t0, txt)
			G.after(t0 - 0.3, function()
				drop.Transparency = 0.2
				S.fly(drop, P + UP * (H - 1 - st.sag), P + UP * 0.6, 0.3, 0, function()
					drop.Transparency = 1
				end)
			end, "grondaia goccia")
			G.after(t0, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", P + UP * 5, { tx = txt, c = WATER, size = 0.8 })
				S.hit(u, P, 3.4, 2.5 * k, { knock = 0, slow = 1, bag = rec })
			end, "grondaia plic")
		end
		plic(0.9, "PLIC!")
		plic(1.3, "PLOC!")
		S.anim(1.2, function(a)
			st.sag = 0.9 * a
		end)
		S.seq({
			{ 1.4, function()
				S.warn(P, 4.2, 0.75, c)
				S.say(P + UP * (H + 2), "CRIIIC...", cB, 0.5)
			end },
			{ 1.9, function()
				S.show("label", L0 + side * LEN + UP * 2, { tx = "CRAC!", c = cG, size = 1 })
				S.anim(0.5, function(a)
					st.th = 1.35 * S.ease.bounce(a)
					st.sag = 0.9 * (1 - a)
				end)
				local blob = S.part({ shape = "Ball", size = Vector3.new(5, 3, 5), color = WATER, mat = "Glass", transp = 0.3, life = 1 })
				st.full = 0
				S.fly(blob, P + UP * (H - 1), P + UP * 1, 0.25, 0, function()
					S.fade(blob, 0.2)
				end)
				for i = 1, 3 do
					S.fly(leaves[i], leaves[i].Position, P + Vector3.new(math.cos(i * 2), 0, math.sin(i * 2)) * 2.5 + UP * 0.2, 0.4, 1)
				end
			end },
			{ 2.15, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", P + UP * 6, { tx = "SCIAAAF!", c = WATER, size = 1.3 })
				S.fx("geyser", { c = WATER, pos = P, r = 4 })
				S.hit(u, P, 4.2, 9 * k, { knock = 22, up = 12, stun = 0.5, fx = item.fx, bag = rec })
			end },
			{ 2.5, function()
				S.anim(1, function(a)
					st.th = 1.35 + math.sin(a * math.pi * 3) * 0.2 * (1 - a)
				end)
			end },
			{ 2.9, function()
				S.say(P + UP * (H + 2), "...CHI LA PULISCE?", cG, 0.6)
			end },
			{ 3.6, function()
				for _, p in ipairs({ roof, bottom, lipA, lipB, water, drop, leaves[1], leaves[2], leaves[3], cloud[1], cloud[2], cloud[3] }) do
					S.fade(p, 0.3)
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			pcall(S.base, u, rec.item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if S.alive(rec) and u.alive and u.root then
					go(rec, spot, dir, u)
				end
			end, "grondaia")
		end,
	}
end
