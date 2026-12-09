-- NASTRO DA CANTIERE (stella Q, trap): le zone col nastro dove si resta impigliati restano. In piu' spuntano
-- due paletti, uno accanto a te e uno dietro al nemico, e il nastro bianco e rosso si stende per terra fra i
-- due passandogli sotto i piedi. Tu scuoti il tuo capo, "SU E GIU'!": una gobba corre lungo il nastro come
-- un'onda nella corda e lo fa saltellare. "PIU' FORTE!": la seconda onda e' enorme e lo lancia per aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(225, 40, 40)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local N = 14

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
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
				if d.Magnitude < 0.1 then
					d = dir
				end
				local A = S.ground(G.pos(u) + d * 3)
				local B = S.ground(P + d * 6)
				local L = 3.6
				local posts = {}
				for i = 1, 2 do
					posts[i] = S.part({ shape = "Cylinder", size = Vector3.new(3, 0.6, 0.6), color = (i == 1) and cA or cB, life = L })
				end
				local segs = {}
				for i = 1, N do
					segs[i] = S.part({ size = Vector3.new(1.4, 0.12, 1), color = (i % 2 == 0) and cA or cB, neon = (i % 2 == 1), life = L })
				end
				-- x = dove sta la gobba (0..1 lungo il nastro), h = altezza, w = larghezza, lay = quanto e' steso
				local st = { x = -1, h = 0, w = 0.1, lay = 0, rise = 0 }
				local function at(s)
					local g = (s - st.x) / st.w
					return A:Lerp(B, s) + UP * (0.15 + st.h * math.exp(-g * g))
				end
				S.loop(function(dt)
					if not segs[1].Parent then
						return false
					end
					posts[1].CFrame = CFrame.new(A + UP * (1.5 * st.rise - 1.5) - d) * CFrame.Angles(0, 0, math.pi / 2)
					posts[2].CFrame = CFrame.new(B + UP * (1.5 * st.rise - 1.5) + d) * CFrame.Angles(0, 0, math.pi / 2)
					local last = at(0)
					for i = 1, N do
						local q = at(math.min(i / N, st.lay))
						local len = (q - last).Magnitude
						segs[i].Size = Vector3.new(1.4, 0.12, math.max(0.05, len + 0.1))
						segs[i].CFrame = CFrame.lookAt((q + last) / 2, q + d * 0.001)
						last = q
					end
					return S.alive(rec)
				end, L)
				S.anim(0.25, function(a)
					st.rise = S.ease.back(a)
				end)
				S.anim(0.4, function(a)
					st.lay = a
				end)
				S.say(posts[2], "ZONA DELIMITATA!", cA, 0.6)
				local function wave(t0, h, w, dmg, up, text)
					local seen = {}
					local last
					S.seq({
						{ t0, function()
							S.say(u.model, text, cA, 0.6)
							S.warn(P, 3.2, 0.9, c)
						end },
						{ t0 + 0.5, function()
							st.h = h
							st.w = w
							S.anim(0.7, function(a)
								st.x = -0.1 + 1.2 * a
								local p = A:Lerp(B, math.clamp(st.x, 0, 1)) + UP * 2.5
								if last and u.alive and S.alive(rec) then
									S.sweep(u, last, p, 2.6, dmg, { knock = 6, up = up, slow = 1, fx = item.fx, bag = rec }, seen)
								end
								last = p
							end, function()
								st.h = 0
								st.x = -1
							end)
						end },
					})
				end
				wave(0.4, 2.2, 0.08, 4 * k, 8, "SU E GIU'!")
				wave(1.6, 5, 0.12, 8 * k, 26, "PIU' FORTE!")
				S.seq({
					{ 2.75, function()
						S.show("label", P + UP * 7, { tx = "OOOPLA'!", c = cB, size = 1.2 })
					end },
					{ 3.1, function()
						for i = 1, N do
							S.fade(segs[i], 0.3)
						end
						S.fade(posts[1], 0.3)
						S.fade(posts[2], 0.3)
					end },
				})
			end, "nastro_cantiere")
		end,
	}
end
