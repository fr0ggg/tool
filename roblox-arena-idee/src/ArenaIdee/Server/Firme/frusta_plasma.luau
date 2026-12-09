-- FRUSTA AL PLASMA (stella L, melee): le frustate lunghissime restano. Al primo colpo e poi ogni quattro
-- la frusta schiocca tre volte sopra il nemico, "CRACK!", e ogni schiocco lascia nell'aria il suo arco di
-- plasma acceso, come un archetto luminoso piantato a terra. Tre archi incrociati fanno una GABBIA attorno
-- a lui (il cerchio e' l'avviso): "GABBIA!". Poi tiri la frusta di colpo, "SCHIOCC!": tutti gli archi si
-- chiudono giu' su di lui con un lampo che lo stordisce e lo sbalza.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 90, 200)
	local CYAN = Color3.fromRGB(70, 200, 255)
	local NS = 7
	local R = 3.6

	local function cage(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 35)
		if not (e and u.root) then
			return
		end
		w.gabbiaT = G.now() + 2.6
		local k = S.mul(item)
		local c1 = item.colors[1] or PINK
		local c2 = G.fxColor(item.fx, item.colors[2] or CYAN)
		local L = 2.4
		local P = S.ground(G.pos(e))
		local a0 = math.random() * math.pi
		-- tre archi: ognuno ha i suoi pezzi e la sua altezza (h: 0 = schiacciato a terra, 1 = arco pieno)
		local arcs = {}
		for i = 1, 3 do
			local th = a0 + (i - 1) * math.pi / 3
			local ar = { ax = Vector3.new(math.cos(th), 0, math.sin(th)), h = 0, segs = {} }
			for j = 1, NS do
				ar.segs[j] = S.part({ size = Vector3.new(0.3, 0.3, 1), color = (j % 2 == 0) and c2 or c1, neon = true, transp = 1, life = L })
			end
			arcs[i] = ar
		end
		local function pt(ar, s)
			local an = math.pi * s
			return P + ar.ax * (R * math.cos(an)) + UP * (0.2 + R * 1.4 * ar.h * math.sin(an))
		end
		S.loop(function(dt, t)
			if not arcs[1].segs[1].Parent then
				return false
			end
			for i = 1, 3 do
				local ar = arcs[i]
				for j = 1, NS do
					local p, q = pt(ar, (j - 1) / NS), pt(ar, j / NS)
					local len = (q - p).Magnitude
					local sg = ar.segs[j]
					sg.Transparency = (ar.h > 0.02) and (0.15 + 0.1 * math.sin(t * 25 + j)) or 1
					if len > 0.05 then
						sg.Size = Vector3.new(0.3, 0.3, len + 0.1)
						sg.CFrame = CFrame.lookAt((p + q) / 2, q)
					end
				end
			end
			return u.alive
		end, L)
		-- tre schiocchi: la frusta (una riga di luce dalla mano) e l'arco che resta acceso
		for i = 1, 3 do
			G.after(0.1 + (i - 1) * 0.35, function()
				if not (u.alive and u.root) then
					return
				end
				local ar = arcs[i]
				S.fx("line", { c = c1, from = u.root.Position + UP * 1.2, to = pt(ar, 0.5) + UP * 1.5, w = 0.4 })
				S.show("label", P + UP * (6 + i), { tx = "CRACK!", c = (i % 2 == 0) and c1 or c2, size = 0.7 + i * 0.1 })
				S.fx("pop", { c = c2, pos = pt(ar, 0), r = 1 })
				S.fx("pop", { c = c2, pos = pt(ar, 1), r = 1 })
				S.anim(0.2, function(a)
					ar.h = S.ease.back(a)
				end)
			end, "frusta arco")
		end
		G.after(0.8, function()
			if not u.alive then
				return
			end
			S.say(P + UP * 8, "GABBIA!", c1, 0.6)
			S.warn(P, R + 0.4, 0.7, c1)
		end, "frusta gabbia")
		G.after(1.5, function()
			if not (u.alive and u.root) then
				return
			end
			S.say(u.model, "SCHIOCC!", c2, 0.5)
			S.anim(0.15, function(a)
				for i = 1, 3 do
					arcs[i].h = 1 - a
				end
			end, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "CHIUSO!", c = c1, size = 1.3 })
				S.fx("nova", { c = c2, pos = P, r = R + 0.4 })
				S.show("ring", P + UP * 0.3, { c = c1, r = R + 2, n = 2 })
				S.shake(P, 0.4)
				S.hit(u, P, R + 0.4, 11 * k, { knock = 12, up = 8, stun = 0.6, fx = item.fx, bag = w })
			end)
		end, "frusta chiude")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.gabbiaT or 0) then
				return
			end
			cage(ps, item, w)
		end,
	}
end
