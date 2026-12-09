-- ANELLO DEL POTERE (stella H, potenziamento): i colpi quasi doppi restano. In piu' l'anello ti scivola
-- dal dito, diventa grande come una ruota e, dopo che a terra si accende la sua corsia, ROTOLA verso il
-- nemico travolgendo chi incontra. Arrivato si abbatte su un fianco attorno a lui e gira come una moneta
-- che sta per fermarsi, "UONG... UONG... UONG..." (cerchio d'avviso), finche' non sbatte a terra:
-- "TLANG!", un'onda d'oro che stordisce. Poi rimpicciolisce e torna al tuo dito.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(245, 195, 60)
	local N = 10

	local function wheel(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local gold = item.colors[1] or GOLD
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(255, 120, 40))
		local Rr = 2.8 * math.clamp(item.size or 1, 0.8, 1.4)
		local segs = {}
		for i = 1, N do
			segs[i] = S.part({ size = Vector3.new(0.7, 1.9 * Rr * math.pi / N, 0.7), color = gold, mat = "Metal", life = 4 })
		end
		local function put(cf)
			for i = 1, N do
				if segs[i].Parent then
					segs[i].CFrame = cf * CFrame.Angles(0, 0, i * 2 * math.pi / N) * CFrame.new(Rr, 0, 0)
				end
			end
		end
		local A = G.pos(u)
		local e = S.enemy(u, 45)
		local d = e and G.flatDir(A, G.pos(e)) or S.dir(u)
		local P = S.ground(e and G.pos(e) or (A + d * 16))
		local A0 = S.ground(A + d * 2)
		local perp = Vector3.new(-d.Z, 0, d.X)
		local len = (Vector3.new(P.X - A0.X, 0, P.Z - A0.Z)).Magnitude
		S.say(u.model, "ROTOLA!", gold, 0.8)
		S.part({ size = Vector3.new(1.2, 0.08, len), cf = S.face(A0 + d * len / 2 + UP * 0.1, d), color = c, neon = true, transp = 0.5, life = 1.3 })
		S.warn(P, Rr + 2, 1.3, c)
		local seen, spin, prev = {}, 0, nil
		S.anim(1.3, function(a, dt)
			if a < 0.4 then
				local g = a / 0.4
				put(CFrame.lookAt(A0 + UP * (Rr * g + 0.3), A0 + UP * (Rr * g + 0.3) + perp) * CFrame.Angles(0, 0, g * 6))
				return
			end
			local b = (a - 0.4) / 0.6
			local C = A0:Lerp(P, b) + UP * (Rr + 0.3)
			spin = spin - dt * 14
			put(CFrame.lookAt(C, C + perp) * CFrame.Angles(0, 0, spin))
			if prev and u.alive then
				S.sweep(u, prev, C, Rr * 0.6, 5 * k, { knock = 25, fx = item.fx, bag = bag }, seen)
			end
			prev = C
		end, function()
			if not u.alive then
				return
			end
			S.say(P + UP * 3, "UONG... UONG...", gold, 1)
			S.warn(P, Rr + 2, 1, gold)
			S.anim(1, function(a)
				local alpha = math.rad(90) * (1 - a) * (1 - a)
				local phi = a * 18
				local axis = Vector3.new(math.cos(phi) * d.X - math.sin(phi) * perp.X, 0, math.cos(phi) * d.Z - math.sin(phi) * perp.Z)
				local C = P + UP * (Rr * math.sin(alpha) + 0.4)
				put(CFrame.new(C) * CFrame.fromAxisAngle(axis.Unit, alpha) * CFrame.Angles(math.pi / 2, 0, 0))
			end, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "TLANG!", c = gold, size = 1.2 })
				S.fx("nova", { c = gold, pos = P, r = Rr + 2 })
				S.hit(u, P, Rr + 2, 9 * k, { knock = 30, stun = 0.7, fx = item.fx, bag = bag })
				local start = P + UP * 0.4
				S.anim(0.6, function(a)
					local C = start:Lerp(G.pos(u) + UP * 2, a) + UP * (4 * a * (1 - a) * 4)
					local s = 1 - a * 0.85
					for i = 1, N do
						if segs[i].Parent then
							segs[i].CFrame = CFrame.new(C) * CFrame.Angles(0, a * 8 + i * 2 * math.pi / N, 0) * CFrame.new(Rr * s, 0, 0)
						end
					end
				end, function()
					for i = 1, N do
						S.remove(segs[i])
					end
					if u.alive then
						S.show("sparkle", u, { c = gold, n = 8 })
					end
				end)
			end)
		end)
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			wheel(ps, item)
		end,
	}
end
