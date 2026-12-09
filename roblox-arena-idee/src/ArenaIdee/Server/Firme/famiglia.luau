-- FAMIGLIA (stella T, summon): tutta la famiglia scende in campo e carica i nemici, come sempre. Ogni tanto
-- qualcuno chiede "CHI C'E' NELL'ALBERO?": accanto al nemico cresce in un attimo un ALBERO GENEALOGICO (il
-- cerchio e' l'avviso) con una cornice appesa a ogni ramo, una per parente, del suo colore. Ognuno saluta la
-- sua ("IO SONO QUI!"). Poi l'albero fa festa: gira su se stesso e le cornici spazzano tutto attorno, "C'E'
-- POSTO PER TUTTI!", e alla fine le radici spuntano sotto il nemico e lo lanciano in aria: "CHE BELLA FAMIGLIA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BARK = Color3.fromRGB(120, 80, 45)
	local LEAF = Color3.fromRGB(90, 180, 80)
	local GOLD = Color3.fromRGB(240, 195, 70)
	local WORDS = { "IO SONO QUI!", "E IO QUI!", "CHE BELLA FOTO!", "MANCA IL GATTO!" }

	local function tree(me, t, rec)
		if not (t and t.alive and me.alive and S.alive(rec)) then
			return false
		end
		if G.now() < (rec.famBusy or 0) then
			return false
		end
		rec.famBusy = G.now() + 7
		local item = rec.item
		local k = S.mul(item)
		local pal = { item.colors[1] or Color3.fromRGB(60, 110, 230), item.colors[2] or Color3.fromRGB(255, 130, 180), item.colors[3] or Color3.fromRGB(90, 200, 110), GOLD }
		local c = G.fxColor(item.fx, LEAF)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, 1)
		end
		local T = P + d * 2.5
		local L = 3.6
		local trunk = S.part({ shape = "Cylinder", size = Vector3.new(7, 1.4, 1.4), color = BARK, mat = "Wood", life = L })
		local crown = S.part({ shape = "Ball", size = Vector3.new(6, 5, 6), color = LEAF, mat = "Grass", life = L })
		local frames, pics = {}, {}
		for i = 1, 4 do
			frames[i] = S.part({ size = Vector3.new(1.8, 2.2, 0.25), color = GOLD, mat = "Wood", life = L })
			pics[i] = S.part({ size = Vector3.new(1.3, 1.6, 0.3), color = pal[i], mat = "SmoothPlastic", life = L })
		end
		local st = { s = 0.05, rot = 0, R = 3.6 }
		S.loop(function()
			if not (trunk.Parent and S.alive(rec)) then
				return false
			end
			local s = st.s
			trunk.Size = Vector3.new(7 * s, 1.4, 1.4)
			trunk.CFrame = CFrame.new(T + UP * 3.5 * s) * CFrame.Angles(0, 0, math.pi / 2)
			crown.Size = Vector3.new(6, 5, 6) * s
			crown.CFrame = CFrame.new(T + UP * 7.5 * s)
			for i = 1, 4 do
				local a = st.rot + (i - 1) * math.pi / 2
				local p = T + Vector3.new(math.cos(a), 0, math.sin(a)) * st.R * s + UP * (5.2 * s - 1.2)
				local cf = CFrame.lookAt(p, p + Vector3.new(math.cos(a), 0, math.sin(a))) * CFrame.Angles(0, 0, math.sin(st.rot * 3 + i) * 0.2)
				frames[i].CFrame = cf
				pics[i].CFrame = cf * CFrame.new(0, 0, -0.05)
			end
			return true
		end, L)
		S.say(me.model, "CHI C'E' NELL'ALBERO?", pal[1], 0.9)
		S.warn(T, 5.5, 1.3, c)
		S.fx("uproot", { pos = T, r = 3 })
		S.anim(0.5, function(a)
			st.s = 0.05 + 0.95 * S.ease.back(a)
		end)
		-- ogni parente saluta la sua cornice
		local n = 0
		for i = 1, #rec.units do
			local cu = rec.units[i]
			if cu.alive and n < 4 then
				n = n + 1
				local w = WORDS[n]
				local col = pal[n]
				S.hold(cu, 1.2)
				G.after(0.45 + n * 0.17, function()
					if cu.alive then
						S.say(cu.model, w, col, 0.6)
					end
				end, "famiglia saluto")
			end
		end
		S.seq({
			{ 1.3, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", T + UP * 10, { tx = "C'E' POSTO PER TUTTI!", c = GOLD, size = 1.1 })
				S.show("ring", T + UP, { c = c, r = 5.5 })
				S.anim(0.8, function(a)
					st.rot = a * math.pi * 2
					st.R = 3.6 + math.sin(a * math.pi) * 1.4
				end)
				S.hit(me, T, 5.5, 6 * k, { knock = 12, fx = item.fx, bag = rec })
			end },
			{ 1.9, function()
				S.warn(P, 3.5, 0.6, c)
			end },
			{ 2.5, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				for i = 1, 3 do
					local a = i * math.pi * 2 / 3
					local r = S.part({ shape = "Wedge", size = Vector3.new(0.8, 3, 2), color = BARK, mat = "Wood", life = 1, cf = CFrame.new(P + Vector3.new(math.cos(a), 0, math.sin(a)) * 1.5 + UP * 1.2) * CFrame.Angles(0, -a, 0) })
					S.fade(r, 0.9)
				end
				S.fx("thud", { pos = P, r = 3.5 })
				S.show("confetti", P + UP * 3, { c = pal[2], c2 = GOLD, n = 14 })
				S.show("label", P + UP * 7, { tx = "CHE BELLA FAMIGLIA!", c = pal[2], size = 1.2 })
				S.hit(me, P, 3.5, 6 * k, { knock = 6, up = 28, fx = item.fx, bag = rec })
			end },
			{ 3.1, function()
				S.fade(trunk, 0.4)
				S.fade(crown, 0.4)
				for i = 1, 4 do
					S.fade(frames[i], 0.4)
					S.fade(pics[i], 0.4)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 35,
				pause = 2,
				fn = function(me, t)
					return tree(me, t, rec)
				end,
			}
		end,
	}
end
