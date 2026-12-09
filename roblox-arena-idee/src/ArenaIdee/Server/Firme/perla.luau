-- PERLA (stella G, lancio): la perla normale rimbalza come sempre. In piu' ti compare una collana di perle
-- che fai roteare sopra la testa ("VIA!"), la lanci e si posa ad anello attorno al nemico (il cerchio e'
-- l'avviso). "TIC!": il filo si spezza, le perle schizzano fuori rimbalzando e lo fanno sbandare; poi
-- brillano tutte insieme, rotolano di corsa al centro e si scontrano in un lampo di luce: "PLING!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PEARL = Color3.fromRGB(250, 245, 240)
	local N = 10

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			local R = 4.5 * sz
			local white = item.colors[1] or PEARL
			local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(255, 220, 230))
			local pearls = {}
			for i = 1, N do
				local p = S.part({ shape = "Ball", size = Vector3.new(0.75, 0.75, 0.75) * sz, color = (i % 2 == 0) and c or white, mat = "SmoothPlastic", life = 4 })
				p.Reflectance = 0.35
				pearls[i] = p
			end
			-- dove sta l'anello: center/raggio cambiano nelle fasi
			local center, ring, h, spin = G.pos(u) + UP * 4.5, 1.6, 0, 12
			local mode = "ring"
			S.loop(function(dt, t)
				if mode ~= "ring" or not pearls[1].Parent then
					return false
				end
				if not (u.alive and u.root) then
					return false
				end
				for i = 1, N do
					local ang = i / N * math.pi * 2 + t * spin
					pearls[i].CFrame = CFrame.new(center + Vector3.new(math.cos(ang) * ring, h, math.sin(ang) * ring))
				end
				return t < 2
			end, 2.1)
			S.say(u.model, "VIA!", white, 0.7)
			local at
			S.seq({
				{ 0.25, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 50)
					at = S.ground(e and G.pos(e) or S.aim(u, rec.ps.aim, 40))
					S.warn(at, R, 1.25, c)
				end },
				{ 0.6, function()
					-- la collana vola e si allarga attorno al nemico
					if not (at and S.alive(rec)) then
						return
					end
					local from = center
					S.anim(0.6, function(a)
						center = from:Lerp(at + UP * 0.6, a) + UP * (6 * 4 * a * (1 - a))
						ring = 1.6 + (R * 0.85 - 1.6) * a
						spin = 12 * (1 - a) + 1
					end)
				end },
				{ 1.5, function()
					mode = "burst"
					if not (at and S.alive(rec) and u.alive) then
						return
					end
					S.show("label", at + UP * 5, { tx = "TIC!", c = white, size = 1 })
					S.hit(u, at, R, 6 * k, { knock = 0, slow = 1.6, fx = item.fx, bag = rec })
					S.warn(at, R, 0.8, c)
					-- le perle schizzano fuori rimbalzando
					for i = 1, N do
						local p = pearls[i]
						local ang = i / N * math.pi * 2
						local a0 = p.Position
						local out = at + Vector3.new(math.cos(ang), 0, math.sin(ang)) * (R + 3) + UP * 0.4
						S.anim(0.6, function(a)
							if p.Parent then
								p.CFrame = CFrame.new(a0:Lerp(out, a) + UP * math.abs(math.sin(a * math.pi * 3)) * 2 * (1 - a))
							end
						end)
					end
				end },
				{ 2.3, function()
					if not (at and S.alive(rec) and u.alive) then
						return
					end
					-- brillano e tornano al centro
					for i = 1, N do
						local p = pearls[i]
						if p.Parent then
							p.Material = Enum.Material.Neon
							p.Color = c
							S.fly(p, p.Position, at + UP * 1.2, 0.3, 1)
						end
					end
					G.after(0.3, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", at + UP * 6, { tx = "PLING!", c = c, size = 1.3 })
						S.flash(at + UP, c, R + 2)
						S.show("sparkle", at, { c = white, n = 12 })
						S.hit(u, at, R, 9 * k, { knock = 15, up = 22, stun = 0.4, fx = item.fx, bag = rec })
						for i = 1, N do
							S.fade(pearls[i], 0.3)
						end
					end, "perla")
				end },
			})
		end,
	}
end
