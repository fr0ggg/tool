-- LEZIONE (stella R, aura): la lezione che fa venire sonno resta. In piu' attorno al nemico sale un PALLOTTOLIERE
-- gigante con tre file di palline colorate, e la maestra conta con calma: "UNO..." e la prima fila di palline
-- scorre sul suo filo passandogli addosso (il cerchio a terra avvisa ogni volta), "DUE..." la seconda, un po'
-- piu' svelta. "E FA... DIECI!": tutte le palline dell'ultima fila arrivano insieme, "TAC-TAC-TAC!", e lui,
-- dopo tanti conti, si addormenta in piedi: "ZZZ...". La maestra sorride: "BRAVI TUTTI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(150, 100, 60)
	local ROWS = { Color3.fromRGB(230, 70, 70), Color3.fromRGB(250, 200, 50), Color3.fromRGB(70, 140, 230) }
	local WIRE = Color3.fromRGB(200, 200, 210)
	local HALF = 6

	local function lesson(ps, item)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 50)
		if not (e and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or WOOD
		local c = G.fxColor(item.fx, Color3.fromRGB(180, 140, 255))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.6
		local postA = S.part({ size = Vector3.new(0.6, 5.4, 0.6), color = cW, mat = "Wood", life = L })
		local postB = S.part({ size = Vector3.new(0.6, 5.4, 0.6), color = cW, mat = "Wood", life = L })
		local wires, beads = {}, {}
		for r = 1, 3 do
			wires[r] = S.part({ shape = "Cylinder", size = Vector3.new(HALF * 2, 0.15, 0.15), color = WIRE, mat = "Metal", life = L })
			beads[r] = {}
			for b = 1, 4 do
				beads[r][b] = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = ROWS[r], life = L })
			end
		end
		local st = { y = -6, x = { -HALF + 0.8, -HALF + 0.8, -HALF + 0.8 } }
		local function rowY(r)
			return 1.2 + (r - 1) * 1.4
		end
		local function rowPos(r, b)
			return P + side * (st.x[r] + (b - 1) * 1.35) + UP * (rowY(r) + st.y)
		end
		S.loop(function()
			if not postA.Parent then
				return false
			end
			postA.CFrame = CFrame.new(P - side * HALF + UP * (2.7 + st.y))
			postB.CFrame = CFrame.new(P + side * HALF + UP * (2.7 + st.y))
			for r = 1, 3 do
				local W = P + UP * (rowY(r) + st.y)
				wires[r].CFrame = CFrame.lookAt(W, W + d)
				for b = 1, 4 do
					beads[r][b].CFrame = CFrame.new(rowPos(r, b))
				end
			end
			return u.alive
		end, L)
		S.anim(0.35, function(a)
			st.y = -6 + 6 * S.ease.back(a)
		end)
		S.say(P + UP * 8, "CONTIAMO INSIEME!", cW, 0.8)
		local function slide(r, t0, time, txt, dmg)
			G.after(t0 - 0.65, function()
				if u.alive then
					S.warn(P, 2.6, 0.65, c)
					S.say(P + UP * 7.5, txt, ROWS[r], 0.7)
				end
			end, "lezione avviso")
			G.after(t0, function()
				if not u.alive then
					return
				end
				local seen = {}
				local last = rowPos(r, 4)
				S.anim(time, function(a)
					st.x[r] = (-HALF + 0.8) + (HALF * 2 - 1.6 - 4) * S.ease.inOut(a)
					local now = rowPos(r, 4)
					if dmg > 0 then
						S.sweep(u, last, now, 2.6, dmg * k, { knock = 5, fx = item.fx, bag = bag }, seen)
					end
					last = now
				end, function()
					S.show("label", P + side * HALF + UP * 5, { tx = "TAC!", c = ROWS[r], size = 0.8 })
				end)
			end, "lezione fila")
		end
		local P3 = P
		slide(1, 0.85, 0.4, "UNO...", 3)
		slide(2, 1.45, 0.3, "DUE...", 3)
		G.after(1.7, function()
			if u.alive then
				local e3 = S.enemy(u, 50)
				P3 = S.ground((e3 and G.pos(e3)) or P)
				S.say(P3 + UP * 7.5, "E FA...", ROWS[3], 0.6)
				S.warn(P3, 3.2, 0.65, c)
			end
		end, "lezione e fa")
		G.after(2.3, function()
			if not u.alive then
				return
			end
			S.anim(0.12, function(a)
				st.x[3] = (-HALF + 0.8) + (HALF * 2 - 1.6 - 4) * a
			end)
			S.show("label", P3 + UP * 7, { tx = "DIECI!", c = ROWS[3], size = 1.4 })
			S.show("glyphs", P3 + UP * 3, { tx = "Z", c = c, n = 4 })
			local n, list = S.hit(u, P3, 3.2, 7 * k, { knock = 6, fx = item.fx, bag = bag })
			for i = 1, n do
				S.status(list[i].u, "sleep", 1.4)
			end
		end, "lezione dieci")
		G.after(2.75, function()
			S.say(P + UP * 7, "BRAVI TUTTI!", cW, 0.6)
			S.fade(postA, 0.4)
			S.fade(postB, 0.4)
			for r = 1, 3 do
				S.fade(wires[r], 0.4)
				for b = 1, 4 do
					S.fade(beads[r][b], 0.4)
				end
			end
		end, "lezione fine")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				lesson(ps, item)
			end, "lezione")
		end,
	}
end
