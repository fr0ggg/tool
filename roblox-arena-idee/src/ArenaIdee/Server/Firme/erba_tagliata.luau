-- ERBA TAGLIATA (stella N, force): la nuvola d'erba appena tagliata in faccia resta. Al primo uso e poi
-- ogni tre l'erba non torna a terra: cade tutta in una grande INSALATIERA di legno che spunta attorno al
-- nemico (il bordo e' l'avviso): "CHE BELL'INSALATA!". Due cucchiaioni di legno la girano, "MESCOLA!",
-- e il nemico salta su e giu' con le foglie. Per finire piove il condimento a goccioloni: "CONDITA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(190, 135, 80)
	local GRASS = Color3.fromRGB(120, 200, 80)
	local OIL = Color3.fromRGB(235, 200, 60)

	local function salad(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cG = item.colors[1] or GRASS
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local R = 4.6
		local L = 3.3
		local st = { grow = 0, s1 = 0, s2 = 0 }
		local base = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 1, 1), color = WOOD, mat = "Wood", life = L })
		local leaves = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 1, 1), color = cG, mat = "Grass", life = L })
		local wall = {}
		for i = 1, 10 do
			wall[i] = S.part({ size = Vector3.new(3, 2.6, 0.4), color = WOOD, mat = "Wood", life = L })
		end
		local spoon = {}
		for i = 1, 2 do
			spoon[i] = {
				stick = S.part({ shape = "Cylinder", size = Vector3.new(7, 0.5, 0.5), color = WOOD, mat = "Wood", life = L }),
				head = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 2.2, 2.2), color = WOOD, mat = "Wood", life = L }),
			}
		end
		S.loop(function()
			if not base.Parent then
				return false
			end
			local g = st.grow
			local r = R * g
			base.Size = Vector3.new(0.5, r * 2 + 0.1, r * 2 + 0.1)
			base.CFrame = CFrame.new(P + UP * 0.25) * CFrame.Angles(0, 0, math.pi / 2)
			leaves.Size = Vector3.new(0.4, r * 1.8 + 0.1, r * 1.8 + 0.1)
			leaves.CFrame = CFrame.new(P + UP * (0.5 + 0.8 * math.max(st.s1, st.s2))) * CFrame.Angles(0, 0, math.pi / 2)
			for i = 1, 10 do
				local a = i * math.pi / 5
				local out = Vector3.new(math.cos(a), 0, math.sin(a))
				local q = P + out * (r + 0.4) + UP * (1.3 * g)
				wall[i].CFrame = CFrame.lookAt(q, q + out) * CFrame.Angles(math.rad(-25), 0, 0)
			end
			for i = 1, 2 do
				local sg = (i == 1) and 1 or -1
				local s = (i == 1) and st.s1 or st.s2
				local h = P + side * sg * (3.2 - 2 * s) * g + UP * (1.2 + 4.5 * s)
				local dir = (side * sg * 0.55 + UP).Unit
				spoon[i].head.CFrame = CFrame.lookAt(h, h + d) * CFrame.Angles(0, 0, math.pi / 2 + sg * 0.4)
				spoon[i].stick.CFrame = CFrame.lookAt(h + dir * 3.8, h + dir * 8) * CFrame.Angles(0, math.pi / 2, 0)
			end
			return true
		end, L)
		S.anim(0.4, function(a)
			st.grow = S.ease.back(a)
		end)
		S.say(P + UP * 7, "CHE BELL'INSALATA!", cG, 0.8)
		S.warn(P, R, 0.8, c)
		local function ok()
			return u.alive and w.item == item
		end
		local function toss(t0, key, n)
			G.after(t0, function()
				if not ok() then
					return
				end
				S.anim(0.5, function(a)
					st[key] = math.sin(a * math.pi)
				end)
				S.show("label", P + UP * 7, { tx = "MESCOLA!", c = WOOD, size = 0.9 + n * 0.2 })
				S.show("props", P + UP * 2, { mode = "wedge", c = cG, c2 = GRASS, n = 10, size = 0.4 })
				S.hit(u, P, R, 4 * k, { knock = 0, up = 26, fx = item.fx, bag = w })
				if n == 1 then
					S.warn(P, R, 0.55, c)
				end
			end, "insalata mescola")
		end
		toss(0.8, "s1", 1)
		toss(1.4, "s2", 2)
		-- il condimento
		G.after(1.95, function()
			if not ok() then
				return
			end
			S.say(P + UP * 9, "UN FILO D'OLIO...", OIL, 0.6)
			S.warn(P, R, 0.6, OIL)
			S.show("props", P + UP * 10, { mode = "ball", c = OIL, n = 8, size = 0.5 })
		end, "insalata olio")
		G.after(2.55, function()
			if not ok() then
				return
			end
			S.show("label", P + UP * 6, { tx = "CONDITA!", c = OIL, size = 1.3 })
			S.show("sparkle", P + UP * 2, { c = OIL, n = 10, r = R })
			S.fx("pulse", { pos = P, r = R, c = OIL })
			S.hit(u, P, R, 6 * k, { knock = 30, slow = 1.5, fx = item.fx, bag = w })
		end, "insalata condita")
		G.after(2.9, function()
			S.fade(base, 0.3)
			S.fade(leaves, 0.3)
			for i = 1, 10 do
				S.fade(wall[i], 0.3)
			end
			for i = 1, 2 do
				S.fade(spoon[i].stick, 0.3)
				S.fade(spoon[i].head, 0.3)
			end
		end, "insalata via")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			salad(ps, item, w)
		end,
	}
end
