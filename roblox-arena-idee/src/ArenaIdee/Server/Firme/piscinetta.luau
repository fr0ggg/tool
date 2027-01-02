-- PISCINA GONFIABILE (stella J, trap): la pozza che tiene dentro chi ci casca resta. In piu' attorno al
-- nemico si gonfia di colpo una piscinetta a salsicciotti colorati ("FFFSSS!", il cerchio e' l'avviso) e
-- sulle sue braccia spuntano due braccioli arancioni: "BRACCIOLI!", lui galleggia e non scappa. Poi il
-- bordo dalla tua parte si alza da solo, "OOOH... ISSA!", la piscina si svuota tutta in avanti e l'onda
-- lo porta via: "SPLAAASH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local ORANGE = Color3.fromRGB(255, 140, 40)
	local N = 12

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
			local cP = item.colors[1] or Color3.fromRGB(80, 170, 255)
			local c = G.fxColor(item.fx, Color3.fromRGB(90, 200, 255))
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local R = 4.5
				local st = { s = 0.2, tilt = 0, drain = 1 }
				local rim = {}
				for i = 1, N do
					rim[i] = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = (i % 2 == 0) and WHITE or cP, life = 3.4 })
				end
				local water = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 2 * R, 2 * R), color = c, transp = 0.35, life = 3.4 })
				local arms = {}
				S.warn(P, R, 1.1, c)
				S.say(P + UP * 4, "FFFSSS!", cP, 0.7)
				-- disegno: i salsicciotti si gonfiano, il bordo vicino a te si alza
				S.loop(function(dt, t)
					if not water.Parent then
						return false
					end
					for i = 1, N do
						local a = i * math.pi * 2 / N
						local off = Vector3.new(math.cos(a), 0, math.sin(a)) * R
						local lift = math.max(0, -off.Unit:Dot(d)) * st.tilt * 4
						rim[i].Size = Vector3.new(2.2, 2.2, 2.2) * st.s
						rim[i].CFrame = CFrame.new(P + off + UP * (1.1 * st.s + lift))
					end
					local wy = 0.6 * st.s * st.drain
					water.Size = Vector3.new(0.3, 2 * R * st.drain, 2 * R * st.drain)
					water.CFrame = CFrame.new(P + UP * wy + d * (1 - st.drain) * 4) * CFrame.Angles(0, 0, math.pi / 2)
					for j = 1, #arms do
						local v = arms[j].v
						if v.alive and arms[j].p.Parent then
							arms[j].p.CFrame = CFrame.new(G.pos(v) + arms[j].off + UP * math.sin(t * 6) * 0.3)
						end
					end
					return t < 3.3
				end, 3.4)
				S.anim(0.4, function(a)
					st.s = 0.2 + 0.8 * S.ease.back(a)
				end)
				-- i braccioli
				G.after(0.6, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local _, list = S.hit(u, P, R, 4 * k, { knock = 0, fx = item.fx, bag = rec })
					local v = list and list[1] and list[1].u
					if v then
						local sd = Vector3.new(-d.Z, 0, d.X)
						for s = -1, 1, 2 do
							arms[#arms + 1] = { v = v, off = sd * s * 1.5 + UP * 0.5, p = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = item.colors[2] or ORANGE, life = 2.4 }) }
						end
						S.status(v, "glue", 1.5, 1, u)
					end
					S.show("label", P + UP * 6, { tx = "BRACCIOLI!", c = ORANGE, size = 1 })
				end, "piscinetta braccioli")
				-- il bordo si alza: avviso dell'onda
				G.after(1.3, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.say(P - d * (R + 1) + UP * 4, "OOOH... ISSA!", cP, 0.8)
					S.part({ size = Vector3.new(6, 0.1, 14), cf = S.face(P + d * 5 + UP * 0.08, d), color = c, neon = true, transp = 0.55, life = 0.8 })
					S.anim(0.8, function(a)
						st.tilt = S.ease.inOut(a)
					end)
				end, "piscinetta issa")
				G.after(2.1, function()
					S.anim(0.4, function(a)
						st.drain = 1 - a
					end)
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + d * 4 + UP * 6, { tx = "SPLAAASH!", c = c, size = 1.3 })
					S.fx("blast", { c = c, pos = P + d * 4, r = 6 })
					S.show("props", P + d * 3 + UP, { c = c, n = 10, mode = "ball" })
					S.line(u, P - d * 2, P + d * 12, 3.5, 8 * k, { knock = 42, up = 8, fx = item.fx, bag = rec })
				end, "piscinetta onda")
				G.after(2.7, function()
					for i = 1, N do
						S.fade(rim[i], 0.5)
					end
					for j = 1, #arms do
						S.fade(arms[j].p, 0.3)
					end
				end, "piscinetta via")
			end, "piscinetta")
		end,
	}
end
