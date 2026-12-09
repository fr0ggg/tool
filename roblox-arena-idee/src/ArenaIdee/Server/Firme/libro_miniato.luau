-- LIBRO MINIATO (stella S, shoot): le lettere d'oro restano. Al primo colpo e poi ogni cinque accanto al
-- nemico si apre un librone miniato, "C'ERA UNA VOLTA...", e la sua CORNICE DI TRALCI fioriti cresce per
-- terra in un quadrato attorno a lui (l'avviso), poi si stringe: "INTRECCIO!", e resta impigliato e lento.
-- Dal margine salta fuori il LUMACONIGLIO, bestiolina inventata mezzo lumaca e mezzo coniglio: trotterella
-- attorno, si arrotola nel guscio d'oro come una lettera a ricciolo e gli rotola addosso: "MAIUSCOLA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(235, 190, 60)
	local RED = Color3.fromRGB(190, 45, 50)
	local SKY = Color3.fromRGB(90, 160, 230)
	local VINE = Color3.fromRGB(70, 150, 70)
	local PAGE = Color3.fromRGB(245, 232, 200)
	local R0 = 5

	local function go(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		w.miniT = G.now() + 3.4
		local k = S.mul(item)
		local cG = item.colors[1] or GOLD
		local cR = item.colors[2] or RED
		local cS = item.colors[3] or SKY
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local sd = Vector3.new(-d.Z, 0, d.X)
		local L = 3.3
		-- il libro aperto, in piedi di lato al nemico
		local BK = S.ground(P + sd * 8) + UP * 2.5
		local bcf = CFrame.fromMatrix(BK, d, UP)
		local spine = S.part({ size = Vector3.new(0.6, 5, 0.6), color = cR, life = L, cf = bcf })
		local pages = {}
		for i = 1, 2 do
			pages[i] = S.part({ size = Vector3.new(3.6, 4.6, 0.2), color = PAGE, life = L })
		end
		local initial = S.part({ size = Vector3.new(1.4, 1.6, 0.1), color = cG, neon = true, life = L })
		local st = { open = 0, r = R0, grow = 0 }
		local function placeBook()
			for i = 1, 2 do
				local s = (i == 1) and 1 or -1
				local ang = s * (1 - st.open) * 1.45
				pages[i].CFrame = bcf * CFrame.Angles(0, ang, 0) * CFrame.new(s * 1.85, 0, -0.3)
			end
			initial.CFrame = pages[2].CFrame * CFrame.new(-0.6, 1.1, -0.16)
		end
		placeBook()
		S.anim(0.3, function(a)
			st.open = S.ease.back(a)
			placeBook()
		end)
		S.say(BK + UP * 4, "C'ERA UNA VOLTA...", cG, 0.8)
		-- la cornice di tralci
		local sides = { d, -d, sd, -sd }
		local vines, flowers = {}, {}
		for i = 1, 4 do
			vines[i] = S.part({ size = Vector3.new(0.5, 0.5, 0.1), color = VINE, mat = "Grass", life = L })
			flowers[i] = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = (i % 2 == 1) and cR or cS, life = L })
		end
		local corners = { d + sd, d - sd, -d - sd, -d + sd }
		S.loop(function()
			if not vines[1].Parent then
				return false
			end
			local r = st.r
			for i = 1, 4 do
				local v = sides[i]
				local tg = UP:Cross(v)
				local len = math.max(2 * r * st.grow, 0.1)
				vines[i].Size = Vector3.new(0.5, 0.5, len)
				vines[i].CFrame = CFrame.lookAt(P + v * r + UP * 0.3, P + v * r + UP * 0.3 + tg)
				local fs = 0.4 + 1.2 * math.max(st.grow - 0.5, 0) * 2
				flowers[i].Size = Vector3.new(fs, fs, fs)
				flowers[i].CFrame = CFrame.new(P + corners[i] * r + UP * 0.5)
			end
			return u.alive
		end, L)
		S.warn(P, 4.5, 0.75, c)
		S.anim(0.5, function(a)
			st.grow = a
		end)
		G.after(0.75, function()
			if not u.alive then
				return
			end
			S.anim(0.18, function(a)
				st.r = R0 - 3.6 * a * a
			end, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "INTRECCIO!", c = VINE, size = 1 })
				S.hit(u, P, 4.5, 4 * k, { knock = 1, slow = 2, fx = item.fx, bag = w })
			end)
		end, "miniato tralci")
		-- il lumaconiglio
		local shell = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), color = cG, mat = "Metal", life = L })
		local ears = {}
		for i = 1, 2 do
			ears[i] = S.part({ size = Vector3.new(0.3, 1.4, 0.5), color = PAGE, life = L })
		end
		local bst = { pos = BK, ears = 1, roll = 0 }
		S.loop(function(dt, t)
			if not shell.Parent then
				return false
			end
			bst.roll = bst.roll + dt * 18 * (1 - bst.ears)
			local hop = math.abs(math.sin(t * 12)) * 0.6 * bst.ears
			local p = bst.pos + UP * hop
			shell.CFrame = CFrame.new(p) * CFrame.Angles(bst.roll, 0, 0)
			for i = 1, 2 do
				local s = (i == 1) and 1 or -1
				ears[i].Transparency = 1 - bst.ears
				ears[i].CFrame = CFrame.new(p + UP * 1.4 + sd * s * 0.35) * CFrame.Angles(0, 0, s * 0.25)
			end
			return u.alive
		end, L)
		G.after(1.0, function()
			if not u.alive then
				return
			end
			S.say(shell, "TROTTERELLA...", cS, 0.6)
			local a0 = 0
			S.anim(0.6, function(a)
				local ang = a0 + a * math.pi * 1.5
				bst.pos = S.ground(P + (sd * math.cos(ang) + d * math.sin(ang)) * 6.5) + UP * 0.9
			end)
		end, "miniato corsa")
		G.after(1.6, function()
			if not u.alive then
				return
			end
			local A = bst.pos
			local B = S.ground(P + (P - A) * 1.2) + UP * 0.9
			local mid = (A + B) / 2
			S.part({ size = Vector3.new(3, 0.08, (B - A).Magnitude), color = c, neon = true, transp = 0.5, life = 0.65, cf = CFrame.lookAt(S.ground(mid) + UP * 0.05, S.ground(mid) + UP * 0.05 + (B - A)) })
			S.warn(P, 2.8, 0.65, c)
			S.anim(0.3, function(a)
				bst.ears = 1 - a
			end)
			G.after(0.65, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "MAIUSCOLA!", c = cG, size = 1.3 })
				local seen = {}
				local last = A
				S.anim(0.3, function(a)
					local cur = A:Lerp(B, a)
					bst.pos = cur
					S.sweep(u, last, cur, 2.6, 7 * k, { knock = 16, up = 8, fx = item.fx, bag = w }, seen)
					last = cur
				end, function()
					S.show("confetti", B + UP * 2, { c = cG, c2 = cR, n = 12 })
					S.say(B + UP * 4, "CHE MINIATURA!", cG, 0.7)
				end)
			end, "miniato rotola")
		end, "miniato ricciolo")
		G.after(2.95, function()
			for _, p in ipairs({ spine, pages[1], pages[2], initial, shell, ears[1], ears[2], vines[1], vines[2], vines[3], vines[4], flowers[1], flowers[2], flowers[3], flowers[4] }) do
				if p.Parent then
					S.fade(p, 0.3)
				end
			end
		end, "miniato fine")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 or G.now() < (w.miniT or 0) then
				return
			end
			go(ps, item, w)
		end,
	}
end
