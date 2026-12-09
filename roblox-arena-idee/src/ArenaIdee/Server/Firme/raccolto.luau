-- RACCOLTO (stella S, buff): alla festa del raccolto c'e' la cura grande per tutta la squadra, come sempre. E poi
-- c'e' la GARA DELLO ZUCCHINO PIU' LUNGO! Accanto a te spunta una pianta con due foglioni e lo zucchino comincia a
-- crescere dritto verso il nemico, mentre lungo la strada spuntano i paletti con la misura: "1 METRO!", "3 METRI!",
-- "6 METRI!" (la fila di paletti e il cerchio sono l'avviso). Arrivato al nemico gli da' una zucchinata in pieno,
-- "TOC!", poi sulla punta sboccia un grande fiore giallo, arriva il nastro blu del vincitore e scoppia la festa:
-- "PRIMO PREMIO!", coriandoli che lo lanciano in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ZUC = Color3.fromRGB(50, 120, 45)
	local LEAF = Color3.fromRGB(80, 160, 60)
	local FLOWER = Color3.fromRGB(255, 200, 30)
	local POST = Color3.fromRGB(235, 225, 200)
	local RIBBON = Color3.fromRGB(40, 90, 210)

	local function go(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cZ = item.colors[1] or ZUC
		local cF = item.colors[2] or FLOWER
		local c = G.fxColor(item.fx, cF)
		local P = S.ground(G.pos(e))
		local U = S.ground(G.pos(u))
		local d = G.flatDir(U, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local A = U + side * 2 + d * 2
		local flat = P - A
		flat = Vector3.new(flat.X, 0, flat.Z)
		if flat.Magnitude < 1 then
			flat = d
		end
		local full = math.max(4, flat.Magnitude + 0.5)
		local dirZ = flat.Unit
		local L = 3.4
		local leafA = S.part({ size = Vector3.new(2.4, 0.1, 1.8), color = LEAF, mat = "Grass", life = L })
		local leafB = S.part({ size = Vector3.new(2.4, 0.1, 1.8), color = LEAF, mat = "Grass", life = L })
		leafA.CFrame = S.face(A + UP * 0.8, d) * CFrame.new(-1, 0, 0) * CFrame.Angles(0, 0, 0.4)
		leafB.CFrame = S.face(A + UP * 0.8, d) * CFrame.new(1, 0, 0) * CFrame.Angles(0, 0, -0.4)
		local zuc = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 1.3, 1.3), color = cZ, life = L })
		local tip = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = cZ, life = L })
		local petals = {}
		for i = 1, 4 do
			petals[i] = S.part({ size = Vector3.new(0.2, 0.3, 0.3), color = cF, life = L })
		end
		-- len = lunghezza dello zucchino, bloom = fiore aperto (0..1)
		local st = { len = 0.5, bloom = 0.15 }
		S.loop(function(dt, t)
			if not zuc.Parent then
				return false
			end
			local F = CFrame.lookAt(A + UP * 0.7, A + UP * 0.7 + dirZ)
			zuc.Size = Vector3.new(st.len, 1.3, 1.3)
			zuc.CFrame = F * CFrame.new(0, 0, -st.len / 2) * CFrame.Angles(0, math.pi / 2, 0)
			local T = F * CFrame.new(0, 0, -st.len)
			tip.CFrame = T
			for i = 1, 4 do
				local s = 0.3 + 1.6 * st.bloom
				petals[i].Size = Vector3.new(0.15, s, s * 0.6)
				petals[i].CFrame = T * CFrame.new(0, 0, -0.6) * CFrame.Angles(0, 0, i * math.pi / 2 + t * 0.5) * CFrame.new(0, s * 0.45, 0) * CFrame.Angles(-0.5 * st.bloom, 0, 0)
			end
			return u.alive
		end, L)
		S.say(A + UP * 3, "GARA DELLO ZUCCHINO!", cF, 0.8)
		local marks = { { 0.25, "1 METRO!" }, { 0.55, "3 METRI!" }, { 0.85, "6 METRI!" } }
		for i = 1, #marks do
			local s = full * marks[i][1]
			local q = S.ground(A + dirZ * s - side * 1.5)
			S.part({ size = Vector3.new(0.2, 1.8, 0.2), cf = CFrame.new(q + UP * 0.9), color = POST, mat = "Wood", life = L - 0.4 })
			S.part({ size = Vector3.new(1.1, 0.5, 0.1), cf = S.face(q + UP * 1.9, side), color = POST, life = L - 0.4 })
			G.after(0.45 + 1.2 * marks[i][1], function()
				S.show("label", q + UP * 3, { tx = marks[i][2], c = cF, size = 0.7 + i * 0.1 })
			end, "raccolto metro")
		end
		local seen = {}
		S.seq({
			{ 0.4, function()
				S.warn(P, 3.5, 1.1, c)
				local last = A
				S.anim(1.2, function(a)
					st.len = 0.5 + (full - 0.5) * a
					local now = A + dirZ * st.len
					if a > 0.3 and u.alive then
						S.sweep(u, last + UP * 1.5, now + UP * 1.5, 1.6, 7 * k, { knock = 18, stun = 0.5, fx = item.fx, bag = bag }, seen)
					end
					last = now
				end, function()
					S.show("label", A + dirZ * full + UP * 4, { tx = "TOC!", c = cZ, size = 1.1 })
				end)
			end },
			{ 1.75, function()
				S.warn(P, 4, 0.65, c)
				S.anim(0.3, function(a)
					st.bloom = 0.15 + 0.85 * S.ease.back(a)
				end)
			end },
			{ 2.0, function()
				local R = A + dirZ * full + UP * 3.2
				local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1.6, 1.6), color = RIBBON, life = 1.3 })
				disc.CFrame = S.face(R, d * -1) * CFrame.Angles(0, math.pi / 2, 0)
				local tail = S.part({ size = Vector3.new(0.6, 1.4, 0.08), color = RIBBON, life = 1.3 })
				tail.CFrame = S.face(R - UP * 1.1, d * -1)
			end },
			{ 2.4, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "PRIMO PREMIO!", c = RIBBON, size = 1.3 })
				S.show("confetti", P + UP * 2, { c = cF, c2 = RIBBON, n = 24, r = 5 })
				S.fx("pop", { c = cF, pos = P + UP, r = 4 })
				S.hit(u, P, 4, 8 * k, { knock = 10, up = 30, fx = item.fx, bag = bag })
			end },
			{ 2.9, function()
				S.fade(zuc, 0.3)
				S.fade(tip, 0.3)
				S.fade(leafA, 0.3)
				S.fade(leafB, 0.3)
				for i = 1, 4 do
					S.fade(petals[i], 0.3)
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
			G.after(0.2, function()
				go(ps, item)
			end, "raccolto")
		end,
	}
end
