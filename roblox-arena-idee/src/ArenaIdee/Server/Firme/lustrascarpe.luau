-- LUSTRASCARPE (stella K, trap): la passata di lucido che fa scivolare resta. In piu' la scatoletta di
-- lucido vola sul nemico, il coperchio salta via e sotto i suoi piedi si allarga una pozza di lucido nero
-- (l'avviso). Arrivano due spazzole che strofinano avanti e indietro, "SFRIT! SFRAT!", finche' il
-- pavimento brilla come uno specchio: "LUCIDO A SPECCHIO!". Poi lo straccio schiocca, "SCHIOCC!", e
-- lui parte scivolando lontano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local POLISH = Color3.fromRGB(25, 20, 20)
	local TIN = Color3.fromRGB(190, 160, 60)
	local WOOD = Color3.fromRGB(150, 95, 50)
	local RAG = Color3.fromRGB(230, 60, 50)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.9
			rec.expires = G.now() + 3.9
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cP = item.colors[1] or POLISH
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 240, 180))
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.5 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local T = 3.4
				local R = 4.2
				local tin = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 1.8, 1.8), color = item.colors[2] or TIN, mat = "Metal", life = T,
					cf = CFrame.new(G.pos(u) + UP * 2) * CFrame.Angles(0, 0, math.pi / 2) })
				local spotTin = P + side * (R + 1) + UP * 0.4
				S.fly(tin, tin.Position, spotTin, 0.4, 5, function()
					if not tin.Parent then
						return
					end
					tin.CFrame = CFrame.new(spotTin) * CFrame.Angles(0, 0, math.pi / 2)
					local lid = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1.9, 1.9), color = TIN, mat = "Metal", life = 1,
						cf = CFrame.new(spotTin + UP * 0.6) * CFrame.Angles(0, 0, math.pi / 2) })
					S.fly(lid, lid.Position, spotTin + side * 4, 0.6, 3, nil, 3)
					S.show("label", spotTin + UP * 3, { tx = "POP!", c = c, size = 0.7 })
				end)
				local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 1, 1), color = cP, mat = "Glass", life = T,
					cf = CFrame.new(P + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2) })
				local brushes = {}
				for i = 1, 2 do
					brushes[i] = {
						wood = S.part({ size = Vector3.new(1.4, 0.8, 3), color = WOOD, mat = "Wood", life = T, transp = 1 }),
						hair = S.part({ size = Vector3.new(1.2, 0.5, 2.8), color = Color3.fromRGB(40, 30, 25), mat = "Fabric", life = T, transp = 1 }),
					}
				end
				local st = { rub = false, ph = 0 }
				S.loop(function(dt, t)
					if not pool.Parent then
						return false
					end
					if st.rub then
						st.ph = st.ph + dt * 14
					end
					for i = 1, 2 do
						local s = (i == 1) and 1 or -1
						local q = P + side * (s * 1.6) + d * (math.sin(st.ph + i * math.pi) * 2.4) + UP * 0.7
						local cf = S.face(q, d)
						brushes[i].wood.CFrame = cf * CFrame.new(0, 0.5, 0)
						brushes[i].hair.CFrame = cf
					end
					return S.alive(rec)
				end, T)
				S.warn(P, R, 1.2, c)
				S.say(P + UP * 6, "UNA LUCIDATINA?", c, 0.8)
				S.seq({
					{ 0.4, function()
						S.anim(0.4, function(a)
							if pool.Parent then
								pool.Size = Vector3.new(0.12, R * 2 * S.ease.out(a), R * 2 * S.ease.out(a))
							end
						end)
					end },
					{ 0.7, function()
						for i = 1, 2 do
							brushes[i].wood.Transparency = 0
							brushes[i].hair.Transparency = 0
						end
						st.rub = true
					end },
					{ 1.2, function()
						if not u.alive then
							return
						end
						S.show("label", P + UP * 4, { tx = "SFRIT!", c = c, size = 0.8 })
						S.hit(u, P, R, 3 * k, { knock = 6, slow = 1, fx = item.fx, bag = rec })
					end },
					{ 1.6, function()
						if not u.alive then
							return
						end
						S.show("label", P + UP * 4.5, { tx = "SFRAT!", c = c, size = 0.9 })
						S.hit(u, P, R, 3 * k, { knock = 6, slow = 1, fx = item.fx, bag = rec })
						S.warn(P, R, 1.0, RAG)
					end },
					{ 2.0, function()
						st.rub = false
						pool.Reflectance = 0.7
						pool.Color = cP:Lerp(Color3.new(1, 1, 1), 0.25)
						S.say(P + UP * 7, "LUCIDO A SPECCHIO!", c, 0.8)
						S.show("sparkle", P + UP, { c = c, n = 16 })
						local rag = S.part({ size = Vector3.new(6, 0.2, 1.4), color = RAG, mat = "Fabric", life = 1, cf = S.face(P + UP * 1.5 - d * 3, side) })
						S.anim(0.5, function(a)
							if rag.Parent then
								rag.CFrame = S.face(P + UP * 1.5 - d * 3 + d * 6 * a * a, side) * CFrame.Angles(0, 0, math.sin(a * 20) * 0.3)
							end
						end)
					end },
					{ 2.6, function()
						if not u.alive then
							return
						end
						S.show("label", P + UP * 5, { tx = "SCHIOCC!", c = RAG, size = 1.2 })
						S.hit(u, P, R, 7 * k, { knock = 50, stun = 0.3, fx = item.fx, bag = rec })
					end },
					{ 2.9, function()
						S.fade(pool, 0.4)
						S.fade(tin, 0.3)
						for i = 1, 2 do
							S.fade(brushes[i].wood, 0.3)
							S.fade(brushes[i].hair, 0.3)
						end
					end },
				})
			end, "lustrascarpe")
		end,
	}
end
