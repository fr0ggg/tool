-- ANALISI GRAMMATICALE (stella P, melee): le sberle di grammatica che smontano pezzo per pezzo restano. Al
-- primo colpo e poi ogni quattro il nemico diventa la frase da analizzare, e ogni complemento fa proprio
-- quello che dice: "STATO IN LUOGO!" quattro paletti gli si piantano attorno e lo tengono fermo; "MOTO A
-- LUOGO!" una freccia gigante per terra lo trascina fino alla punta; "MOTO DA LUOGO!" e da li' una molla lo
-- sbalza via in aria. Ogni complemento ha il suo cerchio o la sua freccia d'avviso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)

	local function analyse(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 30)
		if not e then
			return
		end
		w.anT = G.now() + 3.2
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or Color3.fromRGB(220, 50, 50)
		local cP = item.colors[2] or Color3.fromRGB(245, 236, 205)
		local cB = Color3.fromRGB(60, 110, 230)
		local cG = G.fxColor(item.fx, Color3.fromRGB(70, 190, 90))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		if math.random() < 0.5 then
			side = -side
		end
		local Q = P + side * 7
		S.warn(P, 2.6, 0.55, cR)
		local posts = {}
		for i = 1, 4 do
			local a = (i - 0.5) * math.pi / 2
			posts[i] = S.part({ size = Vector3.new(0.5, 3, 0.5), color = cR, life = 2, cf = CFrame.new(P - UP * 20) })
			posts[i]:SetAttribute("off", Vector3.new(math.cos(a), 0, math.sin(a)) * 2.2)
		end
		S.seq({
			-- STATO IN LUOGO: i paletti cadono attorno
			{ 0.3, function()
				for i = 1, 4 do
					local p = posts[i]
					local to = P + p:GetAttribute("off") + UP * 1.5
					S.fly(p, to + UP * 12, to, 0.25, 0)
				end
			end },
			{ 0.55, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "STATO IN LUOGO!", c = cR, size = 1 })
				S.hit(u, P, 2.6, 3 * k, { knock = 0, stun = 0.6, fx = item.fx, bag = bag })
			end },
			-- MOTO A LUOGO: la freccia trasparente avvisa, poi trascina
			{ 0.7, function()
				local m = P + side * 3 + UP * 0.12
				local shaft = S.part({ size = Vector3.new(1.4, 0.12, 6), color = cB, neon = true, transp = 0.6, life = 1.6, cf = CFrame.lookAt(m, m + side) })
				local hm = Q - side * 0.6 + UP * 0.12
				local head = S.part({ shape = "Wedge", size = Vector3.new(0.12, 2.6, 2.4), color = cB, neon = true, transp = 0.6, life = 1.6,
					cf = CFrame.lookAt(hm, hm + side) * CFrame.Angles(0, 0, math.pi / 2) })
				G.after(0.55, function()
					shaft.Transparency = 0
					head.Transparency = 0
				end, "analisi freccia")
			end },
			{ 1.25, function()
				if not u.alive then
					return
				end
				S.show("label", P + side * 3 + UP * 6, { tx = "MOTO A LUOGO!", c = cB, size = 1 })
				for i = 1, 4 do
					local p = posts[i]
					if p.Parent then
						S.fly(p, p.Position, S.ground(p.Position + side * 4 + d * ((i % 2 == 0) and 3 or -3)) + UP, 0.4, 3, function()
							S.fade(p, 0.2)
						end, 1)
					end
				end
				S.sweep(u, P - side * 1.5, P + side * 0.5, 2.8, 3 * k, { knock = 30, fx = item.fx, bag = bag })
				S.warn(Q, 3.4, 0.75, cG)
			end },
			-- MOTO DA LUOGO: la molla sbalza via dalla punta
			{ 2.0, function()
				if not u.alive then
					return
				end
				local plate = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 3.4, 3.4), color = cG, life = 1, cf = CFrame.new(Q) * CFrame.Angles(0, 0, math.pi / 2) })
				local coil = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 2, 2), color = cP, mat = "Metal", life = 1, cf = CFrame.new(Q) * CFrame.Angles(0, 0, math.pi / 2) })
				S.anim(0.2, function(a)
					local h = 4 * S.ease.back(a)
					if plate.Parent then
						plate.CFrame = CFrame.new(Q + UP * (0.2 + h)) * CFrame.Angles(0, 0, math.pi / 2)
						coil.Size = Vector3.new(math.max(0.3, h), 2, 2)
						coil.CFrame = CFrame.new(Q + UP * (h / 2)) * CFrame.Angles(0, 0, math.pi / 2)
					end
				end, function()
					S.fade(plate, 0.5)
					S.fade(coil, 0.5)
				end)
				S.show("label", Q + UP * 7, { tx = "MOTO DA LUOGO!", c = cG, size = 1.2 })
				S.say(Q + UP * 4, "BOING!", cP, 0.5)
				S.hit(u, Q, 3.4, 7 * k, { knock = 10, up = 26, fx = item.fx, bag = bag })
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.anT or 0) then
				return
			end
			analyse(ps, item, w)
		end,
	}
end
