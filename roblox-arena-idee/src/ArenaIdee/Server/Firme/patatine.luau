-- PATATINE (stella F, trappola): il sacchetto si pianta davanti a te e si gonfia, si gonfia ("80% ARIA!")
-- finche' scoppia "POP!" e spara le patatine attorno al nemico: restano per terra come un tappeto
-- croccante. Chi ne pesta una la fa tremare e brillare (avviso), poi "CRUNCH!": un'onda di rumore che
-- stordisce. Le briciole saltano sulle patatine vicine, che scrocchiano a catena una dopo l'altra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CHIP = Color3.fromRGB(245, 205, 90)
	local N = 7

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 9
			rec.expires = G.now() + 9
			if not (u and u.alive) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, CHIP)
			dir = dir or S.dir(u)
			local at = S.ground(spot or (G.pos(u) + dir * 6))
			local sack = S.prop("container", "bag", { item.colors[1] or CHIP, item.colors[2] or Color3.fromRGB(220, 40, 40) }, 2)
			S.place(sack, S.face(at, -dir))
			S.remove(sack, 2)
			S.say(sack, "80% ARIA!", c, 0.8)
			-- si gonfia tremando
			S.anim(0.8, function(a)
				if sack.Parent then
					pcall(function()
						sack:ScaleTo(1 + a * 0.7 + math.sin(a * 40) * 0.05)
					end)
				end
			end)
			local chips = {}
			local last = {}
			local function crunch(ch)
				if ch.state then
					return
				end
				ch.state = "warn"
				ch.part.Material = Enum.Material.Neon
				S.warn(ch.pos, 3.2, 0.5, c)
				S.anim(0.5, function()
					if ch.part.Parent then
						ch.part.CFrame = CFrame.new(ch.pos + Vector3.new(math.random() - 0.5, 0.15, math.random() - 0.5) * 0.4) * CFrame.Angles(0, 0, math.pi / 2)
					end
				end, function()
					ch.state = "done"
					if not S.alive(rec) then
						return
					end
					S.remove(ch.part)
					S.show("label", ch.pos + UP * 3, { tx = "CRUNCH!", c = c, size = 0.9 })
					S.show("ring", ch.pos, { c = c, r = 3.2, n = 2 })
					S.show("props", ch.pos, { c = c, n = 5, mode = "wedge", size = 0.3 })
					-- chi e' stato appena colpito non lo riprende subito
					local skip = {}
					local now = G.now()
					for t, when in pairs(last) do
						if now - when < 0.45 then
							skip[t] = true
						end
					end
					local _, list = S.hit(u, ch.pos, 3.2, 5 * k, { knock = 15, stun = 0.5, fx = item.fx, bag = rec, skip = skip })
					for j = 1, #list do
						if not skip[list[j].u] then
							last[list[j].u] = now
						end
					end
					-- le briciole fanno scrocchiare le patatine vicine
					for j = 1, #chips do
						local o = chips[j]
						if not o.state and (o.pos - ch.pos).Magnitude < 5 then
							crunch(o)
						end
					end
				end)
			end
			G.after(0.9, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.remove(sack)
				S.fx("pop", { c = c, pos = at + UP * 2, r = 3 })
				S.show("label", at + UP * 4, { tx = "POP!", c = c, size = 1.2 })
				local e = S.enemy(u, 40)
				local center = e and S.ground(G.pos(e)) or S.ground(at + dir * 10)
				for i = 1, N do
					local p = center
					if i > 1 then
						local a = (i - 1) / (N - 1) * math.pi * 2
						p = S.ground(center + Vector3.new(math.cos(a), 0, math.sin(a)) * 3.8)
					end
					local part = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1.5, 1.5), color = c, life = 9 })
					local ch = { pos = p, part = part }
					chips[i] = ch
					S.fly(part, at + UP * 2, p + UP * 0.1, 0.5, 5, function()
						ch.landed = true
						ch.part.CFrame = CFrame.new(p + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2)
					end, 1.5)
				end
				-- le patatine a terra aspettano un piede
				S.loop(function(dt, t)
					if not (S.alive(rec) and u.alive) then
						return false
					end
					local left = 0
					for i = 1, #chips do
						local ch = chips[i]
						if not ch.state then
							left = left + 1
							if ch.landed and S.targets(u.team, ch.pos, 1.6)[1] then
								crunch(ch)
							end
						end
					end
					return left > 0
				end, 8)
			end, "patatine pop")
		end,
	}
end
