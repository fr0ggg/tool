-- PESCHERECCIO (stella J, trap): le reti che impigliano restano. In piu' il peschereccio arriva navigando
-- sul prato e fa un giro tondo attorno al nemico calando una fila di galleggianti arancioni ("RETE IN
-- ACQUA!"): l'anello di galleggianti e' l'avviso. "CHIUDI LA RETE!": l'anello si stringe come un sacco
-- e chi c'e' dentro resta impigliato. Poi sopra di lui si rovescia una cassa piena di pesci che gli
-- piovono in testa e saltellano sul prato: "PESCE FRESCO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FLOAT = Color3.fromRGB(255, 130, 20)
	local CRATE = Color3.fromRGB(150, 105, 60)
	local FISH = Color3.fromRGB(150, 170, 190)
	local N = 10

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.4)
			local R = 8 * sz
			local cF = item.colors[3] or FLOAT
			local c = G.fxColor(item.fx, cF)
			local st = { r = R, floats = {} }
			S.seq({
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 55)
					st.P = S.ground(e and G.pos(e) or spot)
					local d = G.flatDir(G.pos(u), st.P)
					if d.Magnitude < 0.1 then
						d = dir
					end
					st.a0 = math.atan2(-d.Z, -d.X)
					S.warn(st.P, R, 1.35, c)
					local ok, m = pcall(S.model, item, { height = 3.5 })
					if ok and m then
						st.m = m
						S.remove(m, 3.9)
						S.say(m, "RETE IN ACQUA!", cF, 1)
					end
					-- il giro tondo: un galleggiante ogni decimo di giro
					local laid = 0
					S.anim(0.85, function(a)
						local ang = st.a0 + a * math.pi * 2
						local p = st.P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * R
						local tan = Vector3.new(-math.sin(ang), 0, math.cos(ang))
						if st.m and st.m.Parent then
							S.place(st.m, S.face(S.ground(p) + UP * 0.3, tan) * CFrame.Angles(0, 0, -0.15))
						end
						while laid < math.floor(a * N + 0.001) and laid < N do
							laid = laid + 1
							local fa = st.a0 + (laid / N) * math.pi * 2
							st.floats[laid] = { ang = fa, p = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = cF, life = 3.2,
								cf = CFrame.new(st.P + Vector3.new(math.cos(fa), 0, math.sin(fa)) * R + UP * 0.4) }) }
						end
					end)
					S.loop(function(dt, t)
						if #st.floats == 0 then
							return t < 0.2
						end
						if not st.floats[1].p.Parent then
							return false
						end
						for i = 1, #st.floats do
							local f = st.floats[i]
							if f.p.Parent then
								f.p.CFrame = CFrame.new(st.P + Vector3.new(math.cos(f.ang), 0, math.sin(f.ang)) * st.r + UP * (0.4 + math.sin(t * 6 + i) * 0.15))
							end
						end
						return true
					end, 3.3)
				end },
				{ 1.2, function()
					if not (S.alive(rec) and u.alive and st.P) then
						return
					end
					S.say(st.P + UP * 6, "CHIUDI LA RETE!", cF, 0.9)
					S.anim(0.4, function(a)
						st.r = R - (R - 1.6) * S.ease.inOut(a)
					end, function()
						if not (u.alive and S.alive(rec)) then
							return
						end
						S.fx("trap", { c = cF, mode = "net", pos = st.P })
						local _, list = S.hit(u, st.P, R, 5 * k, { knock = 1, fx = item.fx, bag = rec })
						for i = 1, #(list or {}) do
							S.status(list[i].u, "glue", 1.6)
						end
					end)
				end },
				{ 1.85, function()
					if not (S.alive(rec) and u.alive and st.P) then
						return
					end
					local P = st.P
					S.warn(P, 3.8, 0.75, c)
					local crate = S.part({ size = Vector3.new(3, 1.6, 2.2), color = CRATE, mat = "WoodPlanks", life = 1.6, cf = CFrame.new(P + UP * 10) })
					S.say(crate, "PESCE FRESCO!", FISH, 1)
					S.anim(0.45, function(a)
						if crate.Parent then
							crate.CFrame = CFrame.new(P + UP * 10) * CFrame.Angles(0, 0, math.pi * 0.85 * S.ease.out(a))
						end
					end)
					for i = 1, 6 do
						local off = Vector3.new(math.cos(i * 1.05), 0, math.sin(i * 1.05)) * (0.6 + (i % 3) * 0.7)
						local fish = S.part({ size = Vector3.new(0.5, 0.8, 1.8), color = (i % 2 == 0) and FISH or Color3.fromRGB(230, 120, 90), mat = "Foil", life = 2.4,
							cf = CFrame.new(P + UP * 9.5) })
						S.fly(fish, P + UP * 9.5, P + off + UP * 0.3, 0.3 + i * 0.05, 1, function()
							S.anim(0.8, function(a)
								if fish.Parent then
									fish.CFrame = CFrame.new(P + off + UP * (0.3 + math.abs(math.sin(a * 12)) * 0.8)) * CFrame.Angles(0, i, math.pi / 2)
								end
							end, function()
								S.fade(fish, 0.3)
							end)
						end, 1.5)
					end
					G.after(0.75, function()
						if not (u.alive and S.alive(rec)) then
							return
						end
						S.show("label", P + UP * 6, { tx = "SPLOF!", c = FISH, size = 1.2 })
						S.fx("poof", { c = FISH, pos = P + UP, r = 3.5 })
						S.hit(u, P, 3.8, 8 * k, { knock = 12, up = 14, slow = 1.5, fx = item.fx, bag = rec })
						S.fade(crate, 0.5)
					end, "peschereccio pesci")
				end },
				{ 3.3, function()
					if st.m and st.m.Parent then
						S.fade(st.m, 0.5)
					end
					for i = 1, #st.floats do
						S.fade(st.floats[i].p, 0.4)
					end
				end },
			})
		end,
	}
end
