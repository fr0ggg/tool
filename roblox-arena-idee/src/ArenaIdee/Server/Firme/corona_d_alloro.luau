-- CORONA D'ALLORO (stella S, buff): tu e i compagni colpite piu' forte, come sempre. In piu' accanto a te
-- spunta da terra un piedistallo con un ATLETA DI MARMO bianco, e la tua corona d'alloro gli vola in testa.
-- La statua si gira a scatti verso il nemico, "CRIIIC...", si carica col DISCO di pietra in mano (la corsia
-- e il cerchio sono l'avviso), fa un giro su se stessa e lo lancia: "OPLA'!", il disco gli arriva dritto
-- addosso. Poi la statua torna immobile nella sua posa da campione: "CAPOLAVORO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LEAF = Color3.fromRGB(60, 140, 60)
	local DARK = Color3.fromRGB(30, 90, 40)
	local GOLD = Color3.fromRGB(250, 200, 60)
	local MARBLE = Color3.fromRGB(235, 232, 225)
	local STONE = Color3.fromRGB(150, 145, 140)
	local NL = 6

	local function go(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cL = item.colors[2] or LEAF
		local cD = item.colors[1] or DARK
		local cG = item.colors[3] or GOLD
		local c = G.fxColor(item.fx, cG)
		local U = S.ground(G.pos(u))
		local d0 = G.flatDir(U, S.ground(G.pos(e)))
		if d0.Magnitude < 0.1 then
			d0 = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d0.Z, 0, d0.X)
		local O = U + side * 3.5 + d0 * 1.5
		local L = 3.4
		local ped = S.part({ size = Vector3.new(2.6, 1.6, 2.6), color = STONE, mat = "Marble", life = L })
		local legA = S.part({ size = Vector3.new(0.6, 2, 0.6), color = MARBLE, mat = "Marble", life = L })
		local legB = S.part({ size = Vector3.new(0.6, 2, 0.6), color = MARBLE, mat = "Marble", life = L })
		local torso = S.part({ size = Vector3.new(1.6, 2, 0.9), color = MARBLE, mat = "Marble", life = L })
		local head = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = MARBLE, mat = "Marble", life = L })
		local arm = S.part({ size = Vector3.new(0.45, 0.45, 2.2), color = MARBLE, mat = "Marble", life = L })
		local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.5, 1.5), color = STONE, mat = "Slate", life = L })
		local leaves = {}
		for i = 1, NL do
			leaves[i] = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.3, 0.7), color = (i % 2 == 0) and cL or cD, life = L })
		end
		-- h = quanto e' uscita da terra, yaw = rotazione, arm = braccio (0 di lato, + indietro), crown = corona in volo
		local st = { h = 0, yaw = math.pi, arm = 0.2, crown = 0, thrown = false, face = d0 }
		local crownFrom = G.pos(u) + UP * 3
		S.loop(function()
			if not torso.Parent then
				return false
			end
			local base = CFrame.lookAt(O, O + st.face) * CFrame.Angles(0, st.yaw, 0) * CFrame.new(0, -4.6 + 4.6 * st.h, 0)
			ped.CFrame = base * CFrame.new(0, 0.8, 0)
			legA.CFrame = base * CFrame.new(-0.45, 2.6, 0)
			legB.CFrame = base * CFrame.new(0.45, 2.6, 0)
			torso.CFrame = base * CFrame.new(0, 4.6, 0)
			local hp = base * CFrame.new(0, 6.15, 0)
			head.CFrame = hp
			local sh = base * CFrame.new(0.95, 5.3, 0)
			local ad = Vector3.new(math.cos(st.arm), -0.15, math.sin(st.arm))
			arm.CFrame = CFrame.lookAt((sh * CFrame.new(ad * 1.1)).Position, (sh * CFrame.new(ad * 2)).Position)
			if not st.thrown then
				disc.CFrame = sh * CFrame.new(ad * 2.4) * CFrame.Angles(0, 0, math.pi / 2)
			end
			local top = hp.Position + UP * 0.45
			local cp = crownFrom:Lerp(top, S.ease.out(st.crown)) + UP * math.sin(st.crown * math.pi) * 3
			for i = 1, NL do
				local a = (i - 1) / NL * math.pi * 2
				local off = Vector3.new(math.cos(a), 0, math.sin(a)) * 0.6
				leaves[i].CFrame = CFrame.lookAt(cp + off, cp + off + Vector3.new(-math.sin(a), 0, math.cos(a)))
			end
			return u.alive
		end, L)
		S.fx("uproot", { pos = O, r = 2 })
		S.anim(0.4, function(a)
			st.h = S.ease.out(a)
			st.crown = a
		end)
		S.seq({
			{ 0.45, function()
				S.say(head, "CRIIIC...", MARBLE, 0.6)
				-- si gira a scatti, come una statua che non e' abituata a muoversi
				S.anim(0.4, function(a)
					st.yaw = math.pi * (1 - math.floor(a * 4 + 0.5) / 4)
				end)
			end },
			{ 0.9, function()
				if not (u.alive and e and e.alive ~= false) then
					return
				end
				local P = S.ground(G.pos(e))
				local f = G.flatDir(O, P)
				if f.Magnitude > 0.1 then
					st.face = f
				end
				st.P = P
				st.yaw = 0
				local mid = (O + P) / 2 + UP * 0.08
				local len = (P - O).Magnitude
				S.part({ size = Vector3.new(1.2, 0.1, len), cf = CFrame.lookAt(mid, P + UP * 0.08), color = c, neon = true, transp = 0.5, life = 1.2 })
				S.warn(P, 3.4, 0.9, c)
				S.anim(0.35, function(a)
					st.arm = 0.2 + 1.3 * S.ease.out(a)
				end)
			end },
			{ 1.25, function()
				S.anim(0.5, function(a)
					st.yaw = -a * math.pi * 2
				end)
			end },
			{ 1.8, function()
				if not (u.alive and st.P) then
					return
				end
				st.thrown = true
				st.arm = -0.9
				local P = st.P
				local from = disc.Position
				local to = P + st.face * 6 + UP * 1.5
				local seen, last = {}, from
				S.say(head, "OPLA'!", cG, 0.5)
				S.anim(0.35, function(a)
					local p = from:Lerp(to, a)
					disc.CFrame = CFrame.new(p) * CFrame.Angles(0, a * 20, math.pi / 2)
					S.sweep(u, last, p, 2.6, 11 * k, { knock = 28, up = 8, fx = item.fx, bag = bag }, seen)
					last = p
				end, function()
					S.fx("thud", { pos = S.ground(to), r = 2 })
					S.fade(disc, 0.4)
				end)
			end },
			{ 2.35, function()
				S.show("label", head.Position + UP * 2.5, { tx = "CAPOLAVORO!", c = cG, size = 1.2 })
				S.show("confetti", head.Position + UP * 2, { c = cL, c2 = cG, n = 10 })
			end },
			{ 2.9, function()
				S.anim(0.4, function(a)
					st.h = 1 - a
				end)
				for i = 1, NL do
					S.fade(leaves[i], 0.4)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				go(ps, item)
			end, "corona d'alloro")
		end,
	}
end
