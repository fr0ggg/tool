-- NUBIFRAGIO (stella I, colpo): sopra il nemico si ammassa una nuvola nera con in mezzo un TAPPO da
-- vasca e la catenella che penzola, "GLU GLU..." (cerchio d'avviso). "PLOP!": il tappo salta e tutta
-- l'acqua viene giu' in una colonna sola che lo schiaccia. Poi l'acqua a terra si allarga in un'onda ad
-- anello che travolge chi sta intorno, e nella pozzanghera resta a galleggiare una barchetta di carta.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CLOUD = Color3.fromRGB(55, 60, 75)
	local WATER = Color3.fromRGB(60, 130, 220)
	local FOAM = Color3.fromRGB(225, 240, 255)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[2] or WATER)
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			local R = 4.5 * sz
			local st = {}
			S.seq({
				-- la nuvola col tappo
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 55)
					local P = S.ground(e and G.pos(e) or spot or S.front(u, 14))
					st.P = P
					local top = P + UP * 16
					st.puffs = {}
					for i = 1, 5 do
						local a = i * math.pi * 2 / 5
						local s = 5 + (i % 2) * 1.5
						st.puffs[i] = S.part({ shape = "Ball", size = Vector3.new(s, s * 0.8, s), color = item.colors[1] or CLOUD, transp = 0.1, life = 4.3,
							cf = CFrame.new(top + Vector3.new(math.cos(a) * 3, (i % 2) * 0.8, math.sin(a) * 3)) })
					end
					st.plug = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 2.4, 2.4), color = Color3.fromRGB(40, 40, 45), life = 2,
						cf = CFrame.new(top - UP * 2.4) * CFrame.Angles(0, 0, math.pi / 2) })
					st.chain = S.part({ size = Vector3.new(0.15, 3, 0.15), color = Color3.fromRGB(190, 190, 200), mat = "Metal", life = 2, cf = CFrame.new(top - UP * 4.2) })
					S.say(top + UP * 4, "GLU GLU...", FOAM, 0.8)
					S.warn(P, R, 0.8, c)
					S.show("glyphs", top - UP * 2, { tx = "'", c = c, n = 5, mode = "rain", dur = 0.8 })
				end },
				-- PLOP! la colonna d'acqua
				{ 1.0, function()
					if not (st.P and S.alive(rec) and u.alive) then
						return
					end
					local P = st.P
					local top = P + UP * 14
					S.show("label", top + UP * 3, { tx = "PLOP!", c = FOAM, size = 1.1 })
					S.fly(st.plug, st.plug.Position, top + UP * 8 + Vector3.new(4, 0, 2), 0.5, 2, nil, 2)
					S.fly(st.chain, st.chain.Position, top + UP * 6 + Vector3.new(4, 0, 2), 0.5, 2)
					local col = S.part({ shape = "Cylinder", size = Vector3.new(1, R * 1.6, R * 1.6), color = c, mat = "Glass", transp = 0.3, life = 1 })
					S.anim(0.15, function(a)
						local h = 14 * a
						if col.Parent then
							col.Size = Vector3.new(math.max(h, 0.5), R * 1.6, R * 1.6)
							col.CFrame = CFrame.new(top - UP * (h / 2)) * CFrame.Angles(0, 0, math.pi / 2)
						end
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.shake(P, 1)
						S.fx("geyser", { c = FOAM, pos = P, r = R })
						S.hit(u, P, R, 10 * k, { knock = 5, stun = 0.5, fx = item.fx, bag = rec })
						S.fade(col, 0.5)
						S.warn(P, R + 6, 0.6, c)
					end)
				end },
				-- l'onda ad anello
				{ 1.75, function()
					if not (st.P and S.alive(rec) and u.alive) then
						return
					end
					local P = st.P
					local seen = {}
					local wave = {}
					for i = 1, 8 do
						wave[i] = S.part({ shape = "Wedge", size = Vector3.new(3.5, 1.6, 1.6), color = FOAM, transp = 0.2, life = 1 })
					end
					local pud = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 2, 2), color = c, mat = "Glass", transp = 0.35, life = 2.6 })
					S.anim(0.6, function(a)
						local r = 2 + (R + 4) * a
						for i = 1, 8 do
							local ang = i * math.pi / 4
							local o = Vector3.new(math.cos(ang), 0, math.sin(ang))
							if wave[i].Parent then
								wave[i].CFrame = CFrame.lookAt(P + o * r + UP * 0.8, P + o * (r + 1) + UP * 0.8) * CFrame.Angles(0, math.pi, 0)
							end
						end
						if pud.Parent then
							pud.Size = Vector3.new(0.15, r * 1.6, r * 1.6)
							pud.CFrame = CFrame.new(P + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2)
						end
						if S.alive(rec) and u.alive then
							local _, list = S.hit(u, P, r, 5 * k, { knock = 35, up = 6, slow = 1.5, skip = seen, fx = item.fx, bag = rec })
							for j = 1, #(list or {}) do
								seen[list[j].u] = true
							end
						end
					end, function()
						for i = 1, 8 do
							S.fade(wave[i], 0.3)
						end
					end)
					-- la barchetta di carta
					local boat = S.part({ shape = "Wedge", size = Vector3.new(0.2, 0.8, 1.6), color = Color3.new(1, 1, 1), life = 2.4, cf = CFrame.new(P + UP * 0.5) })
					S.loop(function(dt, t)
						if not boat.Parent then
							return false
						end
						boat.CFrame = CFrame.new(P + Vector3.new(math.cos(t) * 1.5, 0.55 + math.sin(t * 4) * 0.1, math.sin(t) * 1.5)) * CFrame.Angles(0, -t, math.sin(t * 3) * 0.15)
						return t < 2.2
					end, 2.4)
					G.after(0.9, function()
						S.say(boat, "PLIC", FOAM, 0.8)
						S.fade(boat, 1.2)
						S.fade(pud, 1.4)
					end, "nubifragio")
				end },
				{ 3.4, function()
					for i = 1, #(st.puffs or {}) do
						S.fade(st.puffs[i], 0.6)
					end
				end },
			})
		end,
	}
end
