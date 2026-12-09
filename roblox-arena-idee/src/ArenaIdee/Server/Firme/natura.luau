-- NATURA (stella T, strike): radici e liane spuntano e bloccano i nemici, come sempre. In piu' la natura
-- scambia il nemico per una piantina da curare! Sopra di lui arriva una nuvoletta che lo innaffia, "PIC PIC
-- PIC" (il cerchio e' l'avviso), poi spunta un sole sorridente: "CRESCI!". Attorno alle gambe gli sale
-- un'edera a spirale, sempre piu' su... e in cima sboccia tutta insieme in una corona di fiori: "FIORITO!",
-- il nemico schizza in alto tra i petali e resta lento.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LEAF = Color3.fromRGB(70, 160, 60)
	local CLOUD = Color3.fromRGB(235, 240, 250)
	local SUN = Color3.fromRGB(255, 215, 70)
	local FLOWERS = { Color3.fromRGB(250, 120, 170), Color3.fromRGB(255, 240, 120), Color3.fromRGB(190, 130, 240) }
	local NL, NF = 12, 6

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
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cL = item.colors[1] or LEAF
				local c = G.fxColor(item.fx, cL)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local L = 3.4
				local cloud, leaves, flowers, drops = {}, {}, {}, {}
				for i = 1, 3 do
					cloud[i] = S.part({ shape = "Ball", size = Vector3.new(3, 2.4, 2.4), color = CLOUD, life = L })
				end
				local sun = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.6, 2.6), color = SUN, neon = true, life = L })
				for i = 1, 4 do
					drops[i] = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.7, 0.4), color = Color3.fromRGB(110, 180, 255), life = L })
				end
				for i = 1, NL do
					leaves[i] = S.part({ shape = "Ball", size = Vector3.new(1.2, 0.3, 0.8), color = (i % 2 == 0) and cL or LEAF, life = L })
				end
				for i = 1, NF do
					flowers[i] = S.part({ shape = "Ball", size = Vector3.new(0.1, 0.1, 0.1), color = FLOWERS[(i % 3) + 1], life = L })
				end
				-- cy: quota della nuvola; rain: pioggia accesa; grow: edera (0..1); bloom: fiori (0..1); sun: comparsa del sole
				local st = { cy = 20, rain = false, grow = 0, bloom = 0, sun = 0 }
				S.loop(function(dt, t)
					if not sun.Parent then
						return false
					end
					for i = 1, 3 do
						cloud[i].CFrame = CFrame.new(P + UP * st.cy + Vector3.new((i - 2) * 1.9, (i == 2) and 0.6 or 0, 0))
					end
					for i = 1, 4 do
						local f = ((t * 1.8) + i / 4) % 1
						drops[i].CFrame = CFrame.new(P + UP * (st.cy - 1 - f * 8) + Vector3.new((i - 2.5) * 1.1, 0, 0))
						drops[i].Transparency = st.rain and 0 or 1
					end
					sun.CFrame = CFrame.new(P + Vector3.new(5, 9 + math.sin(t * 3) * 0.3, 2) * st.sun)
					sun.Transparency = (st.sun > 0.05) and 0 or 1
					for i = 1, NL do
						local f = i / NL
						local a = f * math.pi * 4
						leaves[i].CFrame = CFrame.new(P + Vector3.new(math.cos(a), 0, math.sin(a)) * 2.3 + UP * (f * 6)) * CFrame.Angles(0, -a, 0.4)
						leaves[i].Transparency = (f <= st.grow) and 0 or 1
					end
					for i = 1, NF do
						local a = i / NF * math.pi * 2
						local s = 1.5 * st.bloom + 0.05
						flowers[i].Size = Vector3.new(s, s * 0.6, s)
						flowers[i].CFrame = CFrame.new(P + Vector3.new(math.cos(a), 0, math.sin(a)) * 2.5 + UP * 6.4)
					end
					return true
				end, L)
				S.anim(0.35, function(a)
					st.cy = 20 - 9 * S.ease.out(a)
				end)
				S.say(P + UP * 14, "UNA PIANTINA!", cL, 0.7)
				S.seq({
					{ 0.15, function()
						S.warn(P, 4, 0.7, c)
						st.rain = true
					end },
					{ 0.85, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 8, { tx = "PIC PIC PIC", c = Color3.fromRGB(110, 180, 255), size = 0.8 })
						S.hit(u, P, 4, 3 * k, { slow = 1, fx = item.fx, bag = rec })
					end },
					{ 1.0, function()
						st.rain = false
						S.anim(0.3, function(a)
							st.sun = S.ease.back(a)
						end)
						S.say(sun, "CRESCI!", SUN, 0.7)
						S.warn(P, 4.5, 1.1, c)
						S.anim(1.0, function(a)
							st.grow = a
						end)
					end },
					{ 2.1, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.2, function(a)
							st.bloom = S.ease.back(a)
						end)
						S.show("label", P + UP * 9, { tx = "FIORITO!", c = FLOWERS[1], size = 1.3 })
						S.show("confetti", P + UP * 6, { c = FLOWERS[1], c2 = FLOWERS[2], n = 16 })
						local n, list = S.hit(u, P, 4.5, 8 * k, { knock = 8, up = 18, stun = 0.4, fx = item.fx, bag = rec })
						for j = 1, #(list or {}) do
							S.status(list[j].u, "slow", 2)
						end
					end },
					{ 2.8, function()
						local all = { sun, cloud[1], cloud[2], cloud[3] }
						for i = 1, NL do
							all[#all + 1] = leaves[i]
						end
						for i = 1, NF do
							all[#all + 1] = flowers[i]
						end
						for i = 1, #all do
							S.fade(all[i], 0.4)
						end
					end },
				})
			end, "natura")
		end,
	}
end
