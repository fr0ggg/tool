-- NONNO (stella D, arma): le bastonate normali restano. Al primo colpo e poi ogni tre, il nonno sbotta:
-- "AI MIEI TEMPI SI GIOCAVA FUORI!". Si fruga in tasca ("DOVE LE HO MESSE...?"), davanti a lui si accende il
-- ventaglio d'avviso e poi spara a raffica sei caramelle alla menta a righe: "TAC! TAC!". Alla fine: "E NON
-- SPRECATELE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MINT = Color3.fromRGB(120, 235, 190)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local RANGE = 26
	local SPEED = 48

	local function mints(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, MINT)
		S.show("bubble", u, { tx = "AI MIEI TEMPI SI GIOCAVA FUORI!", c = WHITE, dur = 1.6 })
		S.seq({
			{ 0.5, function()
				if not (u.alive and u.root) then
					return
				end
				S.say(u.model, "DOVE LE HO MESSE...?", c, 0.8)
				local dir = S.dir(u, ps.aim)
				local from = G.pos(u) + UP * 1
				S.fx("cone", { c = c, dir = dir, from = from, range = RANGE })
				S.warn(S.ground(from + dir * 12), 5, 0.7, c)
				-- la raffica: un solo ciclo muove tutte le caramelle
				local shots = {}
				S.seq({ { 0.7, function()
					if not (u.alive and u.root) then
						return
					end
					S.show("label", G.pos(u) + UP * 4, { tx = "MENTINE!", c = c, size = 0.8 })
					for i = 1, 6 do
						local ang = (i - 3.5) * 0.09
						local d = Vector3.new(dir.X * math.cos(ang) - dir.Z * math.sin(ang), 0, dir.X * math.sin(ang) + dir.Z * math.cos(ang))
						shots[i] = { t0 = (i - 1) * 0.09, d = d, p = nil, last = nil, seen = {}, done = false }
					end
					S.loop(function(dt, t)
						local busy = false
						for i = 1, #shots do
							local s = shots[i]
							if not s.done then
								busy = true
								if t >= s.t0 then
									if not s.p then
										s.start = G.pos(u) + UP * 1.2
										s.last = s.start
										s.p = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = (i % 2 == 0) and WHITE or c, neon = (i % 2 == 1), life = 1.5 })
									end
									local dist = (t - s.t0) * SPEED
									local pos = s.start + s.d * dist
									s.p.CFrame = CFrame.new(pos) * CFrame.Angles(0, 0, t * 20)
									local hits = u.alive and S.sweep(u, s.last, pos, 1.3, 2.5 * k, { knock = 12, fx = item.fx, bag = w }, s.seen) or {}
									s.last = pos
									if #hits > 0 or dist >= RANGE then
										if #hits > 0 then
											S.show("label", pos + UP * 2, { tx = "TAC!", c = c, size = 0.7 })
										end
										s.done = true
										S.remove(s.p)
									end
								end
							end
						end
						return busy
					end, 2)
				end } })
			end },
			{ 2.0, function()
				if u.alive then
					S.say(u.model, "E NON SPRECATELE!", WHITE, 1)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			mints(ps, item, w)
		end,
	}
end
