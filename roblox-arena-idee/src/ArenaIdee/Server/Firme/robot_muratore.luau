-- ROBOT MURATORE (stella S, build): il fortino tirato su mattone su mattone resta. In piu' accanto a te si
-- pianta il robot muratore col caschetto e controlla se il nemico e' dritto col FILO A PIOMBO: il braccio
-- telescopico si allunga sopra di lui e il piombino scende piano piano fino in testa, "TOC!" (il cerchio
-- avvisa). "STORTO DI TRE GRADI!": il robot dà una bella oscillata per raddrizzarlo, "SWISH!"... poi
-- "PLIN!", il filo si spezza e il piombino gli casca dritto in testa: "A PIOMBO, PERFETTO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BRICK = Color3.fromRGB(190, 85, 55)
	local YEL = Color3.fromRGB(255, 205, 40)
	local BRASS = Color3.fromRGB(215, 170, 70)
	local STRING = Color3.fromRGB(245, 245, 235)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.6
			rec.expires = G.now() + 4.6
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cB = item.colors[1] or BRICK
			local cY = item.colors[2] or YEL
			local c = G.fxColor(item.fx, BRASS)
			local side = Vector3.new(-dir.Z, 0, dir.X)
			local R = S.ground(G.pos(u) + side * 4 - dir * 1)
			local L = 4.4
			local f = S.face(R, dir)
			local body = S.part({ size = Vector3.new(2, 2.6, 1.4), color = cB, mat = "Brick", cf = f * CFrame.new(0, 1.3, 0), life = L })
			local head = S.part({ size = Vector3.new(1.4, 1, 1.2), color = Color3.fromRGB(170, 175, 185), mat = "Metal", cf = f * CFrame.new(0, 3.1, 0), life = L })
			local helm = S.part({ shape = "Ball", size = Vector3.new(1.7, 1.2, 1.7), color = cY, cf = f * CFrame.new(0, 3.7, 0), life = L })
			local arm = S.part({ size = Vector3.new(0.4, 0.4, 1), color = cY, mat = "Metal", life = L })
			local str = S.part({ size = Vector3.new(0.08, 1, 0.08), color = STRING, life = L })
			local bob = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = c, mat = "Metal", life = L })
			local tip = S.part({ size = Vector3.new(0.4, 0.8, 0.4), color = c, mat = "Metal", life = L })
			local sh = f * CFrame.new(0.9, 2.6, 0)
			local st = { tip = sh.Position + UP, bob = sh.Position + UP * 0.5, cut = false }
			S.loop(function()
				if not body.Parent then
					return false
				end
				local a = sh.Position
				local len = math.max(0.5, (st.tip - a).Magnitude)
				arm.Size = Vector3.new(0.4, 0.4, len)
				arm.CFrame = CFrame.lookAt((a + st.tip) / 2, st.tip)
				local top = st.cut and (st.bob + UP * 1.5) or st.tip
				local sl = math.max(0.1, (top - st.bob).Magnitude)
				str.Size = Vector3.new(0.08, sl, 0.08)
				str.CFrame = CFrame.lookAt((top + st.bob) / 2, st.bob) * CFrame.Angles(math.pi / 2, 0, 0)
				str.Transparency = st.cut and 1 or 0
				bob.CFrame = CFrame.new(st.bob + UP * 0.4)
				tip.CFrame = CFrame.new(st.bob - UP * 0.3)
				return true
			end, L)
			S.say(helm, "VEDIAMO SE E' A PIOMBO...", cY, 0.8)
			local P, d, sd
			S.seq({
				{ 0.25, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 55)
					P = S.ground(e and G.pos(e) or (R + dir * 16))
					d = G.flatDir(R, P)
					if d.Magnitude < 0.1 then
						d = dir
					end
					sd = Vector3.new(-d.Z, 0, d.X)
					local t0, b0 = st.tip, st.bob
					S.anim(0.5, function(a)
						st.tip = t0:Lerp(P + UP * 10, S.ease.out(a))
						st.bob = st.tip - UP * (1 + 0 * b0.Y)
					end)
				end },
				{ 0.8, function()
					if not (P and S.alive(rec) and u.alive) then
						return
					end
					S.warn(P, 3, 0.7, c)
					S.anim(0.65, function(a)
						st.bob = P + UP * (9 - 3.6 * a)
					end, function()
						if S.alive(rec) and u.alive then
							S.show("label", P + UP * 7.5, { tx = "TOC!", c = c, size = 0.8 })
							S.hit(u, P, 3, 2 * k, { knock = 0, fx = item.fx, bag = rec })
						end
					end)
				end },
				{ 1.6, function()
					if not P then
						return
					end
					S.show("holo", head, { tx = "STORTO DI 3 GRADI!", c = cY, dur = 0.8 })
					S.say(helm, "RADDRIZZO!", cY, 0.6)
					S.warn(P, 3.6, 0.7, cY)
					S.anim(0.6, function(a)
						st.bob = P + UP * (5.4 + 3.6 * a) - sd * 5 * S.ease.out(a)
					end)
				end },
				{ 2.3, function()
					if not (P and S.alive(rec) and u.alive) then
						return
					end
					local seen = {}
					local last = st.bob
					S.anim(0.4, function(a)
						local ang = (-1 + 2 * a) * 0.9
						st.bob = P + UP * 10 + Vector3.new(0, -math.cos(ang) * 7, 0) + sd * math.sin(ang) * 6
						S.sweep(u, last, st.bob - UP * 2, 2.5, 4 * k, { knock = 16, fx = item.fx, bag = rec }, seen)
						last = st.bob - UP * 2
					end)
					S.show("label", P + UP * 6, { tx = "SWISH!", c = Color3.new(1, 1, 1), size = 0.9 })
				end },
				{ 2.75, function()
					if not P then
						return
					end
					local b0 = st.bob
					S.anim(0.35, function(a)
						st.bob = b0:Lerp(P + UP * 7, a)
					end)
					S.say(helm, "...ORA SI'?", cY, 0.5)
					S.warn(P, 3.6, 0.75, Color3.fromRGB(255, 80, 60))
				end },
				{ 3.3, function()
					if not (P and S.alive(rec) and u.alive) then
						return
					end
					st.cut = true
					S.show("label", st.tip + UP, { tx = "PLIN!", c = STRING, size = 0.7 })
					local b0 = st.bob
					S.anim(0.2, function(a)
						st.bob = b0:Lerp(P + UP * 0.4, a * a)
					end, function()
						if S.alive(rec) and u.alive then
							S.show("label", P + UP * 6, { tx = "TUNK! A PIOMBO, PERFETTO!", c = c, size = 1.2 })
							S.shake(P, 0.6)
							S.hit(u, P, 3.6, 8 * k, { knock = 4, stun = 0.8, fx = item.fx, bag = rec })
						end
					end)
				end },
				{ 4, function()
					for _, p in ipairs({ body, head, helm, arm, str, bob, tip }) do
						S.fade(p, 0.35)
					end
				end },
			})
		end,
	}
end
