-- ZAPPARE (stella N, strike): la zappata che fa saltare la terra resta. In piu' una zappa gigante avanza
-- da sola verso il nemico a colpi di "UNO!" e "DUE!" (ogni zappata col suo cerchio, zolle in aria). Al
-- "TRE!" pero' becca un sasso nascosto: "CLANG!", la zappa vibra tutta "DOIOIOING!", schizza in aria
-- facendo la ruota... e ricade di piatto proprio in testa al nemico (cerchio): "TONK!", stelline.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(150, 105, 60)
	local IRON = Color3.fromRGB(150, 155, 165)
	local DIRT = Color3.fromRGB(110, 75, 45)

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
			local sz = math.clamp(item.size or 1, 0.8, 1.3)
			local cW = item.colors[1] or WOOD
			local cI = item.colors[2] or IRON
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 170, 60))
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = Vector3.new(0, 0, -1)
				end
				local L = 3.9
				local handle = S.part({ shape = "Cylinder", size = Vector3.new(6.4, 0.5, 0.5), color = cW, mat = "Wood", life = L })
				local blade = S.part({ size = Vector3.new(2.6, 1.8, 0.3), color = cI, mat = "Metal", life = L })
				local collar = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 0.8, 0.8), color = cI, mat = "Metal", life = L })
				local stone = S.part({ shape = "Ball", size = Vector3.new(1.4, 1, 1.2), color = Color3.fromRGB(140, 140, 135), mat = "Slate", transp = 1, life = L })
				local spots = { P - d * 9, P - d * 5.5, P - d * 2 }
				local st = { at = spots[1], phi = -1.2, buzz = 0, fly = nil, spin = 0 }
				S.loop(function(dt, t)
					if not handle.Parent then
						return false
					end
					local H
					if st.fly then
						H = CFrame.lookAt(st.fly, st.fly + d) * CFrame.Angles(st.spin, 0, 0) * CFrame.new(0, 0, 3.2)
					else
						local pivot = st.at - d * 5 + UP * 4
						local phi = st.phi + math.sin(t * 60) * 0.12 * st.buzz
						H = CFrame.lookAt(pivot, pivot + d) * CFrame.Angles(-phi, 0, 0)
					end
					handle.CFrame = H * CFrame.new(0, 0, -3.2) * CFrame.Angles(0, math.pi / 2, 0)
					collar.CFrame = H * CFrame.new(0, 0, -6.2) * CFrame.Angles(0, math.pi / 2, 0)
					blade.CFrame = H * CFrame.new(0, -0.8, -6.4)
					return S.alive(rec)
				end, L)
				S.say(G.pos(u) + UP * 6, "SI ZAPPA!", cW, 0.6)
				local words = { "UNO!", "DUE!", "TRE!" }
				for i = 1, 3 do
					G.after((i - 1) * 0.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local from = st.at
						local p0 = st.phi
						S.warn(spots[i], 2.8, 0.55, c)
						S.anim(0.3, function(a)
							st.at = from:Lerp(spots[i], a)
							st.phi = p0 + (-1.23 - p0) * S.ease.out(a)
						end)
						G.after(0.45, function()
							S.anim(0.1, function(a)
								st.phi = -1.23 + 1.9 * a
							end)
						end, "zappare giu'")
						G.after(0.55, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", spots[i] + UP * 5, { tx = words[i], c = cW, size = 0.9 })
							S.hit(u, spots[i], 2.8, 4 * k, { knock = 6, up = 12, fx = item.fx, bag = rec })
							if i < 3 then
								S.show("props", spots[i], { c = DIRT, n = 5, mode = "cube" })
							else
								stone.Transparency = 0
								stone.CFrame = CFrame.new(spots[i] + UP * 0.3)
								S.show("label", spots[i] + UP * 7, { tx = "CLANG!", c = cI, size = 1.2 })
								S.show("sparkle", spots[i] + UP, { c = Color3.fromRGB(255, 230, 120), n = 10 })
								S.say(blade, "DOIOIOING!", cI, 0.6)
								st.buzz = 1
							end
						end, "zappare colpo")
					end, "zappare passo")
				end
				G.after(1.95, function()
					st.buzz = 0
					if not (S.alive(rec) and u.alive) then
						return
					end
					local T = S.ground(e and e.alive and G.pos(e) or P)
					st.T = T
					S.warn(T, 3.5 * sz, 0.85, c)
					local from = blade.Position
					st.fly = from
					S.anim(0.85, function(a)
						st.fly = from:Lerp(T + UP * 4, a) + UP * (12 * 4 * a * (1 - a))
						st.spin = a * math.pi * 5
					end)
					S.fade(stone, 0.5)
				end, "zappare volo")
				S.seq({
					{ 2.8, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local T = st.T or P
						S.show("label", T + UP * 7, { tx = "TONK!", c = c, size = 1.4 })
						S.show("glyphs", T + UP * 5, { tx = "*", c = Color3.fromRGB(255, 230, 80), mode = "spin", n = 6 })
						S.shake(T, 1)
						S.hit(u, T, 3.5 * sz, 9 * k, { knock = 4, stun = 1, fx = item.fx, bag = rec })
					end },
					{ 3.3, function()
						S.fade(handle, 0.4)
						S.fade(blade, 0.4)
						S.fade(collar, 0.4)
					end },
				})
			end, "zappare")
		end,
	}
end
