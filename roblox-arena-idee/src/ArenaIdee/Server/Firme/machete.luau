-- MACHETE (stella E, arma): i fendenti normali restano. Al primo colpo e poi ogni 4 apri il SENTIERO:
-- davanti a te spuntano dal terreno liane e foglie lungo una striscia segnata a terra ("SENTIERO!").
-- Mezzo secondo dopo scatti in avanti menando il machete a destra e a sinistra: le liane si tagliano
-- a meta' e volano via insieme ai nemici ("ZAC! ZAC!"). Resta un sentiero d'erba tagliata: finche'
-- ci corri sopra vai piu' veloce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local VINE = Color3.fromRGB(60, 140, 50)
	local LEAF = Color3.fromRGB(110, 200, 70)
	local GRASS = Color3.fromRGB(170, 220, 110)
	local N = 5

	local function path(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, VINE)
		local e = S.enemy(u, 18)
		local dir = e and G.flatDir(G.pos(u), G.pos(e)) or S.dir(u, ps.aim)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local L = 14 * math.clamp(item.size or 1, 0.8, 1.4)
		local a0 = S.ground(G.pos(u))
		local b0 = S.ground(a0 + dir * L)
		item.ready = math.max(item.ready or 0, G.now() + 1.5)
		-- 1) le liane spuntano lungo la striscia (l'avviso)
		local vines = {}
		for i = 1, N do
			local p = S.ground(a0 + dir * (L * i / (N + 1)) + side * ((i % 2 == 0) and 1.3 or -1.3))
			local v = S.part({ shape = "Cylinder", size = Vector3.new(4, 0.5, 0.5), color = c, mat = "Grass", life = 2.5 })
			local leaf = S.part({ size = Vector3.new(1.4, 0.1, 0.8), color = LEAF, mat = "Grass", life = 2.5 })
			vines[i] = { v = v, leaf = leaf, p = p }
			S.anim(0.3, function(a)
				local hgt = 4 * S.ease.back(a)
				v.CFrame = CFrame.new(p + UP * (hgt / 2 - 2 + 2 * a)) * CFrame.Angles(0, 0, math.pi / 2)
				leaf.CFrame = CFrame.new(p + UP * (hgt - 0.2)) * CFrame.Angles(0, i, 0.3)
			end)
		end
		for i = 1, 3 do
			S.warn(S.ground(a0 + dir * (L * i / 4)), 3, 0.6, c)
		end
		S.say(u.model, "SENTIERO!", c, 0.8)
		-- 2) scatto e due fendenti
		G.after(0.6, function()
			if not (u.alive and u.root) then
				return
			end
			G.motion(u, "dash", dir * (L / 0.4) + UP * 4, 0.4)
			for s = 1, 2 do
				G.after((s - 1) * 0.2, function()
					if not u.alive then
						return
					end
					S.fx("swing", { arc = 140, c = LEAF, model = u.model, n = 1, reach = 5, spin = (s == 1) and 1 or -1 })
					S.line(u, a0 + UP * 2, b0 + UP * 2, 3, 5 * k, { knock = 15, slow = 1, fx = item.fx, bag = w })
					S.show("label", a0 + dir * (L * (0.4 + s * 0.2)) + UP * 4, { tx = "ZAC!", c = GRASS, size = 0.9 })
				end, "machete")
			end
			-- le liane si tagliano a meta' e volano via
			for i = 1, N do
				local vn = vines[i]
				G.after(0.4 * i / N, function()
					if vn.leaf.Parent then
						local from = vn.leaf.Position
						S.fly(vn.leaf, from, S.ground(from + side * ((i % 2 == 0) and 4 or -4)) + UP * 0.2, 0.5, 3, function()
							S.fade(vn.leaf, 0.6)
						end, 2)
					end
					if vn.v.Parent then
						vn.v.Size = Vector3.new(1.5, 0.5, 0.5)
						vn.v.CFrame = CFrame.new(vn.p + UP * 0.75) * CFrame.Angles(0, 0, math.pi / 2)
						S.fade(vn.v, 1)
					end
				end, "machete")
			end
			-- 3) il sentiero d'erba tagliata: chi l'ha aperto ci corre sopra piu' veloce
			S.part({ size = Vector3.new(3, 0.06, L), cf = CFrame.lookAt((a0 + b0) / 2 + UP * 0.05, b0 + UP * 0.05), color = GRASS, mat = "Grass", life = 4.5 })
			local said = false
			local tick = 0
			S.loop(function(dt, t)
				if t > 4.3 or not u.alive then
					return false
				end
				tick = tick + dt
				if tick >= 0.4 then
					tick = 0
					if G.hitDist(u, a0 + UP * 2, b0 + UP * 2) <= 3 then
						G.buff(u, "speed", 1.4, 0.6)
						if not said then
							said = true
							S.show("label", G.pos(u) + UP * 4, { tx = "VIA LIBERA!", c = GRASS, size = 0.8 })
						end
					end
				end
				return true
			end, 4.5)
		end, "machete")
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return false
			end
			return path(ps, item, w)
		end,
	}
end
