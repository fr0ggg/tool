-- CABINA DELLE FOTO (stella M, aura): i quattro flash che accecano attorno a te restano. In piu' accanto
-- a te spunta una cabina delle foto con la tendina e l'insegna "FOTO": "FOTO RICORDO?". Fa un balzo e
-- atterra proprio sopra il nemico (il cerchio e' l'avviso), "TUNF!", e la tendina si chiude: lui resta
-- dentro. Dalle fessure escono quattro lampi, "CLIC! CLIC! CLIC! CLIC!", poi la cabina si alza, dalla
-- fessura spunta la striscia con le quattro foto e il nemico esce barcollando: "CHE RICORDO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CLOTH = Color3.fromRGB(30, 30, 35)
	local PAPER = Color3.fromRGB(250, 250, 245)
	local BW, BH = 4.4, 7.5

	local function booth(ps, item)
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
		local cR = item.colors[1] or Color3.fromRGB(210, 40, 45)
		local cB = item.colors[2] or Color3.fromRGB(35, 30, 35)
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 250, 220))
		local P = S.ground(G.pos(e))
		local A = S.ground(G.pos(u))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u)
		end
		A = A + d * 4
		local L = 3.6
		local walls = {
			{ Vector3.new(BW, BH, 0.3), CFrame.new(0, BH / 2, BW / 2), cR },
			{ Vector3.new(0.3, BH, BW), CFrame.new(-BW / 2, BH / 2, 0), cR },
			{ Vector3.new(0.3, BH, BW), CFrame.new(BW / 2, BH / 2, 0), cR },
			{ Vector3.new(BW + 0.4, 0.4, BW + 0.4), CFrame.new(0, BH, 0), cB },
			{ Vector3.new(3, 0.9, 0.3), CFrame.new(0, BH + 0.7, -BW / 2 + 0.3), PAPER },
		}
		local parts = {}
		for i = 1, #walls do
			parts[i] = S.part({ size = walls[i][1], color = walls[i][3], neon = (i == 5), life = L })
		end
		local curtain = S.part({ size = Vector3.new(BW - 0.4, BH - 1, 0.15), color = CLOTH, mat = "Fabric", life = L })
		local st = { pos = A, y = 0, cur = 0.3, tilt = 0 }
		S.loop(function()
			if not (curtain.Parent and parts[1].Parent) then
				return false
			end
			-- la cabina guarda verso chi l'ha chiamata (la tendina davanti)
			local base = S.face(st.pos + UP * st.y, -d) * CFrame.Angles(0, 0, st.tilt)
			for i = 1, #walls do
				parts[i].CFrame = base * walls[i][2]
			end
			local w = (BW - 0.4) * st.cur
			curtain.Size = Vector3.new(math.max(0.2, w), BH - 1, 0.15)
			curtain.CFrame = base * CFrame.new(-(BW - 0.4) / 2 + w / 2, BH / 2 + 0.3, -BW / 2)
			return true
		end, L)
		S.fx("spawn", { c = cR, pos = A, r = 3 })
		S.say(parts[5], "FOTO RICORDO?", cR, 0.8)
		G.after(0.3, function()
			S.warn(P, 3, 0.8, Color3.fromRGB(255, 90, 90))
			local from = st.pos
			S.anim(0.8, function(a)
				st.pos = from + (P - from) * a
				st.y = 4 * 8 * a * (1 - a)
				st.tilt = math.sin(a * math.pi) * 0.25
			end, function()
				st.y = 0
				st.tilt = 0
				if not u.alive then
					return
				end
				S.show("label", P + UP * (BH + 2), { tx = "TUNF!", c = cR, size = 1.1 })
				S.fx("thud", { pos = P, r = 3.5 })
				S.hit(u, P, 3, 5 * k, { knock = 0, stun = 1.4, fx = item.fx, bag = bag })
				S.anim(0.2, function(a)
					st.cur = 0.3 + 0.7 * a
				end)
				S.warn(P, 3, 0.5, c)
			end)
		end, "cabina balzo")
		-- quattro lampi dalle fessure
		for i = 1, 4 do
			G.after(1.6 + (i - 1) * 0.25, function()
				if not (u.alive and curtain.Parent) then
					return
				end
				S.show("flash", P + UP * 3, { c = c, r = 9 })
				S.show("spot", P, { c = c, r = 2.5, dur = 0.2 })
				S.show("label", P + UP * (BH + 1) + Vector3.new((i - 2.5) * 1.5, 0, 0), { tx = "CLIC!", c = c, size = 0.8 })
				S.hit(u, P, 3, 2 * k, { knock = 0, fx = item.fx, bag = bag })
			end, "cabina clic")
		end
		G.after(2.6, function()
			if not curtain.Parent then
				return
			end
			S.anim(0.2, function(a)
				st.cur = 1 - 0.8 * a
			end)
			S.anim(0.5, function(a)
				st.y = 3 * S.ease.out(a)
			end)
			local strip = S.part({ size = Vector3.new(1.4, 5, 0.1), color = PAPER, life = 1 })
			local slot = S.face(P + UP * 3, -d) * CFrame.new(BW / 2 + 0.3, 0, -BW / 2 - 0.2)
			local pics = {}
			for i = 1, 4 do
				pics[i] = S.part({ size = Vector3.new(1, 0.95, 0.05), color = (i % 2 == 0) and cR or cB, life = 1 })
			end
			S.anim(0.4, function(a)
				strip.CFrame = slot * CFrame.new(0, 2.5 * a, 0)
				for i = 1, 4 do
					pics[i].CFrame = strip.CFrame * CFrame.new(0, 2.5 - i * 1.15 + 0.3, -0.08)
				end
			end)
			S.say(strip, "CHE RICORDO!", cR, 0.8)
			S.show("confetti", P + UP * 5, { c = cR, c2 = PAPER, n = 14 })
		end, "cabina striscia")
		G.after(3.1, function()
			S.fx("poof", { c = cR, pos = P + UP * 4, r = 4 })
			for i = 1, #parts do
				if parts[i].Parent then
					S.fade(parts[i], 0.3)
				end
			end
			if curtain.Parent then
				S.fade(curtain, 0.3)
			end
		end, "cabina via")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			booth(ps, item)
		end,
	}
end
