-- FOGLIA (stella J, shoot): le foglie affilate volano come sempre. Al primo tiro e poi ogni quattro, sopra
-- il nemico si stacca una FOGLIA SECCA gigante che scende dondolando come fanno le foglie vere: a destra,
-- "FIUUU...", a sinistra, "FIUUU...", sempre piu' giu', mentre a terra si accende la striscia dove dondola.
-- Al terzo dondolo si posa proprio su di lui: "CRUNCH!", e si sbriciola in mille pezzetti croccanti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DRY = Color3.fromRGB(205, 120, 45)
	local VEIN = Color3.fromRGB(130, 70, 30)

	local function fall(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local dry = item.colors[1] or DRY
		local c = G.fxColor(item.fx, dry)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local T = 1.7
		local leaf = S.part({ size = Vector3.new(4.5, 0.2, 3), color = dry, mat = "Fabric", life = T + 0.4 })
		local vein = S.part({ size = Vector3.new(4.5, 0.3, 0.2), color = VEIN, life = T + 0.4 })
		local stalk = S.part({ size = Vector3.new(1, 0.25, 0.25), color = VEIN, life = T + 0.4 })
		-- la striscia d'avviso dove la foglia dondola
		S.part({ size = Vector3.new(11, 0.1, 2.6), color = c, neon = true, transp = 0.55, life = T, cf = CFrame.lookAt(P + UP * 0.08, P + UP * 0.08 + d) })
		S.say(u.model, "FRUSC FRUSC...", c, 0.7)
		local said = 0
		S.anim(T, function(a)
			if not leaf.Parent then
				return
			end
			-- dondolo: oscilla di lato, scende, e si inclina verso il centro dell'arco
			local sw = math.sin(a * math.pi * 3)
			local h = 1.2 + 12 * (1 - a) + 1.3 * math.abs(sw) * (1 - a)
			local pos = P + side * (4.5 * sw * (1 - a * 0.8)) + UP * h
			local cf = CFrame.lookAt(pos, pos + d) * CFrame.Angles(0, 0, -sw * 0.6)
			leaf.CFrame = cf
			vein.CFrame = cf * CFrame.new(0, 0.05, 0)
			stalk.CFrame = cf * CFrame.new(2.7, 0, 0)
			local n = math.floor(a * 3)
			if n > said and n < 3 then
				said = n
				S.say(pos + UP * 2, "FIUUU...", dry, 0.4)
			end
		end, function()
			S.remove(vein)
			S.remove(stalk)
			S.remove(leaf)
			if not u.alive then
				return
			end
			S.show("label", P + UP * 5, { tx = "CRUNCH!", c = dry, size = 1.3 })
			S.show("props", P + UP, { c = dry, c2 = VEIN, n = 12, mode = "wedge", size = 0.5 })
			S.fx("poof", { c = dry, pos = P + UP * 0.5, r = 3.5 })
			S.hit(u, P, 3.8, 7 * k, { knock = 12, slow = 1.5, fx = item.fx, bag = w })
		end)
		-- il cerchio finale dove si posera'
		G.after(T - 0.7, function()
			if u.alive then
				S.warn(P, 3.8, 0.7, c)
			end
		end, "foglia")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			fall(ps, item, w)
		end,
	}
end
