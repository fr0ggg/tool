-- GIRAFRITTATA (stella I, melee): le palettate normali restano. Al primo colpo e poi ogni quarto, sotto il
-- nemico sfrigola una pozza d'olio dorata ("SFRIII..."): una spatola gigante con le fessure scivola di lato
-- sotto i suoi piedi e "OPLA'!" lo gira in aria come una frittata. Mentre ricade si segna il punto
-- d'arrivo e la spatola gli piomba sopra di piatto: "SPLAT! COTTA!", con schizzi gialli tutt'intorno.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local OIL = Color3.fromRGB(240, 200, 70)
	local EGG = Color3.fromRGB(255, 225, 90)

	local function flip(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local cH = item.colors[1] or Color3.fromRGB(30, 30, 30)
		local cB = item.colors[2] or Color3.fromRGB(190, 195, 205)
		local c = G.fxColor(item.fx, OIL)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.5 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local Wb, L = 3.6 * sz, 4.6 * sz
		-- la pozza d'olio che sfrigola (e' anche l'avviso)
		local oil = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 7 * sz, 7 * sz), cf = CFrame.new(P + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2), color = c, mat = "Glass", transp = 0.35, life = 3 })
		S.warn(P, 3.2 * sz, 0.9, c)
		S.say(oil, "SFRIII...", c, 0.8)
		S.show("sparkle", P + UP, { c = OIL, n = 6 })
		-- la spatola: lama, tre fessure e manico
		local blade = S.part({ size = Vector3.new(Wb, 0.25, L), color = cB, mat = "Metal", life = 3 })
		local slots = {}
		for i = 1, 3 do
			slots[i] = S.part({ size = Vector3.new(0.3, 0.3, L * 0.6), color = Color3.fromRGB(40, 40, 45), life = 3 })
		end
		local handle = S.part({ shape = "Cylinder", size = Vector3.new(6 * sz, 0.6, 0.6), color = cH, mat = "Wood", life = 3 })
		local function put(pos, dir, pitch)
			if not blade.Parent then
				return
			end
			local cf = S.face(pos, dir) * CFrame.Angles(pitch, 0, 0)
			blade.CFrame = cf
			for i = 1, 3 do
				slots[i].CFrame = cf * CFrame.new((i - 2) * Wb * 0.25, 0, -0.3)
			end
			handle.CFrame = cf * CFrame.new(0, 0.5, L / 2 + 3 * sz) * CFrame.Angles(0.15, math.pi / 2, 0)
		end
		local A = P + side * (L + 6) + UP * 0.3
		local B = P + UP * 0.3
		put(A, -side, 0)
		S.seq({
			-- scivola sotto i piedi
			{ 0.5, function()
				S.anim(0.35, function(a)
					put(A:Lerp(B, S.ease.out(a)), -side, 0)
				end)
			end },
			-- OPLA': la lama scatta in su e lo gira
			{ 0.9, function()
				if not u.alive then
					return
				end
				S.anim(0.25, function(a)
					put(B + UP * 2.5 * a, -side, -1.3 * S.ease.out(a))
				end)
				S.show("label", P + UP * 6, { tx = "OPLA'!", c = EGG, size = 1.2 })
				S.hit(u, P, 3.2 * sz, 7 * k, { knock = 0, up = 45, fx = item.fx, bag = w })
				S.warn(P, 3.6 * sz, 0.8, c)
			end },
			-- la spatola sale sopra il punto d'arrivo
			{ 1.2, function()
				S.anim(0.4, function(a)
					put(B + UP * (2.5 + 8 * a), d, -1.3 + 1.3 * a)
				end)
				S.say(blade, "E GIRA!", cB, 0.6)
			end },
			-- SPLAT: cala di piatto
			{ 1.7, function()
				S.anim(0.18, function(a)
					put(B + UP * (10.5 * (1 - a * a)), d, 0)
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "SPLAT! COTTA!", c = EGG, size = 1.2 })
					S.show("props", P + UP, { mode = "ball", c = EGG, n = 10, size = 0.5 })
					S.fx("thud", { pos = P, r = 4 })
					S.hit(u, P, 3.6 * sz, 8 * k, { knock = 28, stun = 0.5, fx = item.fx, bag = w })
				end)
			end },
			{ 2.3, function()
				S.fade(blade, 0.4)
				S.fade(handle, 0.4)
				S.fade(oil, 0.4)
				for i = 1, 3 do
					S.fade(slots[i], 0.4)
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
