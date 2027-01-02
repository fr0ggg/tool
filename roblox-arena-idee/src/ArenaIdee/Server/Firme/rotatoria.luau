-- ROTATORIA (stella K, spinta): il vortice che fa girare in tondo resta. Al primo colpo e poi ogni quarto
-- sotto il nemico spunta da terra l'AIUOLA della rotatoria, tonda, con l'erba, il cordolo bianco e un fiore
-- gigante in mezzo, e comincia a girare come una giostra: "1° GIRO... 2° GIRO... 3° GIRO!" (il cerchio e'
-- l'avviso, chi c'e' sopra si confonde). Poi frena di colpo, "USCITA!", e lo scaraventa fuori.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GRASS = Color3.fromRGB(90, 185, 80)
	local CURB = Color3.fromRGB(235, 235, 230)
	local PETAL = Color3.fromRGB(255, 120, 170)
	local SUN = Color3.fromRGB(255, 220, 60)

	local function island(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cG = item.colors[1] or GRASS
		local cC = item.colors[2] or CURB
		local c = G.fxColor(item.fx, PETAL)
		local P = S.ground(G.pos(e))
		local R = 4
		local L = 2.6
		local curb = S.part({ shape = "Cylinder", size = Vector3.new(1, 2 * R + 0.8, 2 * R + 0.8), color = cC, mat = "Concrete", life = L })
		local grass = S.part({ shape = "Cylinder", size = Vector3.new(1.1, 2 * R, 2 * R), color = cG, mat = "Grass", life = L })
		local stem = S.part({ size = Vector3.new(0.35, 3, 0.35), color = Color3.fromRGB(60, 140, 60), life = L })
		local core = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = SUN, life = L })
		local petals = {}
		for i = 1, 5 do
			petals[i] = S.part({ shape = "Ball", size = Vector3.new(1.4, 0.4, 0.9), color = c, life = L })
		end
		-- st.y = quanto e' uscita da terra, st.rot = rotazione della giostra
		local st = { y = -1.5, rot = 0, spd = 0 }
		S.loop(function(dt)
			if not grass.Parent then
				return false
			end
			st.rot = st.rot + st.spd * (dt or 0.03)
			local b = CFrame.new(P + UP * st.y) * CFrame.Angles(0, st.rot, 0)
			curb.CFrame = b * CFrame.Angles(0, 0, math.pi / 2)
			grass.CFrame = b * CFrame.new(0, 0.1, 0) * CFrame.Angles(0, 0, math.pi / 2)
			stem.CFrame = b * CFrame.new(0, 2, 0)
			core.CFrame = b * CFrame.new(0, 3.6, 0)
			for i = 1, 5 do
				petals[i].CFrame = b * CFrame.new(0, 3.6, 0) * CFrame.Angles(0, i * 2 * math.pi / 5, 0) * CFrame.new(0.95, 0, 0)
			end
			return true
		end, L)
		S.anim(0.3, function(a)
			st.y = -1.5 + 1.8 * S.ease.back(a)
		end)
		S.anim(1.3, function(a)
			st.spd = 1 + 11 * a
		end)
		S.warn(P, R, 1.7, c)
		-- chi sta sull'aiuola gira con lei
		S.loop(function(dt, t)
			if not u.alive or t > 1.6 then
				return false
			end
			local list = S.targets(u.team, P, R)
			for i = 1, #list do
				local off = G.pos(list[i].u) - P
				local tan = Vector3.new(-off.Z, 0, off.X)
				if tan.Magnitude > 0.5 then
					G.pull(list[i].u, tan.Unit * st.spd * 0.5 * (dt or 0.03))
				end
			end
			return true
		end, 1.7)
		local function lap(n, t0)
			G.after(t0, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = n .. "° GIRO", c = cC, size = 0.7 + n * 0.15 })
				S.hit(u, P, R, 2 * k, { knock = 0, fx = item.fx, bag = w })
			end, "rotatoria giro")
		end
		lap(1, 0.55)
		lap(2, 0.95)
		lap(3, 1.35)
		S.seq({
			{ 1.75, function()
				if not u.alive then
					return
				end
				st.spd = 0
				S.show("label", P + UP * 7, { tx = "USCITA!", c = c, size = 1.4 })
				S.fx("pulse", { pos = P, r = R + 1, c = c })
				local _, list = S.hit(u, P, R + 0.5, 8 * k, { knock = 34, up = 10, stun = 0.4, fx = item.fx, bag = w })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "confuse", 1.5)
				end
			end },
			{ 2.05, function()
				S.anim(0.4, function(a)
					st.y = 0.3 - 2 * a
				end)
				S.fade(core, 0.4)
				for i = 1, 5 do
					S.fade(petals[i], 0.4)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() - (w.aiuolaT or -10) < 3 then
				return
			end
			w.aiuolaT = G.now()
			island(ps, item, w)
		end,
	}
end
