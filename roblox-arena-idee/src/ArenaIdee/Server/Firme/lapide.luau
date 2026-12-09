-- LAPIDE (stella H, strike): una lapide cade dal cielo dietro al nemico (cerchio d'avviso) e si pianta
-- a terra: "TUMP!". Sopra compare l'epitaffio buffo "QUI GIACE... LA TUA DIFESA" e spuntano tre
-- fiorellini. Poi la lapide scricchiola, ondeggia e crolla di piatto sul nemico come un domino
-- (striscia d'avviso): "TONF!". Ne esce un fantasmino che fa "BUU!" e se ne vola via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STONE = Color3.fromRGB(110, 110, 120)
	local MOSS = Color3.fromRGB(90, 122, 58)
	local FLOWERS = { Color3.fromRGB(255, 90, 120), Color3.fromRGB(255, 220, 70), Color3.fromRGB(150, 120, 255) }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local stone = item.colors[2] or STONE
			local moss = item.colors[3] or MOSS
			local c = G.fxColor(item.fx, moss)
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			local H, W = 5 * sz, 3.2 * sz
			local slab = S.part({ size = Vector3.new(W, H - W / 2, 0.8), color = stone, mat = "Slate", life = 4.2 })
			local cap = S.part({ shape = "Cylinder", size = Vector3.new(0.8, W, W), color = stone, mat = "Slate", life = 4.2 })
			local cross = S.part({ size = Vector3.new(0.3, 1.4, 0.2), color = moss, life = 4.2 })
			local bar = S.part({ size = Vector3.new(1, 0.3, 0.2), color = moss, life = 4.2 })
			local all = { slab, cap, cross, bar }
			local st = { L = S.ground(G.pos(u) + dir * 18), d = dir, y = 30, ang = 0 }
			local function put()
				local F = CFrame.lookAt(st.L, st.L - st.d) * CFrame.new(0, st.y, -0.4) * CFrame.Angles(-st.ang, 0, 0)
				local sh = H - W / 2
				slab.CFrame = F * CFrame.new(0, sh / 2, 0.4)
				cap.CFrame = F * CFrame.new(0, sh, 0.4) * CFrame.Angles(0, math.pi / 2, 0)
				cross.CFrame = F * CFrame.new(0, sh - 0.4, -0.05)
				bar.CFrame = F * CFrame.new(0, sh - 0.2, -0.1)
			end
			put()
			local E, P
			S.seq({
				-- cade dal cielo dietro al nemico
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					E = S.enemy(u, 55)
					P = S.ground(E and G.pos(E) or (G.pos(u) + dir * 16))
					local d = G.flatDir(G.pos(u), P)
					if d.Magnitude < 0.5 then
						d = dir
					end
					st.d = d
					st.L = S.ground(P + d * (H - 1))
					S.warn(st.L, 3, 0.7, c)
					S.anim(0.7, function(a)
						st.y = 30 * (1 - a * a)
						put()
					end, function()
						if not u.alive then
							return
						end
						S.fx("thud", { pos = st.L, r = 3 })
						S.show("label", st.L + UP * (H + 2), { tx = "TUMP!", c = stone, size = 0.9 })
						S.hit(u, st.L, 3, 4 * k, { knock = 15, fx = item.fx, bag = rec })
					end)
				end },
				-- epitaffio e fiorellini
				{ 1.0, function()
					if not (S.alive(rec) and slab.Parent) then
						return
					end
					S.say(slab, "QUI GIACE... LA TUA DIFESA", Color3.fromRGB(230, 230, 240), 1.3)
					for i = 1, 3 do
						local q = st.L - st.d * 1 + Vector3.new(-st.d.Z, 0, st.d.X) * (i - 2) * 1 + UP * 0.3
						local f = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = FLOWERS[i], cf = CFrame.new(q), neon = true, life = 3 })
						S.grow(f, 0.1, 1, 0.3)
						all[#all + 1] = f
					end
				end },
				-- scricchiola e ondeggia: striscia d'avviso
				{ 1.5, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.say(cap, "CRIIIC...", stone, 0.7)
					for i = 0, 2 do
						S.warn(st.L - st.d * (1.5 + i * (H - 1.5) / 2), 2.4, 0.85, c)
					end
					S.anim(0.8, function(a)
						st.ang = math.sin(a * math.pi * 4) * 0.08 * a
						put()
					end)
				end },
				{ 2.35, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.anim(0.3, function(a)
						st.ang = (math.pi / 2) * a * a
						put()
					end, function()
						if not u.alive then
							return
						end
						local tip = st.L - st.d * H
						S.fx("quake", { pos = (st.L + tip) / 2, r = 5 })
						S.shake(tip, 0.6)
						S.show("label", tip + UP * 5, { tx = "TONF!", c = stone, size = 1.3 })
						S.line(u, st.L - st.d * 0.5 + UP, tip + UP, 2.4, 9 * k, { knock = 12, stun = 0.8, fx = item.fx, bag = rec })
						-- il fantasmino
						local gh = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.8, 1.4), color = Color3.fromRGB(240, 245, 255), transp = 0.35, cf = CFrame.new(tip + UP), life = 1.6 })
						S.say(gh, "BUU!", Color3.fromRGB(200, 220, 255), 0.8)
						S.fly(gh, tip + UP, tip + UP * 9 + st.d * 2, 1.4, 1)
						S.fade(gh, 1.4)
					end)
				end },
				{ 3.5, function()
					for i = 1, #all do
						if all[i].Parent then
							S.fade(all[i], 0.6)
						end
					end
				end },
			})
		end,
	}
end
