-- RICREAZIONE (stella F, potere): la merenda e la corsa normali restano ("INTERVALLO!"). In piu' per terra
-- si disegna col gesso il gioco della campana: sei caselle numerate che vanno da te fino al nemico, con
-- l'ultima casella grande proprio sotto di lui (tutte si vedono prima: sono l'avviso). Tiri il sassolino
-- e lui salta di casella in casella, "UNO! DUE! TRE!...", pizzicando chi ci sta sopra. All'ultima casella
-- arriva il saltone: "ARRIVATO!", e chi c'e' sopra viene sbalzato in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CHALK = Color3.fromRGB(245, 245, 235)
	local STONE = Color3.fromRGB(130, 125, 120)
	local NUM = { "UNO!", "DUE!", "TRE!", "QUATTRO!", "CINQUE!" }

	local function recess(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(230, 60, 60))
		S.say(u.model, "INTERVALLO!", c, 0.7)
		local e = S.enemy(u, 35)
		local d = e and G.flatDir(G.pos(u), G.pos(e)) or S.dir(u, ps.aim)
		local a0 = S.ground(G.pos(u) + d * 2.5)
		local L = math.clamp(e and (G.pos(e) - a0).Magnitude or 14, 8, 24)
		local cells = {}
		-- le caselle di gesso si disegnano una dopo l'altra (0,5 s)
		for i = 1, 6 do
			local last = i == 6
			local p = S.ground(a0 + d * (L * i / 6))
			local s = last and 5 or 2.6
			cells[i] = { p = p, s = s }
			G.after(i * 0.08, function()
				if not u.alive then
					return
				end
				cells[i].part = S.part({ size = Vector3.new(s, 0.06, s), cf = S.face(p + UP * 0.05, d), color = CHALK, mat = "Slate", transp = 0.35, life = 3.2 })
				S.show("label", p + UP * 1.5, { tx = last and "ARRIVO" or tostring(i), c = CHALK, size = 0.6 })
			end, "campana casella")
		end
		S.warn(cells[6].p, 2.5, 0.6, c)
		G.after(0.6, function()
			if u.alive then
				S.warn(cells[6].p, 2.5, 1.4, c)
			end
		end, "campana avviso")
		-- il sassolino salta di casella in casella
		local pebble = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.5, 0.7), color = STONE, mat = "Slate", cf = CFrame.new(G.pos(u) + UP * 2), life = 2.6 })
		local function hop(i, from)
			if not (u.alive and pebble.Parent) then
				S.remove(pebble)
				return
			end
			local cell = cells[i]
			S.fly(pebble, from, cell.p + UP * 0.3, 0.22, i == 6 and 6 or 2.5, function()
				if not u.alive then
					return
				end
				if cell.part and cell.part.Parent then
					cell.part.Color = c
					S.fade(cell.part, 0.6)
				end
				if i < 6 then
					S.say(cell.p + UP * 2, NUM[i], CHALK, 0.4)
					S.hit(u, cell.p, 1.6, 2 * k, { knock = 6, up = 8, fx = item.fx, bag = bag })
					hop(i + 1, cell.p + UP * 0.3)
				else
					S.remove(pebble, 0.3)
					S.show("label", cell.p + UP * 5, { tx = "ARRIVATO!", c = c, size = 1.4 })
					S.show("glyphs", cell.p, { tx = "*", c = CHALK, n = 10, mode = "burst", r = 3 })
					S.shake(cell.p, 0.8)
					S.hit(u, cell.p, 2.5, 8 * k, { knock = 20, up = 40, fx = item.fx, bag = bag })
				end
			end)
		end
		G.after(0.6, function()
			S.say(u.model, "TIRO!", CHALK, 0.4)
			hop(1, G.pos(u) + UP * 2)
		end, "campana tiro")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			recess(ps, item)
		end,
	}
end
