-- ORTICA (stella H, arma): le pizzicate veloci restano. Al primo colpo e poi ogni cinque, attorno ai piedi
-- del nemico spunta un cespuglio di ortiche (cerchio verde, "PIZZICA!"): chi ci sta dentro si riempie di
-- bolle rosse che si gonfiano a vista d'occhio. Poi le bolle si sgonfiano di colpo, "PFFF!", come un
-- palloncino lasciato andare: il nemico sbanda a zig-zag di qua e di la' tre volte.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(70, 150, 60)
	local BUMP = Color3.fromRGB(240, 70, 70)
	local NB = 5

	local function itch(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 22)
		if not e or (w.itchUntil and G.now() < w.itchUntil) then
			return
		end
		w.itchUntil = G.now() + 2.6
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or GREEN)
		local P = S.ground(G.pos(e))
		S.warn(P, 3, 0.6, c)
		S.say(u.model, "PIZZICA!", c, 0.7)
		-- il cespuglio spunta a corona
		for i = 1, 6 do
			local a = i * math.pi / 3
			local d = Vector3.new(math.cos(a), 0, math.sin(a))
			local q = S.ground(P + d * 2.2)
			local leaf = S.part({ shape = "Wedge", size = Vector3.new(0.3, 0.1, 0.8), cf = S.face(q, -d), color = item.colors[2] or c, mat = "Grass", life = 2 })
			S.anim(0.5, function(x)
				if leaf.Parent then
					local hh = 0.1 + 2.2 * S.ease.back(x)
					leaf.Size = Vector3.new(0.3, hh, 0.8)
					leaf.CFrame = S.face(q + UP * hh / 2, -d)
				end
			end)
			G.after(1.4, function()
				if leaf.Parent then
					S.fade(leaf, 0.5)
				end
			end, "ortiche")
		end
		G.after(0.6, function()
			if not u.alive then
				return
			end
			local _, list = S.hit(u, P, 3, 5 * k, { knock = 0, fx = item.fx, bag = w })
			local v = list and list[1] and list[1].u
			if not v then
				return
			end
			S.show("label", P + UP * 5, { tx = "BOLLE!", c = BUMP, size = 0.9 })
			-- le bolle rosse si gonfiano sul nemico
			local bumps = {}
			for i = 1, NB do
				bumps[i] = S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = BUMP, life = 2.4 })
			end
			local size = 0.3
			S.loop(function(dt, t)
				if not (v.alive and bumps[1].Parent) then
					return false
				end
				local vp = G.pos(v)
				for i = 1, NB do
					local a = i * 2.4 + t * 2
					if bumps[i].Parent then
						bumps[i].Size = Vector3.new(size, size, size)
						bumps[i].CFrame = CFrame.new(vp + Vector3.new(math.cos(a) * 1.1, (i % 3) * 0.9 - 0.6, math.sin(a) * 1.1))
					end
				end
				return t < 2.3
			end, 2.4)
			S.anim(0.8, function(a)
				size = 0.3 + 1.1 * S.ease.out(a)
			end)
			-- PFFF: tre sbandate a zig-zag
			for j = 1, 3 do
				G.after(0.8 + (j - 1) * 0.35, function()
					if not (v.alive and u.alive) then
						return
					end
					size = math.max(0.3, size - 0.35)
					local fwd = G.flatDir(G.pos(u), G.pos(v))
					local side = Vector3.new(-fwd.Z, 0, fwd.X) * ((j % 2 == 0) and -1 or 1)
					S.show("label", G.pos(v) + UP * 4, { tx = (j == 3) and "PFFFFF!" or "PFF!", c = BUMP, size = 0.6 + j * 0.15 })
					S.show("smoke", G.pos(v), { c = Color3.fromRGB(255, 200, 200), n = 3 })
					S.hitOne(u, v, 2 * k, { knock = 0, fx = item.fx, bag = w })
					G.knock(v, side * 38 + fwd * 12 + UP * 14)
				end, "pfff")
			end
		end, "ortica")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w then
				return
			end
			local n = w.n or 1
			if n == 1 or n % 5 == 0 then
				itch(ps, item, w)
			end
		end,
	}
end
