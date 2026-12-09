-- PIANTA DA APPARTAMENTO (stella S, build): la piantina da salotto che spara semi resta. In piu' arriva un
-- FICUS nel suo vaso, trascinato fino accanto al nemico: "TRASLOCO!". Ma i ficus odiano essere spostati!
-- "MI AVETE SPOSTATO?!": offeso, perde TUTTE le foglie in un vortice che gira attorno al nemico (il cerchio
-- e' l'avviso) e resta coi rametti spogli a fare il broncio. "...VA BENE, MI ABITUO": tutte le foglie
-- tornano al loro posto nello stesso istante, "POP!", con un colpo che spinge via il nemico.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local POT = Color3.fromRGB(200, 110, 70)
	local LEAF = Color3.fromRGB(60, 160, 70)
	local BARK = Color3.fromRGB(120, 85, 55)
	local N = 8

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cP = item.colors[1] or POT
			local cL = item.colors[2] or LEAF
			local c = G.fxColor(item.fx, cL)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local sd = Vector3.new(-d.Z, 0, d.X)
				local T = S.ground(P + sd * 3.2)
				local L = 4
				local pot = S.part({ shape = "Cylinder", size = Vector3.new(2.2, 2.4, 2.4), color = cP, mat = "Slate", life = L })
				local trunk = S.part({ size = Vector3.new(0.45, 4, 0.45), color = BARK, mat = "Wood", life = L })
				local crowns = {}
				for i = 1, 3 do
					crowns[i] = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.2, 2.6), color = cL, mat = "Grass", life = L })
				end
				local leaves = {}
				for i = 1, N do
					leaves[i] = S.part({ size = Vector3.new(0.9, 0.12, 1.4), color = cL, transp = 1, life = L })
				end
				local cofs = { Vector3.new(0, 5, 0), Vector3.new(1, 4.2, 0.4), Vector3.new(-0.9, 4.4, -0.3) }
				-- at: dove sta il vaso; full: chioma (1 piena, 0.15 spoglia); lp: posizioni delle foglie volanti
				local st = { at = G.pos(u) + d * 3, full = 1, lp = nil, shake = 0 }
				S.loop(function(dt, t)
					if not pot.Parent then
						return false
					end
					local wob = math.sin(t * 30) * st.shake
					local b = CFrame.new(S.ground(st.at)) * CFrame.Angles(wob * 0.15, 0, wob * 0.1)
					pot.CFrame = b * CFrame.new(0, 1.1, 0) * CFrame.Angles(0, 0, math.pi / 2)
					trunk.CFrame = b * CFrame.new(0, 3.6, 0)
					for i = 1, 3 do
						local s = math.max(0.15, st.full)
						crowns[i].Size = Vector3.new(2.6 * s, 2.2 * s, 2.6 * s)
						crowns[i].CFrame = b * CFrame.new(cofs[i])
					end
					if st.lp then
						for i = 1, N do
							leaves[i].CFrame = st.lp[i]
						end
					end
					return true
				end, L)
				local from = st.at
				S.say(pot, "TRASLOCO!", cP, 0.5)
				S.anim(0.45, function(a)
					st.at = from:Lerp(T, S.ease.inOut(a))
					st.shake = 0.3 * math.sin(a * math.pi)
				end)
				local top = T + UP * 4.6
				local function vortice(a)
					local lp = {}
					for i = 1, N do
						local ang = i * math.pi * 2 / N + a * 9
						local r = 3 + math.sin(i * 1.7) * 0.8
						local h = 7 - 6.3 * a + math.sin(a * 12 + i) * 0.4
						local p = P + Vector3.new(math.cos(ang) * r, h, math.sin(ang) * r)
						lp[i] = CFrame.new(p) * CFrame.Angles(math.sin(a * 10 + i), ang, math.cos(a * 8 + i) * 0.6)
					end
					return lp
				end
				S.seq({
					{ 0.5, function()
						st.shake = 0.6
						S.say(pot, "MI AVETE SPOSTATO?!", c, 0.7)
						S.warn(P, 4, 0.8, c)
					end },
					{ 0.85, function()
						st.shake = 0
						S.say(top + UP, "OFFESO!", c, 0.5)
						for i = 1, N do
							leaves[i].Transparency = 0
						end
						S.anim(0.4, function(a)
							st.full = 1 - 0.85 * a
						end)
						local p0 = {}
						for i = 1, N do
							p0[i] = top + Vector3.new(math.cos(i) * 1.2, math.sin(i * 2) * 0.6, math.sin(i) * 1.2)
						end
						S.anim(1.3, function(a)
							if a < 0.25 then
								local tgt = vortice(0)
								local lp = {}
								for i = 1, N do
									lp[i] = CFrame.new(p0[i]:Lerp(tgt[i].Position, a * 4))
								end
								st.lp = lp
							else
								st.lp = vortice((a - 0.25) / 0.75)
							end
						end)
					end },
					{ 1.35, function()
						if u.alive then
							S.hit(u, P, 4, 3 * k, { knock = 3, slow = 1, fx = item.fx, bag = rec })
						end
					end },
					{ 1.85, function()
						if u.alive then
							S.hit(u, P, 4, 3 * k, { knock = 3, fx = item.fx, bag = rec })
						end
					end },
					{ 2.25, function()
						S.say(pot, "...VA BENE, MI ABITUO", cL, 0.8)
						S.warn(T, 5.2, 0.7, c)
					end },
					{ 2.95, function()
						if not u.alive then
							return
						end
						local ps0 = {}
						for i = 1, N do
							ps0[i] = st.lp and st.lp[i].Position or P
						end
						S.anim(0.15, function(a)
							local lp = {}
							for i = 1, N do
								lp[i] = CFrame.new(ps0[i]:Lerp(top, a))
							end
							st.lp = lp
						end, function()
							for i = 1, N do
								leaves[i].Transparency = 1
							end
							st.full = 1.25
							S.anim(0.3, function(a)
								st.full = 1.25 - 0.25 * a
							end)
						end)
						S.show("label", top + UP * 2, { tx = "POP!", c = cL, size = 1.3 })
						S.show("ring", T + UP, { c = cL, r = 5 })
						S.hit(u, T, 5.2, 7 * k, { knock = 20, up = 8, fx = item.fx, bag = rec })
					end },
					{ 3.5, function()
						for _, p in ipairs({ pot, trunk, crowns[1], crowns[2], crowns[3] }) do
							S.fade(p, 0.4)
						end
					end },
				})
			end, "pianta ficus")
		end,
	}
end
