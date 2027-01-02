-- PISTONE (stella L, melee): il colpo di pistone che sbalza via resta. Al primo colpo e poi ogni quattro,
-- "PRESSIONE AL MASSIMO!": dal pavimento spuntano QUATTRO PISTONI in fila, da te fino al nemico, come i
-- cilindri di un motore. La fila si accende per terra (l'avviso), sbuffano vapore "PFFF..." e poi scattano
-- uno dopo l'altro verso l'alto, "PUM! PUM! PUM!", un'onda che corre fino a lui. L'ultimo, il piu' grosso,
-- "TUNK!", lo spara in aria. Poi i pistoni rientrano sibilando nel terreno.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(165, 170, 180)
	local IRON = Color3.fromRGB(80, 80, 90)
	local HOT = Color3.fromRGB(255, 120, 40)
	local VERT = CFrame.Angles(0, 0, math.pi / 2)

	local function engine(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		w.pistBusy = G.now() + 2.6
		local k = S.mul(item)
		local c1 = item.colors[1] or STEEL
		local c2 = item.colors[2] or IRON
		local c = G.fxColor(item.fx, HOT)
		local P = S.ground(G.pos(e))
		local A = S.ground(G.pos(u))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local dist = math.max(6, (P - A).Magnitude)
		local spots, rods = {}, {}
		for i = 1, 4 do
			spots[i] = S.ground(A + d * (dist * (i / 4)))
		end
		S.say(u.model, "PRESSIONE AL MASSIMO!", c, 0.9)
		S.part({ size = Vector3.new(2.2, 0.06, dist), color = c, neon = true, transp = 0.6, life = 1.4, cf = S.face(A + d * (dist / 2) + UP * 0.07, d) })
		S.warn(P, 3, 1.2, c)
		for i = 1, 4 do
			local big = (i == 4)
			local r = big and 2.6 or 1.8
			local G0 = spots[i]
			S.part({ shape = "Cylinder", size = Vector3.new(0.8, r * 1.3, r * 1.3), color = c2, mat = "Metal", life = 2.4, cf = CFrame.new(G0 + UP * 0.3) * VERT })
			local rod = S.part({ shape = "Cylinder", size = Vector3.new(4, r * 0.7, r * 0.7), color = c1, mat = "Metal", life = 2.4 })
			local cap = S.part({ size = Vector3.new(r * 1.2, 0.5, r * 1.2), color = c2, mat = "Metal", life = 2.4 })
			rods[i] = { rod = rod, cap = cap, h = 0, g = G0 }
		end
		S.loop(function()
			if not rods[1].rod.Parent then
				return false
			end
			for i = 1, 4 do
				local p = rods[i]
				p.rod.CFrame = CFrame.new(p.g + UP * (p.h - 1.4)) * VERT
				p.cap.CFrame = CFrame.new(p.g + UP * (p.h + 0.85))
			end
			return u.alive
		end, 2.4)
		-- i pistoni spuntano piano dal terreno
		S.anim(0.4, function(a)
			for i = 1, 4 do
				rods[i].h = -0.8 + 1 * a
			end
		end)
		S.show("smoke", spots[2], { c = Color3.fromRGB(235, 235, 240), n = 6 })
		S.say(spots[2] + UP * 4, "PFFF...", Color3.new(1, 1, 1), 0.6)
		for i = 1, 4 do
			G.after(1.2 + (i - 1) * 0.16, function()
				if not u.alive then
					return
				end
				local p = rods[i]
				local big = (i == 4)
				S.anim(0.08, function(a)
					p.h = 0.2 + (big and 4.5 or 3.2) * a
				end, function()
					S.anim(0.5, function(a)
						p.h = 0.2 + (big and 4.5 or 3.2) * (1 - a) - 1.2 * a
					end)
				end)
				S.show("label", p.g + UP * (big and 8 or 6), { tx = big and "TUNK!" or "PUM!", c = big and c or c1, size = big and 1.4 or 0.8 })
				if big then
					S.shake(p.g, 0.5)
					S.hit(u, p.g, 3, 9 * k, { knock = 10, up = 34, stun = 0.4, fx = item.fx, bag = w })
				else
					S.hit(u, p.g, 2, 3 * k, { knock = 4, up = 12, fx = item.fx, bag = w })
				end
			end, "pistone")
		end
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.pistBusy or 0) then
				return
			end
			engine(ps, item, w)
		end,
	}
end
