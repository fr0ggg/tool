-- ZAPPA (stella I, mischia): le zappate normali restano. Al primo colpo e poi ogni quarto, dietro al nemico
-- si alza una zappa gigante: "UNA BELLA ZOLLA..." (cerchio d'avviso). "ZAC!": la lama si pianta e stacca
-- un quadrato di prato con il nemico sopra. "RIVOLTA!": la zolla salta in aria e fa la capriola come una
-- frittella, poi ricade a testa in giu' con un "SPLOFF!". Sopra la terra nuova spunta un germoglio: "SEMINATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SOIL = Color3.fromRGB(105, 70, 40)
	local GRASS = Color3.fromRGB(90, 170, 70)

	local function flip(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e or (item.zappaFino or 0) > G.now() then
			return
		end
		item.zappaFino = G.now() + 3
		local k = S.mul(item)
		local wood = item.colors[1] or Color3.fromRGB(150, 105, 60)
		local iron = item.colors[2] or Color3.fromRGB(140, 145, 150)
		local c = G.fxColor(item.fx, SOIL)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.5 then
			d = S.dir(u, ps.aim)
		end
		local Rz = 3.5
		-- la zappa gigante: manico e lama, ruota attorno al piede del manico
		local pivot = P + d * 9 + UP * 0.5
		local handle = S.part({ size = Vector3.new(0.6, 0.6, 9), color = wood, mat = "Wood", life = 2.6 })
		local blade = S.part({ size = Vector3.new(3.4, 2.6, 0.35), color = iron, mat = "Metal", life = 2.6 })
		local function hoe(ang)
			if handle.Parent then
				local base = S.face(pivot, -d) * CFrame.Angles(ang, 0, 0)
				handle.CFrame = base * CFrame.new(0, 0, -4.5)
				blade.CFrame = base * CFrame.new(0, -1.2, -9)
			end
		end
		hoe(math.rad(70))
		S.warn(P, Rz, 0.7, c)
		S.say(handle, "UNA BELLA ZOLLA...", wood, 0.7)
		local clod, grass
		local function putClod(h, ang)
			if clod and clod.Parent then
				local cf = S.face(P + UP * h, d) * CFrame.Angles(ang, 0, 0)
				clod.CFrame = cf
				grass.CFrame = cf * CFrame.new(0, 0.7, 0)
			end
		end
		local hit = {}
		S.seq({
			{ 0.7, function()
				S.anim(0.12, function(a)
					hoe(math.rad(70) * (1 - a) + math.rad(8) * a)
				end)
				S.show("label", P + UP * 5, { tx = "ZAC!", c = iron, size = 1 })
				clod = S.part({ size = Vector3.new(6, 1.2, 6), color = SOIL, mat = "Ground", life = 2.4 })
				grass = S.part({ size = Vector3.new(6.1, 0.25, 6.1), color = GRASS, mat = "Grass", life = 2.4 })
				putClod(-0.4, 0)
				local _, list = S.hit(u, P, Rz, 3 * k, { knock = 0, fx = item.fx, bag = w })
				for i = 1, #(list or {}) do
					hit[#hit + 1] = list[i].u
					S.status(list[i].u, "glue", 0.3, 1, u)
				end
				S.warn(P, Rz + 0.5, 0.9, c)
			end },
			{ 0.95, function()
				S.say(P + UP * 7, "RIVOLTA!", c, 0.7)
				S.fade(handle, 0.3)
				S.fade(blade, 0.3)
				for i = 1, #hit do
					S.hitOne(u, hit[i], 4 * k, { knock = 0, up = 40, fx = item.fx, bag = w })
				end
				S.anim(0.6, function(a)
					putClod(-0.4 + 7 * 4 * a * (1 - a), math.pi * S.ease.inOut(a))
				end)
			end },
			{ 1.6, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "SPLOFF!", c = SOIL, size = 1.2 })
				S.fx("thud", { pos = P, r = 4 })
				S.show("smoke", P, { c = SOIL, n = 5 })
				S.hit(u, P, Rz + 0.5, 6 * k, { knock = 25, stun = 0.4, fx = item.fx, bag = w })
				local sprout = S.part({ size = Vector3.new(0.3, 0.1, 0.3), color = GRASS, mat = "Grass", life = 1 })
				S.anim(0.3, function(a)
					if sprout.Parent then
						sprout.Size = Vector3.new(0.3, 1.5 * a + 0.1, 0.3)
						sprout.CFrame = CFrame.new(P + UP * (1.05 + 0.75 * a))
					end
				end)
				S.say(sprout, "SEMINATO!", GRASS, 0.8)
			end },
			{ 2.1, function()
				if clod then
					S.fade(clod, 0.3)
					S.fade(grass, 0.3)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			flip(ps, item, w)
		end,
	}
end
