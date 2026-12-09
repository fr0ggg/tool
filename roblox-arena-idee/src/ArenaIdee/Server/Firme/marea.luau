-- MAREA (stella I, strike): le onde normali che vanno e tornano restano. In piu' sopra il nemico sorge una
-- grande luna piena e accanto a lui si pianta l'asta del mareografo: l'acqua sale tacca dopo tacca,
-- "ALTA MAREA!", finche' la luna lo tira su a galla. Poi l'acqua sparisce di colpo ("BASSA MAREA",
-- restano solo conchiglie)... e torna da tutte le parti in un anello che si chiude: "RIECCOLA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MOON = Color3.fromRGB(245, 240, 210)
	local RED = Color3.fromRGB(220, 60, 50)
	local WHITE = Color3.fromRGB(245, 245, 245)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.4)
			local water = item.colors[1] or Color3.fromRGB(60, 150, 230)
			local foam = item.colors[2] or Color3.fromRGB(170, 220, 255)
			local c = G.fxColor(item.fx, water)
			local R = 6 * sz
			local st = { lv = 0.2, rr = 0 }
			S.seq({
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 60)
					local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 15))
					st.P = P
					local side = Vector3.new(-dir.Z, 0, dir.X)
					S.warn(P, R, 1.3, c)
					-- la luna e l'asta del mareografo con le tacche
					local moon = S.part({ shape = "Ball", size = Vector3.new(5, 5, 5) * sz, color = MOON, neon = true, life = 3.6 })
					local G0 = P + side * (R + 1)
					local pole = S.part({ size = Vector3.new(0.5, 8, 0.5), cf = CFrame.new(G0 + UP * 4), color = WHITE, life = 3.6 })
					local marks = {}
					for i = 1, 4 do
						marks[i] = S.part({ size = Vector3.new(0.7, 0.4, 0.7), cf = CFrame.new(G0 + UP * (i * 1.7)), color = RED, life = 3.6 })
					end
					local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 2 * R, 2 * R), color = water, transp = 0.45, mat = "Glass", life = 3.6 })
					local ring = S.part({ shape = "Cylinder", size = Vector3.new(1.5, 2 * R, 2 * R), color = foam, transp = 1, mat = "Glass", life = 3.6 })
					st.moon, st.pool, st.ring, st.pole, st.marks = moon, pool, ring, pole, marks
					S.say(moon, "OOOOH...", MOON, 1)
					S.loop(function(dt, t)
						if not pool.Parent then
							return false
						end
						moon.CFrame = CFrame.new(P + UP * (14 + math.min(1, t / 1.2) * 10) + side * -2)
						local h = math.max(0.2, st.lv)
						pool.Size = Vector3.new(h, 2 * R, 2 * R)
						pool.CFrame = CFrame.new(P + UP * (h / 2)) * CFrame.Angles(0, 0, math.pi / 2)
						if st.rr > 0 then
							local rr = math.max(0.5, st.rr)
							ring.Size = Vector3.new(1.5, 2 * rr, 2 * rr)
							ring.CFrame = CFrame.new(P + UP * 0.75) * CFrame.Angles(0, 0, math.pi / 2)
						end
						return t < 3.3
					end, 3.6)
					-- l'acqua sale tacca dopo tacca
					S.anim(1.2, function(a)
						st.lv = 0.2 + 5.8 * a
						for i = 1, 4 do
							if marks[i].Parent and st.lv >= i * 1.5 then
								marks[i].Color = water
							end
						end
					end)
					S.show("label", P + UP * 8, { tx = "ALTA MAREA!", c = foam, size = 1 })
				end },
				-- la luna lo tira su a galla
				{ 1.5, function()
					if not (st.P and S.alive(rec) and u.alive) then
						return
					end
					S.show("label", st.P + UP * 9, { tx = "LUNA PIENA!", c = MOON, size = 1.2 })
					if st.moon and st.moon.Parent then
						S.fx("beamhit", { c = MOON, pos = st.P + UP * 2 })
					end
					S.hit(u, st.P, R, 4 * k, { knock = 0, up = 18, slow = 1, fx = item.fx, bag = rec })
				end },
				-- bassa marea: resta la sabbia con le conchiglie
				{ 1.75, function()
					if not (st.P and st.pool and st.pool.Parent) then
						return
					end
					S.anim(0.3, function(a)
						st.lv = 6 * (1 - a)
					end)
					S.show("label", st.P + UP * 6, { tx = "BASSA MAREA", c = WHITE, size = 0.8 })
					for i = 1, 3 do
						local a = i * 2.1
						S.part({ shape = "Ball", size = Vector3.new(0.9, 0.4, 0.9), cf = CFrame.new(st.P + Vector3.new(math.cos(a), 0.2, math.sin(a)) * 2.5), color = (i == 2) and Color3.fromRGB(255, 170, 190) or WHITE, life = 1.8 })
					end
					S.warn(st.P, R, 0.9, foam)
				end },
				-- torna da tutte le parti
				{ 2.15, function()
					if not (st.P and st.ring and st.ring.Parent) then
						return
					end
					st.ring.Transparency = 0.3
					S.say(st.P + UP * 5, "SHHHHH...", foam, 0.6)
					S.anim(0.5, function(a)
						st.rr = R * 2 - (R * 2 - 0.5) * a * a
					end)
				end },
				{ 2.7, function()
					if not (st.P and S.alive(rec) and u.alive) then
						return
					end
					S.show("label", st.P + UP * 7, { tx = "RIECCOLA!", c = c, size = 1.4 })
					S.fx("geyser", { c = c, pos = st.P, r = R })
					S.shake(st.P, 0.8)
					S.hit(u, st.P, R, 8 * k, { knock = 20, up = 8, slow = 1.5, fx = item.fx, bag = rec })
					if st.ring and st.ring.Parent then
						st.ring.Transparency = 1
					end
				end },
				{ 3.0, function()
					local list = { st.moon, st.pool, st.pole }
					for i = 1, #(st.marks or {}) do
						list[#list + 1] = st.marks[i]
					end
					for i = 1, #list do
						if list[i] and list[i].Parent then
							S.fade(list[i], 0.5)
						end
					end
				end },
			})
		end,
	}
end
