-- MACCHINA DEL TEMPO (stella D, potere): l'aura che rallenta resta. In piu' attorno a te si accende un
-- quadrante blu tra le scintille ("TIC... TAC...") e sopra ogni nemico vicino parte un conto alla
-- rovescia: il tempo lo sta registrando. Dopo tre secondi "INDIETRO TUTTA!": i nemici sfarfallano e
-- ripercorrono al contrario la strada fatta verso il punto di tre secondi prima (cerchio blu), e
-- ricevono di nuovo una parte dei colpi presi nel frattempo: "DI NUOVO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(80, 180, 255)
	local SILVER = Color3.fromRGB(215, 220, 230)

	local function rewind(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, BLUE)
		local R = 20 * math.clamp(item.size or 1, 0.8, 1.5)
		-- il quadrante: 12 tacche e una lancetta che gira all'indietro
		local ticks = {}
		for i = 1, 12 do
			ticks[i] = S.part({ size = Vector3.new(0.3, 0.2, 1.2), color = (i % 3 == 1) and SILVER or c, neon = true, life = 4.2 })
		end
		local hand = S.part({ size = Vector3.new(0.25, 0.2, 3.2), color = SILVER, neon = true, life = 4.2 })
		S.say(u.model, "TIC... TAC...", c, 1.4)
		S.show("sparkle", u, { c = c, n = 14 })
		-- i nemici registrati
		local tracks = {}
		local list = G.targets(u.team, G.pos(u), R)
		for i = 1, math.min(#list, 3) do
			local o = list[i].u
			tracks[#tracks + 1] = { o = o, path = { G.pos(o) }, hp0 = G.getHp(o) }
			S.show("count", o, { n = 3, tx = "INDIETRO!", c = c })
		end
		local nextSample = 0.1
		S.loop(function(dt, t)
			if not u.alive then
				return false
			end
			local g = S.ground(G.pos(u)) + UP * 0.2
			for i = 1, 12 do
				local a = i / 12 * math.pi * 2
				if ticks[i].Parent then
					ticks[i].CFrame = CFrame.new(g + Vector3.new(math.cos(a), 0, math.sin(a)) * 5) * CFrame.Angles(0, -a + math.pi / 2, 0)
				end
			end
			if hand.Parent then
				hand.CFrame = CFrame.new(g) * CFrame.Angles(0, t * 6, 0) * CFrame.new(0, 0, -1.6)
			end
			if t >= nextSample and t < 3 then
				nextSample = t + 0.1
				for i = 1, #tracks do
					local tr = tracks[i]
					if tr.o.alive then
						tr.path[#tr.path + 1] = G.pos(tr.o)
					end
				end
			end
			return t < 4
		end, 4.5)
		if #tracks == 0 then
			return
		end

		S.seq({
			-- INDIETRO TUTTA: ripercorrono la strada al contrario
			{ 3.0, function()
				if not u.alive then
					return
				end
				S.show("label", G.pos(u) + UP * 6, { tx = "INDIETRO TUTTA!", c = c })
				for i = 1, #tracks do
					local tr = tracks[i]
					local o = tr.o
					if o.alive then
						tr.lost = math.max(0, tr.hp0 - G.getHp(o))
						tr.home = S.ground(tr.path[1])
						S.warn(tr.home, 4.5, 0.9, c)
						S.show("glitch", o, { c = c, dur = 0.9 })
						local path = tr.path
						S.anim(0.8, function(a, dt)
							if not o.alive then
								return
							end
							local idx = math.max(1, #path - math.floor(a * (#path - 1)))
							local d = path[idx] - G.pos(o)
							G.pull(o, Vector3.new(d.X, 0, d.Z) * math.min(1, dt * 12))
						end)
					end
				end
			end },
			-- e ricevono di nuovo i colpi
			{ 3.9, function()
				if not u.alive then
					return
				end
				for i = 1, #tracks do
					local tr = tracks[i]
					local o = tr.o
					-- l'eco dei colpi arriva a chi e' stato riavvolto ed e' ancora nel campo del tempo
					if tr.home and o.alive and (G.pos(o) - G.pos(u)).Magnitude <= R + 6 then
						local at = G.pos(o)
						S.fx("blink", { c = c, from = at + UP * 8, to = at })
						local dmg = (5 + math.min(tr.lost or 0, 24) * 0.4) * k
						S.hitOne(u, o, dmg, { knock = 15, slow = 1.5, fx = item.fx, bag = bag })
						S.show("label", at + UP * 4, { tx = "DI NUOVO!", c = c })
					end
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			rewind(ps, item)
		end,
	}
end
