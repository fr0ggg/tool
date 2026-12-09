-- GONG (stella H, strike): il GOOONG normale che stordisce resta. In piu' davanti a te compare il gong sul
-- suo telaio: il batacchio lo colpisce, "GONG!", e lui comincia a ronzare, "MMMMMM...", e a tremare cosi'
-- forte che si mette a CAMMINARE DA SOLO: avanza a scatti verso il nemico con telaio e tutto, un saltello
-- per ogni vibrazione (il cerchio e' l'avviso). Arrivato davanti a lui lo urta ronzando, "BZZZ!", poi il
-- batacchio prende la rincorsa e lo suona a tutta forza: "GOOONG!", l'onda grande stordisce tutti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DARK = Color3.fromRGB(90, 30, 25)
	local WOOD = Color3.fromRGB(120, 70, 40)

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
			-- pos = base del telaio; d = verso dove guarda; hop/jit = saltello e tremito; m = batacchio (0 riposo, 1 colpo, -1 rincorsa)
			local st = { pos = S.ground(G.pos(u) + dir * 5), d = dir, hop = 0, jit = 0, m = -0.3 }
			S.loop(function(dt, t)
				if not disc.Parent then
					return false
				end
				local sh = st.jit * math.sin(t * 60) * 0.25
				local F = S.face(st.pos + UP * st.hop, st.d) * CFrame.Angles(0, 0, sh * 0.3) * CFrame.new(sh, 0, 0)
				fa.CFrame = F * CFrame.new(-r - 0.6, r + 1, 0)
				fb.CFrame = F * CFrame.new(r + 0.6, r + 1, 0)
				fc.CFrame = F * CFrame.new(0, 2 * r + 2, 0)
				local dc = F * CFrame.new(0, r + 1, 0) * CFrame.Angles(0, math.pi / 2, 0)
				disc.CFrame = dc
				boss.CFrame = dc
				-- il batacchio sta dietro al gong (verso di te)
				local hp = F * CFrame.new(r * 0.6, r + 1, 0.7 + 2.3 * (1 - st.m))
				head.CFrame = hp
				stick.CFrame = hp * CFrame.new(0.4, -1.4, 0.2) * CFrame.Angles(0.5, 0, 0)
				return t < L - 0.1
			end, L)
			local function swing(to, time, fn)
				local m0 = st.m
				S.anim(time, function(a)
					st.m = m0 + (to - m0) * a * a
				end, fn)
			end
			local P = nil
			S.seq({
				{ 0.1, function()
					swing(1, 0.18, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", disc.Position + UP * (r + 1.5), { tx = "GONG!", c = c, size = 1 })
						S.show("ring", disc.Position, { r = r + 2, c = c })
						swing(0, 0.25)
					end)
				end },
				-- comincia a ronzare e cammina verso il nemico a scatti
				{ 0.4, function()
					if not (S.alive(rec) and u.alive and disc.Parent) then
						return
					end
					local e = S.enemy(u, 60)
					local from = st.pos
					P = S.ground(e and G.pos(e) or (from + dir * 15))
					local d = G.flatDir(from, P)
					if d.Magnitude > 0.1 then
						st.d = d
					end
					local stop = P - st.d * 2.6
					if (stop - from).Magnitude < 1 or G.flatDir(from, stop):Dot(st.d) < 0 then
						stop = from
					end
					S.say(disc, "MMMMMM...", c, 1)
					S.warn(P, 3.6, 1.35, c)
					st.jit = 1
					local n = 6
					S.anim(1.2, function(a)
						local f = a * n
						local step = math.floor(f)
						local w = f - step
						st.hop = math.sin(w * math.pi) * 0.7
						st.pos = from:Lerp(stop, math.min(1, (step + S.ease.out(w)) / n))
					end, function()
						st.hop = 0
					end)
					for i = 1, 3 do
						G.after(i * 0.4, function()
							if disc.Parent then
								S.show("ring", st.pos + UP * 0.3, { r = 3, c = gold })
							end
						end, "gong passo")
					end
				end },
				{ 1.7, function()
					if not (P and S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 5, { tx = "BZZZ!", c = c, size = 0.9 })
					S.hit(u, P, 3.6, 4 * k, { knock = 6, slow = 1, fx = item.fx, bag = rec })
					S.warn(P, R * 1.2, 0.8, c)
					swing(-0.6, 0.6)
				end },
				-- il colpo pieno: GOOONG!
				{ 2.5, function()
					if not (P and S.alive(rec) and u.alive) then
						return
					end
					swing(1, 0.12, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.jit = 2
						S.show("label", P + UP * 7, { tx = "GOOONG!", c = c, size = 1.5 })
						S.fx("nova", { c = c, pos = P + UP, r = R * 1.2, big = true })
						S.shake(P, 1)
						S.hit(u, P, R * 1.2, 10 * k, { knock = 24, up = 10, stun = 1.2, fx = item.fx, bag = rec })
					end)
				end },
				{ 3.0, function()
					st.jit = 0
					for _, p in ipairs({ fa, fb, fc, disc, boss, head, stick }) do
						if p.Parent then
							S.fade(p, 0.4)
						end
					end
				end },
			})
		end,
	}
end
