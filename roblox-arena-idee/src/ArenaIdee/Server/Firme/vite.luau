-- VITE DA LEGNO (stella S, throw): la vite che gira e si pianta nel primo nemico resta. In piu' accanto al
-- nemico spunta una VITE GIGANTE sdraiata in salita che gira su se stessa come una coclea: il filetto fa da
-- scivolo al contrario e porta su tre palline di legno, "SU PER LA VITE!", "GIRA, GIRA...". Arrivata in cima
-- ogni pallina salta giu' addosso al nemico (ogni volta il cerchio avvisa): "TOC!", "TOC!" e l'ultima, la
-- piu' grossa, "TOOONC!". Poi la vite si svita e sparisce sottoterra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(195, 200, 210)
	local WOOD = Color3.fromRGB(205, 160, 105)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.8
			rec.expires = G.now() + 4.8
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cS = item.colors[1] or STEEL
			local cW = item.colors[2] or WOOD
			local c = G.fxColor(item.fx, cS)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = Vector3.new(0, 0, -1)
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local B = P - side * 7 + UP * 0.6
				local T = P - side * 2.2 + UP * 7.5
				local ax = (T - B).Unit
				local p2 = ax:Cross(d).Unit
				local LEN = (T - B).Magnitude
				local L = 4.3
				local shaft = S.part({ shape = "Cylinder", size = Vector3.new(LEN, 1.4, 1.4), color = cS, mat = "Metal", life = L })
				local head = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 3, 3), color = cS, mat = "Metal", life = L })
				local slot1 = S.part({ size = Vector3.new(0.2, 2.2, 0.35), color = Color3.fromRGB(70, 70, 80), life = L })
				local slot2 = S.part({ size = Vector3.new(0.2, 2.2, 0.35), color = Color3.fromRGB(70, 70, 80), life = L })
				local thread = {}
				for i = 1, 10 do
					thread[i] = S.part({ size = Vector3.new(0.5, 0.35, 1.1), color = cS, mat = "Metal", life = L })
				end
				local SIZES = { 1.5, 1.5, 2.5 }
				local balls = {}
				for i = 1, 3 do
					balls[i] = S.part({ shape = "Ball", size = Vector3.new(SIZES[i], SIZES[i], SIZES[i]), color = cW, mat = "Wood", transp = 1, life = L })
				end
				-- grow = esce da terra, spin = rotazione del filetto, s[i] = dove sta la pallina sul filetto (nil = altrove)
				local st = { grow = 0, spin = 0, spd = 0, s = {} }
				local function onAxis(s, ang, r)
					return B + ax * (LEN * s) + (d * math.cos(ang) + p2 * math.sin(ang)) * r
				end
				S.loop(function(dt)
					if not shaft.Parent then
						return false
					end
					st.spin = st.spin + st.spd * dt
					local sink = (1 - st.grow) * LEN
					local base = CFrame.lookAt(B - ax * sink, T - ax * sink)
					shaft.CFrame = base * CFrame.new(0, 0, -LEN / 2) * CFrame.Angles(0, math.pi / 2, 0)
					local hc = base * CFrame.Angles(0, 0, st.spin)
					head.CFrame = hc * CFrame.Angles(0, math.pi / 2, 0)
					slot1.CFrame = hc * CFrame.new(0, 0, 0.3)
					slot2.CFrame = hc * CFrame.new(0, 0, 0.3) * CFrame.Angles(0, 0, math.pi / 2)
					for i = 1, 10 do
						local s = (i - 0.5) / 10
						local pos = onAxis(s, i * 1.6 + st.spin, 0.85) - ax * sink
						thread[i].CFrame = CFrame.lookAt(pos, pos + ax)
					end
					for i = 1, 3 do
						if st.s[i] then
							balls[i].CFrame = CFrame.new(onAxis(st.s[i], st.spin + 1.2, 0.7 + SIZES[i] / 2) + UP * 0.3)
						end
					end
					return S.alive(rec)
				end, L)
				S.anim(0.4, function(a)
					st.grow = S.ease.back(a)
				end, function()
					st.spd = 9
					S.fx("thud", { pos = B, r = 3 })
					S.say(T + UP * 2, "SU PER LA VITE!", cS, 0.9)
				end)
				local function ride(i, t0, dmg, txt, last)
					G.after(t0, function()
						if not S.alive(rec) then
							return
						end
						balls[i].Transparency = 0
						st.s[i] = 0
						S.anim(1.0, function(a)
							st.s[i] = a
						end, function()
							st.s[i] = nil
							local from = balls[i].Position
							S.fly(balls[i], from, P + UP * (SIZES[i] / 2), 0.55, 4, function()
								S.show("label", P + UP * 5, { tx = txt, c = cW, size = last and 1.4 or 0.9 })
								S.shake(P, last and 0.4 or 0.15)
								if S.alive(rec) and u.alive then
									S.hit(u, P, last and 4.2 or 3.4, dmg, { knock = last and 24 or 8, up = last and 14 or 0, fx = item.fx, bag = rec })
								end
								S.anim(0.3, function(a)
									balls[i].Transparency = a
								end)
							end)
						end)
						G.after(0.4, function()
							S.warn(P, last and 4.2 or 3.4, 1.15, c)
						end, "vite avviso")
					end, "vite pallina")
				end
				ride(1, 0.5, 5 * k, "TOC!", false)
				ride(2, 1.1, 5 * k, "TOC!", false)
				ride(3, 1.7, 10 * k, "TOOONC!", true)
				S.seq({
					{ 1.2, function()
						S.say(T + UP * 2, "GIRA, GIRA...", cW, 0.8)
					end },
					{ 3.5, function()
						S.say(B + UP * 2, "SVITA!", cS, 0.6)
						st.spd = -14
						S.anim(0.6, function(a)
							st.grow = 1 - a
						end)
					end },
				})
			end, "vite")
		end,
	}
end
