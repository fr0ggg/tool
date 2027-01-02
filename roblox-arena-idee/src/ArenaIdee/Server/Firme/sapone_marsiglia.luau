-- SAPONE DI MARSIGLIA (stella N, throw): il panetto che ti sguscia di mano e rimbalza resta. In piu' sopra
-- il nemico galleggia un panetto gigante e un GUANTONE DI GOMMA giallo prova ad acchiapparlo: cerchio,
-- "PRESO!"... "SGUSCIA!": il sapone schizza via e gli rimbalza in testa. Due volte. Alla terza il guantone
-- si arrabbia, "ORA BASTA!", chiude il pugno... e acchiappa il nemico, lo strofina e lo lancia via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLOVE = Color3.fromRGB(255, 215, 40)
	local FOAM = Color3.fromRGB(245, 250, 255)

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
			local cS = item.colors[1] or Color3.fromRGB(240, 230, 190)
			local cS2 = item.colors[2] or Color3.fromRGB(170, 220, 140)
			local c = G.fxColor(item.fx, FOAM)
			local L = 3.6
			local soap = S.part({ size = Vector3.new(2, 1.3, 1.4), color = cS, life = L })
			local stamp = S.part({ size = Vector3.new(1.4, 0.1, 0.9), color = cS2, life = L })
			local palm = S.part({ size = Vector3.new(2.6, 0.9, 2.4), color = GLOVE, life = L })
			local cuff = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 2.4, 2.4), color = GLOVE, life = L })
			local fingers = {}
			for i = 1, 4 do
				fingers[i] = S.part({ size = Vector3.new(0.55, 0.55, 1.8), color = GLOVE, life = L })
			end
			local thumb = S.part({ size = Vector3.new(0.6, 0.6, 1.4), color = GLOVE, life = L })
			local e
			local st = { P = S.ground(G.pos(u) + dir * 14), h = 9, close = 0, soap = Vector3.new(), hold = false, d = dir }
			S.loop(function(dt, t)
				if not palm.Parent then
					return false
				end
				if e and e.alive then
					st.P = S.ground(G.pos(e))
				end
				local sp = st.P + UP * (5.5 + math.sin(t * 4) * 0.3) + st.soap
				if st.hold then
					sp = st.P + UP * 3
				end
				soap.CFrame = S.face(sp, st.d) * CFrame.Angles(0, t * 1.5, math.sin(t * 3) * 0.2)
				stamp.CFrame = soap.CFrame * CFrame.new(0, 0.66, 0)
				local g = S.face(st.P + UP * st.h, st.d)
				palm.CFrame = g
				cuff.CFrame = g * CFrame.new(0, 0, 2) * CFrame.Angles(0, math.pi / 2, 0)
				for i = 1, 4 do
					fingers[i].CFrame = g * CFrame.new(-1.0 + (i - 1) * 0.66, 0, -1.2) * CFrame.Angles(-1.4 * st.close, 0, 0) * CFrame.new(0, 0, -0.9)
				end
				thumb.CFrame = g * CFrame.new(1.4, 0, -0.2) * CFrame.Angles(0, -0.6 - 0.9 * st.close, 0) * CFrame.new(0, 0, -0.7)
				return S.alive(rec)
			end, L)
			G.after(0.15, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				e = S.enemy(u, 55)
				if e then
					st.P = S.ground(G.pos(e))
					local d = G.flatDir(G.pos(u), st.P)
					if d.Magnitude > 0.1 then
						st.d = d
					end
				end
				S.say(palm, "VIENI QUI, SAPONETTA!", GLOVE, 0.7)
			end, "sapone mira")
			-- una presa: cerchio, il guantone cala e chiude
			local function grab(t0, n)
				local T
				G.after(t0, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					T = st.P
					S.warn(T, 3, 0.6, (n == 3) and Color3.fromRGB(255, 80, 60) or GLOVE)
					if n == 3 then
						S.say(palm, "ORA BASTA!", Color3.fromRGB(255, 80, 60), 0.6)
					end
				end, "sapone avviso")
				G.after(t0 + 0.45, function()
					if not (S.alive(rec) and u.alive and T) then
						return
					end
					local h0 = st.h
					S.anim(0.15, function(a)
						st.h = h0 + (((n == 3) and 3.5 or 5.5) - h0) * a
						st.close = a
					end, function()
						if n < 3 then
							S.show("label", T + UP * 8, { tx = "PRESO!", c = GLOVE, size = 0.8 })
							-- il sapone sguscia, schizza in alto e ricade in testa al nemico
							local s = (n == 1) and 1 or -1
							local side = Vector3.new(-st.d.Z, 0, st.d.X) * s
							S.anim(0.35, function(a)
								st.soap = side * (3 * math.sin(a * math.pi)) + UP * (4 * math.sin(a * math.pi)) - UP * (3 * a * a)
							end, function()
								st.soap = Vector3.new()
								S.show("label", T + UP * 5, { tx = "SGUSCIA!", c = cS2, size = 1 })
								S.show("props", T + UP * 3, { mode = "ball", c = FOAM, c2 = cS, n = 6, size = 0.35 })
								S.hit(u, T, 3, 4 * k, { knock = 10, fx = item.fx, bag = rec })
							end)
							S.anim(0.3, function(a)
								st.h = 5.5 + 3.5 * a
								st.close = 1 - a
							end)
						else
							st.hold = true
							S.show("label", T + UP * 7, { tx = "SCRUB SCRUB!", c = c, size = 1.2 })
							S.show("props", T + UP * 3, { mode = "ball", c = FOAM, c2 = cS2, n = 10, size = 0.45 })
							S.hit(u, T, 3, 8 * k, { knock = 30, up = 30, stun = 0.6, fx = item.fx, bag = rec })
							S.anim(0.4, function(a)
								st.h = 3.5 + 6 * a
							end, function()
								S.say(palm, "PULITO!", GLOVE, 0.5)
								for _, p in ipairs({ soap, stamp, palm, cuff, thumb, fingers[1], fingers[2], fingers[3], fingers[4] }) do
									S.fade(p, 0.4)
								end
							end)
						end
					end)
				end, "sapone presa")
			end
			grab(0.35, 1)
			grab(1.2, 2)
			grab(2.05, 3)
		end,
	}
end
