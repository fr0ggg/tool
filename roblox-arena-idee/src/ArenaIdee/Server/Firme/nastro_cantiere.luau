-- NASTRO DA CANTIERE (stella Q, trap): le zone col nastro dove si resta impigliati restano. In piu' un
-- rotolo di nastro bianco e rosso vola dal nemico e gli gira attorno, avvolgendolo a spirale ("ZONA
-- CHIUSA!", il cerchio e' l'avviso). Il rotolo torna da te: "IL CAPO LO TENGO IO!". Poi "TIRA!": il nastro
-- si srotola tutto di colpo e il nemico gira come una TROTTOLA, "TROTTOLAAA!", e schizza via confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(225, 40, 40)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local NSEG = 12
	local R = 3.2

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cA = item.colors[1] or RED
				local cB = item.colors[2] or WHITE
				local c = G.fxColor(item.fx, cA)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				local L = 4
				local roll = S.part({ shape = "Cylinder", size = Vector3.new(0.9, 1.8, 1.8), color = cB, life = L })
				local core = S.part({ shape = "Cylinder", size = Vector3.new(1, 0.8, 0.8), color = Color3.fromRGB(150, 110, 70), life = L })
				local segs = {}
				local st = { pos = G.pos(u) + UP * 2, spin = 0, pulled = 0 }
				S.loop(function(dt, t)
					if not roll.Parent then
						return false
					end
					st.spin = st.spin + dt * 12
					local cf = CFrame.new(st.pos) * CFrame.Angles(0, 0, math.pi / 2) * CFrame.Angles(st.spin, 0, 0)
					roll.CFrame = cf
					core.CFrame = cf
					return S.alive(rec)
				end, L)
				local function ringPos(a)
					local ang = a * math.pi * 3
					return P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * R + UP * (1.3 + a * 2.2)
				end
				S.say(roll, "ZONA CHIUSA!", cA, 0.7)
				S.warn(P, 3.8, 1.4, c)
				local from0 = st.pos
				S.anim(0.35, function(a)
					st.pos = from0:Lerp(ringPos(0), a) + UP * (12 * a * (1 - a))
				end)
				G.after(0.35, function()
					local last = ringPos(0)
					local made = 0
					S.anim(1, function(a)
						st.pos = ringPos(a)
						local want = math.floor(a * NSEG)
						while made < want do
							made = made + 1
							local q = ringPos(made / NSEG)
							local len = (q - last).Magnitude
							segs[made] = S.part({ size = Vector3.new(0.12, 0.6, len + 0.2), cf = CFrame.lookAt((q + last) / 2, q), color = (made % 2 == 0) and cA or cB, neon = made % 2 == 1, life = L })
							last = q
						end
					end)
				end, "nastro giro")
				S.seq({
					{ 1.4, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "IMPACCHETTATO!", c = cA, size = 1 })
						S.hit(u, P, 3.8, 2 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = rec })
						local from = st.pos
						S.anim(0.35, function(a)
							st.pos = from:Lerp(G.pos(u) + d * 2 + UP * 2, S.ease.out(a))
						end)
						S.say(u.model, "IL CAPO LO TENGO IO!", cA, 0.7)
					end },
					{ 1.95, function()
						S.show("label", P + UP * 8, { tx = "TIRA!", c = c, size = 1.2 })
						S.warn(P, 3.8, 0.65, c)
					end },
					{ 2.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						-- il nastro si srotola dall'ultimo giro al primo: il nemico gira come una trottola
						S.anim(0.4, function(a)
							local keep = math.floor((1 - a) * NSEG)
							for i = NSEG, keep + 1, -1 do
								if segs[i] then
									S.remove(segs[i])
									segs[i] = nil
								end
							end
						end)
						S.show("label", P + UP * 7, { tx = "TROTTOLAAA!", c = cB, size = 1.3 })
						S.show("glyphs", P + UP * 4, { tx = "@", c = cA, mode = "spin", n = 5 })
						S.fx("vortex", { c = cA, pos = P, r = 3.5, time = 0.6 })
						local n, list = S.hit(u, P, 3.8, 8 * k, { knock = 26, up = 8, fx = item.fx, bag = rec })
						for i = 1, #list do
							S.status(list[i].u, "confuse", 1.5)
						end
					end },
					{ 3.3, function()
						S.say(roll, "TUTTO RIAVVOLTO!", cB, 0.5)
						S.fade(roll, 0.4)
						S.fade(core, 0.4)
					end },
				})
			end, "nastro_cantiere")
		end,
	}
end
