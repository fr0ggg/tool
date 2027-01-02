-- GARGARISMO (stella K, strike): i tre spruzzi normali saltano fuori come sempre. In piu' sopra il nemico
-- compare un BICCHIERONE di collutorio alla menta che si inclina e gli versa un fiume azzurro ai piedi: la
-- pozza (il cerchio e' l'avviso) comincia a fare i gargarismi da sola, "GLGLGLGL!", gira in tondo con le
-- bolle e lo fa girare la testa. Poi un ultimo "AAAAH... FRESCO!": la pozza sputa su una fontana di menta.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MINT = Color3.fromRGB(110, 220, 230)
	local GLASS = Color3.fromRGB(220, 240, 255)
	local FOAM = Color3.fromRGB(245, 255, 255)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4
			rec.expires = G.now() + 4
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cM = item.colors[1] or MINT
			local c = G.fxColor(item.fx, cM)
			local R = 4.5 * math.clamp(item.size or 1, 0.8, 1.3)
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
				local gp = P - d * 3 + UP * 11
				local cf0 = CFrame.lookAt(gp, gp + d)
				local st = { tilt = 0, pour = 0, pool = 0.1, spin = 0, jet = 0 }
				local glass = S.part({ shape = "Cylinder", size = Vector3.new(6, 4, 4), color = GLASS, mat = "Glass", transp = 0.55, life = 3.4 })
				local drink = S.part({ shape = "Cylinder", size = Vector3.new(4, 3.4, 3.4), color = cM, transp = 0.2, life = 3.4 })
				local stream = S.part({ size = Vector3.new(0.8, 0.8, 1), color = cM, neon = true, transp = 1, life = 3.4 })
				local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1, 1), color = cM, transp = 0.25, life = 3.4 })
				local jet = S.part({ shape = "Cylinder", size = Vector3.new(1, 1, 1), color = cM, neon = true, transp = 1, life = 3.4 })
				local bubbles = {}
				for i = 1, 4 do
					bubbles[i] = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = FOAM, transp = 0.3, life = 3.4 })
				end
				S.loop(function(dt, t)
					if not glass.Parent then
						return false
					end
					local cg = cf0 * CFrame.Angles(-st.tilt, 0, 0)
					glass.CFrame = cg * CFrame.Angles(0, 0, math.pi / 2)
					drink.CFrame = cg * CFrame.new(0, -0.8 + 0.6 * st.tilt, 0) * CFrame.Angles(0, 0, math.pi / 2)
					drink.Size = Vector3.new(4 * (1 - 0.6 * st.pour), 3.4, 3.4)
					local rim = (cg * CFrame.new(0, 3, 0)).Position
					if st.pour > 0 and st.pour < 1 then
						local len = (rim - P).Magnitude
						stream.Transparency = 0.15
						stream.Size = Vector3.new(0.8, 0.8, len)
						stream.CFrame = CFrame.lookAt((rim + P) / 2, P)
					else
						stream.Transparency = 1
					end
					local rr = R * st.pool
					pool.Size = Vector3.new(0.3, 2 * rr, 2 * rr)
					pool.CFrame = CFrame.new(P + UP * 0.15) * CFrame.Angles(0, st.spin, math.pi / 2)
					for i = 1, 4 do
						local a = st.spin * 2 + i * math.pi / 2
						local h = ((t * 2 + i * 0.25) % 1) * 3
						bubbles[i].CFrame = CFrame.new(P + Vector3.new(math.cos(a), 0, math.sin(a)) * rr * 0.6 + UP * (0.4 + h * st.pool))
					end
					if st.jet > 0 then
						local hj = 14 * st.jet
						jet.Transparency = 0.2
						jet.Size = Vector3.new(hj, 2.4, 2.4)
						jet.CFrame = CFrame.new(P + UP * (hj / 2)) * CFrame.Angles(0, 0, math.pi / 2)
					end
					return S.alive(rec)
				end, 3.4)
				S.warn(P, R, 1.1, c)
				S.say(gp + UP * 3, "GLU GLU?", cM, 0.8)
				S.anim(0.4, function(a)
					st.tilt = 1.9 * S.ease.out(a)
				end)
				S.seq({
					{ 0.35, function()
						S.anim(0.7, function(a)
							st.pour = math.max(0.01, a)
							st.pool = 0.1 + 0.9 * a
						end)
					end },
					{ 1.1, function()
						st.pour = 1
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "GLGLGLGL!", c = cM, size = 1.1 })
						S.anim(0.8, function(a)
							st.spin = a * 9
						end)
						local _, list = S.hit(u, P, R, 4 * k, { knock = 0, slow = 1.4, fx = item.fx, bag = rec })
						for i = 1, #(list or {}) do
							S.status(list[i].u, "confuse", 1.3, 1, u)
						end
						S.anim(0.3, function(a)
							st.tilt = 1.9 - 1.9 * a
						end)
					end },
					{ 1.45, function()
						if S.alive(rec) then
							S.warn(P, R * 0.8, 0.65, FOAM)
							S.say(P + UP * 4, "AAAAH...", FOAM, 0.6)
						end
					end },
					{ 2.1, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.25, function(a)
							st.jet = S.ease.out(a)
						end)
						S.show("label", P + UP * 9, { tx = "FRESCO!", c = FOAM, size = 1.3 })
						S.show("sparkle", P + UP * 5, { c = cM, n = 12 })
						S.fx("geyser", { c = cM, pos = P, r = R * 0.8 })
						S.hit(u, P, R * 0.8, 8 * k, { knock = 8, up = 30, fx = item.fx, bag = rec })
					end },
					{ 2.7, function()
						S.fade(glass, 0.4)
						S.fade(drink, 0.4)
						S.fade(pool, 0.6)
						S.fade(jet, 0.4)
						for i = 1, 4 do
							S.fade(bubbles[i], 0.3)
						end
					end },
				})
			end, "gargarismo")
		end,
	}
end
