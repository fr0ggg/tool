-- BANDIERA (stella S, build): pianti la bandiera che cura la tua squadra come sempre. In piu' accanto al
-- nemico spunta un pennone altissimo con la carrucola in cima, e la corda scende col moschettone: "CLIC!"
-- (il cerchio e' l'avviso), lo aggancia per la cintura. "ALZABANDIERA!": la manovella cigola, "CRIC...
-- CRIC...", e su per il pennone salgono a strattoni la tua bandiera a pallini e il nemico appeso sotto.
-- In cima la corda fa "TWANG!" e si sgancia: lui ricade giu' con un tonfo, e la bandiera sventola lassu'.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local POLE = Color3.fromRGB(200, 200, 210)
	local ROPE = Color3.fromRGB(240, 230, 200)
	local H = 14

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.9
			rec.expires = G.now() + 3.9
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cF = item.colors[1] or Color3.fromRGB(220, 50, 50)
			local cD = item.colors[2] or Color3.fromRGB(250, 250, 250)
			local c = G.fxColor(item.fx, cF)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = Vector3.new(0, 0, -1)
				end
				local sd = Vector3.new(-d.Z, 0, d.X)
				local Q = P + sd * 2.6
				local L = 3.5
				local pole = S.part({ shape = "Cylinder", size = Vector3.new(H, 0.45, 0.45), color = POLE, mat = "Metal", life = L })
				local wheel = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.2, 1.2), color = cF, life = L })
				local rope = S.part({ size = Vector3.new(0.12, 0.12, 1), color = ROPE, life = L })
				local clip = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = Color3.fromRGB(150, 150, 160), mat = "Metal", life = L })
				local cloth = S.part({ size = Vector3.new(0.15, 2.6, 3.8), color = cF, mat = "Fabric", life = L })
				local dots = {}
				for i = 1, 3 do
					dots[i] = S.part({ shape = "Ball", size = Vector3.new(0.3, 0.7, 0.7), color = cD, life = L })
				end
				-- clip = dove sta il moschettone, flag = altezza della bandiera, hooked = il nemico appeso
				local st = { rise = -H, clip = Q + UP * H, flag = 2, spin = 0, flap = 0, hooked = nil }
				S.loop(function(dt, t)
					if not pole.Parent then
						return false
					end
					local q = Q + UP * st.rise
					pole.CFrame = CFrame.new(q + UP * H / 2) * CFrame.Angles(0, 0, math.pi / 2)
					local top = q + UP * (H + 0.4)
					wheel.CFrame = CFrame.lookAt(top, top + sd) * CFrame.Angles(0, math.pi / 2, st.spin)
					if st.hooked and st.hooked.alive then
						st.clip = G.pos(st.hooked) + UP * 1.2
					end
					local cp = st.clip
					rope.Size = Vector3.new(0.12, 0.12, math.max(0.2, (top - cp).Magnitude))
					rope.CFrame = CFrame.lookAt((top + cp) / 2, cp)
					clip.CFrame = CFrame.new(cp)
					local fy = q + UP * math.min(H - 1.5, st.flag)
					local wave = math.sin(t * 9) * (0.15 + st.flap)
					local cf = CFrame.lookAt(fy - d * 1.9, fy - d * 1.9 + sd) * CFrame.Angles(0, wave, 0)
					cloth.CFrame = cf
					for i = 1, 3 do
						dots[i].CFrame = cf * CFrame.new(-0.1, (i - 2) * 0.7, (i - 2) * 1)
					end
					return true
				end, L)
				S.anim(0.35, function(a)
					st.rise = -H * (1 - S.ease.out(a))
				end)
				S.anim(0.6, function(a)
					st.clip = (Q + UP * H):Lerp(P + UP * 1.2, S.ease.inOut(a))
				end)
				S.warn(P, 3.5, 0.7, c)
				local function crank(word)
					S.say(Q + UP * 3, word, ROPE, 0.4)
					S.anim(0.3, function(a, dt)
						st.spin = st.spin + 18 * dt
						st.flag = st.flag + 8 * dt
					end)
				end
				S.seq({
					{ 0.7, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 4, { tx = "CLIC!", c = c, size = 0.9 })
						local _, list = S.hit(u, P, 3.5, 4 * k, { stun = 0.5, fx = item.fx, bag = rec })
						if list and list[1] then
							st.hooked = list[1].u
						end
					end },
					{ 0.9, function()
						S.say(Q + UP * (H + 2), "ALZABANDIERA!", cF, 0.8)
						crank("CRIC...")
					end },
					{ 1.4, function()
						if st.hooked and st.hooked.alive and S.alive(rec) and u.alive then
							S.hitOne(u, st.hooked, 3 * k, { up = 14, fx = item.fx, bag = rec })
						end
						crank("CRIC...")
					end },
					{ 1.9, function()
						if st.hooked and st.hooked.alive and S.alive(rec) and u.alive then
							S.hitOne(u, st.hooked, 3 * k, { up = 18, fx = item.fx, bag = rec })
						end
						S.anim(0.4, function(a)
							st.flag = st.flag + (H - st.flag) * a
						end)
					end },
					{ 2.3, function()
						local t = st.hooked
						st.P2 = S.ground((t and t.alive) and G.pos(t) or P)
						st.hooked = nil
						S.show("label", Q + UP * (H - 2), { tx = "TWANG!", c = ROPE, size = 1 })
						S.fade(rope, 0.2)
						S.fade(clip, 0.2)
						st.flap = 0.4
						S.warn(st.P2, 4, 0.6, c)
					end },
					{ 2.9, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", st.P2 + UP * 4, { tx = "TONF!", c = cF, size = 1.1 })
						S.fx("thud", { pos = st.P2, r = 4 })
						S.hit(u, st.P2, 4, 7 * k, { knock = 14, fx = item.fx, bag = rec })
						S.show("confetti", Q + UP * H, { c = cF, c2 = cD, n = 8 })
					end },
					{ 3.2, function()
						S.fade(pole, 0.3)
						S.fade(wheel, 0.3)
						S.fade(cloth, 0.3)
						for i = 1, 3 do
							S.fade(dots[i], 0.3)
						end
					end },
				})
			end, "bandiera")
		end,
	}
end
