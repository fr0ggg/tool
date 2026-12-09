-- VERME SPAZIALE (stella L, strike): il vermone spunta da terra come sempre. In piu' un verme spaziale rosa,
-- con gli occhialoni e due antenne, fa i SALTI DEL DELFINO nella sabbia: tre tuffi ad arco, uno dopo
-- l'altro, sempre piu' vicino al nemico ("HOP!... HOP!..."), e dove ricadra' si accende il cerchio. Al terzo
-- tuffo piomba di testa proprio su di lui: "SPLOFF!", lo spara in aria tra la sabbia, poi rispunta e fa
-- un rutto cosmico di stelline: "BURP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(250, 150, 190)
	local SAND = Color3.fromRGB(230, 200, 140)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4
			rec.expires = G.now() + 4
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cP = item.colors[2] or PINK
			local cS = item.colors[1] or SAND
			local c = G.fxColor(item.fx, cP)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 16))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local S0 = S.ground(G.pos(u) + d * 4)
				local hops = {
					{ a = S0, b = S.ground(S0:Lerp(P, 0.4) + side * 3), t0 = 0, T = 0.55, H = 6 },
				}
				hops[2] = { a = hops[1].b, b = S.ground(S0:Lerp(P, 0.72) - side * 3), t0 = 0.6, T = 0.55, H = 7 }
				hops[3] = { a = hops[2].b, b = P, t0 = 1.2, T = 0.6, H = 9 }
				hops[4] = { a = P, b = P, t0 = 2.05, T = 0.8, H = 5.5 }
				local function path(t)
					for i = #hops, 1, -1 do
						local h = hops[i]
						if t >= h.t0 then
							local x = math.clamp((t - h.t0) / h.T, 0, 1)
							return h.a:Lerp(h.b, x) + UP * (math.sin(math.pi * x) * h.H - 2.5)
						end
					end
					return hops[1].a - UP * 2.5
				end
				local segs = {}
				for j = 1, 7 do
					local s = 2.2 - j * 0.15
					segs[j] = S.part({ shape = "Ball", size = Vector3.new(s, s, s), color = (j % 2 == 0) and cS or cP, life = 3.6 })
				end
				local eyeL = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = Color3.new(1, 1, 1), mat = "Glass", life = 3.6 })
				local eyeR = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = Color3.new(1, 1, 1), mat = "Glass", life = 3.6 })
				local ant = S.part({ size = Vector3.new(1.6, 0.15, 0.15), color = c, neon = true, life = 3.6 })
				local st = { t = 0 }
				S.loop(function(dt)
					if not segs[1].Parent then
						return false
					end
					st.t = st.t + dt
					local hp = path(st.t)
					local ahead = path(st.t + 0.03)
					local look = ahead - hp
					if look.Magnitude < 0.01 then
						look = d
					elseif math.abs(look.Unit.Y) > 0.9 then
						look = d + look.Unit * 0.5
					end
					local cf = CFrame.lookAt(hp, hp + look)
					segs[1].CFrame = cf
					eyeL.CFrame = cf * CFrame.new(-0.5, 0.6, -0.6)
					eyeR.CFrame = cf * CFrame.new(0.5, 0.6, -0.6)
					ant.CFrame = cf * CFrame.new(0, 1.3, 0.2) * CFrame.Angles(0, 0, math.sin(st.t * 14) * 0.3)
					for j = 2, #segs do
						segs[j].CFrame = CFrame.new(path(st.t - (j - 1) * 0.07))
					end
					return S.alive(rec)
				end, 3.6)
				for i = 1, 3 do
					local h = hops[i]
					G.after(h.t0, function()
						if not S.alive(rec) then
							return
						end
						if i == 3 then
							local e2 = S.enemy(u, 60)
							if e2 then
								h.b = S.ground(G.pos(e2))
								P = h.b
								hops[4].a = P
								hops[4].b = P
							end
						end
						S.warn(h.b, i == 3 and 4.2 or 3, h.T, c)
						S.show("smoke", h.a, { c = cS, n = 4 })
						S.say(h.a + UP * 3, i == 3 and "TUFFOOO!" or "HOP!", c, 0.5)
					end, "verme salto")
					G.after(h.t0 + h.T, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.fx("thud", { pos = h.b, r = 2.5 })
						S.show("props", h.b + UP, { c = cS, n = 6, mode = "cube", dur = 0.6 })
						if i < 3 then
							S.hit(u, h.b, 3, 3 * k, { knock = 10, up = 10, fx = item.fx, bag = rec })
						else
							S.show("label", h.b + UP * 7, { tx = "SPLOFF!", c = c, size = 1.4 })
							S.shake(h.b, 1.2)
							S.hit(u, h.b, 4.2, 10 * k, { knock = 14, up = 40, stun = 0.5, fx = item.fx, bag = rec })
						end
					end, "verme tuffo")
				end
				-- rispunta e fa il rutto cosmico (solo spettacolo)
				G.after(2.4, function()
					if not S.alive(rec) then
						return
					end
					S.say(segs[1], "BURP!", c, 0.7)
					S.show("sparkle", P + UP * 4, { c = c, n = 10 })
					S.show("confetti", P + UP * 3, { c = cP, c2 = Color3.fromRGB(255, 240, 120), n = 8 })
				end, "verme rutto")
				G.after(2.9, function()
					for j = 1, #segs do
						S.fade(segs[j], 0.4)
					end
					S.fade(eyeL, 0.3)
					S.fade(eyeR, 0.3)
					S.fade(ant, 0.3)
				end, "verme via")
			end, "verme")
		end,
	}
end
