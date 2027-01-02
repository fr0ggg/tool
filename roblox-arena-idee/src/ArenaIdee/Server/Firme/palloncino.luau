-- PALLONCINO (stella C, potere): il volo normale resta. Sopra la tua testa spunta un palloncino legato
-- a un filo che si gonfia a scatti ("FFFSSS!", barra "ARIA"). Quando e' pieno lo lasci andare: vola
-- da solo sopra il nemico piu' vicino, si gonfia ancora tremando con un conto alla rovescia e un
-- cerchio a terra (l'avviso), poi "BANG!": scoppia con un'onda che stordisce e una pioggia di coriandoli.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STRING = Color3.fromRGB(240, 240, 240)
	local AIR = Color3.fromRGB(200, 235, 255)

	local function balloon(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = item.colors[1] or Color3.fromRGB(230, 40, 50)
		local cfx = G.fxColor(item.fx, c)
		local h = 2.6 * math.clamp(item.size or 1, 0.8, 1.6)
		local R = 7 * math.clamp(item.size or 1, 0.8, 1.5)

		local b = S.prop("toy", "balloon", { c, item.colors[2] or c }, h)
		S.remove(b, 7)
		local thread = S.part({ size = Vector3.new(0.08, 1, 0.08), color = STRING, life = 7 })
		local scale = 1
		local free = false
		local lift = 0

		-- 1) legato a te: si gonfia a scatti (tre sbuffi)
		S.say(u.model, "FFFSSS!", AIR, 0.8)
		S.show("meter", u, { tx = "ARIA", c = c, dur = 1.6 })
		for i = 1, 3 do
			S.seq({
				{ i * 0.5, function()
					if b.Parent and not free then
						S.grow(b, scale, scale + 0.25, 0.25)
						scale = scale + 0.25
						S.fx("poof", { pos = G.pos(u) + UP * 4, r = 1, c = AIR })
						S.show("smoke", u, { c = AIR, n = 3 })
					end
				end },
			})
		end
		S.loop(function(dt, t)
			if not (b.Parent and u.alive and u.root) or free then
				return false
			end
			lift = lift + dt
			local hand = G.pos(u) + UP * 2
			local top = hand + UP * (5 + math.sin(t * 3) * 0.3) + Vector3.new(math.sin(t * 2) * 0.6, 0, 0)
			S.place(b, CFrame.new(top) * CFrame.Angles(0, 0, math.sin(t * 2) * 0.15))
			thread.Size = Vector3.new(0.08, (top - hand).Magnitude, 0.08)
			thread.CFrame = CFrame.lookAt((top + hand) / 2, top) * CFrame.Angles(math.pi / 2, 0, 0)
			return true
		end, 4)

		-- 2) lo lasci andare: vola sopra il nemico
		S.seq({
			{ 1.9, function()
				if not (b.Parent and u.alive) then
					return
				end
				free = true
				S.remove(thread)
				S.say(u.model, "VAI, PALLONCINO!", c, 0.9)
				local e = S.enemy(u, 45)
				local land = e and S.ground(G.pos(e)) or S.front(u, 16, ps.aim)
				local from = S.cf(b).Position
				local over = land + UP * 7
				S.fly(b, from, over, 0.8, 3, function()
					if not b.Parent then
						return
					end
					-- 3) trema e si gonfia: avviso a terra + conto alla rovescia
					S.warn(land, R, 1.1, cfx)
					S.show("count", over, { n = 3, tx = "BANG!", c = c, dur = 1.1 })
					S.say(b, "SQUIIIK...", Color3.new(1, 1, 1), 1)
					local base = S.cf(b)
					S.anim(1.1, function(a)
						if b.Parent then
							local wob = math.sin(a * 60) * 0.25 * a
							S.place(b, base * CFrame.new(wob, 0, 0) * CFrame.Angles(0, 0, wob * 0.4))
						end
					end)
					S.grow(b, scale, scale * 1.8, 1.1, function()
						-- 4) BANG!
						S.remove(b)
						if not u.alive then
							return
						end
						S.flash(over, c, R)
						S.shake(land, 2)
						S.show("label", over, { tx = "BANG!", c = c })
						S.show("confetti", over, { c = c, c2 = item.colors[2], n = 24 })
						S.show("ring", land + UP * 0.5, { c = c, r = R, n = 2 })
						S.show("props", over, { mode = "wedge", c = c, n = 8, size = 0.4 })
						local n, list = S.hit(u, land, R, 8 * k, { knock = 40, up = 20, fx = item.fx, bag = bag })
						for i = 1, #list do
							S.status(list[i].u, "stun", 1.2, 1, u)
						end
						if n > 0 then
							S.say(land + UP * 3, "CHE BOTTO!", Color3.new(1, 1, 1), 0.9)
						end
					end)
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			balloon(ps, item)
		end,
	}
end
