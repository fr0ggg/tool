-- PARATA (stella G, scudo): lo scudo che rimanda i colpi resta. In piu' davanti a te fluttua il guanto
-- d'armatura e attorno ai tuoi piedi un anello d'oro si stringe come un metronomo ("TIC... TAC..."),
-- mentre a terra si accende la corsia verso il nemico (l'avviso). Quando l'anello si chiude: "PARATA
-- PERFETTA!", i proiettili vicini tornano indietro e scatti in un affondo col guanto lungo la corsia: "TING!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(215, 220, 230)
	local GOLD = Color3.fromRGB(255, 205, 70)

	local function riposte(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cs = item.colors[1] or SILVER
		local cg = item.colors[2] or GOLD
		local fxc = G.fxColor(item.fx, cg)
		local glove = S.prop("glove", "gauntlet", { cs, cg }, 1.8)
		S.remove(glove, 2.4)
		local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 18, 18), color = cg, neon = true, transp = 0.35, life = 1.3 })
		local mode, dir, A, L = "guard", nil, nil, 18
		local t0 = G.now()
		S.loop(function()
			local t = G.now() - t0
			if not (u.alive and u.root and glove.Parent) or mode ~= "guard" then
				return false
			end
			local p = G.pos(u)
			local d = dir or S.dir(u, ps.aim)
			-- il guanto ondeggia davanti a te, girato verso il nemico
			S.place(glove, S.face(p + d * 2.5 + UP * (1 + math.sin(t * 8) * 0.2), d))
			if ring.Parent then
				local s = 18 - 15 * math.min(1, t / 1)
				ring.Size = Vector3.new(0.2, s, s)
				ring.CFrame = CFrame.new(S.ground(p) + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2)
			end
			return t < 2
		end, 2.2)
		S.say(u.model, "TIC...", cg, 0.4)
		S.seq({
			{ 0.25, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 40)
				dir = e and G.flatDir(G.pos(u), G.pos(e)) or S.dir(u, ps.aim)
				if dir.Magnitude < 0.01 then
					dir = S.dir(u, ps.aim)
				end
				A = S.ground(G.pos(u))
				if e then
					L = math.clamp((G.pos(e) - A).Magnitude + 4, 10, 24)
				end
				local strip = S.part({ size = Vector3.new(3.5, 0.15, L), cf = S.face(A + dir * (L / 2) + UP * 0.1, dir), color = fxc, neon = true, transp = 0.5, life = 0.9 })
				S.fade(strip, 0.85)
				S.say(u.model, "TAC...", cg, 0.4)
			end },
			{ 1.0, function()
				mode = "lunge"
				S.remove(ring)
				if not (u.alive and A) then
					S.remove(glove)
					return
				end
				S.show("label", G.pos(u) + UP * 5, { tx = "PARATA PERFETTA!", c = cg, size = 1.1 })
				S.flash(G.pos(u), cg, 6)
				-- i proiettili vicini tornano da dove sono venuti
				local near = S.projectiles(u, G.pos(u), 14)
				for i = 1, #near do
					near[i].vel = -near[i].vel * 1.2
				end
				local a, b = G.pos(u), A + dir * L + UP * 2
				S.fly(glove, a + dir * 2.5 + UP, b, 0.18, 0, function()
					S.fx("beamhit", { c = cs, pos = b })
					S.remove(glove, 0.25)
				end)
				G.motion(u, "dash", dir * 45, 0.2)
				S.fx("line", { c = cs, from = a + UP, to = b, w = 1.2 })
				local hits = S.sweep(u, A + UP * 2, b, 3, 11 * k, { knock = 45, stun = 0.5, fx = item.fx, bag = bag }, {})
				for i = 1, #hits do
					S.show("label", hits[i], { tx = "TING!", c = cs, size = 1 })
					S.show("sparkle", hits[i], { c = cg, n = 8 })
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
			riposte(ps, item)
		end,
	}
end
