-- TRAPPOLA LASER (stella E, trappola): due paletti neri volano a piantarsi ai lati del nemico, col raggio
-- rosso che li unisce. Il raggio va a ritmo: prima si carica (linea sottile e trasparente, l'avviso), poi
-- si accende pieno per un attimo e si rispegne. Chi lo attraversa acceso si scotta e fa scattare la
-- sirena: le punte dei paletti lampeggiano rosso e blu, "INTRUSO!", e un faro lo segnala a tutti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LASER = Color3.fromRGB(255, 30, 40)
	local BLUE = Color3.fromRGB(60, 120, 255)
	local BLACK = Color3.fromRGB(25, 25, 28)
	local ON, OFF = 0.55, 0.6

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			local k = S.mul(item)
			local red = G.fxColor(item.fx, LASER)
			rec.life = 8
			rec.expires = G.now() + 8
			local beam, posts, tips, a0, b0
			-- dopo 0,2 s si sceglie dove mettere la barriera (sul nemico o davanti)
			G.after(0.2, function()
				if not (u and u.alive and S.alive(rec)) then
					return
				end
				local e = S.enemy(u, 35)
				local mid = e and S.ground(G.pos(e)) or S.ground(spot + dir * 6)
				local d = G.flatDir(G.pos(u), mid)
				if d.Magnitude < 0.01 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local half = 6 * math.clamp(item.size or 1, 0.8, 1.6)
				a0, b0 = S.ground(mid - side * half), S.ground(mid + side * half)
				posts, tips = {}, {}
				local ends = { a0, b0 }
				for i = 1, 2 do
					posts[i] = S.part({ size = Vector3.new(0.5, 3, 0.5), color = BLACK, mat = "Metal", cf = CFrame.new(G.pos(u) + UP * 2), life = 7.8 })
					tips[i] = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = red, neon = true, cf = CFrame.new(ends[i] + UP * 3.2), life = 7.8 })
					S.fly(posts[i], G.pos(u) + UP * 2, ends[i] + UP * 1.5, 0.35, 4, function()
						S.fx("thud", { pos = ends[i], r = 1.5 })
					end)
				end
				beam = S.part({ size = Vector3.new(0.12, 0.12, (b0 - a0).Magnitude), color = red, neon = true, transp = 1, cf = CFrame.lookAt((a0 + b0) / 2 + UP * 2.4, b0 + UP * 2.4), life = 7.8 })
				S.say((a0 + b0) / 2 + UP * 4, "BZZZ...", red, 0.8)
			end, "firma laser")
			local siren = 0
			local seen = nil
			S.loop(function(dt, t)
				if not (u and u.alive and S.alive(rec)) then
					return false
				end
				if not (beam and beam.Parent) then
					return t < 1
				end
				-- ciclo: carica (OFF) poi acceso (ON)
				local ph = (t - 0.6) % (ON + OFF)
				local lit = t > 0.6 and ph >= OFF
				if lit then
					beam.Size = Vector3.new(0.45, 0.45, beam.Size.Z)
					beam.Transparency = 0
					seen = seen or {}
					do
						local list = G.targets(u.team, (a0 + b0) / 2, (b0 - a0).Magnitude / 2 + 6)
						for j = 1, #list do
							local v = list[j].u
							if not seen[v] and G.hitDist(v, a0 + UP * 2.4, b0 + UP * 2.4) <= 1.2 + (v.radius or 1) then
								seen[v] = true
								S.hitOne(u, v, 5 * k, { knock = 20, burn = 1, fx = item.fx, bag = rec })
								siren = t + 1.6
								S.show("label", G.pos(v) + UP * 3.5, { tx = "INTRUSO!", c = red })
								S.show("spot", v, { c = red, dur = 1.4 })
								S.show("tint", v, { c = red, dur = 1.4 })
							end
						end
					end
				else
					seen = nil
					beam.Size = Vector3.new(0.12, 0.12, beam.Size.Z)
					beam.Transparency = math.clamp(0.6 - 0.4 * (ph / OFF), 0.2, 1)
				end
				-- sirena sulle punte
				for i = 1, 2 do
					if tips[i] and tips[i].Parent then
						if t < siren then
							tips[i].Color = (math.floor(t * 8 + i) % 2 == 0) and red or BLUE
						else
							tips[i].Color = red
						end
					end
				end
				return true
			end, 7.8)
		end,
	}
end
