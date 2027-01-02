-- QUASAR (stella I, raggio): il raggio piu' luminoso dell'universo resta. Al primo colpo e poi ogni
-- quattro, davanti a te si accende un mini quasar: un disco di luce che gira attorno a un buco nero e
-- risucchia granelli di stelle ("STO MANGIANDO STELLE..."), tirando un po' verso di se' chi e' vicino. Il
-- disco lampeggia tre volte sempre piu' forte (corsia accesa: l'avviso) e "GETTI GEMELLI!": due getti
-- partono insieme dai poli, uno avanti e uno indietro, e attraversano l'arena.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 250, 255)
	local CORE = Color3.fromRGB(10, 10, 20)

	local function jets(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(110, 230, 255))
		local e = S.enemy(u, 60)
		local O = S.ground(G.pos(u))
		local d = e and G.flatDir(O, G.pos(e)) or S.dir(u, ps.aim)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local C = O + d * 4 + UP * 3.5
		local FAR, BACK = 60, 18
		local disk = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 5, 5), color = c, neon = true, transp = 0.3, life = 2.6 })
		local core = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = CORE, life = 2.6, cf = CFrame.new(C) })
		local grains = {}
		for i = 1, 6 do
			grains[i] = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = WHITE, neon = true, life = 1.6 })
		end
		-- le corsie dei due getti (avviso)
		S.part({ size = Vector3.new(3, 0.08, FAR), color = c, neon = true, transp = 0.65, life = 1.3, cf = S.face(O + d * (4 + FAR / 2) + UP * 0.05, d) })
		S.part({ size = Vector3.new(3, 0.08, BACK), color = c, neon = true, transp = 0.65, life = 1.3, cf = S.face(O + d * (4 - BACK / 2) + UP * 0.05, d) })
		S.say(core, "STO MANGIANDO STELLE...", c, 1)
		local st = { spin = 0, flick = 0 }
		S.loop(function(dt, t)
			if not (disk.Parent and u.alive) then
				return false
			end
			st.spin = st.spin + dt * 9
			-- il disco sta di taglio rispetto alla corsia: i poli puntano avanti e indietro
			disk.CFrame = CFrame.lookAt(C, C + d) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(st.spin, 0, 0)
			disk.Transparency = math.max(0, 0.35 - st.flick)
			for i = 1, #grains do
				local g = grains[i]
				if g.Parent then
					local r = 5 - ((t * 1.6 + i / 6) % 1) * 4.2
					local a = st.spin * 0.7 + i * math.pi / 3
					local side = Vector3.new(-d.Z, 0, d.X)
					g.Position = C + (side * math.cos(a) + UP * math.sin(a)) * r
				end
			end
			return t < 2.4
		end, 2.6)
		-- tre lampi sempre piu' forti (la variabilita' del quasar)
		for i = 1, 3 do
			G.after(0.3 * i, function()
				if not (u.alive and disk.Parent) then
					return
				end
				st.flick = 0.12 * i
				local s = 5 + i * 1.2
				disk.Size = Vector3.new(0.2, s, s)
				S.show("flash", C, { c = WHITE, r = 3 + i })
				S.show("ring", C, { c = c, r = 2 + i })
				if i == 2 then
					local list = S.targets(u.team, C + d * 6, 9)
					for j = 1, #list do
						local t = list[j].u
						G.knock(t, G.flatDir(G.pos(t), C) * 14)
					end
				end
			end, "quasar lampo")
		end
		S.seq({
			{ 1.2, function()
				if not u.alive then
					return
				end
				S.show("label", C + UP * 4, { tx = "GETTI GEMELLI!", c = WHITE, size = 1.2 })
				local fA, fB = C + d * 1, C + d * FAR
				local bA, bB = C - d * 1, C - d * BACK
				for _, seg in ipairs({ { fA, fB }, { bA, bB } }) do
					local a, b = seg[1], seg[2]
					local jet = S.part({ size = Vector3.new(1.6, 1.6, (b - a).Magnitude), color = WHITE, neon = true, life = 0.7, cf = CFrame.lookAt((a + b) / 2, b) })
					S.fade(jet, 0.6)
					S.fx("line", { big = true, c = c, from = a, to = b, w = 0.8 })
				end
				S.line(u, fA, fB, 2.2, 11 * k, { knock = 30, up = 6, fx = item.fx, bag = w })
				S.line(u, bA, bB, 2.2, 6 * k, { knock = 20, fx = item.fx, bag = w })
				S.shake(C, 0.6)
			end },
			{ 1.6, function()
				if disk.Parent then
					S.anim(0.5, function(a)
						local s = math.max(0.2, 8.6 * (1 - a))
						if disk.Parent then
							disk.Size = Vector3.new(0.2, s, s)
						end
					end, function()
						S.remove(disk)
						S.fade(core, 0.3)
					end)
				end
				S.say(C + UP * 2, "...SPENTO.", c, 0.7)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.quasarBusy or 0) then
				return
			end
			w.quasarBusy = G.now() + 2.2
			jets(ps, item, w)
		end,
	}
end
