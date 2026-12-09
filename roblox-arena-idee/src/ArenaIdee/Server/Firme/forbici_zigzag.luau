-- FORBICI A ZIGZAG (stella Q, melee): i due tagli a zigzag larghissimi restano. Al primo colpo e poi ogni
-- quattro sotto il nemico si stende un grande CARTAMODELLO di carta velina con un cerchio tratteggiato
-- attorno a lui (e' l'avviso). Le forbici giganti ci corrono sopra ritagliandolo tutto intorno, "ZIG! ZAG!
-- ZIG! ZAG!", e il bordo seghettato si accende pezzo per pezzo. Chiuso il giro: "PIEGA, PIEGA...", il
-- dischetto ritagliato si piega da solo in un AEROPLANINO DI CARTA proprio sotto i suoi piedi e "DECOLLO!":
-- parte in salita e lo porta in aria con se'. Poi plana via da solo: "AEROPLANINO IN VOLO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(245, 230, 190)
	local GOLD = Color3.fromRGB(230, 185, 70)
	local BLACK = Color3.fromRGB(30, 30, 35)
	local N = 12
	local R = 4.5

	local function pattern(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.zigzagT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or GOLD
		local cH = item.colors[2] or BLACK
		local c = G.fxColor(item.fx, cB)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.2
		local sheet = S.part({ size = Vector3.new(0.1, 0.1, 13), color = PAPER, mat = "Fabric", life = L })
		local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.15, R * 2, R * 2), color = PAPER, mat = "Fabric", transp = 1, life = L })
		local marks = {}
		for i = 1, N do
			local th = (i - 0.5) / N * math.pi * 2
			local rr = (i % 2 == 0) and R - 0.3 or R + 0.3
			local p = P + (d * math.cos(th) + side * math.sin(th)) * rr + UP * 0.16
			local tang = -d * math.sin(th) + side * math.cos(th)
			marks[i] = S.part({ size = Vector3.new(0.3, 0.08, 1.3), color = c, transp = 0.75, life = L,
				cf = CFrame.lookAt(p, p + tang) * CFrame.Angles(0, (i % 2 == 0) and 0.6 or -0.6, 0) })
		end
		local b1 = S.part({ size = Vector3.new(0.3, 0.2, 3.2), color = cB, mat = "Metal", life = L })
		local b2 = S.part({ size = Vector3.new(0.3, 0.2, 3.2), color = cB, mat = "Metal", life = L })
		local r1 = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.2, 1.2), color = cH, life = L })
		local r2 = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.2, 1.2), color = cH, life = L })
		local w1 = S.part({ size = Vector3.new(2.4, 0.12, 6), color = PAPER, mat = "Fabric", transp = 1, life = L })
		local w2 = S.part({ size = Vector3.new(2.4, 0.12, 6), color = PAPER, mat = "Fabric", transp = 1, life = L })
		local keel = S.part({ size = Vector3.new(0.12, 0.9, 6), color = PAPER, mat = "Fabric", transp = 1, life = L })
		local st = { th = -0.6, open = 0.4, unroll = 0, fold = -1, pp = P + UP * 0.6, pitch = 0 }
		S.loop(function(dt, t)
			if not sheet.Parent then
				return false
			end
			sheet.Size = Vector3.new(13 * st.unroll + 0.1, 0.1, 13)
			sheet.CFrame = CFrame.lookAt(P + UP * 0.08, P + UP * 0.08 + d)
			local p = P + (d * math.cos(st.th) + side * math.sin(st.th)) * R + UP * 1
			local tang = -d * math.sin(st.th) + side * math.cos(st.th)
			local F = CFrame.lookAt(p, p + tang)
			local op = st.open * (0.5 + 0.5 * math.abs(math.sin(t * 18)))
			b1.CFrame = F * CFrame.Angles(0, op, 0) * CFrame.new(0, 0, -1.6)
			b2.CFrame = F * CFrame.Angles(0, -op, 0) * CFrame.new(0, 0.2, -1.6)
			r1.CFrame = F * CFrame.Angles(0, -op, 0) * CFrame.new(0, 0, 0.9) * CFrame.Angles(0, 0, math.pi / 2)
			r2.CFrame = F * CFrame.Angles(0, op, 0) * CFrame.new(0, 0.2, 0.9) * CFrame.Angles(0, 0, math.pi / 2)
			if st.fold >= 0 then
				-- il dischetto si rimpicciolisce mentre crescono ali e chiglia dell'aeroplanino
				local f = st.fold
				disc.Transparency = (f >= 1) and 1 or 0
				disc.Size = Vector3.new(0.15, R * 2 * (1 - f) + 0.1, R * 2 * (1 - f) + 0.1)
				disc.CFrame = CFrame.new(P + UP * 0.2) * CFrame.Angles(0, 0, math.pi / 2)
				local Fp = CFrame.lookAt(st.pp, st.pp + d) * CFrame.Angles(st.pitch, 0, 0)
				local ws = math.max(0.1, f)
				w1.Transparency = 1 - f
				w2.Transparency = 1 - f
				keel.Transparency = 1 - f
				w1.Size = Vector3.new(2.4 * ws, 0.12, 6 * ws)
				w2.Size = Vector3.new(2.4 * ws, 0.12, 6 * ws)
				keel.Size = Vector3.new(0.12, 0.9 * ws, 6 * ws)
				w1.CFrame = Fp * CFrame.new(1.1 * ws, 0, 0) * CFrame.Angles(0, -0.22, 0.15)
				w2.CFrame = Fp * CFrame.new(-1.1 * ws, 0, 0) * CFrame.Angles(0, 0.22, -0.15)
				keel.CFrame = Fp * CFrame.new(0, -0.4 * ws, 0)
			end
			return u.alive
		end, L)
		S.anim(0.25, function(a)
			st.unroll = S.ease.out(a)
		end)
		S.warn(P, R, 1.75, c)
		S.say(P + UP * 6, "CARTAMODELLO!", PAPER, 0.5)
		local lit = 0
		S.seq({
			{ 0.3, function()
				S.anim(1.05, function(a)
					st.th = -0.6 + a * math.pi * 2
					local want = math.floor(a * N + 0.001)
					while lit < want do
						lit = lit + 1
						marks[lit].Transparency = 0
						marks[lit].Material = Enum.Material.Neon
						if lit % 3 == 0 then
							local word = (lit % 6 == 0) and "ZAG!" or "ZIG!"
							S.show("label", marks[lit].Position + UP * 3, { tx = word, c = cB, size = 0.6 })
						end
					end
				end)
			end },
			{ 1.4, function()
				st.open = 0
				st.fold = 0
				for i = 1, N do
					S.fade(marks[i], 0.2)
				end
				S.say(P + UP * 7, "PIEGA, PIEGA...", cB, 0.5)
				S.anim(0.3, function(a)
					st.fold = a
				end)
			end },
			{ 1.75, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "DECOLLO!", c = cB, size = 1.2 })
				S.hit(u, P, R, 9 * k, { knock = 6, up = 22, fx = item.fx, bag = bag })
				local from = st.pp
				S.anim(0.9, function(a)
					st.pitch = 0.5 * (1 - a)
					st.pp = from + d * (14 * a) + UP * (8 * math.sin(a * math.pi * 0.6))
				end, function()
					S.say(st.pp + UP * 2, "AEROPLANINO IN VOLO!", PAPER, 0.5)
				end)
			end },
			{ 2.75, function()
				S.fade(sheet, 0.3)
				S.fade(disc, 0.3)
				S.fade(w1, 0.3)
				S.fade(w2, 0.3)
				S.fade(keel, 0.3)
				S.fade(b1, 0.3)
				S.fade(b2, 0.3)
				S.fade(r1, 0.3)
				S.fade(r2, 0.3)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.zigzagT or 0) then
				return
			end
			G.after(0.1, function()
				pattern(ps, item, w)
			end, "forbici_zigzag")
		end,
	}
end
