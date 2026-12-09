-- OSSOBUCO (stella R, melee): i colpi normali restano. Al primo colpo e poi ogni quattro accanto al nemico
-- si pianta in piedi una fetta di ossobuco gigante, con l'osso tondo e il midollo in mezzo. Trema tutta,
-- "BLUB... BLUB...", e il midollo salta fuori come un tappo: "PLOP!". Poi rimbalza come una pallina di
-- gomma, "BOING!", inseguendo il nemico (ogni rimbalzo ha il suo cerchio), e all'ultimo si spiaccica in
-- una nuvola verde di gremolata che rallenta: "SPLAT!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MEAT = Color3.fromRGB(150, 80, 50)
	local BONE = Color3.fromRGB(240, 230, 205)
	local MARROW = Color3.fromRGB(245, 200, 150)
	local HERB = Color3.fromRGB(110, 180, 70)

	local function pop(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 30)
		if not e then
			return
		end
		w.obT = G.now() + 3.2
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or BONE
		local cM = item.colors[2] or MEAT
		local c = G.fxColor(item.fx, MARROW)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local Q = S.ground(P + side * 5) + UP * 2.4
		local L = 2.9
		-- la fetta in piedi: carne fuori, anello d'osso, midollo al centro (asse verso il nemico)
		local face = CFrame.lookAt(Q, Q - side) * CFrame.Angles(0, math.pi / 2, 0)
		local meat = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 4.6, 4.6), color = cM, life = L, cf = face })
		local ring = S.part({ shape = "Cylinder", size = Vector3.new(1.3, 2.4, 2.4), color = cB, life = L, cf = face })
		local marrow = S.part({ shape = "Ball", size = Vector3.new(1.5, 1.5, 1.5), color = c, life = L, cf = face })
		S.anim(0.5, function(a)
			local f = face * CFrame.Angles(math.sin(a * 40) * 0.08, 0, 0)
			meat.CFrame = f
			ring.CFrame = f
			marrow.CFrame = f * CFrame.new(math.sin(a * 50) * 0.15, 0, 0)
		end)
		S.say(Q + UP * 3.5, "BLUB... BLUB...", cM, 0.6)
		-- il midollo-pallina: tre salti, ognuno col suo cerchio
		local hops = {
			{ 0, "PLOP!", 5, { knock = 4, fx = item.fx, bag = bag } },
			{ 0.7, "BOING!", 4, { knock = 4, up = 10, fx = item.fx, bag = bag } },
			{ 1.4, "SPLAT!", 7, { knock = 10, slow = 1.5, fx = item.fx, bag = bag } },
		}
		local from = Q
		for i = 1, #hops do
			local h = hops[i]
			G.after(h[1], function()
				if not (u.alive and marrow.Parent) then
					return
				end
				local T = P
				if i > 1 and e.alive then
					T = S.ground(G.pos(e))
				end
				S.warn(T, 3, 0.65, (i == 3) and HERB or c)
				G.after(0.3, function()
					if not (u.alive and marrow.Parent) then
						return
					end
					local a0 = (i == 1) and Q or marrow.Position
					S.fly(marrow, a0, T + UP * 0.8, 0.35, 3 + i, function()
						if not u.alive then
							return
						end
						S.show("label", T + UP * 5, { tx = h[2], c = (i == 3) and HERB or c, size = 0.9 + i * 0.15 })
						S.hit(u, T, 3, h[3] * k, h[4])
						if i == 3 then
							S.show("smoke", T + UP, { c = HERB, n = 4 })
							S.show("props", T + UP, { c = HERB, n = 8, mode = "wedge" })
							S.fade(marrow, 0.3)
						end
					end, 2)
				end, "ossobuco salto")
			end, "ossobuco midollo")
		end
		S.seq({
			{ 0.35, function()
				S.show("ring", Q, { c = cB, n = 1 })
			end },
			{ 2.2, function()
				S.fade(meat, 0.4)
				S.fade(ring, 0.4)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.obT or 0) then
				return
			end
			pop(ps, item, w)
		end,
	}
end
