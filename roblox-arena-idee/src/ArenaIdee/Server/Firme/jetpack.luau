-- JETPACK (stella C, potere): il volo normale resta. Il jetpack si accende con un ruggito ("VROOOM!")
-- e sotto di te scende una colonna di fiamma: per terra si vede il cerchio arancione che ti segue e
-- chi ci resta sotto si scotta. Sul jetpack c'e' la lancetta del carburante (barra "BENZINA"). Finale:
-- quando la benzina finisce il jetpack tossisce "COF COF!", si stacca dalla schiena e, impazzito, fa
-- un giro in aria e piomba sul nemico piu' vicino (cerchio d'avviso) esplodendo: "VAI, ZAINO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FIRE = Color3.fromRGB(255, 140, 40)

	local function burn(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[2] or FIRE)
		local time = math.clamp((item.p and item.p.time) or 5, 3, 7)
		S.say(u.model, "VROOOM!", c, 0.9)
		S.show("meter", u, { tx = "BENZINA", c = c, dur = time })

		-- colonna di fuoco + cerchio che ti segue (chi ci sta sotto da 0,5 s si scotta)
		local flame = S.part({ size = Vector3.new(1, 4, 1), shape = "Cylinder", color = c, neon = true, transp = 0.35, life = time + 0.5 })
		local ring = S.part({ size = Vector3.new(0.2, 6, 6), shape = "Cylinder", color = c, neon = true, transp = 0.7, life = time + 0.5 })
		local under = {}
		local tick = 0
		S.loop(function(dt, t)
			if not (u.alive and u.root and flame.Parent) or t > time then
				S.remove(flame)
				S.remove(ring)
				return false
			end
			local p = G.pos(u)
			local g = S.ground(p)
			local hgt = math.max(1, p.Y - g.Y)
			flame.Size = Vector3.new(hgt, 0.8 + math.sin(t * 25) * 0.2, 0.8 + math.sin(t * 25) * 0.2)
			flame.CFrame = CFrame.new((p + g) / 2) * CFrame.Angles(0, 0, math.pi / 2)
			ring.CFrame = CFrame.new(g + UP * 0.1) * CFrame.Angles(0, t * 3, math.pi / 2)
			if t >= tick then
				tick = t + 0.5
				local list = G.targets(u.team, g, 3)
				for i = 1, #list do
					local o = list[i].u
					under[o] = (under[o] or 0) + 1
					-- secondo mezzo secondo sotto la colonna: scotta
					if under[o] >= 2 then
						S.hitOne(u, o, 3 * k, { knock = 10, burn = 1.5, bag = bag })
					end
				end
				S.fx("poof", { pos = g, r = 1.5, c = c })
			end
			return true
		end, time + 1)

		-- finale: lo zaino impazzito
		S.seq({
			{ time - 0.6, function()
				if u.alive then
					S.say(u.model, "COF COF!", Color3.fromRGB(120, 120, 120), 0.8)
					S.show("smoke", u, { c = Color3.fromRGB(70, 70, 70), n = 5 })
				end
			end },
			{ time, function()
				if not (u.alive and u.root) then
					return
				end
				local from = G.pos(u) + UP * 1.5 - S.dir(u, ps.aim) * 1.2
				local e = S.enemy(u, 40)
				local land = e and S.ground(G.pos(e)) or S.front(u, 14, ps.aim)
				local pack = S.prop("jetpack", "jetpack", item.colors, 2)
				S.say(u.model, "VAI, ZAINO!", c, 1)
				S.warn(land, 5, 1.1, c)
				local top = (from + land) / 2 + UP * 12
				S.fly(pack, from, top, 0.5, 2, function()
					if not pack.Parent then
						return
					end
					S.spin(pack, 1, 0.3, "x")
					G.after(0.3, function()
						if not pack.Parent then
							return
						end
						S.fly(pack, top, land + UP, 0.3, 0, function()
							S.remove(pack)
							if u.alive then
								S.boom(u, land, 5, 10 * k, { fx = item.fx, knock = 55, c = c, bag = bag })
								S.show("label", land + UP * 4, { tx = "KABOOM!", c = c })
							end
						end)
					end, "zaino")
				end, 1)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			burn(ps, item)
		end,
	}
end
