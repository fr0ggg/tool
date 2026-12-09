-- PIASTRELLA (stella S, shoot): le piastrelle lanciate di taglio che trapassano restano. Al primo tiro e
-- poi ogni quinto le piastrelle atterrano attorno al nemico, "TIC TIC TIC", e formano il GIOCO DEL QUINDICI
-- (in piccolo: otto tessere numerate e un buco proprio sotto i suoi piedi). "RIORDINA!": la tessera 8 scivola
-- nel buco, "CLAC!", e lo spinge via (il cerchio e' l'avviso). "SBAGLIATO!": torna indietro, le altre girano
-- in tondo e si accendono in ordine, "1, 2, 3... 8!". Manca solo la 9: sbuca da sotto terra nel buco come
-- una molla, "BOING! COMPLETO!", e lo fa saltare in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(240, 245, 250)
	local BLUE = Color3.fromRGB(70, 140, 220)
	local GOLD = Color3.fromRGB(255, 200, 60)
	local CELL = 3.4
	-- giro delle 8 caselle attorno al centro (la tessera i parte dalla casella i)
	local RING = { { -1, -1 }, { 0, -1 }, { 1, -1 }, { 1, 0 }, { 1, 1 }, { 0, 1 }, { -1, 1 }, { -1, 0 } }

	local function quindici(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 50)
		if not (e and u.root) then
			return
		end
		w.quindiciT = G.now() + 3.2
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or WHITE
		local cB = item.colors[2] or BLUE
		local c = G.fxColor(item.fx, cB)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, 1)
		end
		local sd = Vector3.new(-d.Z, 0, d.X)
		local rot = CFrame.lookAt(Vector3.new(), d)
		local function cell(gx, gz)
			return P + sd * (gx * CELL) + d * (gz * CELL) + UP * 0.2
		end
		local L = 3.2
		local tiles, pos = {}, {}
		for i = 1, 8 do
			tiles[i] = S.part({ size = Vector3.new(3.1, 0.4, 3.1), color = cW, mat = "Glass", life = L })
			pos[i] = G.pos(u) + UP * 3
		end
		local nine = S.part({ size = Vector3.new(3.1, 0.6, 3.1), color = GOLD, neon = true, life = L })
		-- pos[i] = dove sta la tessera i; nineY = altezza della 9 nel buco (sotto terra all'inizio)
		local st = { nineY = -3 }
		S.loop(function()
			if not nine.Parent then
				return false
			end
			for i = 1, 8 do
				tiles[i].CFrame = CFrame.new(pos[i]) * rot
			end
			nine.CFrame = CFrame.new(P + UP * st.nineY) * rot
			return true
		end, L)
		for i = 1, 8 do
			G.after(0.05 * i, function()
				local from = pos[i]
				local to = cell(RING[i][1], RING[i][2])
				S.anim(0.35, function(a)
					pos[i] = from:Lerp(to, a) + UP * (5 * 4 * a * (1 - a))
				end)
			end, "piastrella tic")
		end
		local function slide(i, to, t, done)
			local from = pos[i]
			S.anim(t, function(a)
				pos[i] = from:Lerp(to, a)
			end, done)
		end
		S.seq({
			{ 0.45, function()
				S.show("label", P + UP * 6, { tx = "TIC TIC TIC", c = cB, size = 0.8 })
				S.say(P + UP * 8, "RIORDINA!", cB, 0.7)
				S.warn(P, 3, 0.55, c)
			end },
			{ 0.75, function()
				S.say(tiles[8], "8", cB, 0.5)
			end },
			{ 1.0, function()
				if not u.alive then
					return
				end
				local a = pos[8]
				slide(8, cell(0, 0), 0.15)
				S.sweep(u, a, cell(0, 0), 2, 4 * k, { knock = 10, fx = item.fx, bag = bag }, {})
				S.show("label", P + UP * 5, { tx = "CLAC!", c = cW, size = 1 })
			end },
			{ 1.25, function()
				S.say(P + UP * 8, "SBAGLIATO!", cW, 0.5)
				slide(8, cell(-1, 0), 0.2)
			end },
			{ 1.45, function()
				-- le tessere girano in tondo di un posto
				local from = {}
				for i = 1, 8 do
					from[i] = pos[i]
				end
				S.anim(0.35, function(a)
					for i = 1, 8 do
						local n = RING[(i % 8) + 1]
						pos[i] = from[i]:Lerp(cell(n[1], n[2]), a)
					end
				end)
				S.warn(P, 3.6, 0.85, GOLD)
			end },
			{ 1.75, function()
				for i = 1, 8 do
					G.after(0.06 * (i - 1), function()
						if tiles[i].Parent then
							tiles[i].Color = GOLD
							tiles[i].Material = Enum.Material.Neon
						end
					end, "piastrella accesa")
				end
				S.say(P + UP * 8, "1, 2, 3... 8!", GOLD, 0.6)
			end },
			{ 2.3, function()
				if not u.alive then
					return
				end
				S.anim(0.2, function(a)
					st.nineY = -3 + 4.2 * S.ease.back(a)
				end, function()
					S.anim(0.3, function(a)
						st.nineY = 1.2 - a
					end)
				end)
				S.show("label", P + UP * 6, { tx = "BOING! COMPLETO!", c = GOLD, size = 1.3 })
				S.show("confetti", P + UP * 4, { c = GOLD, c2 = cB, n = 14 })
				S.hit(u, P, 3.6, 8 * k, { knock = 6, up = 24, fx = item.fx, bag = bag })
			end },
			{ 2.7, function()
				for i = 1, 8 do
					S.fade(tiles[i], 0.35)
				end
				S.fade(nine, 0.35)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 or G.now() < (w.quindiciT or 0) then
				return
			end
			quindici(ps, item, w)
		end,
	}
end
