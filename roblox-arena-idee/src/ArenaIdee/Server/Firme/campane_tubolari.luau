-- CAMPANE TUBOLARI (stella P, strike): i tre rintocchi che cadono dal cielo restano. In piu' davanti al
-- nemico spunta da terra la rastrelliera delle campane, con cinque tubi appesi in fila che puntano dritti
-- verso di lui: "DIN DON?". Il primo tubo si tira indietro da solo, "TIRA...", e il cerchio si accende... poi
-- parte: "DIN!", il colpo passa da un tubo all'altro come nel pendolino da scrivania, "DIN DIN DIN", e
-- l'ultimo tubo schizza fuori e gli suona in pieno: "DOOONG!". Poi i tubi tornano a sbattere avanti e
-- indietro sempre piu' piano, "clac... clac...", finche' tutto si ferma con un ultimo "DONG".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(205, 210, 220)
	local FRAME = Color3.fromRGB(90, 60, 40)
	local N = 5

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
			local cT = item.colors[1] or SILVER
			local cG = item.colors[2] or Color3.fromRGB(230, 190, 80)
			local c = G.fxColor(item.fx, cG)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.9
				local H = 11
				local tops, tubes, ang = {}, {}, {}
				for i = 1, N do
					tops[i] = P - d * (2 + (N - i) * 1.3)
					tubes[i] = S.part({ shape = "Cylinder", size = Vector3.new(8, 1.2, 1.2), color = cT, mat = "Metal", life = L })
					ang[i] = 0
				end
				local mid = (tops[1] + tops[N]) / 2
				local bar = S.part({ size = Vector3.new(0.6, 0.6, 7.6), color = cG, mat = "Metal", life = L })
				local cross = S.part({ size = Vector3.new(4, 0.6, 0.6), color = FRAME, mat = "Wood", life = L })
				local postA = S.part({ size = Vector3.new(0.6, H, 0.6), color = FRAME, mat = "Wood", life = L })
				local postB = S.part({ size = Vector3.new(0.6, H, 0.6), color = FRAME, mat = "Wood", life = L })
				local st = { y = -H }
				S.loop(function(dt, t)
					if not bar.Parent then
						return false
					end
					local lift = UP * st.y
					local base = CFrame.lookAt(mid + lift, mid + lift + d)
					bar.CFrame = base * CFrame.new(0, H + 0.4, 0)
					cross.CFrame = base * CFrame.new(0, H, 0)
					postA.CFrame = base * CFrame.new(1.8, H / 2, 0)
					postB.CFrame = base * CFrame.new(-1.8, H / 2, 0)
					for i = 1, N do
						local top = tops[i] + lift + UP * H
						tubes[i].CFrame = CFrame.lookAt(top, top + d) * CFrame.Angles(ang[i], 0, 0) * CFrame.new(0, -4.2, 0) * CFrame.Angles(0, 0, math.pi / 2)
					end
					return S.alive(rec)
				end, L)
				S.fx("build", { c = cG, pos = mid, r = 4 })
				S.anim(0.35, function(a)
					st.y = -H * (1 - S.ease.out(a))
				end)
				S.say(mid + UP * (H + 3), "DIN DON?", cG, 0.7)
				local function swing(i, to, time, done)
					local from = ang[i]
					S.anim(time, function(a)
						ang[i] = from + (to - from) * a
					end, done)
				end
				S.seq({
					{ 0.4, function()
						S.say(tubes[1], "TIRA...", cT, 0.6)
						swing(1, -1, 0.5)
						S.warn(P, 4, 1.05, c)
					end },
					{ 1.0, function()
						swing(1, 0, 0.18, function()
							S.show("label", tops[1] + UP * 6, { tx = "DIN!", c = cT, size = 0.9 })
							for i = 2, N - 1 do
								G.after((i - 1) * 0.06, function()
									swing(i, 0.06, 0.03, function()
										swing(i, 0, 0.03)
									end)
								end, "campane passa")
							end
							S.show("label", mid + UP * 9, { tx = "DIN DIN DIN", c = cT, size = 0.8 })
						end)
					end },
					{ 1.42, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						swing(N, 1.3, 0.2)
						G.after(0.05, function()
							if not u.alive then
								return
							end
							S.show("label", P + UP * 8, { tx = "DOOONG!", c = c, size = 1.4 })
							S.show("ring", P + UP * 3, { c = c, n = 3 })
							S.hit(u, P, 4, 9 * k, { knock = 40, up = 10, stun = 0.4, fx = item.fx, bag = rec })
						end, "campane dong")
					end },
					-- il pendolino continua da solo, sempre piu' piano
					{ 1.75, function()
						swing(N, 0, 0.25, function()
							swing(1, -0.6, 0.22, function()
								S.say(tubes[1], "clac...", cT, 0.4)
								swing(1, 0, 0.22, function()
									swing(N, 0.35, 0.2, function()
										swing(N, 0, 0.2)
									end)
								end)
							end)
						end)
					end },
					{ 3.0, function()
						S.show("label", mid + UP * (H + 2), { tx = "DONG", c = cG, size = 0.8 })
						S.anim(0.6, function(a)
							st.y = -H * a * a
						end)
					end },
					{ 3.5, function()
						for i = 1, N do
							S.fade(tubes[i], 0.3)
						end
						S.fade(bar, 0.3)
						S.fade(cross, 0.3)
						S.fade(postA, 0.3)
						S.fade(postB, 0.3)
					end },
				})
			end, "campane")
		end,
	}
end
