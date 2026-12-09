-- COMPITI (stella D): sopra di te si forma una pila di fogli che gira come un mulinello. La pila vola
-- sopra il nemico (cerchio d'avviso) e i fogli gli piovono addosso: e' costretto a sedersi a scrivere
-- (lettere e numeri che gli girano sulla testa, "UFFA!"). Appena si rialza grida "FINITO!"... ma una
-- nuova pila lo insegue gia' ("ALTRI COMPITI!"). Tre ondate; l'ultima e' una pila doppia che lo
-- manda in confusione.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(248, 248, 240)
	local INK = Color3.fromRGB(50, 90, 200)
	local CRY = { "UFFA!", "NOOO...", "PIETA'!" }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 8
			rec.expires = G.now() + 8
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local ink = G.fxColor(item.fx, item.colors[2] or INK)
			local paper = item.colors[1] or PAPER
			dir = dir or S.dir(u)
			local sheets = {}
			for i = 1, 8 do
				sheets[i] = S.part({ size = Vector3.new(1.6, 0.05, 2.1), color = (i % 3 == 0) and ink or paper, life = 8.2 })
			end
			-- la pila gira sopra un centro che si sposta; "drop" = quanto i fogli sono caduti
			local center = G.pos(u) + UP * 5
			local drop = 0
			local gone = false
			S.loop(function(dt, t)
				if gone then
					return false
				end
				if not S.alive(rec) then
					for i = 1, #sheets do
						S.remove(sheets[i])
					end
					return false
				end
				for i = 1, #sheets do
					local s = sheets[i]
					if s.Parent then
						local ang = t * 4 + i * 0.8
						local rr = 1.5 + (i % 3) * 0.6 + drop * 2
						local p = center + Vector3.new(math.cos(ang) * rr, i * 0.35 - drop * (5 + i * 0.3), math.sin(ang) * rr)
						s.CFrame = CFrame.new(p) * CFrame.Angles(math.sin(t * 6 + i) * 0.5, ang, math.cos(t * 5 + i) * 0.4)
					end
				end
				return true
			end, 8.2)
			S.say(u.model, "COMPITI PER CASA!", ink, 0.9)

			local function wave(n)
				if not (S.alive(rec) and u.alive) then
					return
				end
				local last = n == 3
				local e = S.enemy(u, 45)
				local land = e and S.ground(G.pos(e)) or S.ground(G.pos(u) + dir * 14)
				local from = center
				drop = 0
				if n > 1 then
					S.say(land + UP * 6, "ALTRI COMPITI!", ink, 0.9)
				end
				-- la pila vola sopra il bersaglio
				S.anim(0.35, function(a)
					center = from:Lerp(land + UP * 8, S.ease.out(a))
				end)
				S.warn(land, last and 5 or 3.5, 0.8, ink)
				G.after(0.8, function()
					S.anim(0.25, function(a)
						drop = a
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("props", land + UP, { mode = "cube", c = paper, n = last and 12 or 7, r = 4, size = 0.4 })
						local _, list = S.hit(u, land, last and 5 or 3.5, (last and 7 or 5) * k, { knock = 4, fx = item.fx, bag = rec })
						for i = 1, #(list or {}) do
							local t = list[i].u
							S.status(t, last and "confuse" or "stun", last and 1.5 or 0.9, 1, u)
							S.show("glyphs", t, { tx = "ABC123", c = ink, n = 6, mode = "orbit", dur = 1 })
							S.say(G.pos(t), CRY[n], paper, 0.9)
							if not last then
								G.after(1, function()
									if t.alive then
										S.say(G.pos(t), "FINITO!", Color3.fromRGB(120, 230, 90), 0.8)
									end
								end, "firma")
							end
						end
						drop = 0
						center = land + UP * 8
					end)
				end, "firma")
			end

			S.seq({
				{ 0.4, function() wave(1) end },
				{ 2.4, function() wave(2) end },
				{ 4.4, function() wave(3) end },
				{ 6.4, function()
					gone = true
					for i = 1, #sheets do
						if sheets[i].Parent then
							S.fly(sheets[i], sheets[i].Position, sheets[i].Position + Vector3.new(math.random(-8, 8), 12, math.random(-8, 8)), 0.8, 2)
							S.fade(sheets[i], 0.8)
						end
					end
				end },
			})
		end,
	}
end
