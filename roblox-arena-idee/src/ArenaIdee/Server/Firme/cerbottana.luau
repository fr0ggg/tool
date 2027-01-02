-- CERBOTTANA (stella E, arma): i dardi normali restano. Ogni 3 soffi (dal primo) prendi fiato
-- ("FFFFH...") e davanti a te si accende una fila di puntini verdi che mostra la traiettoria (0,5 s).
-- Poi parte un DARDO SONNIFERO lento che lascia una scia di puntini: chi lo prende sbadiglia "UAAH"
-- e va al rallentatore per 2 s. Se un dormiglione viene colpito di nuovo entro 4 s, crolla addormentato
-- per un attimo ("RONF!", ZZZ che salgono).
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(120, 220, 90)
	local LILAC = Color3.fromRGB(190, 150, 255)

	local function blow(ps, item, w)
		local u = ps.unit
		local k = S.mul(item)
		local c = G.fxColor(item.fx, GREEN)
		local aimP = (ps.aim and typeof(ps.aim.pos) == "Vector3") and ps.aim.pos or (G.pos(u) + S.dir(u) * 20)
		local from = G.pos(u) + UP * 1.2
		local d3 = aimP - from
		if d3.Magnitude < 1 then
			d3 = S.dir(u)
		end
		d3 = d3.Unit
		from = from + d3 * 2
		local range = 40
		S.say(u.model, "FFFFH...", c, 0.5)
		-- l'avviso: la fila di puntini
		for i = 1, 6 do
			S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = c, neon = true, transp = 0.3, cf = CFrame.new(from + d3 * (i * 3)), life = 0.55 })
		end
		w.drowsy = w.drowsy or {}
		G.after(0.5, function()
			if not u.alive then
				return
			end
			local dart = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 0.25, 0.25), color = item.colors[2] or Color3.fromRGB(40, 90, 50), life = 2.2 })
			local tip = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = LILAC, neon = true, life = 2.2 })
			local seen, prev, dist, dots = {}, from, 0, 0
			S.say(u.model, "PFFT!", c, 0.4)
			S.loop(function(dt, t)
				if not (u.alive and dart.Parent) or dist >= range then
					S.remove(dart)
					S.remove(tip)
					return false
				end
				dist = dist + 24 * dt
				local p = from + d3 * dist
				dart.CFrame = CFrame.lookAt(p, p + d3) * CFrame.Angles(0, math.pi / 2, 0)
				tip.CFrame = CFrame.new(p + d3 * 0.7)
				if dist >= (dots + 1) * 2 then
					dots = dots + 1
					S.part({ shape = "Ball", size = Vector3.new(0.25, 0.25, 0.25), color = c, neon = true, cf = CFrame.new(p), life = 0.9 })
				end
				local hits = S.sweep(u, prev, p, 1.3, 4 * k, { knock = 3, fx = item.fx, bag = w }, seen)
				prev = p
				for i = 1, #hits do
					local v = hits[i]
					local now = G.now()
					if w.drowsy[v] and now < w.drowsy[v] then
						w.drowsy[v] = nil
						S.status(v, "sleep", 1.2, 1, u)
						S.show("label", v, { tx = "RONF!", c = LILAC, size = 1.2 })
						S.show("glyphs", v, { tx = "Z", c = LILAC, n = 6, mode = "rise", dur = 1.4 })
					else
						w.drowsy[v] = now + 4
						S.status(v, "slow", 2, 0.4, u)
						S.show("label", v, { tx = "UAAH...", c = LILAC })
						S.show("tint", v, { c = LILAC, dur = 2 })
					end
				end
				if #hits > 0 then
					S.fx("pop", { pos = p, r = 1.5, c = LILAC })
					S.remove(dart)
					S.remove(tip)
					return false
				end
				return true
			end, 2.2)
		end, "cerbottana")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not (w and ps.unit and ps.unit.alive) or w.n % 3 ~= 1 then
				return
			end
			blow(ps, item, w)
		end,
	}
end
