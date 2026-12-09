-- BARRIERA CORALLINA (stella P, strike): gli spuntoni di corallo che tagliano i piedi restano. In piu'
-- attorno al nemico cresce a scatti un CORALLO A CANNE D'ORGANO: quattro tubi colorati a semicerchio,
-- dal piu' basso al piu' alto. Ognuno suona la sua nota e gli soffia addosso una bolla, "TU! TU! TU!
-- TUU!" (il cerchio avvisa), poi la canna piu' grossa di tutte spunta proprio sotto i suoi piedi:
-- "TUUUUUM!" e lo spara in aria in una fontana di bollicine.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CORAL = Color3.fromRGB(255, 120, 100)
	local FUCHSIA = Color3.fromRGB(230, 70, 160)
	local YELLOW = Color3.fromRGB(255, 210, 70)
	local BUBBLE = Color3.fromRGB(190, 240, 255)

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
			local k = S.mul(item)
			local cols = { item.colors[1] or CORAL, item.colors[2] or FUCHSIA, item.colors[3] or YELLOW }
			local c = G.fxColor(item.fx, cols[1])
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local Q = P
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.4
				local pipes, rims, bubbles = {}, {}, {}
				local spots = {}
				for i = 1, 4 do
					local a = math.pi * (i - 1) / 3
					spots[i] = S.ground(P + side * math.cos(a) * 5 + d * math.sin(a) * 5)
					pipes[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 1.2, 1.2), color = cols[(i - 1) % 3 + 1], mat = "Slate", life = L })
					rims[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 1.6, 1.6), color = cols[i % 3 + 1], neon = true, life = L })
					bubbles[i] = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = BUBBLE, transp = 1, life = L })
				end
				local big = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 3, 3), color = cols[2], mat = "Slate", life = L })
				local bigRim = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 3.6, 3.6), color = cols[3], neon = true, transp = 1, life = L })
				local st = { h = { 0, 0, 0, 0 }, puff = { 0, 0, 0, 0 }, big = 0 }
				S.loop(function(dt, t)
					if not big.Parent then
						return false
					end
					for i = 1, 4 do
						local h = math.max(0.1, st.h[i])
						local w = 1.2 + st.puff[i] * 0.6
						pipes[i].Size = Vector3.new(h, w, w)
						pipes[i].CFrame = CFrame.new(spots[i] + UP * (h / 2)) * CFrame.Angles(0, 0, math.pi / 2)
						rims[i].CFrame = CFrame.new(spots[i] + UP * h) * CFrame.Angles(0, 0, math.pi / 2)
						rims[i].Transparency = (st.h[i] > 0.3) and 0 or 1
					end
					local bh = math.max(0.1, st.big)
					big.Size = Vector3.new(bh, 3, 3)
					big.CFrame = CFrame.new(Q + UP * (bh / 2 - 0.3)) * CFrame.Angles(0, 0, math.pi / 2)
					bigRim.CFrame = CFrame.new(Q + UP * (bh - 0.3)) * CFrame.Angles(0, 0, math.pi / 2)
					bigRim.Transparency = (st.big > 0.5) and 0 or 1
					return true
				end, L)
				for i = 1, 4 do
					G.after(0.08 * i, function()
						S.anim(0.25, function(a)
							st.h[i] = (2 + i * 1.2) * S.ease.back(a)
						end)
						S.fx("spikes", { c = cols[(i - 1) % 3 + 1], pos = spots[i], r = 1.5 })
					end, "barriera_corallina")
				end
				S.say(P + UP * 8, "CORALLO IN CONCERTO!", cols[1], 0.8)
				S.warn(P, 3, 1.4, c)
				local texts = { "TU!", "TU!", "TU!", "TUU!" }
				for i = 1, 4 do
					G.after(0.55 + (i - 1) * 0.25, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local b = bubbles[i]
						local from = spots[i] + UP * st.h[i]
						b.Transparency = 0.35
						S.anim(0.15, function(a)
							st.puff[i] = math.sin(a * math.pi)
						end)
						S.show("label", from + UP * 1.5, { tx = texts[i], c = cols[(i - 1) % 3 + 1], size = 0.7 + i * 0.1 })
						S.fly(b, from, P + UP * 2, 0.22, 1.5, function()
							S.fx("pop", { c = BUBBLE, pos = P + UP * 2, r = 1.5 })
							S.remove(b)
							if S.alive(rec) and u.alive then
								print("BCbub", S.hit(u, P, 3, 2 * k, { knock = 3, fx = item.fx, bag = rec }), G.now())
							end
						end)
					end, "barriera_corallina")
				end
				S.seq({
					-- la canna grossa mira dove si trova adesso il nemico (fermo da qui in poi)
					{ 1.35, function()
						local e2 = S.enemy(u, 50) print("BCe2", e2 and (G.pos(e2)-P).Magnitude, G.now())
						if e2 then
							Q = S.ground(G.pos(e2))
						end
						S.warn(Q, 4, 0.7, c)
						S.show("props", Q, { mode = "ball", c = BUBBLE, n = 4, size = 0.3 })
					end },
					{ 2.05, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.2, function(a)
							st.big = 8 * S.ease.back(a)
						end)
						S.fx("geyser", { c = BUBBLE, pos = Q, r = 3 })
						S.show("label", Q + UP * 11, { tx = "TUUUUUM!", c = cols[2], size = 1.4 })
						S.show("props", Q + UP * 8, { mode = "ball", c = BUBBLE, n = 10, size = 0.4 })
						print("BCbig", S.hit(u, Q, 4, 8 * k, { knock = 6, up = 50, fx = item.fx, bag = rec }), (Q-P).Magnitude, G.now())
					end },
					{ 2.8, function()
						S.anim(0.5, function(a)
							for i = 1, 4 do
								st.h[i] = st.h[i] * (1 - a)
							end
							st.big = st.big * (1 - a)
						end)
					end },
				})
			end, "barriera_corallina")
		end,
	}
end
