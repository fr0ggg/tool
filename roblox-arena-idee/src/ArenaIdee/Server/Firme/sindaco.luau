-- SINDACO (stella K, buff): fascia e discorso rendono piu' forti tutti i cittadini vicini, come sempre. In
-- piu' davanti a te sale il leggio ("CARI CITTADINI...") e si inaugura un'opera pubblica proprio sotto il
-- nemico: "POSA DELLA PRIMA PIETRA!". Per terra si stende un cerchio di malta fresca (l'avviso), dall'alto
-- cala piano piano sulle funi un grosso blocco di marmo con la targa dorata... le funi si sciolgono:
-- "TONF!", e chi c'e' sotto resta stordito. Applausi e coriandoli: "CLAP CLAP! OPERA AVVIATA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MARBLE = Color3.fromRGB(235, 232, 225)
	local MORTAR = Color3.fromRGB(150, 145, 140)
	local GOLD = Color3.fromRGB(230, 185, 60)
	local WOOD = Color3.fromRGB(110, 70, 40)

	local function stone(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cA = item.colors[1] or Color3.fromRGB(30, 50, 120)
		local cB = item.colors[2] or Color3.fromRGB(40, 150, 70)
		local c = G.fxColor(item.fx, GOLD)
		local A = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local L = 3.4
		local lect = S.part({ size = Vector3.new(1.6, 2.6, 1), color = WOOD, mat = "Wood", life = L })
		local band = S.part({ size = Vector3.new(1.65, 0.4, 1.05), color = cB, life = L })
		local mortar = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 1, 1), color = MORTAR, mat = "Sand", life = L, cf = CFrame.new(P + UP * 0.06) * CFrame.Angles(0, 0, math.pi / 2) })
		local block = S.part({ size = Vector3.new(3.6, 2.6, 3.6), color = MARBLE, mat = "Marble", life = L })
		local plaque = S.part({ size = Vector3.new(1.8, 0.9, 0.1), color = GOLD, mat = "Metal", life = L })
		local ropeL = S.part({ size = Vector3.new(0.15, 14, 0.15), color = WOOD, life = L })
		local ropeR = S.part({ size = Vector3.new(0.15, 14, 0.15), color = WOOD, life = L })
		local st = { y = 18, ly = -3, swing = 0, sink = 0 }
		local spot = A + d * 3
		S.loop(function(dt, t)
			if not block.Parent then
				return false
			end
			local lc = S.face(spot + UP * st.ly, d)
			lect.CFrame = lc * CFrame.new(0, 1.3, 0)
			band.CFrame = lc * CFrame.new(0, 2.1, 0)
			local bc = S.face(P + UP * (st.y + 1.3 - st.sink), -d) * CFrame.Angles(0, 0, math.sin(t * 3) * st.swing)
			block.CFrame = bc
			plaque.CFrame = bc * CFrame.new(0, 0.2, -1.85)
			ropeL.CFrame = bc * CFrame.new(-1.2, 8.3, 0)
			ropeR.CFrame = bc * CFrame.new(1.2, 8.3, 0)
			return true
		end, L)
		S.anim(0.3, function(a)
			st.ly = -3 + 3 * S.ease.out(a)
			local r = 1 + 7 * a
			if mortar.Parent then
				mortar.Size = Vector3.new(0.12, r, r)
			end
		end)
		S.say(lect, "CARI CITTADINI...", cA, 0.9)
		S.show("label", P + UP * 9, { tx = "POSA DELLA PRIMA PIETRA!", c = GOLD, size = 0.9 })
		S.warn(P, 4, 1.5, c)
		st.swing = 0.06
		S.anim(1.15, function(a)
			st.y = 18 - 11 * S.ease.inOut(a)
		end)
		S.say(plaque, "1a PIETRA", GOLD, 1.3)
		S.seq({
			{ 0.7, function()
				S.say(block, "CALA... CALA...", cA, 0.5)
			end },
			{ 1.25, function()
				st.swing = 0
				S.fade(ropeL, 0.15)
				S.fade(ropeR, 0.15)
				S.anim(0.25, function(a)
					st.y = 7 * (1 - a * a)
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "TONF!", c = MARBLE, size = 1.5 })
					S.fx("thud", { pos = P, r = 4 })
					S.shake(P, 1)
					S.hit(u, P, 4, 10 * k, { knock = 14, stun = 1, fx = item.fx, bag = bag })
				end)
			end },
			{ 1.8, function()
				S.show("confetti", P + UP * 5, { c = cA, c2 = cB, n = 16 })
				S.show("glyphs", lect, { tx = "CLAP", c = GOLD, n = 5 })
				S.say(u.model, "CLAP CLAP! OPERA AVVIATA!", cA, 0.9)
			end },
			{ 2.7, function()
				S.anim(0.5, function(a)
					st.sink = 2.8 * a
					st.ly = -3 * a
				end)
				S.fade(mortar, 0.5)
				S.fade(plaque, 0.4)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				stone(ps, item)
			end, "sindaco")
		end,
	}
end
