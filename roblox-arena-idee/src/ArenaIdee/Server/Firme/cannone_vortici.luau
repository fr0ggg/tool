-- CANNONE A VORTICI (stella O, shoot): gli anelli di fumo che ribaltano restano. Al primo colpo e poi
-- ogni quattro, davanti al nemico spunta un tavolino con una PIRAMIDE DI BICCHIERI di carta, come alla
-- fiera della scienza: "TIRO AI BICCHIERI!". Il cannone spara tre anelli di fumo uno dopo l'altro: il
-- primo fa volare il bicchiere in cima, il secondo i due di mezzo, e tutti gli piovono in testa, "TOC!"
-- (il cerchio e' l'avviso). Il terzo anello, gigante, spazza via la fila di sotto e il tavolino: "BICCHIERI A TERRA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SMOKE = Color3.fromRGB(235, 238, 245)
	local PAPER = Color3.fromRGB(255, 255, 250)
	local WOOD = Color3.fromRGB(170, 120, 70)

	local function cups(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cR = item.colors[1] or Color3.fromRGB(230, 60, 60)
		local c = G.fxColor(item.fx, SMOKE)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local T = P - d * 4
		local L = 3.1
		local top = S.part({ size = Vector3.new(4.4, 0.3, 2), color = WOOD, mat = "Wood", life = L, cf = S.face(T + UP * 1.6, d) })
		local leg = S.part({ size = Vector3.new(0.5, 1.5, 0.5), color = WOOD, mat = "Wood", life = L, cf = S.face(T + UP * 0.75, d) })
		-- piramide: 3 sotto, 2 in mezzo, 1 in cima (indice per fila)
		local row = { 3, 3, 3, 2, 2, 1 }
		local off = { -1, 0, 1, -0.5, 0.5, 0 }
		local cup = {}
		for i = 1, 6 do
			local h = 1.75 + 0.6 + (row[i] == 3 and 0 or (row[i] == 2 and 1.2 or 2.4))
			cup[i] = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 0.9, 0.9), color = i % 2 == 0 and cR or PAPER, life = L, cf = CFrame.new(T + side * off[i] * 1.05 + UP * h) * CFrame.Angles(0, 0, math.pi / 2) })
		end
		local ring = {}
		for i = 1, 6 do
			ring[i] = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = SMOKE, transp = 1, life = L })
		end
		local st = { rp = G.pos(u), rs = 1, rv = false }
		S.loop(function(dt, t)
			if not ring[1].Parent then
				return false
			end
			for i = 1, 6 do
				local an = i * math.pi / 3 + t * 4
				ring[i].Position = st.rp + (side * math.cos(an) + UP * math.sin(an)) * 1.3 * st.rs
				ring[i].Transparency = st.rv and 0.25 or 1
			end
			return true
		end, L)
		S.say(top, "TIRO AI BICCHIERI!", cR, 0.7)
		S.show("sparkle", T + UP * 3, { c = PAPER, n = 6 })
		local function fire(t0, scale, list, dmg, last)
			G.after(t0, function()
				if not (u.alive and w.item == item) then
					return
				end
				S.warn(P, 3.2, 0.65, c)
				local a0 = G.pos(u) + UP * 2.5
				st.rs = scale
				st.rv = true
				S.show("label", a0 + UP * 2, { tx = "PUFF!", c = SMOKE, size = 0.8 })
				S.anim(0.5, function(a)
					st.rp = a0:Lerp(T + UP * 2.6, a)
				end, function()
					st.rv = false
					S.fx("poof", { c = SMOKE, pos = T + UP * 2.6, r = 1.5 * scale })
					for _, i in ipairs(list) do
						if cup[i].Parent then
							S.fly(cup[i], cup[i].Position, P + UP * (2 + (i % 3) * 0.6), 0.25, 3, nil, 1)
							S.fade(cup[i], 0.5)
						end
					end
					if last then
						S.fly(top, top.Position, P + UP * 1.5, 0.25, 2, nil, 1)
						S.fade(top, 0.5)
						S.fade(leg, 0.3)
					end
				end)
			end, "vortici anello")
			G.after(t0 + 0.75, function()
				if not (u.alive and w.item == item) then
					return
				end
				S.show("label", P + UP * (last and 7 or 5), { tx = last and "BICCHIERI A TERRA!" or "TOC!", c = last and cR or PAPER, size = last and 1.4 or 0.9 })
				if last then
					S.show("props", P + UP * 2, { mode = "cyl", c = PAPER, c2 = cR, n = 10, size = 0.4 })
					S.hit(u, P, 3.6, dmg * k, { knock = 24, up = 7, fx = item.fx, bag = w })
				else
					S.hit(u, P, 3.2, dmg * k, { knock = 4, fx = item.fx, bag = w })
				end
			end, "vortici colpo")
		end
		fire(0.15, 1, { 6 }, 2, false)
		fire(0.85, 1.2, { 4, 5 }, 3, false)
		fire(1.55, 1.9, { 1, 2, 3 }, 7, true)
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			cups(ps, item, w)
		end,
	}
end
