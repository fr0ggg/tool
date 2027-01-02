-- CABINA DA SPIAGGIA (stella P, buff): entri a cambiarti e quando esci nessuno ti vede, come sempre. In piu'
-- accanto al nemico spunta una cabina a righe col cartellino "LIBERO": "PERMESSO!", la porta si spalanca
-- piano piano (il cerchio e' l'avviso) e poi si richiude di colpo come una paletta: "SBAM!". Il cartellino
-- gira su "OCCUPATO!", la cabina trema tutta ("FRUSC FRUSC...") e dal tetto schizzano fuori ciabatte,
-- salvagente e cuffia che piovono sul nemico: "PRONTO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local BLUE = Color3.fromRGB(80, 170, 235)
	local RED = Color3.fromRGB(235, 70, 70)
	local GREEN = Color3.fromRGB(80, 200, 110)

	local function hut(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or WHITE
		local cB = item.colors[2] or BLUE
		local c = G.fxColor(item.fx, cB)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local B = P - side * 5
		local CF0 = CFrame.lookAt(B, B + side) -- la facciata guarda il nemico
		local L = 3.8
		local body = S.part({ size = Vector3.new(4, 7, 4), color = cW, mat = "Wood", life = L })
		local band1 = S.part({ size = Vector3.new(4.15, 0.9, 4.15), color = cB, mat = "Wood", life = L })
		local band2 = S.part({ size = Vector3.new(4.15, 0.9, 4.15), color = cB, mat = "Wood", life = L })
		local roof = S.part({ size = Vector3.new(5, 0.5, 5), color = cB, mat = "Wood", life = L })
		local door = S.part({ size = Vector3.new(3.6, 6, 0.3), color = cB, mat = "Wood", life = L })
		local sign = S.part({ size = Vector3.new(1.8, 0.8, 0.15), color = GREEN, neon = true, life = L })
		local st = { rise = 0, door = 0, shake = 0, flip = 0 }
		local Q = P
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local j = st.shake * math.sin(t * 40) * 0.25
			local cf = CF0 * CFrame.new(j, -7 + 10.5 * st.rise, 0) * CFrame.Angles(0, 0, j * 0.15)
			body.CFrame = cf
			band1.CFrame = cf * CFrame.new(0, 1.2, 0)
			band2.CFrame = cf * CFrame.new(0, -1.4, 0)
			roof.CFrame = cf * CFrame.new(0, 3.75, 0)
			door.CFrame = cf * CFrame.new(-1.8, -0.3, -2.1) * CFrame.Angles(0, math.rad(st.door), 0) * CFrame.new(1.8, 0, 0)
			sign.CFrame = cf * CFrame.new(0, 2.9, -2.15) * CFrame.Angles(st.flip * math.pi, 0, 0)
			return u.alive
		end, L)
		S.anim(0.35, function(a)
			st.rise = S.ease.back(a)
		end)
		S.show("smoke", B, { c = Color3.fromRGB(230, 205, 150), n = 5 })
		S.say(B + UP * 6, "LIBERO", GREEN, 0.6)
		S.seq({
			{ 0.4, function()
				S.say(B + UP * 6, "PERMESSO!", cB, 0.7)
				S.anim(0.6, function(a)
					st.door = 165 * S.ease.out(a)
				end)
				S.warn(P, 3.6, 0.9, c)
			end },
			{ 1.3, function()
				S.anim(0.12, function(a)
					st.door = 165 * (1 - a)
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "SBAM!", c = cB, size = 1.3 })
					S.shake(P, 0.4)
					S.hit(u, P, 3.6, 7 * k, { knock = 16, fx = item.fx, bag = bag })
				end)
			end },
			{ 1.7, function()
				S.anim(0.25, function(a)
					st.flip = a
				end)
				sign.Color = RED
				S.say(B + UP * 6, "OCCUPATO!", RED, 0.7)
				st.shake = 1
				S.show("glyphs", B + UP * 3, { tx = "FRUSC", c = cB, n = 4 })
			end },
			{ 2.1, function()
				if not u.alive then
					return
				end
				st.shake = 0
				local e2 = S.enemy(u, 50)
				Q = S.ground(e2 and G.pos(e2) or P)
				S.warn(Q, 4, 0.8, c)
				-- ciabatte, salvagente e cuffia escono dal tetto
				local top = B + UP * 4.5
				local stuff = {
					S.part({ size = Vector3.new(0.9, 0.3, 2), color = RED, life = 1.6 }),
					S.part({ size = Vector3.new(0.9, 0.3, 2), color = cB, life = 1.6 }),
					S.part({ shape = "Cylinder", size = Vector3.new(0.6, 2.6, 2.6), color = Color3.fromRGB(255, 140, 40), life = 1.6 }),
					S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = Color3.fromRGB(250, 200, 220), life = 1.6 }),
				}
				for i = 1, #stuff do
					local off = Vector3.new(math.cos(i * 1.6), 0, math.sin(i * 1.6)) * 1.8
					S.fly(stuff[i], top, Q + off + UP * 0.5, 0.8, 8 + i, nil, 2)
				end
			end },
			{ 2.9, function()
				if not u.alive then
					return
				end
				S.show("label", Q + UP * 6, { tx = "PRONTO!", c = cW, size = 1.2 })
				S.show("props", Q + UP, { c = cB, c2 = RED, n = 8, mode = "cube" })
				S.hit(u, Q, 4, 6 * k, { knock = 6, up = 14, slow = 1.5, fx = item.fx, bag = bag })
			end },
			{ 3.3, function()
				for _, p in ipairs({ body, band1, band2, roof, door, sign }) do
					S.fade(p, 0.4)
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
				hut(ps, item)
			end, "cabina_spiaggia")
		end,
	}
end
