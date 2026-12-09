-- CALCIO ROTANTE (stella E, arma corpo a corpo): i calci normali restano. Al primo colpo e poi ogni tre
-- ti alzi da terra girando come un'elica ("TROTTOLA!") con la gamba tesa che disegna cerchi: sotto di te si
-- accende un anello e chi c'e' dentro viene spazzato via. Mentre ricadi davanti a te si accende la striscia
-- dell'ultimo calcio: atterri con un calcio in avanti che spinge lontano ("SBAM!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local DARK = Color3.fromRGB(30, 30, 35)

	local function spin(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or WHITE)
		local R = 8 * math.clamp(item.size or 1, 0.8, 1.4)
		local p0 = S.ground(G.pos(u))
		-- avviso: l'anello a terra (fermo) e il cerchio rosso
		local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.12, R * 2, R * 2), color = c, neon = true, transp = 0.6, life = 1.4,
			cf = CFrame.new(p0 + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2) })
		S.warn(p0, R, 0.6, c)
		S.say(u.model, "TROTTOLA!", c, 0.7)
		G.knock(u, UP * 38)
		-- la gamba tesa e la scarpa che girano attorno a te
		local leg = S.part({ size = Vector3.new(0.6, 0.6, 2.4), color = item.colors[1] or DARK, life = 1.3 })
		local shoe = S.model(item, { height = 1.2 })
		S.remove(shoe, 1.3)
		S.loop(function(dt, t)
			if t > 1.2 or not (u.alive and u.root and leg.Parent) then
				S.remove(leg)
				S.remove(shoe)
				return false
			end
			local spinA = t * 22
			local base = CFrame.new(G.pos(u)) * CFrame.Angles(0, spinA, 0)
			leg.CFrame = base * CFrame.new(0, -0.4, -1.6)
			if shoe.Parent then
				S.place(shoe, base * CFrame.new(0, -0.9, -3) * CFrame.Angles(0, math.pi, 0))
			end
			if ring.Parent then
				ring.Transparency = 0.6 - 0.3 * math.abs(math.sin(t * 12))
			end
			return true
		end, 1.4)
		local dir, from
		S.seq({
			{ 0.6, function()
				if not (u.alive and u.root) then
					return
				end
				S.fx("swing", { arc = 360, c = c, model = u.model, n = 2, reach = R, spin = true })
				S.show("ring", p0 + UP, { c = c, r = R })
				S.hit(u, p0, R, 6 * k, { knock = 45, fx = item.fx, bag = w })
				-- l'ultimo calcio: striscia ferma davanti
				dir = S.dir(u, ps.aim)
				from = S.ground(G.pos(u))
				S.part({ size = Vector3.new(3.5, 0.1, 16), color = c, neon = true, transp = 0.5, life = 0.6,
					cf = S.face(from + dir * 8 + UP * 0.1, dir) })
				S.warn(from + dir * 8, 4, 0.6, c)
			end },
			{ 1.2, function()
				if not (dir and u.alive and u.root) then
					return
				end
				S.remove(ring)
				S.fx("dash", { c = c, model = u.model })
				S.fx("cone", { c = c, dir = dir, from = from + UP * 2, range = 16 })
				local n = S.line(u, from + UP * 2, from + dir * 16 + UP * 2, 3.5, 8 * k, { knock = 90, up = 20, fx = item.fx, bag = w })
				S.show("label", from + dir * 6 + UP * 4, { tx = "SBAM!", c = c, size = n > 0 and 1.2 or 0.8 })
				S.shake(from, 0.8)
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if (w.n or 1) % 3 ~= 1 then
				return false
			end
			return spin(ps, item, w)
		end,
	}
end
