-- PICCONE PIXEL (stella O, uproot): sradichi la zolla e la scagli come sempre. In piu' attorno al nemico
-- compaiono QUATTRO PICCONI PIATTI, disegnati come vecchi sprite a 8 bit con il contorno che sfarfalla: sono
-- "TROPPI SPRITE!" e se ne vede solo uno alla volta (il cerchio e' l'avviso). Poi si accendono tutti insieme
-- e calano di colpo: "TAC!". Ripartono a girargli attorno sfarfallando, "SFARFALLIO!", gli danno una
-- spazzata, "ZZZT!", e si sbriciolano in coriandoli colorati.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MAG = Color3.fromRGB(255, 60, 200)
	local YEL = Color3.fromRGB(255, 230, 60)
	local WHITE = Color3.fromRGB(255, 255, 255)
	local N = 4

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			if not (u and u.alive and u.root) then
				return
			end
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local c = G.fxColor(item.fx, MAG)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local L = 3.2
				local sp = {}
				for i = 1, N do
					local s = {}
					for j = 1, 3 do
						s[j] = S.part({ size = Vector3.new(0.9, 0.9, 0.2), color = YEL, neon = true, life = L })
					end
					s[4] = S.part({ size = Vector3.new(3.6, 0.9, 0.2), color = c, neon = true, life = L })
					s[5] = S.part({ size = Vector3.new(0.9, 0.9, 0.2), color = WHITE, neon = true, life = L })
					s[6] = S.part({ size = Vector3.new(0.9, 0.9, 0.2), color = WHITE, neon = true, life = L })
					sp[i] = s
				end
				local st = { th = -0.6, rr = 3.2, yaw = 0, spin = 0, flick = true, wob = 1 }
				S.loop(function(dt, t)
					if not sp[1][1].Parent then
						return false
					end
					st.yaw = st.yaw + dt * st.spin
					local vis = math.floor(t / 0.06) % N + 1
					local th = st.th + math.sin(t * 6) * 0.15 * st.wob
					for i = 1, N do
						local a = st.yaw + i * 2 * math.pi / N
						local rad = -Vector3.new(math.cos(a), 0, math.sin(a))
						local grip = P - rad * st.rr + UP * 2.2
						local h = UP * math.cos(th) + rad * math.sin(th)
						local p = -UP * math.sin(th) + rad * math.cos(th)
						local tr = (st.flick and i ~= vis) and 1 or 0
						local s = sp[i]
						for j = 1, 3 do
							s[j].CFrame = CFrame.fromMatrix(grip + h * (0.45 + 0.9 * (j - 1)), p, h)
						end
						local hd = grip + h * 3.2
						s[4].CFrame = CFrame.fromMatrix(hd, p, h)
						s[5].CFrame = CFrame.fromMatrix(hd + p * 2.2 - h * 0.6, p, h)
						s[6].CFrame = CFrame.fromMatrix(hd - p * 2.2 - h * 0.6, p, h)
						if not st.gone then
							for j = 1, 6 do
								s[j].Transparency = tr
							end
						end
					end
					return S.alive(rec)
				end, L)
				S.say(P + UP * 9, "TROPPI SPRITE!", c, 0.8)
				S.warn(P, 4.6, 1.1, c)
				S.seq({
					{ 1.1, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.flick = false
						st.wob = 0
						st.th = math.pi / 2
						S.show("label", P + UP * 6, { tx = "TAC!", c = YEL, size = 1.3 })
						S.show("ring", P + UP * 0.5, { c = c, r = 4.6, dur = 0.3 })
						S.fx("thud", { pos = P, r = 4 })
						S.hit(u, P, 4.6, 8 * k, { knock = 4, up = 12, fx = item.fx, bag = rec })
					end },
					{ 1.4, function()
						st.flick = true
						st.spin = 7
						S.show("label", P + UP * 7, { tx = "SFARFALLIO!", c = MAG, size = 0.9 })
						S.warn(P, 5.2, 0.6, c)
						S.anim(0.3, function(a)
							st.th = math.pi / 2 + (-0.3 - math.pi / 2) * a
							st.rr = 3.2 + 1.4 * a
						end)
					end },
					{ 2.0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "ZZZT!", c = WHITE, size = 1.1 })
						S.show("sparkle", P + UP * 2, { c = c, n = 10 })
						S.hit(u, P, 5.2, 4 * k, { knock = 16, fx = item.fx, bag = rec })
					end },
					{ 2.4, function()
						st.flick = false
						st.gone = true
						S.show("confetti", P + UP * 4, { c = MAG, c2 = YEL, n = 16 })
						for i = 1, N do
							for j = 1, 6 do
								sp[i][j].Transparency = 0
								S.fade(sp[i][j], 0.3)
							end
						end
					end },
				})
			end, "piccone_pixel")
		end,
	}
end
