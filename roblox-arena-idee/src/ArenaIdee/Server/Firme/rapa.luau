-- RAPA (stella Q, uproot): tira, tira, tira... la rapa esce e la scagli, come sempre. In piu' accanto al
-- nemico spunta una seconda RAPA gigante che si mette in punta sulla radice e gira come una trottola, con le
-- foglie aperte a gonnellina: gli gira attorno sempre piu' vicino e gli passa in mezzo, "VRRRUM!". Poi la
-- rapa ne ha abbastanza: "SI RIPIANTA!", fa un salto e si rituffa nella terra di punta proprio sul nemico
-- (cerchio d'avviso), in una fontana di zolle. Restano fuori solo le foglie: "QUI STO BENE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 240, 230)
	local PURPLE = Color3.fromRGB(150, 60, 160)
	local LEAF = Color3.fromRGB(70, 160, 60)
	local SOIL = Color3.fromRGB(120, 85, 55)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cW = item.colors[1] or WHITE
			local cV = item.colors[2] or PURPLE
			local c = G.fxColor(item.fx, Color3.fromRGB(200, 150, 90))
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.7
				local root = S.part({ shape = "Cylinder", size = Vector3.new(2.4, 0.5, 0.5), color = cW, life = L })
				local bulb = S.part({ shape = "Ball", size = Vector3.new(4, 4, 4), color = cW, life = L })
				local cap = S.part({ shape = "Ball", size = Vector3.new(3.6, 3.2, 3.6), color = cV, life = L })
				local leaves = {}
				for i = 1, 3 do
					leaves[i] = S.part({ size = Vector3.new(1, 0.15, 3.4), color = LEAF, mat = "Grass", life = L })
				end
				local st = { pos = S.ground(P + side * 5), y = -7, spin = 0, spd = 0, open = 0, wob = 0 }
				S.loop(function(dt, t)
					if not bulb.Parent then
						return false
					end
					st.spin = st.spin + st.spd * dt
					local wf = Vector3.new(math.cos(t * 6), 0, math.sin(t * 6))
					local F = CFrame.new(st.pos + UP * st.y)
					if st.wob > 0.001 then
						F = F * CFrame.fromAxisAngle(UP:Cross(wf).Unit, st.wob)
					end
					F = F * CFrame.Angles(0, st.spin, 0)
					root.CFrame = F * CFrame.new(0, 1.2, 0) * CFrame.Angles(0, 0, math.pi / 2)
					bulb.CFrame = F * CFrame.new(0, 3.8, 0)
					cap.CFrame = F * CFrame.new(0, 4.9, 0)
					for i = 1, 3 do
						leaves[i].CFrame = F * CFrame.new(0, 6.2, 0) * CFrame.Angles(0, i * 2 * math.pi / 3, 0) * CFrame.Angles(1.2 - 0.95 * st.open, 0, 0) * CFrame.new(0, 0, -1.7)
					end
					return S.alive(rec)
				end, L)
				S.fx("uproot", { pos = st.pos, r = 3 })
				S.anim(0.3, function(a)
					st.y = -7 * (1 - S.ease.back(a))
				end)
				S.say(st.pos + UP * 9, "SI BALLA!", cV, 0.6)
				local Q = P
				S.seq({
					{ 0.35, function()
						S.anim(0.5, function(a)
							st.spd = 25 * a
							st.open = a
						end)
						S.warn(P, 4, 1.25, c)
						local a0 = math.atan2(side.Z, side.X)
						S.anim(1.25, function(a)
							local ang = a0 + a * math.pi * 2.2
							local r = 5 * (1 - a * a)
							st.pos = S.ground(P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * r)
							st.wob = 0.08
						end)
					end },
					{ 1.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 8, { tx = "VRRRUM!", c = cV, size = 1.2 })
						S.show("ring", P + UP, { c = LEAF, r = 4, n = 2 })
						local _, list = S.hit(u, P, 4, 6 * k, { knock = 14, fx = item.fx, bag = rec })
						for i = 1, #(list or {}) do
							S.status(list[i].u, "confuse", 1.2)
						end
					end },
					{ 1.75, function()
						local t = (e and e.alive) and e or S.enemy(u, 60)
						Q = S.ground(t and G.pos(t) or P)
						S.say(st.pos + UP * 9, "SI RIPIANTA!", cW, 0.7)
						S.warn(Q, 4.5, 0.8, c)
						st.wob = 0
						local from = st.pos
						S.anim(0.45, function(a)
							st.pos = from:Lerp(Q, a)
							st.y = 10 * 4 * a * (1 - a) + 4 * a
							st.spd = 25 + 25 * a
							st.open = 1 - a
						end)
					end },
					{ 2.2, function()
						S.anim(0.2, function(a)
							st.y = 4 - 9.6 * a * a
						end)
					end },
					{ 2.55, function()
						st.spd = 0
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", Q + UP * 6, { tx = "PIANTATA!", c = cW, size = 1.3 })
						S.show("props", Q + UP, { mode = "cube", c = SOIL, c2 = LEAF, n = 12, r = 7, size = 0.5 })
						S.fx("uproot", { pos = Q, r = 4.5 })
						S.shake(Q, 0.5)
						S.hit(u, Q, 4.5, 9 * k, { knock = 18, up = 14, fx = item.fx, bag = rec })
					end },
					{ 2.75, function()
						S.say(Q + UP * 3, "QUI STO BENE!", LEAF, 0.6)
						S.anim(0.5, function(a)
							st.open = 0.5 + 0.5 * math.sin(a * math.pi * 4)
						end)
					end },
					{ 3.3, function()
						for _, p in ipairs({ root, bulb, cap, leaves[1], leaves[2], leaves[3] }) do
							S.fade(p, 0.35)
						end
					end },
				})
			end, "rapa")
		end,
	}
end
