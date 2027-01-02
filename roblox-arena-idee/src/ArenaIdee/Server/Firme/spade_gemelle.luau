-- SPADE GEMELLE (stella H, melee): la trottola di lame resta. Al primo colpo e poi ogni quarto le due spade
-- ti scappano di mano e LITIGANO: compaiono ai due lati del nemico gridando "IO PRIMA!" "NO, IO!" e a terra
-- si accendono due corsie che si incrociano a X sotto di lui. Partono insieme e lo attraversano a croce;
-- poi si girano, "MIA!" "MIA!", e corrono di nuovo al centro: si scontrano proprio su di lui ("CLANG!!")
-- e rimbalzano via tutte stordite.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FWD = CFrame.Angles(-math.pi / 2, 0, 0) -- la lama del modello guarda avanti

	local function bicker(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		local P = e and S.ground(G.pos(e)) or S.aim(u, ps.aim, 20)
		local k = S.mul(item)
		local c1 = item.colors[1] or Color3.fromRGB(200, 200, 210)
		local c2 = item.colors[2] or Color3.fromRGB(150, 70, 220)
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.5 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local R = 9
		-- le due diagonali della X
		local dirs = { (side + d).Unit, (-side + d).Unit }
		local blades, starts = {}, {}
		for i = 1, 2 do
			starts[i] = P - dirs[i] * R + UP * 2.5
			local m = S.model(item, { height = 4 })
			S.place(m, CFrame.lookAt(starts[i], starts[i] + dirs[i]) * FWD)
			S.remove(m, 3.2)
			blades[i] = m
			S.part({ size = Vector3.new(1.4, 0.1, R * 2), cf = S.face(P + UP * 0.07, dirs[i]), color = (i == 1) and c1 or c2, neon = true, transp = 0.45, life = 1.2 })
			S.fx("spawn", { c = (i == 1) and c1 or c2, pos = starts[i], r = 2 })
		end
		S.warn(P, 2.5, 0.85, c2)
		S.say(blades[1], "IO PRIMA!", c1, 0.6)
		S.seq({ { 0.35, function()
			S.say(blades[2], "NO, IO!", c2, 0.6)
		end } })
		-- prima carica: si incrociano attraverso il nemico
		S.seq({ { 0.85, function()
			if not u.alive then
				return
			end
			for i = 1, 2 do
				local m = blades[i]
				local seen, last = {}, starts[i]
				S.anim(0.25, function(a)
					if not m.Parent then
						return
					end
					local p = starts[i] + dirs[i] * (2 * R * a)
					S.place(m, CFrame.lookAt(p, p + dirs[i]) * FWD)
					S.sweep(u, last, p, 1.8, 6 * k, { knock = 12, fx = item.fx, bag = w }, seen)
					last = p
				end)
			end
			S.show("label", P + UP * 6, { tx = "ZING!", c = c1, size = 0.9 })
		end } })
		-- si girano, litigano e tornano al centro: lo scontro
		S.seq({ { 1.2, function()
			for i = 1, 2 do
				local m = blades[i]
				if m.Parent then
					local p = P + dirs[i] * R + UP * 2.5
					S.place(m, CFrame.lookAt(p, P + UP * 2.5) * FWD)
					S.say(m, "MIA!", (i == 1) and c1 or c2, 0.6)
				end
			end
			S.warn(P, 4.5, 0.7, Color3.fromRGB(255, 80, 60))
		end }, { 1.9, function()
			for i = 1, 2 do
				local m = blades[i]
				local from = P + dirs[i] * R + UP * 2.5
				S.anim(0.2, function(a)
					if m.Parent then
						local p = from:Lerp(P + dirs[i] * 1 + UP * 2.5, a)
						S.place(m, CFrame.lookAt(p, P + UP * 2.5) * FWD)
					end
				end)
			end
		end }, { 2.1, function()
			if not u.alive then
				return
			end
			S.show("label", P + UP * 6, { tx = "CLANG!!", c = Color3.fromRGB(255, 230, 120), size = 1.3 })
			S.fx("boom", { c = c2, pos = P + UP * 2.5, r = 4 })
			S.show("sparkle", P + UP * 2.5, { c = c1, n = 14 })
			S.hit(u, P, 4.5, 8 * k, { knock = 30, up = 12, stun = 0.6, fx = item.fx, bag = w })
			-- rimbalzano via storditi
			for i = 1, 2 do
				local m = blades[i]
				if m.Parent then
					local p0 = S.cf(m).Position
					S.fly(m, p0, p0 + dirs[i] * 5, 0.6, 3, function()
						if m.Parent then
							S.say(m, "OPS...", Color3.new(1, 1, 1), 0.5)
							S.fade(m, 0.4)
						end
					end, 2)
				end
			end
		end } })
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.twinBusy or 0) then
				return
			end
			w.twinBusy = G.now() + 3
			bicker(ps, item, w)
		end,
	}
end
