-- POZZO DI PETROLIO (stella J, strike): accanto al nemico spunta da terra una pompa a bilanciere nera e
-- gialla, quella che dondola la testa come un cavallo che beve. "CIUF... CIUF... CIUF...": a ogni inchino
-- sotto il nemico si allarga una pozza nera e appiccicosa (l'avviso). Al terzo: "C'E' PETROLIO!" e dalla
-- pozza erutta un getto nero altissimo che lancia in aria; poi le gocce ricadono in tre cerchi intorno.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local OIL = Color3.fromRGB(20, 18, 22)
	local YELLOW = Color3.fromRGB(245, 195, 40)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.4)
			local oil = item.colors[1] or OIL
			local paint = item.colors[2] or YELLOW
			local c = G.fxColor(item.fx, paint)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				-- la pompa: il perno sta di lato, la testa a cavallo arriva sopra la pozza
				local B = P + side * 6 * sz
				local face = G.flatDir(B, P)
				local L = 3.3
				local base = S.part({ size = Vector3.new(3, 0.6, 7) * sz, color = oil, mat = "Metal", life = L })
				local legA = S.part({ size = Vector3.new(0.4, 5, 0.4) * sz, color = paint, mat = "Metal", life = L })
				local legB = S.part({ size = Vector3.new(0.4, 5, 0.4) * sz, color = paint, mat = "Metal", life = L })
				local beam = S.part({ size = Vector3.new(0.7, 0.7, 7.5) * sz, color = paint, mat = "Metal", life = L })
				local head = S.part({ shape = "Wedge", size = Vector3.new(1.2, 2.4, 1.6) * sz, color = oil, mat = "Metal", life = L })
				local weight = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 2.2, 2.2) * sz, color = oil, mat = "Metal", life = L })
				local puddle = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 1, 1), color = oil, mat = "Glass", life = 3.6 })
				local st = { rise = 0, ang = 0, speed = 4, r = 0.5, pc = P }
				S.anim(0.35, function(a)
					st.rise = S.ease.back(a)
				end)
				S.loop(function(dt, t)
					if not (beam.Parent and S.alive(rec)) then
						return false
					end
					st.ang = st.ang + dt * st.speed
					local tilt = math.sin(st.ang) * 0.35
					local root = S.face(B + UP * (5 * st.rise - 5), face)
					base.CFrame = root * CFrame.new(0, 0.3 * sz, 0)
					legA.CFrame = root * CFrame.new(-0.7 * sz, 2.6 * sz, 0) * CFrame.Angles(0, 0, -0.15)
					legB.CFrame = root * CFrame.new(0.7 * sz, 2.6 * sz, 0) * CFrame.Angles(0, 0, 0.15)
					local pivot = root * CFrame.new(0, 5 * sz, 0) * CFrame.Angles(tilt, 0, 0)
					beam.CFrame = pivot
					head.CFrame = pivot * CFrame.new(0, -0.6 * sz, -4 * sz) * CFrame.Angles(0, math.pi, 0)
					weight.CFrame = pivot * CFrame.new(0, -0.8 * sz, 3.6 * sz) * CFrame.Angles(0, 0, math.pi / 2)
					if puddle.Parent then
						puddle.CFrame = CFrame.new(st.pc + UP * 0.07) * CFrame.Angles(0, 0, math.pi / 2)
						puddle.Size = Vector3.new(0.12, st.r * 2, st.r * 2)
					end
					return t < 3.2
				end, 3.3)
				local R = 4.2 * sz
				S.warn(P, R, 1.7, oil)
				for i = 1, 3 do
					G.after(0.35 + (i - 1) * 0.45, function()
						if not (S.alive(rec) and beam.Parent) then
							return
						end
						st.speed = 4 + i * 2.5
						local r0 = st.r
						S.anim(0.3, function(a)
							st.r = r0 + (R * i / 3 - r0) * S.ease.out(a)
						end)
						S.show("label", B + UP * (8 + i * 0.6) * sz, { tx = "CIUF...", c = paint, size = 0.7 })
						S.show("smoke", P + UP * 0.5, { c = oil, n = 2, r = st.r })
					end, "pozzo ciuf")
				end
				-- la pozza appiccica gia' (avviso partito da 0,75 s)
				G.after(0.95, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local _, list = S.hit(u, P, R * 0.7, 2 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = rec })
					for j = 1, #(list or {}) do
						S.status(list[j].u, "sticky", 1.2)
					end
				end, "pozzo pozza")
				-- la vena di petrolio insegue il nemico sotto terra: il getto esce dove sta adesso
				local Q = P
				G.after(1.5, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local t2 = S.enemy(u, 60)
					if t2 and (S.ground(G.pos(t2)) - P).Magnitude < 20 then
						Q = S.ground(G.pos(t2))
					end
					S.anim(0.3, function(a)
						st.pc = P:Lerp(Q, a)
					end)
					if (Q - P).Magnitude > 1 then
						S.fx("line", { from = P + UP * 0.1, to = Q + UP * 0.1, c = oil, w = 1.5 })
					end
					S.say(B + UP * 9 * sz, "C'E' PETROLIO!", c, 0.9)
					S.warn(Q, R, 0.55, c)
					S.shake(Q, 0.4)
				end, "pozzo avviso")
				-- il getto nero
				G.after(2.05, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.fx("geyser", { c = oil, pos = Q, r = R })
					S.show("label", Q + UP * 9, { tx = "GLOP-SPLOOSH!", c = paint, size = 1.3 })
					local jet = S.part({ shape = "Cylinder", size = Vector3.new(1, 3, 3), color = oil, mat = "Glass", life = 1.4 })
					S.anim(0.35, function(a)
						if jet.Parent then
							local h = 2 + 20 * S.ease.out(a)
							jet.Size = Vector3.new(h, 3 * sz, 3 * sz)
							jet.CFrame = CFrame.new(Q + UP * (h / 2)) * CFrame.Angles(0, 0, math.pi / 2)
						end
					end, function()
						S.fade(jet, 0.8)
					end)
					local _, list = S.hit(u, Q, R, 9 * k, { knock = 6, up = 24, fx = item.fx, bag = rec })
					for j = 1, #(list or {}) do
						S.status(list[j].u, "sticky", 1.5)
					end
					-- le gocce che ricadono
					for i = 1, 3 do
						local a = i * 2.09 + 0.5
						local D = S.ground(Q + (side * math.cos(a) + d * math.sin(a)) * 5.5 * sz)
						S.warn(D, 2.6, 0.6, oil)
						local drop = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = oil, mat = "Glass", life = 1 })
						S.fly(drop, Q + UP * 18, D + UP * 0.5, 0.6, 4, function()
							S.remove(drop)
							S.fx("pop", { c = oil, pos = D + UP * 0.5, r = 2 })
							if u.alive then
								S.hit(u, D, 2.6, 2 * k, { knock = 4, slow = 1.5, fx = item.fx, bag = rec })
							end
						end)
					end
					S.fade(puddle, 1.4)
				end, "pozzo getto")
				G.after(2.9, function()
					local list = { base, legA, legB, beam, head, weight }
					for j = 1, #list do
						S.fade(list[j], 0.4)
					end
				end, "pozzo via")
			end, "pozzo")
		end,
	}
end
