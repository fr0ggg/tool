-- PROVETTA (stella I, bomb): la provetta atterra davanti a te e trema ("ESPERIMENTO N.3"). Sputa tre gocce
-- di tre colori diversi che cadono a triangolo attorno al nemico (ognuna col suo cerchietto) e fanno tre
-- pozzette. Le pozzette scorrono l'una verso l'altra fino ai suoi piedi, sale la barra "REAZIONE" e al
-- centro esplode un FUNGO colorato e frizzante: "REAZIONE!", chi c'e' dentro gira la testa e si intossica.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			local cols = {
				item.colors[1] or Color3.fromRGB(150, 255, 120),
				item.colors[2] or Color3.fromRGB(170, 80, 230),
				item.colors[3] or Color3.fromRGB(255, 150, 40),
			}
			local c = G.fxColor(item.fx, cols[1])
			local T0 = S.ground(typeof(spot) == "Vector3" and spot or S.front(u, 6))
			local tube = S.model(item, { height = 3 * sz })
			S.remove(tube, 3.6)
			local st = { shake = 0.3 }
			S.loop(function(dt, t)
				if not (tube.Parent and S.alive(rec)) then
					return false
				end
				S.place(tube, CFrame.new(T0) * CFrame.Angles(math.sin(t * 40) * 0.1 * st.shake, 0, math.cos(t * 33) * 0.1 * st.shake))
				return true
			end, 3.6)
			S.say(tube, "ESPERIMENTO N.3", cols[2], 0.8)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = e and S.ground(G.pos(e)) or S.ground(T0 + S.dir(u, rec.ps.aim) * 14)
				local R = 3 * sz
				local pts = {}
				local pools = {}
				for i = 1, 3 do
					local a = i * math.pi * 2 / 3
					pts[i] = P + Vector3.new(math.cos(a), 0, math.sin(a)) * R
				end
				-- tre gocce, una per colore
				for i = 1, 3 do
					G.after((i - 1) * 0.3, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.shake = 1 + i * 0.5
						local Q = pts[i]
						S.warn(Q, 1.8, 0.6, cols[i])
						local drop = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1) * sz, color = cols[i], mat = "Glass", life = 1 })
						S.fly(drop, T0 + UP * 3 * sz, Q + UP * 0.4, 0.55, 6, function()
							S.remove(drop)
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", Q + UP * 4, { tx = "PLIC!", c = cols[i], size = 0.8 })
							pools[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 2.6, 2.6) * sz, cf = CFrame.new(Q + UP * 0.07) * CFrame.Angles(0, 0, math.pi / 2), color = cols[i], neon = true, transp = 0.3, life = 2.4 })
							S.hit(u, Q, 1.8, 2 * k, { knock = 0, fx = item.fx, bag = rec })
						end)
					end, "provetta goccia")
				end
				S.seq({
					-- le pozzette scorrono al centro
					{ 1.2, function()
						if not S.alive(rec) then
							return
						end
						S.warn(P, 5.5 * sz, 0.9, c)
						S.show("meter", P + UP * 5, { tx = "REAZIONE", c = c, dur = 0.8 })
						S.anim(0.8, function(a)
							for i = 1, 3 do
								local pl = pools[i]
								if pl and pl.Parent then
									pl.CFrame = CFrame.new(pts[i]:Lerp(P, S.ease.inOut(a)) + UP * 0.07) * CFrame.Angles(0, 0, math.pi / 2)
								end
							end
						end)
					end },
					-- il fungo colorato
					{ 2.1, function()
						st.shake = 0
						if not (S.alive(rec) and u.alive) then
							return
						end
						for i = 1, 3 do
							if pools[i] then
								S.remove(pools[i])
							end
						end
						local stem = S.part({ shape = "Cylinder", size = Vector3.new(1, 2, 2), color = cols[2], mat = "Glass", transp = 0.3, life = 1.4 })
						local cap = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = cols[3], mat = "Glass", transp = 0.25, life = 1.4 })
						S.anim(0.35, function(a)
							local h = 1 + 7 * S.ease.out(a) * sz
							if stem.Parent then
								stem.Size = Vector3.new(h, 2.2 * sz, 2.2 * sz)
								stem.CFrame = CFrame.new(P + UP * h / 2) * CFrame.Angles(0, 0, math.pi / 2)
							end
							if cap.Parent then
								local r = 1 + 7 * S.ease.back(a) * sz
								cap.Size = Vector3.new(r, r * 0.6, r)
								cap.CFrame = CFrame.new(P + UP * h)
							end
						end, function()
							S.fade(stem, 0.8)
							S.fade(cap, 0.8)
						end)
						S.show("label", P + UP * 10, { tx = "REAZIONE!", c = c, size = 1.4 })
						S.show("smoke", P + UP * 4, { c = cols[1], n = 6 })
						S.show("glyphs", P + UP * 5, { tx = "?!", c = cols[2], n = 6 })
						local n, list = S.boom(u, P, 5.5 * sz, 10 * k, { knock = 20, up = 10, fx = item.fx, bag = rec, c = c })
						for i = 1, #(list or {}) do
							S.status(list[i].u, "confuse", 1.5, 1, u)
						end
						S.remove(tube)
					end },
				})
			end, "provetta")
		end,
	}
end
