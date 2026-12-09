-- ASPIRAFANTASMI (stella I, force): il risucchio a cono resta. Al primo colpo e poi ogni tre, dal nemico
-- salta fuori il suo fantasmino della paura ("UUUH!") e l'aspiratore lo tira via lungo il tubo, insieme a
-- lui: "GLOMP!", la boccia di vetro sulla tua schiena si gonfia e si illumina. Troppo pieno! Sul prato
-- compare la striscia verde, la boccia tossisce "BLEAH!" e risputa un fantasmone che travolge chi trova.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(120, 255, 140)
	local GHOST = Color3.fromRGB(245, 250, 255)
	local EYE = Color3.fromRGB(20, 20, 30)

	local function ghostAt(g, cf, s)
		g[1].Size = Vector3.new(1.6, 1.8, 1.6) * s
		g[1].CFrame = cf
		g[2].CFrame = cf * CFrame.new(-0.3 * s, 0.25 * s, -0.75 * s)
		g[3].CFrame = cf * CFrame.new(0.3 * s, 0.25 * s, -0.75 * s)
	end

	local function catch(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or GREEN)
		local P = S.ground(G.pos(e))
		local st = { s = 1, tank = 1.3 }
		local tank = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = c, mat = "Glass", transp = 0.4, life = 2.8 })
		local g = {
			S.part({ shape = "Ball", size = Vector3.new(1.6, 1.8, 1.6), color = GHOST, neon = true, transp = 0.2, life = 2.8 }),
			S.part({ shape = "Ball", size = Vector3.new(0.3, 0.4, 0.3), color = EYE, life = 2.8 }),
			S.part({ shape = "Ball", size = Vector3.new(0.3, 0.4, 0.3), color = EYE, life = 2.8 }),
		}
		local function nozzle()
			return u.root.Position + u.root.CFrame.LookVector * 2.2 + UP * 0.6
		end
		ghostAt(g, CFrame.lookAt(P + UP * 3, G.pos(u) + UP * 3), 1)
		S.loop(function()
			if not (tank.Parent and u.alive and u.root) then
				return false
			end
			tank.Size = Vector3.new(st.tank, st.tank, st.tank)
			tank.CFrame = CFrame.new(u.root.Position - u.root.CFrame.LookVector * (0.8 + st.tank / 2) + UP * 1)
			return true
		end, 2.8)
		S.say(P + UP * 6, "UUUH!", GHOST, 0.7)
		S.warn(P, 3, 0.6, c)
		-- risucchio del fantasmino (e un po' del nemico)
		G.after(0.6, function()
			if not u.alive then
				return
			end
			local n, list = S.hit(u, P, 3.2, 3 * k, { knock = 0, fx = item.fx, bag = w })
			for j = 1, #list do
				local t = list[j].u
				if t.alive then
					G.knock(t, G.flatDir(G.pos(t), G.pos(u)) * 22)
				end
			end
			local from = P + UP * 3
			S.anim(0.45, function(a)
				if u.alive and u.root and g[1].Parent then
					local p = from:Lerp(nozzle(), a * a) + UP * math.sin(a * 12) * 0.6
					ghostAt(g, CFrame.lookAt(p, nozzle() + u.root.CFrame.LookVector), 1 - a * 0.7)
				end
			end, function()
				for i = 1, 3 do
					g[i].Transparency = 1
				end
				S.show("label", nozzle() + UP * 2, { tx = "GLOMP!", c = c, size = 0.8 })
				S.anim(0.3, function(a)
					st.tank = 1.3 + 1.1 * S.ease.back(a)
				end)
				tank.Material = Enum.Material.Neon
			end)
		end, "aspirafantasmi")
		-- troppo pieno: striscia d'avviso, poi BLEAH!
		local A, B
		G.after(1.2, function()
			G.report("DBG", tostring(u.alive) .. " " .. tostring(A) .. " " .. tostring(G.now())) -- full", u.alive, u.root ~= nil, G.pos(u))
			if not (u.alive and u.root) then
				return
			end
			S.say(tank, "TROPPO PIENO!", c, 0.6)
			local d = S.dir(u, ps.aim)
			local en = S.enemy(u, 40)
			if en then
				d = G.flatDir(G.pos(u), G.pos(en))
			end
			A = S.ground(G.pos(u)) + d * 2
			B = A + d * 24
			S.part({ size = Vector3.new(3.6, 0.1, 24), cf = S.face((A + B) / 2 + UP * 0.08, d), color = c, neon = true, transp = 0.6, life = 0.8 })
			S.warn(B - d * 6, 3, 0.7, c)
		end, "aspirafantasmi")
		G.after(1.9, function()
			G.report("DBG", tostring(u.alive) .. " " .. tostring(A) .. " " .. tostring(G.now())) -- bleah", u.alive, A, B, S.enemy(u,60) and G.pos(S.enemy(u,60)))
			if not (u.alive and A) then
				return
			end
			st.tank = 1.3
			tank.Material = Enum.Material.Glass
			S.show("label", A + UP * 4, { tx = "BLEAH!", c = c, size = 1.1 })
			for i = 1, 3 do
				g[i].Transparency = (i == 1) and 0.15 or 0
			end
			local seen = {}
			local last = A + UP * 2.5
			S.anim(0.4, function(a)
				local p = A:Lerp(B, a) + UP * 2.5
				ghostAt(g, CFrame.lookAt(p, p + (B - A).Unit), 2.2)
				local hit = S.sweep(u, last, p, 2.2, 7 * k, { knock = 30, up = 10, fx = item.fx, bag = w }, seen)
				for j = 1, #hit do
					S.status(hit[j], "confuse", 1, 1, u)
					S.show("label", G.pos(hit[j]) + UP * 4, { tx = "BUUU!", c = GHOST, size = 0.9 })
				end
				last = p
			end, function()
				local en = S.enemy(u, 80)
				G.report("DBG2", tostring(en and G.pos(en)) .. " d=" .. tostring(en and G.hitDist(en, A + UP * 2.5, B + UP * 2.5)) .. " me=" .. tostring(G.pos(u)))
				for i = 1, 3 do
					S.fade(g[i], 0.3)
				end
				S.fade(tank, 0.3)
			end)
		end, "aspirafantasmi")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.ghostBusy or 0) then
				return
			end
			w.ghostBusy = G.now() + 2.6
			catch(ps, item, w)
		end,
	}
end
