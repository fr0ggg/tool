-- ISOLA (stella K, costruzione): l'isoletta con la palma dove riposarti resta. In piu' sotto il nemico
-- spunta dal nulla un isolotto minuscolo con una palma sola, in mezzo a un anello d'acqua (l'avviso):
-- "NAUFRAGO!", e lui resta li' un attimo spaesato. Poi la palma si piega piano piano su di lui come una
-- molla, cigolando "CRIII...", e scatta: "SBOING!", e lo catapulta lontano. L'isolotto affonda: "BLUB".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SAND = Color3.fromRGB(235, 210, 150)
	local GRASS = Color3.fromRGB(80, 170, 80)
	local SEA = Color3.fromRGB(60, 170, 220)
	local TRUNK = Color3.fromRGB(150, 100, 60)
	local NS = 3

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cS = item.colors[1] or SAND
			local cG = item.colors[2] or GRASS
			local c = G.fxColor(item.fx, SEA)
			local L = 3.4
			local HIDE = CFrame.new(spot - UP * 30)
			local sea = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 11, 11), color = SEA, neon = true, transp = 0.5, life = L, cf = HIDE })
			local isle = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 6, 6), color = cS, mat = "Sand", life = L, cf = HIDE })
			local seg, leaf = {}, {}
			for i = 1, NS do
				seg[i] = S.part({ shape = "Cylinder", size = Vector3.new(1.9, 0.6 - i * 0.08, 0.6 - i * 0.08), color = TRUNK, mat = "Wood", life = L, cf = HIDE })
			end
			for i = 1, 4 do
				leaf[i] = S.part({ size = Vector3.new(0.7, 0.12, 2.8), color = cG, mat = "Grass", life = L, cf = HIDE })
			end
			local nut = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = Color3.fromRGB(110, 70, 40), life = L, cf = HIDE })
			-- st.y = isolotto che sale/affonda, st.bend = quanto la palma e' piegata verso il nemico (radianti)
			local st = { P = nil, d = dir, y = -2, bend = 0 }
			S.loop(function(dt, t)
				if not isle.Parent then
					return false
				end
				if not st.P then
					return true
				end
				local d = st.d
				local G0 = st.P + UP * st.y
				sea.CFrame = CFrame.new(st.P + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2)
				isle.CFrame = CFrame.new(G0 + UP * 0.3) * CFrame.Angles(0, 0, math.pi / 2)
				-- la palma: base sul bordo vicino a te, si piega verso il nemico (e oltre)
				local p = G0 - d * 2.3 + UP * 0.9
				local cf = S.face(p, d)
				for i = 1, NS do
					cf = cf * CFrame.Angles(-st.bend / NS, 0, 0)
					seg[i].CFrame = cf * CFrame.new(0, 0.95, 0) * CFrame.Angles(0, 0, math.pi / 2)
					cf = cf * CFrame.new(0, 1.9, 0)
				end
				for i = 1, 4 do
					local a = i * (math.pi / 2) + 0.4 + math.sin(t * 5) * 0.1
					leaf[i].CFrame = cf * CFrame.Angles(0, a, 0) * CFrame.new(0, 0.2, -1.3) * CFrame.Angles(-0.35, 0, 0)
				end
				nut.CFrame = cf * CFrame.new(0.3, -0.3, 0.3)
				return true
			end, L)
			S.seq({
				{ 0.2, function()
					local e = S.enemy(u, 55)
					local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
					local d = G.flatDir(G.pos(u), P)
					if d.Magnitude < 0.5 then
						d = dir
					end
					st.P, st.d = P, d
					S.warn(P, 3.5, 0.7, c)
				end },
				{ 0.55, function()
					S.anim(0.35, function(a)
						st.y = -2 + 2 * S.ease.back(a)
					end)
				end },
				{ 0.9, function()
					if not (S.alive(rec) and u.alive and st.P) then
						return
					end
					S.show("label", st.P + UP * 6, { tx = "NAUFRAGO!", c = cS, size = 1.1 })
					S.fx("spawn", { c = SEA, pos = st.P, r = 4 })
					S.hit(u, st.P, 3.5, 3 * k, { up = 8, stun = 0.9, fx = item.fx, bag = rec })
				end },
				{ 1.05, function()
					if not st.P then
						return
					end
					S.say(seg[NS], "CRIII...", TRUNK, 0.8)
					S.warn(st.P, 3.8, 0.85, cG)
					S.anim(0.8, function(a)
						st.bend = 1.5 * S.ease.inOut(a) + math.sin(a * 30) * 0.03
					end)
				end },
				{ 1.9, function()
					if not (S.alive(rec) and u.alive and st.P) then
						return
					end
					S.anim(0.25, function(a)
						st.bend = 1.5 - 2.1 * S.ease.out(a)
					end, function()
						S.anim(0.4, function(a)
							st.bend = -0.6 * (1 - S.ease.elastic(a))
						end)
					end)
					S.show("label", st.P + UP * 7, { tx = "SBOING!", c = cG, size = 1.4 })
					S.hit(u, st.P - st.d * 1.5, 4.2, 7 * k, { knock = 30, up = 22, fx = item.fx, bag = rec })
				end },
				{ 2.6, function()
					if not st.P then
						return
					end
					S.say(st.P + UP * 3, "BLUB", SEA, 0.5)
					S.anim(0.5, function(a)
						st.y = -2.5 * a
					end)
				end },
				{ 3.0, function()
					S.fade(sea, 0.3)
					S.fade(isle, 0.3)
					S.fade(nut, 0.3)
					for i = 1, NS do
						S.fade(seg[i], 0.3)
					end
					for i = 1, 4 do
						S.fade(leaf[i], 0.3)
					end
				end },
			})
		end,
	}
end
