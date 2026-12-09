-- SCUDO PIXEL (stella O, shield): lo scudo a quadretti che para tutto davanti resta. In piu' davanti a te si
-- disegna un CONTORNO DI SCUDO PIATTO, come uno sprite a 8 bit che sfarfalla. Ogni colpo nemico che ci arriva
-- sopra viene mangiato e diventa un quadratino in cima: "PARATO!". Poi per terra si accende la striscia verso
-- il nemico (e' l'avviso) e lo scudo gli rispara addosso tutti i quadratini in fila, piu' tre di regalo,
-- "BLIP! BLIP! BLOP!": l'ultimo e' grosso e lo spinge via. "RESTITUITO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(255, 255, 255)
	local YEL = Color3.fromRGB(255, 225, 60)
	-- contorno a scalini: { x, y, largo, alto }
	local OUT = { { 0, 2.2, 3, 0.6 }, { -1.8, 0.6, 0.6, 3 }, { 1.8, 0.6, 0.6, 3 }, { -1.2, -1.2, 0.6, 0.6 }, { 1.2, -1.2, 0.6, 0.6 }, { -0.6, -1.8, 0.6, 0.6 }, { 0.6, -1.8, 0.6, 0.6 }, { 0, -2.4, 0.6, 0.6 } }
	local EMB = { { 0, 0.3, 0.6, 1.8 }, { 0, 0.6, 1.8, 0.6 } }

	local function guard(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cO = item.colors[1] or Color3.fromRGB(70, 210, 255)
		local c = G.fxColor(item.fx, YEL)
		local L = 2.9
		local outl, emb, stock = {}, {}, {}
		for i = 1, #OUT do
			outl[i] = S.part({ size = Vector3.new(OUT[i][3], OUT[i][4], 0.2), color = cO, neon = true, life = L })
		end
		for i = 1, #EMB do
			emb[i] = S.part({ size = Vector3.new(EMB[i][3], EMB[i][4], 0.2), color = c, neon = true, life = L })
		end
		local st = { C = u.root.Position, cf = CFrame.new(), eat = true }
		local function at(x, y)
			return st.cf * CFrame.new(x, y, 0)
		end
		S.loop(function(dt, t)
			if not outl[1].Parent then
				return false
			end
			if u.alive and u.root then
				local look = S.dir(u)
				st.C = u.root.Position + look * 3 + UP * 0.3
				st.cf = CFrame.fromMatrix(st.C, Vector3.new(-look.Z, 0, look.X), UP)
			end
			local blink = math.floor(t / 0.08) % 2 == 0
			for i = 1, #OUT do
				outl[i].CFrame = at(OUT[i][1], OUT[i][2])
				outl[i].Color = blink and cO or WHITE
			end
			for i = 1, #EMB do
				emb[i].CFrame = at(EMB[i][1], EMB[i][2])
			end
			for i = 1, #stock do
				stock[i].CFrame = at(-1.2 + (i - 1) * 0.6, 3)
			end
			if st.eat and #stock < 5 then
				local list = S.projectiles(u, st.C, 6)
				for i = 1, #list do
					if #stock < 5 then
						S.absorb(list[i])
						stock[#stock + 1] = S.part({ size = Vector3.new(0.5, 0.5, 0.2), color = YEL, neon = true, life = L })
						S.show("label", st.C + UP * 4, { tx = "PARATO!", c = cO, size = 0.7 })
					end
				end
			end
			return true
		end, L)
		S.say(u.model, "SCUDO A 8 BIT!", cO, 0.6)
		local P
		S.seq({
			{ 1.0, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 50)
				P = S.ground(e and G.pos(e) or S.front(u, 14))
				local A = S.ground(st.C)
				local d = G.flatDir(A, P)
				local len = math.max(2, (P - A).Magnitude)
				if d.Magnitude > 0.1 then
					S.part({ size = Vector3.new(1.4, 0.08, len), color = c, neon = true, transp = 0.55, cf = S.face(A:Lerp(P, 0.5) + UP * 0.06, d), life = 1 })
				end
				S.warn(P, 2.6, 1.4, c)
			end },
			{ 1.8, function()
				if not (u.alive and P) then
					return
				end
				st.eat = false
				local n = 3 + #stock
				for i = 1, #stock do
					S.remove(stock[i])
				end
				stock = {}
				for i = 1, n do
					local last = (i == n)
					G.after((i - 1) * 0.08, function()
						if not u.alive then
							return
						end
						local sz = last and 1.4 or 0.7
						local sq = S.part({ size = Vector3.new(sz, sz, 0.2), color = last and c or YEL, neon = true, life = 0.6 })
						S.fly(sq, st.C, P + UP * 1.5, 0.22, 0, function()
							S.remove(sq)
							if not u.alive then
								return
							end
							S.show("label", P + UP * (4 + (i % 3)), { tx = last and "BLOP!" or "BLIP!", c = last and c or YEL, size = last and 1.2 or 0.6 })
							S.hit(u, P, 2.6, (last and 5 or 2) * k, { knock = last and 14 or 2, stun = last and 0.4 or nil, fx = item.fx, bag = bag })
						end)
					end, "scudo pixel quadratino")
				end
			end },
			{ 2.5, function()
				if u.alive then
					S.say(u.model, "RESTITUITO!", cO, 0.5)
				end
				for i = 1, #OUT do
					S.fade(outl[i], 0.3)
				end
				for i = 1, #EMB do
					S.fade(emb[i], 0.3)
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
			G.after(0.15, function()
				guard(ps, item)
			end, "scudo_pixel")
		end,
	}
end
