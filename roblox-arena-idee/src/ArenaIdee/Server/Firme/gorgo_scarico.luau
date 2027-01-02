-- GORGO DELLO SCARICO (stella N, strike): sotto il nemico si apre lo scarico della vasca, un disco azzurro
-- con la spirale di schiuma (il cerchio e' l'avviso), e l'acqua comincia a girare: "GIRA GIRA GIRA!", la
-- barra dei GIRI sale e il nemico va in tondo insieme alle bolle, tutto confuso. Dall'alto scende il tappo
-- con la catenella: "TAP!", lo scarico si chiude, il vortice si mette a girare al rovescio e "SGIRAAA!"
-- sputa tutti fuori con un'onda di schiuma.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FOAM = Color3.fromRGB(245, 250, 255)
	local PLUG = Color3.fromRGB(70, 70, 80)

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
			local k = S.mul(item)
			local cA = item.colors[1] or Color3.fromRGB(80, 160, 230)
			local cB = item.colors[2] or Color3.fromRGB(170, 220, 255)
			local c = G.fxColor(item.fx, cA)
			local R = 5 * math.clamp(item.size or 1, 0.8, 1.4)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or spot)
				local L = 3.4
				local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.2, R * 2, R * 2), color = cA, mat = "Glass", transp = 0.25, life = L, cf = CFrame.new(P + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2) })
				local hole = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 1.6, 1.6), color = Color3.fromRGB(30, 40, 60), life = L, cf = CFrame.new(P + UP * 0.15) * CFrame.Angles(0, 0, math.pi / 2) })
				local arms, bubbles = {}, {}
				for i = 1, 4 do
					arms[i] = S.part({ size = Vector3.new(0.5, 0.15, R * 0.9), color = FOAM, transp = 0.2, life = L })
				end
				for i = 1, 6 do
					local s = 0.6 + (i % 3) * 0.3
					bubbles[i] = S.part({ shape = "Ball", size = Vector3.new(s, s, s), color = (i % 2 == 0) and cB or FOAM, mat = "Glass", transp = 0.4, life = L })
				end
				local plug = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 1.9, 1.9), color = PLUG, life = L })
				local chain = S.part({ size = Vector3.new(0.2, 14, 0.2), color = Color3.fromRGB(200, 205, 215), mat = "Metal", life = L })
				local st = { ang = 0, spd = 2, plug = 16 }
				S.loop(function(dt, t)
					if not disc.Parent then
						return false
					end
					st.ang = st.ang + dt * st.spd
					for i = 1, 4 do
						arms[i].CFrame = CFrame.new(P + UP * 0.25) * CFrame.Angles(0, st.ang + i * math.pi / 2, 0) * CFrame.new(0, 0, R * 0.45) * CFrame.Angles(0, 0.7, 0)
					end
					for i = 1, (st.free and 0 or 6) do
						local a = st.ang * 1.3 + i * 1.05
						local r = R * (0.35 + (i % 3) * 0.2)
						bubbles[i].CFrame = CFrame.new(P + Vector3.new(math.cos(a) * r, 0.6 + math.sin(t * 5 + i) * 0.3, math.sin(a) * r))
					end
					local pc = P + UP * st.plug
					plug.CFrame = CFrame.new(pc) * CFrame.Angles(0, 0, math.pi / 2)
					chain.CFrame = CFrame.new(pc + UP * 7.3)
					return true
				end, L)
				-- lo scarico si apre: avviso, poi il mulinello trascina in tondo
				S.warn(P, R, 0.7, c)
				S.say(P + UP * 4, "GLU GLU...", cB, 0.6)
				S.anim(0.7, function(a)
					st.spd = 2 + a * 6
				end)
				S.show("meter", P + UP * 6, { tx = "GIRI", c = c, dur = 1.2 })
				for i = 1, 3 do
					G.after(0.7 + (i - 1) * 0.4, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						if i == 1 then
							S.show("label", P + UP * 5, { tx = "GIRA GIRA GIRA!", c = cB, size = 1 })
						end
						local _, list = S.hit(u, P, R, 3 * k, { knock = 0, fx = item.fx, bag = rec })
						for j = 1, #(list or {}) do
							local t = list[j].u
							local off = G.pos(t) - P
							local fl = Vector3.new(off.X, 0, off.Z)
							if fl.Magnitude > 0.2 then
								local tan = Vector3.new(-fl.Z, 0, fl.X).Unit
								G.knock(t, tan * 16 - fl.Unit * 6)
							end
							S.status(t, "confuse", 0.7, 1, u)
							S.show("glyphs", t, { tx = "@", c = cB, n = 3, mode = "spin" })
						end
					end, "gorgo giro")
				end
				-- il tappo scende e chiude: il vortice gira al rovescio
				G.after(1.3, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.warn(P, R + 1.5, 0.9, c)
					S.anim(0.5, function(a)
						st.plug = 16 - 15.6 * a * a
					end, function()
						S.show("label", P + UP * 4, { tx = "TAP!", c = PLUG, size = 1 })
						S.fx("thud", { pos = P, r = 2 })
						S.anim(0.35, function(a)
							st.spd = 8 - a * 22
						end)
					end)
				end, "gorgo tappo")
				G.after(2.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 6, { tx = "SGIRAAA!", c = cA, size = 1.4 })
					S.fx("geyser", { c = c, pos = P, r = R })
					S.show("ring", P + UP, { c = FOAM, n = 3, r = R + 3 })
					S.show("props", P + UP * 2, { mode = "ball", c = FOAM, c2 = cB, n = 12, size = 0.5 })
					S.hit(u, P, R + 1.5, 8 * k, { knock = 40, up = 12, fx = item.fx, bag = rec })
					st.free = true
					for i = 1, 6 do
						local b = bubbles[i]
						S.fly(b, b.Position, b.Position + (b.Position - P) * 2 + UP * 4, 0.5, 3, function()
							S.fade(b, 0.2)
						end)
					end
					G.after(0.5, function()
						S.fade(disc, 0.5)
						S.fade(hole, 0.5)
						S.fade(plug, 0.5)
						S.fade(chain, 0.5)
						for i = 1, 4 do
							S.fade(arms[i], 0.5)
						end
					end, "gorgo fine")
				end, "gorgo sgira")
			end, "gorgo scarico")
		end,
	}
end
