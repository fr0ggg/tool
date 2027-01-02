-- BIGLIETTINO (stella K, buff): diventi invisibile e piu' veloce come sempre. In piu' ai tuoi piedi
-- spunta un bigliettino piegato a triangolo, "PSST!", e lo fai viaggiare a colpi di dito come sotto i
-- banchi: TIC... TIC... salta tre volte verso il nemico (dove atterra si accende il cerchio). L'ultimo
-- salto gli arriva addosso, "TOC!", il foglietto si apre davanti alla sua faccia con un messaggio gentile
-- e lui arrossisce tutto confuso. Poi il foglio si appallottola e gli rimbalza in testa: "PAF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(250, 250, 240)
	local BLUE = Color3.fromRGB(60, 110, 220)
	local BLUSH = Color3.fromRGB(255, 130, 150)
	local NOTES = { "SEI FORTE!", "CIAO :)", "BRAVO!", "SIMPATICO!" }

	local function pass(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cP = item.colors[1] or PAPER
		local cB = item.colors[2] or BLUE
		local c = G.fxColor(item.fx, cB)
		local note = S.part({ shape = "Wedge", size = Vector3.new(0.3, 1.4, 1.6), color = cP, life = 3.4, cf = CFrame.new(G.pos(u)) })
		S.say(note, "PSST!", cB, 0.6)
		G.after(0.2, function()
			if not (u.alive and note.Parent) then
				return
			end
			local e = S.enemy(u, 45)
			if not e then
				S.fade(note, 0.3)
				return
			end
			local A = S.ground(G.pos(u)) + UP * 0.3
			local P = S.ground(G.pos(e))
			local hops = { A:Lerp(P, 0.35), A:Lerp(P, 0.68), P }
			local from = A
			for i = 1, 3 do
				local q = S.ground(hops[i]) + UP * 0.3
				local t0 = (i - 1) * 0.55
				G.after(t0, function()
					if not note.Parent then
						return
					end
					S.warn(q, (i == 3) and 3 or 1.6, (i == 3) and 0.7 or 0.5, c)
				end, "bigliettino avviso")
				G.after(t0 + 0.15, function()
					if not note.Parent then
						return
					end
					S.show("label", from + UP * 2, { tx = "TIC!", c = cB, size = 0.6 })
					local f = from
					S.fly(note, f, q, 0.4, (i == 3) and 3 or 2, nil, 1)
					from = q
				end, "bigliettino salto")
			end
			-- l'ultimo salto arriva a 1.1 + 0.15 + 0.4 = 1.65
			G.after(1.7, function()
				if not (u.alive and note.Parent) then
					return
				end
				S.show("label", P + UP * 5, { tx = "TOC!", c = cB, size = 1 })
				local _, list = S.hit(u, P, 3, 5 * k, { knock = 4, fx = item.fx, bag = bag })
				-- il foglio si apre davanti alla faccia
				note.Size = Vector3.new(2.6, 2.2, 0.08)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = Vector3.new(0, 0, 1)
				end
				local sheetPos = P - d * 1.6 + UP * 3.8
				local base = CFrame.lookAt(sheetPos, sheetPos - d)
				S.anim(0.2, function(a)
					if note.Parent then
						note.CFrame = base * CFrame.Angles(0, (1 - a) * 3, 0)
					end
				end)
				S.show("label", sheetPos + UP * 2, { tx = NOTES[math.random(1, #NOTES)], c = cB, size = 0.9 })
				for j = 1, #(list or {}) do
					S.status(list[j].u, "confuse", 1, 1, u)
					S.show("tint", list[j].u, { c = BLUSH, dur = 1 })
				end
				S.show("glyphs", P + UP * 4, { tx = "♥", c = BLUSH, n = 4, mode = "orbit" })
				S.warn(P, 3, 0.65, c)
			end, "bigliettino apre")
			G.after(2.4, function()
				if not (u.alive and note.Parent) then
					return
				end
				-- si appallottola e rimbalza in testa
				local p0 = note.Position
				S.remove(note)
				local wad = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = cP, mat = "Fabric", cf = CFrame.new(p0), life = 1.2 })
				S.fly(wad, p0, P + UP * 4.5, 0.15, 1)
				S.show("label", P + UP * 6, { tx = "PAF!", c = cB, size = 1.1 })
				S.hit(u, P, 3, 4 * k, { knock = 10, up = 12, fx = item.fx, bag = bag })
				G.after(0.2, function()
					if wad.Parent then
						S.fly(wad, wad.Position, S.ground(P + Vector3.new(2, 0, 2)) + UP * 0.6, 0.4, 3, function()
							S.fade(wad, 0.3)
						end)
					end
				end, "bigliettino rimbalzo")
			end, "bigliettino paf")
		end, "bigliettino")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			pass(ps, item)
		end,
	}
end
