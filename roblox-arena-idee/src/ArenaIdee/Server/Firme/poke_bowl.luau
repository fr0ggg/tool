-- POKE BOWL (stella S, buff): il pasto energetico che ti da' piu' forza e piu' scatto resta. In piu' attorno
-- al nemico si posa una CIOTOLA gigante e si compone da sola, spicchio per spicchio: riso, salmone, avocado,
-- edamame, mango... ogni ingrediente piomba nel suo spicchio con un "PLOP!" e lui resta li' in mezzo come
-- ospite d'onore (il cerchio e' l'avviso). A ciotola completa, "PRONTA!", piove il sesamo che lo rallenta, e
-- poi la ciotola fa un saltello allegro che lo lancia in aria: "BUON APPETITO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BOWL = Color3.fromRGB(245, 245, 240)
	local ING = {
		{ "RISO", Color3.fromRGB(250, 250, 245) },
		{ "SALMONE", Color3.fromRGB(250, 130, 100) },
		{ "AVOCADO", Color3.fromRGB(150, 200, 80) },
		{ "EDAMAME", Color3.fromRGB(90, 170, 70) },
		{ "MANGO", Color3.fromRGB(255, 190, 50) },
	}
	local R = 4.6

	local function compose(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local bag = { item = item }
		local k = S.mul(item)
		local cB = item.colors[3] or BOWL
		local c = G.fxColor(item.fx, item.colors[1] or ING[2][2])
		local P = S.ground(G.pos(e))
		local L = 3.2
		-- le parti stanno ferme rispetto alla ciotola: off = posizione relativa, y = saltello di tutta la ciotola
		local all = {}
		local st = { y = 0, s = 0.2 }
		local function add(p, off, rot)
			all[#all + 1] = { p = p, off = off, rot = rot or CFrame.new() }
			return all[#all]
		end
		add(S.part({ shape = "Cylinder", size = Vector3.new(0.3, R * 2, R * 2), color = cB, life = L }), Vector3.new(0, 0.15, 0), CFrame.Angles(0, 0, math.pi / 2))
		for i = 1, 10 do
			local an = i * math.pi * 2 / 10
			local o = Vector3.new(math.cos(an), 0, math.sin(an))
			add(S.part({ size = Vector3.new(3, 1.6, 0.35), color = cB, life = L }), o * (R + 0.2) + UP * 0.9, CFrame.lookAt(Vector3.new(), o) * CFrame.Angles(-0.35, 0, 0))
		end
		S.loop(function()
			if not all[1].p.Parent then
				return false
			end
			for i = 1, #all do
				local a = all[i]
				if a.p.Parent then
					local pos = P + a.off * ((i <= 11) and st.s or 1) + UP * st.y
					a.p.CFrame = CFrame.new(pos) * a.rot
				end
			end
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.s = 0.2 + 0.8 * S.ease.back(a)
		end)
		S.warn(P, R, 1.6, c)
		for i = 1, #ING do
			G.after(0.3 + i * 0.2, function()
				if not u.alive then
					return
				end
				local an = i * math.pi * 2 / #ING
				local o = Vector3.new(math.cos(an), 0, math.sin(an))
				for j = 1, 3 do
					local side = Vector3.new(-o.Z, 0, o.X) * (j - 2) * 0.9
					local off = o * (2.9 + (j % 2) * 0.6) + side + UP * 0.6
					local cube = S.part({ size = Vector3.new(1, 1, 1), color = ING[i][2], life = L - 0.3 - i * 0.2 })
					local a = add(cube, off + UP * 9, CFrame.Angles(j, i, 0))
					S.anim(0.2, function(t)
						a.off = off + UP * 9 * (1 - t * t)
					end)
				end
				S.show("label", P + o * 3 + UP * 4, { tx = ING[i][1], c = ING[i][2], size = 0.6 })
			end, "poke spicchio")
		end
		S.seq({
			{ 0.9, function()
				S.show("label", P + UP * 6, { tx = "PLOP!", c = cB, size = 0.8 })
			end },
			{ 1.6, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "PRONTA!", c = ING[2][2], size = 1.1 })
				S.show("props", P + UP * 7, { mode = "ball", c = Color3.fromRGB(250, 245, 225), n = 12, size = 0.2 })
				S.hit(u, P, R, 3 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = bag })
				S.warn(P, R, 0.65, c)
			end },
			{ 2.25, function()
				if not u.alive then
					return
				end
				S.anim(0.4, function(a)
					st.y = 2.5 * math.sin(math.pi * a)
				end)
				S.show("label", P + UP * 8, { tx = "BUON APPETITO!", c = ING[5][2], size = 1.3 })
				S.hit(u, P, R, 9 * k, { knock = 6, up = 24, fx = item.fx, bag = bag })
			end },
			{ 2.75, function()
				for i = 1, #all do
					if all[i].p.Parent then
						S.fade(all[i].p, 0.3)
					end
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
				compose(ps, item)
			end, "poke_bowl")
		end,
	}
end
