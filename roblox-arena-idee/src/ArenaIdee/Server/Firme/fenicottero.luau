-- FENICOTTERO (stella D, arma): le mazzate normali restano. Al primo colpo e poi ogni quarto, accanto a
-- te atterra un fenicottero gigante che si mette IN EQUILIBRIO SU UNA ZAMPA e dondola ("SU UNA
-- ZAMPA!"). Attorno a te si accende il cerchio rosa: i nemici dentro, incantati, provano a imitarlo
-- ("COSI'?") e barcollano. Poi PIROETTA: il fenicottero gira attorno a te come una ballerina e col collo
-- lungo spazza via tutti, tra una pioggia di piume rosa.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 130, 170)
	local FEATHER = Color3.fromRGB(255, 190, 210)

	local function ballet(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or PINK)
		local reach = 9
		item.ready = math.max(item.ready or 0, G.now() + 1.8)
		local at = S.ground(G.pos(u))
		local dir = S.dir(u, ps.aim)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local bird = S.model(item, { height = 5 })
		S.remove(bird, 3)
		local spot = at + side * 3.5
		S.place(bird, S.face(spot, dir))
		S.fx("spawn", { c = c, pos = spot, r = 3 })
		S.say(bird, "SU UNA ZAMPA!", FEATHER, 0.9)
		S.warn(at, reach, 0.9, c)
		-- dondola in equilibrio
		S.anim(0.85, function(a)
			if bird.Parent then
				S.place(bird, S.face(spot, dir) * CFrame.Angles(0, 0, math.sin(a * math.pi * 4) * 0.25))
			end
		end)
		S.seq({
			-- i nemici provano a imitarlo e barcollano (niente danni)
			{ 0.25, function()
				for _, e in ipairs(S.targets(u.team, at, reach)) do
					S.status(e.u, "confuse", 1, 1, u)
					S.say(G.pos(e.u) + UP * 3, "COSI'?", FEATHER, 0.8)
				end
			end },
			-- la piroetta: il fenicottero gira attorno a te e spazza col collo
			{ 0.9, function()
				if not (u.alive and u.root) then
					return
				end
				local center = at -- il cerchio d'avviso resta dov'era
				S.say(u.model, "PIROETTA!", c, 0.7)
				S.fx("swing", { model = u.model, c = c, arc = 360, reach = reach, n = 1, spin = true })
				local a0 = math.atan2(side.Z, side.X)
				S.anim(0.5, function(a)
					if bird.Parent then
						local ang = a0 + a * math.pi * 2
						local p = center + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 4
						local tang = Vector3.new(-math.sin(ang), 0, math.cos(ang))
						S.place(bird, S.face(p, tang) * CFrame.Angles(0, 0, -0.35))
					end
				end, function()
					if bird.Parent then
						S.fade(bird, 0.5)
					end
				end)
				S.hit(u, center, reach, 10 * k, { knock = 55, fx = item.fx, bag = w })
				S.show("props", center + UP * 2, { c = FEATHER, n = 10, mode = "wedge" })
				S.show("ring", center, { c = c, r = reach, n = 1 })
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return false
			end
			return ballet(ps, item, w)
		end,
	}
end
