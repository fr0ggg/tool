-- SEGNALIBRO (stella K, move): torni in un lampo alla pagina giusta come sempre. In piu' sotto il nemico si
-- stende la PAGINA di un libro gigante, col segnalibro rosso e oro che la tiene: "TENGO IL SEGNO!". Lui sta
-- proprio sull'angolo (il cerchio e' l'avviso) e l'angolo si piega come un'ORECCHIA: "ORECCHIA!", lo ribalta
-- in aria verso di te. Ma il segnalibro protesta, "NON QUI! LA PAGINA GIUSTA E' QUELLA!": l'orecchia si
-- riapre di scatto (avviso sull'altra meta') e lo rispedisce indietro: "STIRATA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RIBBON = Color3.fromRGB(200, 30, 50)
	local GOLD = Color3.fromRGB(240, 190, 60)
	local PAPER = Color3.fromRGB(250, 244, 225)
	local INK = Color3.fromRGB(150, 145, 135)
	local LEG = 9
	local R2 = math.sqrt(2)

	local function earmark(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or RIBBON
		local cG = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 2.9
		-- la piega (diagonale dell'angolo) passa 2,2 davanti al nemico; l'angolo e' dietro di lui
		local H0 = P - d * 2.2
		local corner = H0 + d * (LEG / R2)
		local pageC = corner - d * (14 / R2)
		local page = S.part({ size = Vector3.new(14, 0.15, 14), cf = S.face(pageC + UP * 0.08, d) * CFrame.Angles(0, math.pi / 4, 0), color = PAPER, mat = "Fabric", life = L })
		local rows = {}
		for i = 1, 3 do
			rows[i] = S.part({ size = Vector3.new(7 - i, 0.05, 0.25), cf = S.face(H0 - d * (1.5 + i * 1.6) + UP * 0.18, d), color = INK, life = L, shadow = false })
		end
		-- l'orecchia: un cuneo piatto a triangolo, la cerniera e' la sua diagonale
		local flap = S.part({ shape = "Wedge", size = Vector3.new(0.16, LEG, LEG), color = PAPER, mat = "Fabric", life = L })
		-- il segnalibro: nastro steso sulla pagina e cima che spunta in piedi
		local strip = S.part({ size = Vector3.new(1.4, 0.06, 7), cf = S.face(H0 - d * 5 + side * 2.5 + UP * 0.2, d), color = cR, mat = "Fabric", life = L })
		local tab = S.part({ size = Vector3.new(1.4, 3, 0.1), cf = S.face(H0 - d * 8.6 + side * 2.5 + UP * 1.5, d), color = cR, mat = "Fabric", life = L })
		local tip = S.part({ shape = "Wedge", size = Vector3.new(0.12, 0.8, 1.4), cf = S.face(H0 - d * 8.6 + side * 2.5 + UP * 3.4, side), color = cG, mat = "Metal", life = L })
		local st = { th = 0 }
		local function place()
			local hz = d * math.cos(st.th) + UP * math.sin(st.th)
			local Z = (side + hz) / R2
			local Y = (side - hz) / R2
			local pos = H0 + UP * (0.13 + 0.04 * math.sin(st.th))
			flap.CFrame = CFrame.lookAt(pos, pos - Z, Y)
		end
		place()
		S.loop(function(dt, t)
			if not flap.Parent then
				return false
			end
			place()
			return true
		end, L)
		S.say(tab, "TENGO IL SEGNO!", cR, 0.8)
		S.warn(P, 3.8, 0.9, c)
		S.seq({
			-- l'angolo si piega e lo ribalta verso di te
			{ 0.9, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "ORECCHIA!", c = cR, size = 1.2 })
				S.anim(0.35, function(a)
					st.th = math.pi * S.ease.inOut(a)
				end)
			end },
			{ 1.0, function()
				if not u.alive then
					return
				end
				S.show("props", P + UP, { mode = "wedge", c = PAPER, c2 = cR, n = 6, size = 0.5 })
				S.hit(u, P + d * 2.5, 5, 6 * k, { knock = 22, up = 20, fx = item.fx, bag = bag })
			end },
			-- il segnalibro protesta: avviso sulla meta' dove e' caduto
			{ 1.4, function()
				if not u.alive then
					return
				end
				S.say(tab, "NON QUI! LA PAGINA GIUSTA E' QUELLA!", cG, 0.8)
				S.warn(H0 - d * 2.5, 4.5, 0.7, c)
			end },
			{ 2.1, function()
				if not u.alive then
					return
				end
				S.anim(0.25, function(a)
					st.th = math.pi * (1 - S.ease.inOut(a))
				end)
				S.show("label", P + UP * 6, { tx = "STIRATA!", c = cG, size = 1.3 })
				S.show("sparkle", H0, { c = cG, c2 = PAPER, n = 10, r = 3 })
				S.sweep(u, H0 - d * 4.5, P + d * 1, 3.5, 7 * k, { knock = 20, up = 12, fx = item.fx, bag = bag }, {})
			end },
			{ 2.5, function()
				for _, p in ipairs({ page, flap, strip, tab, tip, rows[1], rows[2], rows[3] }) do
					S.fade(p, 0.35)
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
			G.after(0.1, function()
				earmark(ps, item)
			end, "segnalibro")
		end,
	}
end
