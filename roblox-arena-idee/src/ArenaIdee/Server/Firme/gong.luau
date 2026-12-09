-- GONG (stella H, strike): il GOOONG normale che stordisce resta. In piu' davanti a te compare il gong sul suo
-- telaio e il suono si vede davvero: a ogni colpo di batacchio dal gong esce una grande "O" dorata che spinge avanti
-- le altre e la targa "NG" in testa alla fila: "GO... GOO... GOOOO...", la parola si allunga fino al nemico (il
-- cerchio e' l'avviso) e la targa lo urta. Poi il colpo pieno: tutte le O si accartocciano su di lui, "NG!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DARK = Color3.fromRGB(90, 30, 25)
	local WOOD = Color3.fromRGB(120, 70, 40)
	local NO = 6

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
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			local gold = item.colors[1] or Color3.fromRGB(230, 180, 60)
			local c = G.fxColor(item.fx, gold)
			local r = 2.6 * sz
			local R = 6 * sz
			local L = 3.5
			local fa = S.part({ size = Vector3.new(0.5, 2 * r + 2, 0.5), color = WOOD, mat = "Wood", life = L })
			local fb = S.part({ size = Vector3.new(0.5, 2 * r + 2, 0.5), color = WOOD, mat = "Wood", life = L })
			local fc = S.part({ size = Vector3.new(2 * r + 1.7, 0.5, 0.5), color = DARK, life = L })
			local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 2 * r, 2 * r), color = gold, mat = "Metal", life = L })
			local boss = S.part({ shape = "Cylinder", size = Vector3.new(0.6, r, r), color = DARK, mat = "Metal", life = L })
			local head = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = item.colors[2] or DARK, life = L })
			local stick = S.part({ size = Vector3.new(0.25, 0.25, 3), color = WOOD, life = L })
			local plate = S.part({ size = Vector3.new(2.6, 2.6, 0.5), color = DARK, mat = "Metal", transp = 1, life = L })
			local ohs, holes = {}, {}
			for i = 1, NO do
				ohs[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 2.6, 2.6), color = c, neon = true, transp = 1, life = L })
				holes[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.45, 1.3, 1.3), color = DARK, transp = 1, life = L })
			end
			-- pos/d: telaio; m: batacchio (0 riposo, 1 colpo, -1 rincorsa); n: O uscite; gap: distanza tra le O; squash: accartocciate
			local st = { pos = S.ground(G.pos(u) + dir * 5), d = dir, m = -0.3, n = 0, gap = 2, squash = 0, jit = 0 }
			local function D0()
				return st.pos + UP * (r + 1)
			end
			S.loop(function(dt, t)
				if not disc.Parent then
					return false
				end
				local sh = st.jit * math.sin(t * 60) * 0.2
				local F = S.face(st.pos, st.d) * CFrame.new(sh, 0, 0)
				fa.CFrame = F * CFrame.new(-r - 0.6, r + 1, 0)
				fb.CFrame = F * CFrame.new(r + 0.6, r + 1, 0)
				fc.CFrame = F * CFrame.new(0, 2 * r + 2, 0)
				local dc = F * CFrame.new(0, r + 1, 0) * CFrame.Angles(0, math.pi / 2, 0)
				disc.CFrame = dc
				boss.CFrame = dc
				local hp = F * CFrame.new(r * 0.6, r + 1, 0.7 + 2.3 * (1 - st.m))
				head.CFrame = hp
				stick.CFrame = hp * CFrame.new(0.4, -1.4, 0.2) * CFrame.Angles(0.5, 0, 0)
				-- la fila di O: la piu' vecchia davanti, la targa NG in testa
				local base = D0()
				local gap = st.gap * (1 - st.squash)
				local front = base + st.d * (0.8 + gap * st.n + st.squash * st.gap * st.n)
				for i = 1, NO do
					if i <= st.n then
						local p = front - st.d * (gap * (i - 0.5)) + UP * math.sin(t * 20 + i) * 0.1
						local cf = S.face(p, st.d) * CFrame.Angles(0, math.pi / 2, 0)
						ohs[i].Transparency = 0.1
						holes[i].Transparency = 0
						ohs[i].CFrame = cf
						holes[i].CFrame = cf
					end
				end
				if st.n > 0 then
					plate.Transparency = 0
					plate.CFrame = S.face(front + st.d * 0.3, st.d)
				end
				return t < L - 0.1
			end, L)
			local function swing(to, time, fn)
				local m0 = st.m
				S.anim(time, function(a)
					st.m = m0 + (to - m0) * a * a
				end, fn)
			end
			local P = nil
			local label = "G"
			local function strike()
				swing(1, 0.1, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					st.n = math.min(NO, st.n + 1)
					if st.n == 1 then
						S.say(plate, "NG", c, 1.3)
					end
					label = (st.n == 1) and "GO" or (label .. "O")
					S.show("label", disc.Position + UP * (r + 1.5), { tx = label .. "...", c = c, size = 0.8 + st.n * 0.08 })
					S.show("ring", disc.Position, { r = r + 1, c = c })
					swing(0, 0.08)
				end)
			end
			S.seq({
				{ 0.15, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 60)
					P = S.ground(e and G.pos(e) or (st.pos + dir * 15))
					local d = G.flatDir(st.pos, P)
					if d.Magnitude > 0.1 then
						st.d = d
					end
					local far = (P - st.pos).Magnitude
					st.gap = math.clamp((far - 2.2) / NO, 0.8, 7)
					S.warn(P, 3.6, 1.55, c)
				end },
				{ 0.3, strike },
				{ 0.52, strike },
				{ 0.74, strike },
				{ 0.96, strike },
				{ 1.18, strike },
				{ 1.4, strike },
				-- la targa NG arriva e lo urta
				{ 1.55, function()
					if not (P and S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 5, { tx = "TONK!", c = c, size = 0.9 })
					local ee = S.enemy(u, 80)
					print("DBG gong tonk", ee and (G.pos(ee) - P).Magnitude, G.now())
					S.hit(u, P, 3.6, 4 * k, { knock = 6, slow = 1, fx = item.fx, bag = rec })
					S.warn(P, R, 0.85, c)
					swing(-0.6, 0.55)
				end },
				-- il colpo pieno: le O si accartocciano tutte sul nemico
				{ 2.4, function()
					if not (P and S.alive(rec) and u.alive) then
						return
					end
					swing(1, 0.12, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.jit = 2
						S.anim(0.15, function(a)
							st.squash = a
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 7, { tx = "GOOOOOOOONG!", c = c, size = 1.5 })
							S.fx("nova", { c = c, pos = P + UP, r = R, big = true })
							S.shake(P, 1)
							local ee = S.enemy(u, 80)
							print("DBG gong final", ee and (G.pos(ee) - P).Magnitude, G.now())
							S.hit(u, P, R, 10 * k, { knock = 24, up = 10, stun = 1.2, fx = item.fx, bag = rec })
						end)
					end)
				end },
				{ 3, function()
					st.jit = 0
					local all = { fa, fb, fc, disc, boss, head, stick, plate }
					for i = 1, NO do
						all[#all + 1] = ohs[i]
						all[#all + 1] = holes[i]
					end
					for _, p in ipairs(all) do
						if p.Parent then
							S.fade(p, 0.4)
						end
					end
				end },
			})
		end,
	}
end
