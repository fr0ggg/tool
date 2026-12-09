-- DANZA DELLE API (stella N, buff): balli e tu e gli alleati correte piu' veloci, come sempre. In piu'
-- un'ape ballerina fa una giravolta attorno a te e poi parte a passo di danza: a ogni saltello per terra
-- si accende una CELLA DI FAVO dorata, "UN, DUE, TRE!", fino ai piedi del nemico (l'ultima cella e'
-- l'avviso). "FIORI DI QUA!": dall'ultima cella spunta di colpo un FIORE GIGANTE che lo catapulta in aria
-- e apre i petali: "SBOCCIATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local HONEY = Color3.fromRGB(255, 190, 40)
	local STEM = Color3.fromRGB(90, 190, 80)
	local PETAL = Color3.fromRGB(255, 120, 190)
	local BLACK = Color3.fromRGB(30, 30, 30)
	local N = 5

	local function hexAt(pos, color, L)
		local h = {}
		for j = 1, 3 do
			h[j] = S.part({ size = Vector3.new(2.6, 0.2, 1.5), color = color, neon = true, transp = 1, life = L,
				cf = CFrame.new(pos + UP * 0.12) * CFrame.Angles(0, j * math.pi / 3, 0) })
		end
		return h
	end

	local function dance(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or HONEY
		local c = G.fxColor(item.fx, HONEY)
		local e = S.enemy(u, 50)
		local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 16))
		local O = S.ground(G.pos(u))
		local L = 3.4
		local cells, spots = {}, {}
		for i = 1, N do
			spots[i] = S.ground(O:Lerp(P, i / N))
			cells[i] = hexAt(spots[i], c1, L)
		end
		local bee = S.part({ shape = "Ball", size = Vector3.new(1, 0.9, 1.3), color = c1, life = L })
		local band = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 0.95, 0.95), color = item.colors[2] or BLACK, life = L })
		local stem = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 1, 1), color = STEM, transp = 1, life = L })
		local head = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 2.6, 2.6), color = HONEY, transp = 1, life = L })
		local petals = {}
		for i = 1, 6 do
			petals[i] = S.part({ shape = "Ball", size = Vector3.new(2.4, 0.5, 1.4), color = PETAL, transp = 1, life = L })
		end
		local st = { bp = O + UP * 3, spin = 0, grow = 0, open = 0 }
		S.loop(function(dt, t)
			if not bee.Parent then
				return false
			end
			local cf = CFrame.new(st.bp) * CFrame.Angles(0, st.spin + t * 3, math.sin(t * 12) * 0.3)
			bee.CFrame = cf
			band.CFrame = cf * CFrame.Angles(0, math.pi / 2, 0)
			if st.grow > 0 then
				local h = 9 * st.grow
				stem.Size = Vector3.new(h, 0.8, 0.8)
				stem.CFrame = CFrame.new(P + UP * (h / 2)) * CFrame.Angles(0, 0, math.pi / 2)
				local top = CFrame.new(P + UP * h)
				head.CFrame = top * CFrame.Angles(0, 0, math.pi / 2)
				for i = 1, 6 do
					local a = i * math.pi / 3
					petals[i].CFrame = top * CFrame.Angles(0, a, 0) * CFrame.new(1.2 + 1.3 * st.open, 0, 0) * CFrame.Angles(0, 0, (1 - st.open) * 1.2)
				end
			end
			return true
		end, L)
		S.say(bee, "UN, DUE, TRE... GIRAVOLTA!", c1, 0.8)
		S.show("glyphs", G.pos(u) + UP * 4, { tx = "~", c = c1, mode = "spin", n = 6 })
		S.anim(0.45, function(a)
			local ang = a * math.pi * 2
			st.bp = G.pos(u) + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 3 + UP * 3
			st.spin = a * 10
		end)
		for i = 1, N do
			G.after(0.45 + (i - 1) * 0.14, function()
				local from = st.bp
				S.anim(0.14, function(a)
					st.bp = from:Lerp(spots[i] + UP * 1.5, a) + UP * math.sin(a * math.pi) * 2
				end)
				for j = 1, 3 do
					cells[i][j].Transparency = 0.35
				end
				if i == N then
					S.warn(P, 4.5, 0.95, c)
					S.say(P + UP * 6, "FIORI DI QUA!", c1, 0.7)
				end
			end, "danza delle api")
		end
		S.seq({
			{ 1.9, function()
				if not u.alive then
					return
				end
				stem.Transparency = 0
				head.Transparency = 0
				for i = 1, 6 do
					petals[i].Transparency = 0
				end
				S.anim(0.2, function(a)
					st.grow = S.ease.back(a)
				end)
				st.bp = P + UP * 11
				S.show("label", P + UP * 12, { tx = "SBOCCIATO!", c = PETAL, size = 1.4 })
				S.fx("uproot", { pos = P, r = 3 })
				S.hit(u, P, 4.5, 10 * k, { knock = 6, up = 45, fx = item.fx, bag = bag })
				S.anim(0.4, function(a)
					st.open = S.ease.out(a)
				end)
			end },
			{ 2.3, function()
				S.show("confetti", P + UP * 9, { c = PETAL, c2 = c1, n = 14 })
			end },
			{ 2.8, function()
				for i = 1, N do
					for j = 1, 3 do
						S.fade(cells[i][j], 0.4)
					end
				end
				for _, p in ipairs({ bee, band, stem, head, petals[1], petals[2], petals[3], petals[4], petals[5], petals[6] }) do
					S.fade(p, 0.4)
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
				dance(ps, item)
			end, "danza delle api")
		end,
	}
end
