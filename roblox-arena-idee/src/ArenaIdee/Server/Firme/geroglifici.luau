-- GEROGLIFICI (stella S, trap): i simboli magici a terra fanno rallentare e confondere chi li calpesta, come
-- sempre. In piu' accanto al nemico si alza una tavoletta di pietra con una frase di figurine inventate: un
-- pesciolino, un'onda, una spirale, un piede, una teiera... "TRADUZIONE: TUTTI IN FILA!". Le figurine si
-- staccano e marciano di profilo, piatte come disegni, in girotondo attorno a lui (il cerchio e' l'avviso),
-- "TAP TAP TAP". Poi si voltano tutte insieme e lo travolgono: "TUTTI DENTRO!". Rimbalzano via, tornano al
-- loro posto sulla pietra, e la tavoletta scrive l'ultima parola: "FINE".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STONE = Color3.fromRGB(215, 190, 140)
	local GOLD = Color3.fromRGB(240, 190, 60)
	local NAVY = Color3.fromRGB(30, 50, 110)
	local N = 6
	local SHAPES = { "Ball", "Block", "Cylinder", "Wedge", "Ball", "Block" }
	local SIZES = {
		Vector3.new(0.2, 1, 1.8), Vector3.new(0.2, 0.5, 1.8), Vector3.new(0.2, 1.4, 1.4),
		Vector3.new(0.2, 1.4, 1.2), Vector3.new(0.2, 1.3, 1.3), Vector3.new(0.2, 1.6, 0.7),
	}

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cS = item.colors[1] or STONE
			local cA = item.colors[2] or GOLD
			local cB = item.colors[3] or NAVY
			local c = G.fxColor(item.fx, cA)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = Vector3.new(0, 0, -1)
				end
				local sd = Vector3.new(-d.Z, 0, d.X)
				local T = P + sd * 7 + d * 1
				local L = 3.4
				local tab = S.part({ size = Vector3.new(4.6, 5, 0.6), color = cS, mat = "Sandstone", life = L })
				local gl = {}
				for i = 1, N do
					local shape = SHAPES[i]
					local spec = { size = SIZES[i], color = (i % 2 == 0) and cB or cA, neon = (i % 2 == 1), life = L }
					if shape ~= "Block" then
						spec.shape = shape
					end
					gl[i] = S.part(spec)
				end
				-- slot = posto sulla tavoletta; mode: "stone" (sulla pietra), "march" (girotondo), "free" (in volo)
				local st = { rise = -5, mode = "stone", ang = 0, R = 6, hop = 0 }
				local face = G.flatDir(T, P)
				local tsd = Vector3.new(-face.Z, 0, face.X)
				local function slot(i)
					local col = (i - 1) % 3 - 1
					local row = math.floor((i - 1) / 3)
					return T + UP * (st.rise + 3.6 - row * 1.8) + tsd * col * 1.4 + face * 0.4
				end
				S.loop(function(dt, t)
					if not tab.Parent then
						return false
					end
					tab.CFrame = CFrame.lookAt(T + UP * (st.rise + 2.5), T + UP * (st.rise + 2.5) + face)
					if st.mode == "stone" then
						for i = 1, N do
							gl[i].CFrame = CFrame.fromMatrix(slot(i), face, UP)
						end
					elseif st.mode == "march" then
						st.ang = st.ang + 2.6 * dt
						for i = 1, N do
							local a = st.ang + (i - 1) * math.pi * 2 / N
							local rad = Vector3.new(math.cos(a), 0, math.sin(a))
							local bob = math.abs(math.sin(t * 12 + i)) * 0.5 + st.hop
							local p = P + rad * st.R + UP * (1.2 + bob)
							-- di profilo: la faccia piatta guarda fuori, poi si girano verso il centro
							gl[i].CFrame = CFrame.fromMatrix(p, rad, UP) * CFrame.Angles(0, st.turn or 0, 0)
						end
					end
					return true
				end, L)
				S.anim(0.35, function(a)
					st.rise = -5 * (1 - S.ease.out(a))
				end)
				S.say(T + UP * 6.5, "TRADUZIONE: TUTTI IN FILA!", cA, 0.8)
				S.seq({
					{ 0.45, function()
						st.mode = "march"
						st.R = 6
						S.say(P + UP * 5, "TAP TAP TAP", cB, 0.7)
						S.warn(P, 4.5, 1.0, c)
					end },
					{ 1.15, function()
						S.anim(0.2, function(a)
							st.turn = a * math.pi / 2
						end)
					end },
					{ 1.25, function()
						S.anim(0.2, function(a)
							st.R = 6 - 5.2 * S.ease.inOut(a)
							st.hop = math.sin(a * math.pi) * 1.5
						end)
					end },
					{ 1.45, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 5, { tx = "TUTTI DENTRO!", c = cA, size = 1.2 })
						S.show("glyphs", P + UP * 2, { tx = "~@*", c = cA, mode = "burst", n = 8 })
						local _, list = S.hit(u, P, 4.5, 9 * k, { knock = 16, up = 8, fx = item.fx, bag = rec })
						for i = 1, #(list or {}) do
							S.status(list[i].u, "confuse", 1, 1, u)
						end
					end },
					{ 1.7, function()
						st.mode = "free"
						for i = 1, N do
							local g = gl[i]
							G.after(0.06 * i, function()
								if g.Parent then
									S.fly(g, g.Position, slot(i), 0.5, 5, nil, 1)
								end
							end, "geroglifici")
						end
					end },
					{ 2.6, function()
						st.mode = "stone"
						S.say(tab, "FINE", cB, 0.7)
						S.show("sparkle", T + UP * 3, { c = cA, n = 8 })
					end },
					{ 3.0, function()
						S.fade(tab, 0.35)
						for i = 1, N do
							S.fade(gl[i], 0.35)
						end
					end },
				})
			end, "geroglifici")
		end,
	}
end
