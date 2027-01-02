-- TESTA DEL MARTELLO (stella Q, throw): la testa che vola via e rimbalza parte come sempre. In piu' ne
-- scappa una seconda, gigante e con due occhioni: saltella verso il nemico, "BONK! BONK! BONK!", e
-- l'ultimo salto gli atterra davanti (cerchio d'avviso). Il manico le corre dietro a saltelli, "TORNA
-- QUI!". Sopra di lui si ritrovano: "CLIC!", il martello si rimonta in aria e da' un gran TOC per terra
-- da cartone animato: l'onda fa saltare chi c'e' attorno tra le stelline. "RIMONTATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local IRON = Color3.fromRGB(90, 95, 105)
	local WOOD = Color3.fromRGB(180, 130, 75)
	local STAR = Color3.fromRGB(255, 220, 80)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cH = item.colors[1] or IRON
				local c = G.fxColor(item.fx, STAR)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local O = S.ground(G.pos(u))
				local d = G.flatDir(O, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local A = O + d * 3
				local L = 3.4
				local head = S.part({ size = Vector3.new(3, 1.8, 1.8), color = cH, mat = "Metal", life = L })
				local eyes = {}
				for i = 1, 4 do
					local white = i <= 2
					eyes[i] = S.part({ shape = "Ball", size = white and Vector3.new(0.8, 0.8, 0.8) or Vector3.new(0.35, 0.35, 0.35), color = white and Color3.new(1, 1, 1) or Color3.new(0, 0, 0), life = L })
				end
				local handle = S.part({ shape = "Cylinder", size = Vector3.new(4.6, 0.6, 0.6), color = WOOD, mat = "Wood", life = L })
				local st = { head = CFrame.lookAt(A + UP * 0.9, A + UP * 0.9 + d), stick = CFrame.lookAt(A - d * 2 + UP * 0.4, A + UP * 0.4) * CFrame.Angles(0, math.pi / 2, 0) }
				S.loop(function()
					if not head.Parent then
						return false
					end
					head.CFrame = st.head
					for i = 1, 4 do
						local x = (i % 2 == 1) and -0.55 or 0.55
						eyes[i].CFrame = st.head * CFrame.new(x, 0.3, (i <= 2) and -0.85 or -1.15)
					end
					handle.CFrame = st.stick
					return S.alive(rec)
				end, L)
				-- tre saltelli: la testa davanti, il manico dietro
				local hops = { A + d * ((P - A).Magnitude / 3), A + d * ((P - A).Magnitude * 2 / 3), P - d * 1.5 }
				S.warn(P, 4.2, 1.35, c)
				for i = 1, 3 do
					local from = (i == 1) and A or hops[i - 1]
					local to = hops[i]
					S.seq({
						{ (i - 1) * 0.45, function()
							S.anim(0.4, function(a)
								local p = from:Lerp(to, a) + UP * (0.9 + math.sin(a * math.pi) * 4)
								st.head = CFrame.lookAt(p, p + d) * CFrame.Angles(0, 0, math.sin(a * math.pi * 2) * 0.3)
							end, function()
								S.show("label", to + UP * 4, { tx = "BONK!", c = cH, size = 0.7 + i * 0.15 })
								if i == 3 and S.alive(rec) and u.alive then
									S.hit(u, P, 4.2, 5 * k, { knock = 8, up = 8, fx = item.fx, bag = rec })
								end
							end)
						end },
						{ (i - 1) * 0.45 + 0.25, function()
							local sf = (i == 1) and (A - d * 2) or (hops[i - 1] - d * 2)
							local stt = to - d * 2.5
							S.anim(0.35, function(a)
								local p = sf:Lerp(stt, a) + UP * (0.4 + math.sin(a * math.pi) * 2.5)
								st.stick = CFrame.lookAt(p, p + d) * CFrame.Angles(0, math.pi / 2, math.sin(a * math.pi) * 0.4)
							end)
						end },
					})
				end
				S.say(A + UP * 5, "TORNA QUI!", WOOD, 0.8)
				-- rimontaggio in aria e gran TOC per terra
				local pivot = P - d * 4.6
				local function swing(ang)
					local cf = CFrame.lookAt(pivot + UP * 0.6, pivot + UP * 0.6 + d) * CFrame.Angles(-ang, 0, 0)
					st.stick = cf * CFrame.new(0, 2.3, 0) * CFrame.Angles(0, 0, math.pi / 2)
					st.head = cf * CFrame.new(0, 4.6, 0) * CFrame.Angles(0, math.pi / 2, 0)
				end
				S.seq({
					{ 1.6, function()
						local h0, s0 = st.head, st.stick
						S.anim(0.3, function(a)
							swing(0)
							st.head = h0:Lerp(st.head, S.ease.out(a))
							st.stick = s0:Lerp(st.stick, S.ease.out(a))
						end, function()
							S.show("label", pivot + UP * 7, { tx = "CLIC!", c = WOOD, size = 0.9 })
						end)
						S.warn(P, 5, 0.85, c)
					end },
					{ 2.05, function()
						S.anim(0.4, function(a)
							swing(-0.4 + (math.pi / 2 + 0.4) * a * a)
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 6, { tx = "TOC!", c = c, size = 1.4 })
							S.show("glyphs", P + UP * 3, { tx = "★", c = STAR, mode = "orbit", n = 6 })
							S.show("ring", P + UP * 0.3, { c = c, r = 5, dur = 0.5 })
							S.fx("thud", { pos = P, r = 5 })
							S.hit(u, P, 5, 8 * k, { knock = 10, up = 16, stun = 0.4, fx = item.fx, bag = rec })
						end)
					end },
					{ 2.8, function()
						S.say(head, "RIMONTATO!", c, 0.6)
						for _, p in ipairs({ head, handle, eyes[1], eyes[2], eyes[3], eyes[4] }) do
							S.fade(p, 0.4)
						end
					end },
				})
			end, "testa_martello")
		end,
	}
end
