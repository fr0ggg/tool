-- BIOTRITURATORE (stella N, build): la macchina che sputa schegge di legno resta. In piu' accanto a te ne
-- arriva una gemella affamata e ci si infila dentro un ALBERELLO INTERO, chioma in giu': "GNAM GNAM GNAM!",
-- la macchina trema tutta. Poi il becco si gira verso il nemico e sputa una fontana di trucioli e coriandoli
-- di legno lungo la corsia accesa, e infine gli rovescia addosso un mucchio di pacciame: "CONCIMATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TRUNK = Color3.fromRGB(120, 85, 50)
	local CROWN = Color3.fromRGB(70, 160, 60)
	local CHIPS = Color3.fromRGB(205, 160, 100)
	local MULCH = Color3.fromRGB(110, 75, 45)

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
			local cM = item.colors[1] or Color3.fromRGB(255, 130, 30)
			local c = G.fxColor(item.fx, CHIPS)
			local side = Vector3.new(-dir.Z, 0, dir.X)
			local M = S.ground(G.pos(u) - side * 4.5 + dir * 1.5)
			local st = { shake = 0, yaw = dir, tree = 1 }
			local body = S.part({ size = Vector3.new(3, 2.4, 3.4), color = cM, life = 3.6 })
			local hopper = S.part({ size = Vector3.new(2.6, 2.2, 0.4), color = Color3.fromRGB(60, 60, 65), mat = "Metal", life = 3.6 })
			local chute = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 0.9, 0.9), color = Color3.fromRGB(60, 60, 65), mat = "Metal", life = 3.6 })
			local trunk = S.part({ shape = "Cylinder", size = Vector3.new(4, 0.7, 0.7), color = TRUNK, mat = "Wood", life = 3.6 })
			local crown = S.part({ shape = "Ball", size = Vector3.new(3, 3, 3), color = CROWN, mat = "Grass", life = 3.6 })
			S.loop(function(dt, t)
				if not body.Parent then
					return false
				end
				local j = Vector3.new(math.sin(t * 50), math.abs(math.sin(t * 37)), math.cos(t * 43)) * st.shake
				local base = CFrame.lookAt(M + UP * 1.2 + j, M + UP * 1.2 + j + st.yaw)
				body.CFrame = base
				hopper.CFrame = base * CFrame.new(0, 1.6, 1.4) * CFrame.Angles(-0.5, 0, 0)
				chute.CFrame = base * CFrame.new(0, 1.4, -1.8) * CFrame.Angles(0.6, math.pi / 2, 0)
				-- l'alberello scende nella tramoggia a testa in giu'
				local f = st.tree
				local top = base * CFrame.new(0, 1.8 + 4 * f, 1.6)
				crown.Size = Vector3.new(3, 3, 3) * math.max(0.05, f)
				crown.CFrame = top * CFrame.new(0, -0.5, 0)
				trunk.Size = Vector3.new(4 * math.max(0.05, f), 0.7, 0.7)
				trunk.CFrame = top * CFrame.new(0, 2 * f + 0.5, 0) * CFrame.Angles(0, 0, math.pi / 2)
				return S.alive(rec)
			end, 3.6)
			S.say(M + UP * 6, "UN ALBERO INTERO?!", CROWN, 0.7)
			S.anim(0.9, function(a)
				st.tree = 1 - a
				st.shake = 0.25 * math.min(1, a * 3)
			end, function()
				S.remove(trunk)
				S.remove(crown)
			end)
			S.show("glyphs", M + UP * 4, { tx = "GNAM", c = cM, mode = "rise", n = 3 })
			G.after(0.3, function()
				S.say(body, "GNAM GNAM GNAM!", cM, 0.7)
			end, "trituratore gnam")
			local A, P
			-- il becco si gira verso il nemico (corsia d'avviso)
			G.after(0.9, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				A = M
				local d = G.flatDir(A, P)
				if d.Magnitude > 0.1 then
					st.yaw = d
				end
				for i = 1, 3 do
					S.warn(A:Lerp(P, i / 3), 1.8 + i * 0.3, 0.6, c)
				end
			end, "trituratore mira")
			G.after(1.5, function()
				st.shake = 0.1
				if not (S.alive(rec) and u.alive and P) then
					return
				end
				S.show("label", A + UP * 5, { tx = "PRRRRT!", c = CHIPS, size = 1.1 })
				for i = 1, 3 do
					S.show("props", A:Lerp(P, i / 3) + UP * 2, { mode = "cube", c = CHIPS, c2 = cM, n = 6, size = 0.35 })
				end
				S.show("confetti", P + UP * 3, { c = CHIPS, c2 = CROWN, n = 14 })
				S.line(u, A + UP, P + UP, 2.6, 4 * k, { knock = 18, fx = item.fx, bag = rec })
				-- il mucchio di pacciame: avviso e poi giu'
				S.warn(P, 3.6, 0.6, MULCH)
			end, "trituratore trucioli")
			G.after(2.1, function()
				st.shake = 0
				if not (S.alive(rec) and u.alive and P) then
					return
				end
				local mound = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = MULCH, mat = "Ground", life = 1.5, cf = CFrame.new(P + UP * 6) })
				S.anim(0.3, function(a)
					if mound.Parent then
						local s = 1 + 6 * a
						mound.Size = Vector3.new(s * 1.1, s * 0.6, s * 1.1)
						mound.CFrame = CFrame.new(P + UP * (6 * (1 - a) + s * 0.15))
					end
				end, function()
					S.show("label", P + UP * 6, { tx = "CONCIMATO!", c = CROWN, size = 1.3 })
					S.fx("thud", { pos = P, r = 3.6 })
					S.hit(u, P, 3.6, 7 * k, { knock = 8, up = 10, slow = 1.5, fx = item.fx, bag = rec })
					S.show("sparkle", P + UP * 2, { c = CROWN, n = 6 })
					S.fade(mound, 1.1)
				end)
			end, "trituratore pacciame")
			G.after(3.1, function()
				S.fade(body, 0.4)
				S.fade(hopper, 0.4)
				S.fade(chute, 0.4)
			end, "trituratore via")
		end,
	}
end
