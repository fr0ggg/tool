-- STUDENTE (stella R, shoot): gli aeroplanini di carta dall'ultimo banco restano. Al primo tiro e poi ogni quattro
-- lo studente ripassa con una MAPPA CONCETTUALE gigante: attorno al nemico spuntano quattro nuvolette colorate e
-- sotto di lui si allarga la nuvola grande dell'IDEA PRINCIPALE (e' l'avviso). "COLLEGO...": dalle nuvolette
-- partono le frecce, una alla volta, e gli arrivano addosso, "TOC!". Quando sono collegate tutte la nuvola
-- centrale si gonfia come un pallone e scoppia: "HO CAPITO TUTTO!", e lui vola in aria tra i coriandoli.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(250, 250, 245)
	local INK = Color3.fromRGB(40, 60, 130)
	local NODES = {
		Color3.fromRGB(255, 160, 160), Color3.fromRGB(160, 220, 255),
		Color3.fromRGB(180, 240, 160), Color3.fromRGB(255, 220, 130),
	}

	local function study(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not (e and u.root) then
			return
		end
		w.mapT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cP = item.colors[1] or PAPER
		local c = G.fxColor(item.fx, INK)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		local side = Vector3.new(-d.Z, 0, d.X)
		local dirs = { d, side, -d, -side }
		local L = 3
		local nodes, arrows = {}, {}
		for i = 1, 4 do
			nodes[i] = S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = NODES[i], life = L })
			arrows[i] = S.part({ size = Vector3.new(0.35, 0.35, 3), color = INK, neon = true, transp = 1, life = L })
		end
		local hub = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1, 1), color = cP, transp = 0.2, life = L })
		local puff = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = cP, transp = 1, life = L })
		local st = { nr = 0.3, hub = 1, arr = { -1, -1, -1, -1 }, puff = 0 }
		S.loop(function(dt, t)
			if not hub.Parent then
				return false
			end
			for i = 1, 4 do
				local N = P + dirs[i] * 7 + UP * (3 + math.sin(t * 3 + i) * 0.3)
				nodes[i].Size = Vector3.new(st.nr * 1.4, st.nr, st.nr * 1.4)
				nodes[i].CFrame = CFrame.new(N)
				local a = st.arr[i]
				if a >= 0 then
					local from = N:Lerp(P + UP * 2, a * 0.75)
					local to = N:Lerp(P + UP * 2, 0.25 + a * 0.75)
					local mid = (from + to) / 2
					arrows[i].Size = Vector3.new(0.35, 0.35, (to - from).Magnitude)
					arrows[i].CFrame = CFrame.lookAt(mid, to)
					arrows[i].Transparency = 0
				end
			end
			hub.Size = Vector3.new(0.2, st.hub, st.hub)
			hub.CFrame = CFrame.new(P + UP * 0.15) * CFrame.Angles(0, 0, math.pi / 2)
			if st.puff > 0 then
				puff.Transparency = 0.15
				puff.Size = Vector3.new(st.puff * 1.3, st.puff, st.puff * 1.3)
				puff.CFrame = CFrame.new(P + UP * (st.puff / 2))
			end
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.nr = 0.3 + 2.2 * S.ease.back(a)
			st.hub = 1 + 5 * S.ease.out(a)
		end)
		S.say(P + UP * 8, "MAPPA CONCETTUALE!", INK, 0.8)
		S.warn(P, 3, 1.6, c)
		for i = 1, 4 do
			local t0 = 0.55 + (i - 1) * 0.25
			G.after(t0, function()
				if i == 1 then
					S.say(P + UP * 8, "COLLEGO...", INK, 0.7)
				end
				S.anim(0.2, function(a)
					st.arr[i] = a
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 4.5 + dirs[i] * 1.5, { tx = "TOC!", c = NODES[i], size = 0.7 })
					S.hit(u, P, 3, 2 * k, { knock = 2, fx = item.fx, bag = bag })
				end)
			end, "studente freccia")
		end
		G.after(1.6, function()
			if u.alive then
				S.warn(P, 4.5, 0.75, c)
				S.anim(0.7, function(a)
					st.puff = 1 + 5 * a
				end)
			end
		end, "studente gonfia")
		G.after(2.35, function()
			if not u.alive then
				return
			end
			st.puff = 0
			puff.Transparency = 1
			S.show("label", P + UP * 7, { tx = "HO CAPITO TUTTO!", c = INK, size = 1.3 })
			S.show("confetti", P + UP * 3, { c = NODES[1], c2 = NODES[2], n = 12 })
			S.fx("pop", { c = cP, pos = P + UP * 2, r = 4.5 })
			S.hit(u, P, 4.5, 7 * k, { knock = 10, up = 14, fx = item.fx, bag = bag })
			for i = 1, 4 do
				S.fade(nodes[i], 0.3)
				S.fade(arrows[i], 0.3)
			end
			S.fade(hub, 0.3)
		end, "studente scoppio")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.mapT or 0) then
				return
			end
			G.after(0.1, function()
				study(ps, item, w)
			end, "studente")
		end,
	}
end
