-- SALVAGENTE (stella C, potere): la bolla che ti fa galleggiare resta. In piu' prendi la mira con la
-- corda (una linea tratteggiata segna il tiro: l'avviso) e lanci il salvagente che rotola in avanti
-- girando e allargandosi. Si infila attorno ai primi tre nemici in fila e li lega insieme con la corda
-- ("PRESI!"). Poi "TIRA!": la corda si tende, li trascini verso di te e sbattono uno contro l'altro
-- in uno spruzzo d'acqua ("SPLASH!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ROPE = Color3.fromRGB(235, 215, 160)
	local WATER = Color3.fromRGB(80, 170, 255)

	local function rope(a, b, p)
		p.Size = Vector3.new(0.15, 0.15, math.max(0.1, (b - a).Magnitude))
		p.CFrame = CFrame.lookAt((a + b) / 2, b)
	end

	local function toss(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = item.colors[1] or Color3.fromRGB(230, 40, 40)
		local cw = G.fxColor(item.fx, WATER)
		local dir = S.dir(u, ps.aim)
		local range = 32
		local p0 = G.pos(u)
		local p1 = S.ground(p0 + dir * range) + UP * 1.5

		-- 1) mira: la corda tratteggiata indica il tiro (0,6 s)
		S.say(u.model, "UOMO IN MARE!", c, 0.8)
		for i = 1, 6 do
			local m = p0 + dir * (i * range / 6.5)
			S.part({ size = Vector3.new(0.3, 0.1, 2), cf = S.face(S.ground(m) + UP * 0.15, dir), color = ROPE, neon = true, transp = 0.3, life = 0.6 })
		end
		S.warn(S.ground(p1), 3, 0.6, c)

		S.seq({
			{ 0.6, function()
				if not (u.alive and u.root) then
					return
				end
				-- 2) il salvagente vola girando e si allarga
				local ring = S.prop("tire", "lifebuoy", { c, item.colors[2] or Color3.new(1, 1, 1) }, 2)
				S.remove(ring, 5)
				local caught, seen, ropes = {}, {}, {}
				local from = G.pos(u) + UP * 1.5
				local last = from
				local stopped = false
				S.anim(0.7, function(a)
					if not ring.Parent or stopped then
						return
					end
					local pos = from:Lerp(p1, a) + UP * math.sin(a * math.pi) * 2
					S.place(ring, S.face(pos, dir) * CFrame.Angles(a * 14, 0, 0))
					local got = S.sweep(u, last, pos, 2.5, 3 * k, { knock = 0, fx = item.fx, bag = bag }, seen)
					for i = 1, #got do
						if #caught < 3 then
							caught[#caught + 1] = got[i]
							S.status(got[i], "glue", 2, 1, u)
							S.show("label", got[i], { tx = "PRESO!", c = c })
							ropes[#ropes + 1] = S.part({ size = Vector3.new(0.15, 0.15, 1), color = ROPE, life = 3 })
						end
					end
					if #caught >= 3 then
						stopped = true
					end
					last = pos
				end, function()
					if not ring.Parent then
						return
					end
					-- 3) si infila attorno al primo preso, la corda li lega
					S.grow(ring, 1, 1.8, 0.3)
					S.say(ring, #caught > 0 and "PRESI!" or "SPLASH...", Color3.new(1, 1, 1), 0.8)
					S.fx("pulse", { pos = S.cf(ring).Position, r = 3, c = cw })
				end)

				-- corde tese da te a ognuno (e il salvagente sul primo)
				S.loop(function(dt, t)
					if not (u.alive and u.root and ring.Parent) or t > 2.3 then
						for i = 1, #ropes do
							S.remove(ropes[i])
						end
						return false
					end
					local hand = G.pos(u) + UP * 1.5
					for i = 1, #ropes do
						local o = caught[i]
						if o and o.alive then
							local tp = G.pos(o) + UP * 1
							rope(hand, tp, ropes[i])
							if i == 1 and t > 0.7 then
								S.place(ring, CFrame.new(tp))
							end
						end
					end
					return true
				end, 3)

				-- 4) TIRA!: avviso sotto di te, poi li trascini e sbattono
				S.seq({
					{ 1.0, function()
						if u.alive and #caught > 0 then
							S.say(u.model, "TIRA!", c, 0.8)
							S.show("meter", u, { tx = "TIRA", c = c, dur = 0.6 })
							S.warn(S.ground(G.pos(u) + dir * 4), 4.5, 0.7, cw)
						end
					end },
					{ 1.7, function()
						if not u.alive then
							return
						end
						for i = 1, #caught do
							local o = caught[i]
							if o.alive then
								G.knock(o, G.flatDir(G.pos(o), G.pos(u)) * 75 + UP * 18)
							end
						end
					end },
					{ 2.1, function()
						S.remove(ring)
						if not u.alive or #caught == 0 then
							return
						end
						local at = S.ground(G.pos(u) + dir * 4)
						S.fx("geyser", { pos = at, r = 3, c = cw })
						S.show("label", at + UP * 3, { tx = "SPLASH!", c = cw })
						S.show("ring", at + UP * 0.3, { c = cw, r = 5, n = 2 })
						for i = 1, #caught do
							local o = caught[i]
							if o.alive then
								-- piu' sono legati insieme, piu' forte sbattono
								S.hitOne(u, o, (5 + #caught * 2) * k, { knock = 35, fx = item.fx, bag = bag })
							end
						end
					end },
				})
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			toss(ps, item)
		end,
	}
end
