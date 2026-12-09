-- CESTO DELLA BIANCHERIA (stella N, build): il cesto rovesciato che intrappola tra i panni resta. In piu'
-- accanto al nemico spunta un secondo cesto stracolmo che non ce la fa piu': "TROPPA ROBA!". Sputa i panni
-- uno alla volta (cerchio d'avviso) e glieli impila in testa: calzino, maglietta, jeans, asciugamano...
-- la torre ondeggia e lui si piega: "IL PESO DEL BUCATO!". Poi si scrolla tutto di dosso e i panni volano
-- dappertutto: "TUTTO DA STIRARE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WICKER = Color3.fromRGB(215, 185, 135)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cB = item.colors[1] or WICKER
			local c = G.fxColor(item.fx, cB)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (S.ground(G.pos(u)) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				local side = Vector3.new(-d.Z, 0, d.X)
				local B = P + side * 4.5
				local L = 4
				local basket = S.prop("container", "basket", { cB, item.colors[2] or Color3.new(1, 1, 1) }, 3)
				S.place(basket, S.face(B - UP * 3, d))
				S.anim(0.25, function(a)
					if basket.Parent then
						S.place(basket, S.face(B - UP * 3 * (1 - S.ease.back(a)), d))
					end
				end)
				S.remove(basket, L)
				S.say(B + UP * 5, "TROPPA ROBA!", cB, 0.8)
				local defs = {
					{ Vector3.new(0.8, 0.5, 2), Color3.fromRGB(230, 70, 70) },
					{ Vector3.new(2.4, 0.5, 2.2), Color3.fromRGB(250, 250, 250) },
					{ Vector3.new(2, 0.6, 2.8), Color3.fromRGB(70, 100, 170) },
					{ Vector3.new(2.8, 0.5, 2.4), Color3.fromRGB(255, 210, 90) },
				}
				local stack = {}
				local st = { wob = 0, sq = 1, T = 0, on = true }
				-- la torre segue la testa del nemico e ondeggia
				S.loop(function(dt)
					if not st.on then
						return false
					end
					st.T = st.T + dt
					local head = (e and e.alive) and (G.pos(e) + UP * 2.6) or (P + UP * 6)
					for i = 1, #stack do
						local pc = stack[i]
						if pc.Parent then
							local sway = math.sin(st.T * 5) * st.wob * i * 0.35
							pc.CFrame = CFrame.new(head + UP * (i - 0.5) * 0.6 * st.sq + side * sway) * CFrame.Angles(0, i * 0.7, sway * 0.2)
						end
					end
					return S.alive(rec)
				end, L)
				S.warn(P, 3.2, 1.6, c)
				for i = 1, 4 do
					G.after(0.3 + (i - 1) * 0.35, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local pc = S.part({ size = defs[i][1], color = defs[i][2], mat = "Fabric", life = L })
						local to = ((e and e.alive) and G.pos(e) or P) + UP * (2.6 + i * 0.6)
						S.fly(pc, B + UP * 2.5, to, 0.35, 5, function()
							if not pc.Parent then
								return
							end
							stack[#stack + 1] = pc
							st.wob = st.wob + 0.25
							S.show("label", to + UP * 2, { tx = (i % 2 == 1) and "PLOF!" or "PAF!", c = defs[i][2], size = 0.7 })
							if u.alive then
								S.hit(u, P, 3.2, 2 * k, { knock = 0, slow = 1, fx = item.fx, bag = rec })
							end
						end)
					end, "cesto panno")
				end
				S.seq({
					{ 1.95, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(P + UP * 9, "IL PESO DEL BUCATO!", cB, 0.9)
						S.anim(0.3, function(a)
							st.sq = 1 - 0.4 * a
						end)
						S.hit(u, P, 3.2, 4 * k, { knock = 0, stun = 0.8, fx = item.fx, bag = rec })
						S.warn(P, 5, 0.8, c)
						st.wob = 2
					end },
					{ 2.8, function()
						st.on = false
						if not (S.alive(rec) and u.alive) then
							return
						end
						local C = (e and e.alive) and S.ground(G.pos(e)) or P
						S.show("label", C + UP * 8, { tx = "TUTTO DA STIRARE!", c = cB, size = 1.2 })
						S.hit(u, C, 5, 6 * k, { knock = 18, up = 10, fx = item.fx, bag = rec })
						for i = 1, #stack do
							local pc = stack[i]
							if pc.Parent then
								local a = i * 1.7
								S.fly(pc, pc.Position, C + Vector3.new(math.cos(a), 0, math.sin(a)) * 7, 0.5, 5, function()
									S.fade(pc, 0.4)
								end)
							end
						end
						if basket.Parent then
							S.fade(basket, 0.6)
						end
					end },
				})
			end, "cesto_biancheria")
		end,
	}
end
