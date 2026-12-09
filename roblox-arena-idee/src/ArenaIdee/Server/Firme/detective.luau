-- DETECTIVE (stella D, arma): il raggio della lente resta. Dopo il colpo una lente gigante resta sospesa
-- sopra il nemico e lo segue ("?!": si sente osservato): ovunque cammini lascia impronte luminose per
-- terra. Dopo tre secondi "CASO RISOLTO!": le impronte si accendono una dopo l'altra (un cerchio su
-- ognuna: l'avviso) e scoppiano in fila, "!"; l'ultimo cerchio e' sul colpevole: "COLPEVOLE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLOW = Color3.fromRGB(255, 220, 90)
	local BRASS = Color3.fromRGB(190, 140, 60)

	local function inspect(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		if w.caseUntil and G.now() < w.caseUntil then
			return
		end
		local t = S.enemy(u, 45)
		if not t then
			return
		end
		w.caseUntil = G.now() + 4.5
		local k = S.mul(item)
		local c = G.fxColor(item.fx, GLOW)
		local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 4, 4), color = item.colors[1] or BRASS, mat = "Metal", life = 3.4 })
		local glass = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 3.6, 3.6), color = Color3.fromRGB(200, 235, 255), transp = 0.6, life = 3.4 })
		S.say(u.model, "UN INDIZIO...", c, 1)
		S.show("label", t, { tx = "?!", c = c })
		local prints = {}
		local nextT, side = 0.2, 1
		S.loop(function(dt, tt)
			if tt > 3 or not (u.alive and t.alive) then
				S.remove(ring)
				S.remove(glass)
				return false
			end
			local tp = G.pos(t)
			local cf = CFrame.new(tp + UP * 6) * CFrame.Angles(0, tt * 2, math.rad(70))
			ring.CFrame = cf
			glass.CFrame = cf
			if tt >= nextT and #prints < 6 then
				nextT = tt + 0.45
				side = -side
				local g = S.ground(tp) + Vector3.new(side * 0.5, 0.06, 0)
				prints[#prints + 1] = S.part({ size = Vector3.new(0.9, 0.08, 1.5), cf = CFrame.new(g) * CFrame.Angles(0, tt, 0), color = c, transp = 0.5, life = 5.5 })
			end
			return true
		end, 4)
		G.after(3, function()
			if not u.alive then
				return
			end
			S.say(u.model, "CASO RISOLTO!", c, 1.2)
			for i = 1, #prints do
				local fp = prints[i]
				G.after((i - 1) * 0.15, function()
					if not fp.Parent then
						return
					end
					fp.Material = Enum.Material.Neon
					fp.Transparency = 0
					S.warn(fp.Position, 2.8, 0.6, c)
					G.after(0.6, function()
						if not (fp.Parent and u.alive) then
							return
						end
						S.fx("pop", { pos = fp.Position, r = 2.5, c = c })
						S.show("label", fp.Position + UP * 3, { tx = "!", c = c, size = 0.6 })
						S.hit(u, fp.Position, 2.8, 3.5 * k, { knock = 20, fx = item.fx, bag = w })
						S.remove(fp)
					end, "impronta")
				end, "impronta")
			end
			-- il colpevole: dove si trova adesso
			if t.alive then
				local guilty = S.ground(G.pos(t))
				local at = #prints * 0.15 + 0.3
				S.warn(guilty, 3.5, at + 0.6, c)
				G.after(at + 0.6, function()
					if not u.alive then
						return
					end
					S.show("label", guilty + UP * 4, { tx = "COLPEVOLE!", c = c })
					S.fx("blast", { pos = guilty, r = 3.5, c = c })
					S.hit(u, guilty, 3.5, 6 * k, { knock = 35, stun = 0.5, fx = item.fx, bag = w })
				end, "colpevole")
			end
		end, "caso")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w then
				return
			end
			inspect(ps, item, w)
		end,
	}
end
