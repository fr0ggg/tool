-- CALCIO (stella C, arma): i calci normali restano. Al primo calcio e poi ogni 3, il CALCIO ROTANTE: la
-- scarpa ti gira attorno alle caviglie sempre piu' veloce ("GIRA... GIRA...") mentre a terra si accende il
-- cerchio; poi giri su te stesso e parte un mulinello d'aria a quattro anelli che spinge via tutti in
-- cerchio ("SWOOSH!"). Finale buffo: la scarpa ti scappa dal piede ("OPS!"), vola sul nemico piu' vicino
-- (cerchio sotto di lui) e gli rimbalza in testa: "TOC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WIND = Color3.fromRGB(230, 245, 255)

	local function spinKick(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(80, 140, 255))
		local R = 8 * math.clamp(item.size or 1, 0.8, 1.5)
		local shoe = S.prop("shoe", "sneaker", { item.colors[1], item.colors[2], item.colors[3] }, 1.2)
		S.remove(shoe, 3)
		S.say(u.model, "GIRA... GIRA...", c, 0.6)
		S.warn(S.ground(G.pos(u)), R, 0.6, c)
		-- 1) la scarpa gira attorno alle caviglie, sempre piu' veloce
		local ang = 0
		S.anim(0.6, function(a, dt)
			if not (shoe.Parent and u.alive and u.root) then
				return
			end
			ang = ang + dt * (6 + 30 * a)
			local p = u.root.Position + Vector3.new(math.cos(ang) * 2.2, -1.8, math.sin(ang) * 2.2)
			S.place(shoe, CFrame.lookAt(p, p + Vector3.new(-math.sin(ang), 0, math.cos(ang))))
		end)
		S.seq({
			-- 2) il mulinello
			{ 0.6, function()
				if not (u.alive and u.root) then
					return
				end
				local center = S.ground(G.pos(u))
				S.fx("swing", { model = u.model, arc = 360, spin = true, c = WIND, reach = R })
				S.show("label", center + UP * 5, { tx = "SWOOSH!", c = c })
				local rings = {}
				for i = 1, 4 do
					rings[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 2, 2), color = WIND, transp = 0.4, life = 0.7 })
				end
				S.anim(0.45, function(a)
					for i = 1, 4 do
						if rings[i].Parent then
							local r = 2 + (R * 2 - 2) * math.min(1, a * (1 + i * 0.15))
							rings[i].Size = Vector3.new(0.2, r, r)
							rings[i].Transparency = 0.4 + 0.6 * a
							rings[i].CFrame = CFrame.new(center + UP * (0.5 + i * 0.6)) * CFrame.Angles(0, a * 8 * i, math.pi / 2)
						end
					end
				end, function()
					for i = 1, 4 do
						S.remove(rings[i])
					end
				end)
				S.hit(u, center, R, 8 * k, { knock = 70, fx = item.fx, bag = w })
			end },
			-- 3) la scarpa scappa e vola in testa al nemico
			{ 1.05, function()
				if not (u.alive and shoe.Parent) then
					S.remove(shoe)
					return
				end
				local e = S.enemy(u, 25)
				local land = e and S.ground(G.pos(e)) or S.front(u, 10)
				S.say(u.model, "OPS!", c, 0.6)
				S.warn(land, 2.5, 0.6, c)
				local from = S.cf(shoe).Position
				S.fly(shoe, from, land + UP * 3, 0.6, 6, function()
					if not u.alive then
						S.remove(shoe)
						return
					end
					S.show("label", land + UP * 4, { tx = "TOC!", c = c, dur = 0.7 })
					S.hit(u, land, 2.5, 5 * k, { knock = 10, stun = 0.6, bag = w })
					S.fly(shoe, land + UP * 3, land + Vector3.new(1.5, 0.3, 1.5), 0.4, 3, function()
						S.fade(shoe, 0.4)
					end, 1)
				end, 2)
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return false
			end
			return spinKick(ps, item, w)
		end,
	}
end
