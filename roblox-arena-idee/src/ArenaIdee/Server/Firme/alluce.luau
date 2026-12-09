-- ALLUCE (stella K, strike): l'alluce gigante che cade dal cielo resta. In piu' accanto al nemico un altro
-- ALLUCIONE spunta dal terreno come un periscopio, si dondola e saluta: "CUCU'!" (il cerchio e' l'avviso).
-- Poi gli fa lo SGAMBETTO di lato e lo fa inciampare. Si rintana sottoterra, la terra si gonfia sotto i
-- piedi del nemico (nuovo cerchio) e "TOC!": l'alluce sbuca di colpo e lo spara in aria come un tappo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SKIN = Color3.fromRGB(240, 190, 160)
	local NAIL = Color3.fromRGB(255, 160, 180)
	local DIRT = Color3.fromRGB(120, 85, 55)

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
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cS = item.colors[1] or SKIN
			local cN = item.colors[2] or NAIL
			local c = G.fxColor(item.fx, Color3.fromRGB(230, 150, 90))
			local sz = math.clamp(item.size or 1, 0.8, 1.3)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 16))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local st = { pos = P + side * 3.5, h = -4, roll = 0, mound = 0 }
				local W, H = 3.2 * sz, 4.4 * sz
				local toe = S.part({ shape = "Ball", size = Vector3.new(W, H, W * 0.9), color = cS, life = 3.8 })
				local nail = S.part({ shape = "Ball", size = Vector3.new(W * 0.7, H * 0.35, 0.6), color = cN, life = 3.8 })
				local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.6, W * 1.6, W * 1.6), color = DIRT, mat = "Ground", life = 3.8 })
				local mound = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = DIRT, mat = "Ground", transp = 1, life = 3.8 })
				S.loop(function(dt, t)
					if not toe.Parent then
						return false
					end
					local base = CFrame.lookAt(st.pos, st.pos - d) * CFrame.Angles(0, 0, st.roll)
					local cT = base * CFrame.new(0, st.h, 0)
					toe.CFrame = cT
					nail.CFrame = cT * CFrame.new(0, H * 0.28, -W * 0.38) * CFrame.Angles(-0.35, 0, 0)
					ring.CFrame = CFrame.new(S.ground(st.pos) + UP * 0.2) * CFrame.Angles(0, 0, math.pi / 2)
					if st.mound > 0 then
						mound.Transparency = 0
						mound.Size = Vector3.new(4, 1.6, 4) * st.mound
						mound.CFrame = CFrame.new(st.pos)
					else
						mound.Transparency = 1
					end
					return S.alive(rec)
				end, 3.8)
				-- spunta e saluta
				S.warn(P, 4, 1, c)
				S.anim(0.35, function(a)
					st.h = -4 + (4 + H * 0.4) * S.ease.back(a)
				end)
				S.anim(0.6, function(a)
					st.roll = math.sin(a * math.pi * 4) * 0.35
				end)
				S.say(toe, "CUCU'!", cN, 0.7)
				S.seq({
					{ 0.75, function()
						if not S.alive(rec) then
							return
						end
						-- carica di lato e sgambetto
						S.anim(0.2, function(a)
							st.roll = -0.5 * a
						end)
					end },
					{ 1.0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.15, function(a)
							st.roll = -0.5 + 1.5 * a
						end)
						S.show("label", P + UP * 6, { tx = "SGAMBETTO!", c = cN, size = 1 })
						S.fx("swing", { arc = 120, c = cS, model = nil, n = 1, reach = 4 })
						S.hit(u, P, 4, 6 * k, { knock = 10, up = 16, stun = 0.4, fx = item.fx, bag = rec })
					end },
					{ 1.3, function()
						if not S.alive(rec) then
							return
						end
						S.anim(0.3, function(a)
							st.h = H * 0.4 - (H * 0.4 + 4.5) * a
							st.roll = 1 - a
						end)
					end },
					-- la terra si gonfia sotto il nemico
					{ 1.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local e2 = S.enemy(u, 60)
						local Q = S.ground(e2 and G.pos(e2) or P)
						st.pos = Q
						S.warn(Q, 3.6, 0.7, c)
						S.say(Q + UP * 3, "BRRR...", DIRT, 0.6)
						S.anim(0.6, function(a)
							st.mound = 0.3 + 0.7 * a + math.sin(a * 30) * 0.05
						end)
					end },
					{ 2.3, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.mound = 0
						local Q = st.pos
						S.anim(0.18, function(a)
							st.h = -4.5 + (4.5 + H * 0.7) * S.ease.out(a)
						end)
						S.show("label", Q + UP * 8, { tx = "TOC!", c = cS, size = 1.4 })
						S.show("props", Q + UP, { c = DIRT, n = 8, mode = "cube", dur = 0.7 })
						S.fx("uproot", { pos = Q, r = 3.5 })
						S.hit(u, Q, 3.6, 8 * k, { knock = 6, up = 32, fx = item.fx, bag = rec })
					end },
					{ 2.6, function()
						S.anim(0.5, function(a)
							st.roll = math.sin(a * math.pi * 3) * 0.3
						end)
						S.say(toe, "ALLUCIONE!", cN, 0.6)
					end },
					{ 3.2, function()
						S.anim(0.35, function(a)
							st.h = H * 0.7 - (H * 0.7 + 5) * a
						end, function()
							S.fade(toe, 0.1)
							S.fade(nail, 0.1)
						end)
						S.fade(ring, 0.5)
						S.fade(mound, 0.3)
					end },
				})
			end, "alluce")
		end,
	}
end
