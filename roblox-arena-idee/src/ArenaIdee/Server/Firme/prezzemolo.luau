-- PREZZEMOLO (stella Q, move): come il prezzemolo spunti ovunque, e ti teletrasporti come sempre. In piu'
-- attorno al nemico spuntano tre ciuffetti di prezzemolo con gli occhietti, uno dopo l'altro: "CI SONO
-- ANCH'IO!", "ANCHE QUI!", "E QUI!". Tutti insieme gli saltano in testa come la guarnizione, "GUARNITO!"
-- (il cerchio e' l'avviso). Poi sotto i suoi piedi sale un PIATTO gigante, "SERVITO!", che fa una
-- capriola e lo lancia in aria come una frittata: "OPLA'!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(60, 160, 60)
	local DARK = Color3.fromRGB(30, 100, 40)
	local WHITE = Color3.fromRGB(250, 250, 245)
	local LINES = { "CI SONO ANCH'IO!", "ANCHE QUI!", "E QUI!" }

	return {
		route = "power",
		onUse = function(ps, item, w)
			local u = ps.unit
			if not (u and u.alive and u.root) then
				return
			end
			local bag = { item = item }
			local k = S.mul(item)
			local cG = item.colors[1] or GREEN
			local cD = item.colors[2] or DARK
			local c = G.fxColor(item.fx, cG)
			G.after(0.2, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 60)
				if not e then
					return
				end
				local P = S.ground(G.pos(e))
				local L = 3.1
				local sp = {}
				for i = 1, 3 do
					local a = i * 2 * math.pi / 3
					local s = { pos = S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * 4.5), y = -3, parts = {} }
					s.parts.stem = S.part({ shape = "Cylinder", size = Vector3.new(2, 0.3, 0.3), color = cD, life = L })
					s.parts.l1 = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.2, 1.4), color = cG, mat = "Grass", life = L })
					s.parts.l2 = S.part({ shape = "Ball", size = Vector3.new(1.1, 1, 1.1), color = cG, mat = "Grass", life = L })
					s.parts.eL = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = WHITE, life = L })
					s.parts.eR = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = WHITE, life = L })
					sp[i] = s
				end
				local plate = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 6, 6), color = WHITE, mat = "SmoothPlastic", life = L })
				local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 6.6, 6.6), color = Color3.fromRGB(120, 170, 230), life = L })
				local st = { py = -2, flip = 0 }
				S.loop(function(dt, t)
					if not plate.Parent then
						return false
					end
					for i = 1, 3 do
						local s = sp[i]
						local f = G.flatDir(s.pos, P)
						if f.Magnitude < 0.1 then
							f = Vector3.new(0, 0, -1)
						end
						local F = S.face(s.pos + UP * s.y, f) * CFrame.Angles(0, 0, math.sin(t * 7 + i) * 0.12)
						s.parts.stem.CFrame = F * CFrame.new(0, 1, 0) * CFrame.Angles(0, 0, math.pi / 2)
						s.parts.l1.CFrame = F * CFrame.new(0, 2.3, 0)
						s.parts.l2.CFrame = F * CFrame.new(0.5, 2.9, 0.2)
						s.parts.eL.CFrame = F * CFrame.new(-0.3, 2.4, -0.62)
						s.parts.eR.CFrame = F * CFrame.new(0.3, 2.4, -0.62)
					end
					local pc = CFrame.new(P + UP * st.py) * CFrame.Angles(st.flip, 0, 0) * CFrame.Angles(0, 0, math.pi / 2)
					plate.CFrame = pc
					rim.CFrame = pc * CFrame.new(-0.05, 0, 0)
					return u.alive
				end, L)
				for i = 1, 3 do
					G.after((i - 1) * 0.22, function()
						local s = sp[i]
						S.anim(0.2, function(a)
							s.y = -3 + 3 * S.ease.back(a)
						end)
						S.say(s.pos + UP * 4.5, LINES[i], cG, 0.6)
					end, "prezzemolo spunta")
				end
				S.warn(P, 3.5, 1.05, c)
				-- tutti in testa al nemico
				G.after(0.75, function()
					for i = 1, 3 do
						local s = sp[i]
						local from = s.pos
						local to = P + (from - P) * 0.15
						S.anim(0.3, function(a)
							s.pos = from:Lerp(to, a)
							s.y = 4 * math.sin(a * math.pi) + 2.2 * a
						end)
					end
				end, "prezzemolo salto")
				G.after(1.05, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 7, { tx = "GUARNITO!", c = cG, size = 1.1 })
					S.show("sparkle", P + UP * 4, { c = cG, n = 8 })
					S.hit(u, P, 3.5, 4 * k, { stun = 0.5, fx = item.fx, bag = bag })
					S.warn(P, 4, 0.75, c)
					S.say(P + UP * 9, "SERVITO!", cD, 0.6)
					S.anim(0.35, function(a)
						st.py = -2 + 2.25 * S.ease.out(a)
					end)
				end, "prezzemolo guarnito")
				G.after(1.8, function()
					if not u.alive then
						return
					end
					S.anim(0.45, function(a)
						st.flip = math.pi * 2 * a
						st.py = 0.25 + 3 * math.sin(a * math.pi)
					end)
					S.show("label", P + UP * 8, { tx = "OPLA'!", c = WHITE, size = 1.3 })
					S.hit(u, P, 4, 8 * k, { up = 26, knock = 8, fx = item.fx, bag = bag })
					for i = 1, 3 do
						local s = sp[i]
						local from = s.pos
						local to = from + (from - P) * 3
						S.anim(0.4, function(a)
							s.pos = from:Lerp(to, a)
							s.y = 2.2 + 3 * math.sin(a * math.pi)
						end)
					end
				end, "prezzemolo opla")
				G.after(2.5, function()
					for i = 1, 3 do
						for _, p in pairs(sp[i].parts) do
							S.fade(p, 0.3)
						end
					end
					S.fade(plate, 0.3)
					S.fade(rim, 0.3)
				end, "prezzemolo via")
			end, "prezzemolo")
		end,
	}
end
