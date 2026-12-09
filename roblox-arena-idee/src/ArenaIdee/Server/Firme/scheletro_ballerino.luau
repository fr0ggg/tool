-- SCHELETRO BALLERINO (stella L, aura): le ossa ballano e i nemici si mettono a ballare, come sempre. In
-- piu' accanto a te salta fuori lo scheletro buffo con le ginocchia che tremano: "UN PO' DI MUSICA?".
-- Tira fuori un ossicino-bacchetta e suona le sue COSTOLE come uno xilofono: "PLIN! PLON! PLAN!", ogni
-- costola che suona sputa una nota colorata che rimbalza sul nemico (il cerchio e' l'avviso). Gran finale:
-- passa la bacchetta su tutte le costole, "DLIN-DLIN-DLIN!", e l'onda di musica lo fa girare come una trottola.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BONE = Color3.fromRGB(240, 235, 215)
	local PURPLE = Color3.fromRGB(160, 90, 220)
	local NOTES = {
		Color3.fromRGB(255, 90, 90), Color3.fromRGB(255, 200, 60), Color3.fromRGB(90, 220, 120), Color3.fromRGB(90, 170, 255),
	}
	local WORDS = { "PLIN!", "PLON!", "PLAN!" }

	local function concert(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or BONE
		local cV = item.colors[2] or PURPLE
		local c = G.fxColor(item.fx, cV)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local O = S.ground(G.pos(u) + side * 3.5 + d * 1.5)
		local ok, sk = pcall(S.model, item, { height = 5 })
		local cf0 = CFrame.lookAt(O, O + d)
		if ok and sk then
			S.place(sk, cf0 * CFrame.new(0, -5, 0))
			S.anim(0.35, function(a)
				if sk.Parent then
					S.place(sk, cf0 * CFrame.new(0, -5 + 5 * S.ease.back(a), 0))
				end
			end)
			S.remove(sk, 3.4)
		else
			sk = nil
		end
		local ribs = {}
		for i = 1, 4 do
			ribs[i] = S.part({ size = Vector3.new(1.6 - i * 0.15, 0.22, 0.25), color = NOTES[i], life = 3.3,
				cf = cf0 * CFrame.new(0, 3.6 - i * 0.38, -0.75) })
		end
		local stick = S.part({ size = Vector3.new(0.18, 0.18, 1.6), color = cB, life = 3.3 })
		local function tap(i)
			local r = ribs[i]
			if r and r.Parent then
				r.Material = Enum.Material.Neon
				stick.CFrame = CFrame.lookAt(r.Position + side * 0.9 - d * 0.6, r.Position)
				G.after(0.18, function()
					if r.Parent then
						r.Material = Enum.Material.SmoothPlastic
					end
				end, "scheletro costola")
			end
			if sk and sk.Parent then
				S.pose(sk, "ArmR", CFrame.Angles(-1.2 - (i % 2) * 0.5, 0, 0), 0.1)
				S.pose(sk, "LegL", CFrame.Angles(0, 0, (i % 2 == 0) and 0.5 or -0.2), 0.1)
				S.pose(sk, "LegR", CFrame.Angles(0, 0, (i % 2 == 0) and 0.2 or -0.5), 0.1)
			end
		end
		S.say(O + UP * 6, "UN PO' DI MUSICA?", cV, 0.8)
		S.warn(P, 4, 1.9, c)
		for n = 1, 3 do
			G.after(0.25 + n * 0.4, function()
				if not u.alive then
					return
				end
				tap(n)
				local note = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = NOTES[n], neon = true, life = 1 })
				S.fly(note, ribs[n].Position, P + UP * 1.5, 0.4, 5, function()
					S.remove(note)
					if not u.alive then
						return
					end
					S.show("label", P + UP * (5 + n * 0.5), { tx = WORDS[n], c = NOTES[n], size = 0.9 })
					S.show("glyphs", P + UP * 3, { tx = "♪", c = NOTES[n], n = 3, mode = "rise" })
					S.hit(u, P, 4, 3 * k, { knock = 5, fx = item.fx, bag = bag })
				end)
			end, "scheletro nota")
		end
		S.seq({
			{ 1.75, function()
				if not u.alive then
					return
				end
				S.say(O + UP * 6, "GRAN FINALE!", cV, 0.7)
				S.warn(P, 6, 0.75, c)
				for i = 1, 4 do
					G.after((i - 1) * 0.12, function()
						tap(i)
					end, "scheletro glissando")
				end
				S.show("glyphs", O + UP * 4, { tx = "♪♫", c = cV, n = 8, mode = "spin", dur = 1 })
			end },
			{ 2.5, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "DLIN-DLIN-DLIN!", c = cV, size = 1.2 })
				S.show("ring", P + UP, { c = cV, r = 6, dur = 0.4 })
				local _, list = S.hit(u, P, 6, 6 * k, { knock = 16, up = 6, fx = item.fx, bag = bag })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "confuse", 1.5, 1, u)
				end
				if sk and sk.Parent then
					S.spin(sk, 1, 0.5)
				end
			end },
			{ 3.0, function()
				if sk and sk.Parent then
					S.say(sk, "MUSICA DA BRIVIDI!", cB, 0.6)
					S.pose(sk, "ArmR", CFrame.new(), 0.2)
					S.fade(sk, 0.35)
				end
				for i = 1, 4 do
					S.fade(ribs[i], 0.3)
				end
				S.fade(stick, 0.3)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				concert(ps, item)
			end, "scheletro ballerino")
		end,
	}
end
